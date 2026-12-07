// ============ التخزين الآمن للملفات ============
// الطبقة الأساسية (الإنتاج والتطوير معاً): قاعدة البيانات نفسها —
// بايتات الملف تُخزَّن مقاطع Base64 في جدول FileChunk تحت المفتاح
// {officeId}/{folder}/{uuid}.{ext} (نفس المفتاح المكتوب في filePath للسجلات).
// السبب: دوال Netlify تعمل على نظام ملفات للقراءة فقط
// (ENOENT: mkdir '/var/task/storage') فأي تخزين قرصي هناك يفشل،
// بينما القاعدة (Turso في الإنتاج) متاحة ودائمة على كل المزودات بلا أي إعداد.
// طبقات قراءة احتياطية للملفات التي خُزِّنت قديماً قبل هذه النسخة:
// 2) Netlify Blobs (إن كانت مضبوطة في بيئة الدوال) 3) المجلد المحلي storage/
import "server-only";
import { promises as fs } from "fs";
import path from "path";
import crypto from "crypto";
import { db } from "@/lib/db";

const STORAGE_ROOT = path.join(process.cwd(), "storage");
const BLOB_STORE_NAME = "marasa-files";

const MIME_WHITELIST: Record<string, string> = {
  "application/pdf": "pdf",
  "image/jpeg": "jpg",
  "image/png": "png",
};

const EXT_WHITELIST = new Set(["pdf", "jpg", "jpeg", "png"]);
const MAX_SIZE_MB = 10;

/** حجم المقطع الخام قبل ترميز Base64 — 256KB يصبح ~349KB نصاً في الصف */
const CHUNK_BYTES = 256 * 1024;
/** عدد المقاطع المتوازية عند تجميع الملف للقراءة */
const READ_BATCH = 4;

function mimeFromExt(p: string): string {
  const ext = p.split(".").pop()?.toLowerCase();
  return ext === "pdf" ? "application/pdf" : ext === "png" ? "image/png" : "image/jpeg";
}

// ------- إنشاء جدول المقاطع تلقائياً (idempotent: IF NOT EXISTS) -------
// القاعدة القائمة للمستخدم تُنشئ الجدول عند أول رفع/قراءة بعد التحديث
// بلا أي أوامر يدوية، والقواعد الجديدة تنشئه من dump.sql / SCHEMA_SQL.
let ensurePromise: Promise<void> | null = null;
function ensureFileChunkTable(): Promise<void> {
  if (!ensurePromise) {
    ensurePromise = (async () => {
      await db.$executeRawUnsafe(
        'CREATE TABLE IF NOT EXISTS "FileChunk" (' +
          '"id" TEXT NOT NULL PRIMARY KEY, ' +
          '"path" TEXT NOT NULL, ' +
          '"idx" INTEGER NOT NULL, ' +
          '"data" TEXT NOT NULL' +
          ")"
      );
      await db.$executeRawUnsafe(
        'CREATE UNIQUE INDEX IF NOT EXISTS "FileChunk_path_idx_key" ON "FileChunk"("path", "idx")'
      );
      await db.$executeRawUnsafe(
        'CREATE INDEX IF NOT EXISTS "FileChunk_path_idx" ON "FileChunk"("path")'
      );
    })().catch((e) => {
      ensurePromise = null; // فشل الإعداد — يُعاد في الطلب التالي
      throw e;
    });
  }
  return ensurePromise;
}

/** حفظ ملف مرفوع داخل عزل المكتب — التحقق من الصيغة والحجم ثم مقاطع في القاعدة */
export async function saveUpload(
  file: File,
  officeId: string,
  folder: string
): Promise<{ path: string; size: number; mime: string; name: string }> {
  const ext = (file.name.split(".").pop() || "").toLowerCase();
  if (!EXT_WHITELIST.has(ext)) {
    throw new Error(`الصيغة غير مسموحة (.${ext}) — المسموح: PDF, JPG, PNG`);
  }
  const mime = file.type || (ext === "pdf" ? "application/pdf" : `image/${ext === "jpg" ? "jpeg" : ext}`);
  if (!MIME_WHITELIST[mime]) {
    // تسامح مع بعض المتصفحات التي ترسل أنواعاً فارغة
    if (mime && !Object.keys(MIME_WHITELIST).includes(mime)) {
      throw new Error("نوع الملف غير مدعوم");
    }
  }
  if (file.size > MAX_SIZE_MB * 1024 * 1024) {
    throw new Error(`حجم الملف يتجاوز ${MAX_SIZE_MB} ميجابايت`);
  }
  const safeFolder = folder.replace(/[^a-zA-Z0-9_-]/g, "/");
  const id = crypto.randomBytes(12).toString("hex");
  const fileName = `${id}.${ext}`;
  const relPath = `${officeId}/${safeFolder}/${fileName}`;
  const buffer = Buffer.from(await file.arrayBuffer());

  try {
    await ensureFileChunkTable();
    for (let i = 0; i < buffer.length; i += CHUNK_BYTES) {
      const chunk = buffer.subarray(i, Math.min(i + CHUNK_BYTES, buffer.length));
      await db.fileChunk.create({
        data: { path: relPath, idx: Math.floor(i / CHUNK_BYTES), data: chunk.toString("base64") },
      });
    }
  } catch (e) {
    console.error("FILE_DB_STORE_ERROR", e);
    try {
      // تنظيف المقاطع المكتوبة جزئياً كي لا تبقى يتيماً
      await db.fileChunk.deleteMany({ where: { path: relPath } });
    } catch {
      /* تنظيف بأفضل جهد */
    }
    throw new Error("تعذّر حفظ الملف في قاعدة البيانات — حاول مرة أخرى، وإن تكرر الخطأ تواصل مع الدعم");
  }
  return { path: relPath, size: file.size, mime, name: file.name };
}

/** قراءة ملف للتقديم عبر API بعد التحقق من الصلاحيات — القاعدة ثم الطبقات الاحتياطية */
export async function readStoredFile(relPath: string): Promise<{ buffer: Buffer; mime: string } | null> {
  // منع اجتياز المسار
  const normalized = path.normalize(relPath).replace(/^(\.\.(\/|\\|$))+/, "");

  // 1) قاعدة البيانات (المسار الأساسي)
  try {
    await ensureFileChunkTable();
    const idxRows = await db.fileChunk.findMany({
      where: { path: normalized },
      orderBy: { idx: "asc" },
      select: { idx: true },
    });
    // تكامل التسلسل 0..n-1 — فجوة تعني رفعاً تالفاً
    if (idxRows.length > 0 && idxRows.every((r, i) => r.idx === i)) {
      const parts: Buffer[] = [];
      let ok = true;
      for (let b = 0; b < idxRows.length && ok; b += READ_BATCH) {
        const batch = idxRows.slice(b, b + READ_BATCH);
        const rows = await Promise.all(
          batch.map((r) =>
            db.fileChunk.findUnique({ where: { path_idx: { path: normalized, idx: r.idx } }, select: { data: true } })
          )
        );
        if (rows.some((x) => !x)) ok = false;
        else for (const x of rows) parts.push(Buffer.from(x!.data, "base64"));
      }
      if (ok && parts.length > 0) {
        return { buffer: Buffer.concat(parts), mime: mimeFromExt(normalized) };
      }
      console.warn("FILE_CHUNKS_INCOMPLETE", normalized);
    }
  } catch (e) {
    console.warn("FILE_DB_READ_ERROR", e instanceof Error ? e.message : e); // نكمل للطبقات الاحتياطية
  }

  // 2) Netlify Blobs (توافق خلفي — إن كانت مضبوطة في بيئة الدوال)
  const store = await getBlobsStore();
  if (store) {
    try {
      const data = await store.get(normalized, { type: "arrayBuffer" });
      if (data) {
        return { buffer: Buffer.from(data), mime: mimeFromExt(normalized) };
      }
    } catch {
      // نكمل إلى المسار المحلي
    }
  }

  // 3) نظام الملفات المحلي (التطوير/المعاينة)
  const abs = path.join(STORAGE_ROOT, normalized);
  if (!abs.startsWith(STORAGE_ROOT)) return null;
  try {
    const buffer = await fs.readFile(abs);
    return { buffer, mime: mimeFromExt(abs) };
  } catch {
    return null;
  }
}

export function storageSizeMb(bytes: number): number {
  return Math.round((bytes / (1024 * 1024)) * 100) / 100;
}

// ------- Netlify Blobs (قراءة احتياطية فقط عند توفر البيئة) -------
let blobsStoreCache: unknown | null | undefined = undefined;

function blobsEnabled(): boolean {
  // بيئة الدوال على Netlify تضبط هذه المتغيرات تلقائياً؛ غيابها = تطوير محلي
  return Boolean(process.env.NETLIFY_BLOBS_CONTEXT || process.env.NETLIFY);
}

async function getBlobsStore(): Promise<any | null> {
  if (blobsStoreCache !== undefined) return blobsStoreCache;
  if (!blobsEnabled()) {
    blobsStoreCache = null;
    return null;
  }
  try {
    const mod: any = await import("@netlify/blobs");
    const store = await mod.getStore(BLOB_STORE_NAME);
    blobsStoreCache = store && typeof store.get === "function" ? store : null;
  } catch (e) {
    console.warn("NETLIFY_BLOBS_UNAVAILABLE — تخطي طبقة قراءة Blobs", e instanceof Error ? e.message : e);
    blobsStoreCache = null;
  }
  return blobsStoreCache;
}
