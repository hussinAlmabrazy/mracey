// ============ أدوات رفع الملفات من المتصفح ============
// ضغط صور المستندات قبل الإرسال (Canvas) — يمنع فشل حفظ الطلب
// عندما يتجاوز حجم المرفقات حد نشر Netlify (~6MB لكل طلب Server Action)
// لأن الطلب يُرسل كامل الملفات دفعة واحدة ولا يظهر أي خطأ للزائر حينها.
"use client";

/** الحد الأقصى لمجموع ملفات طلب واحد (ميجابايت) — أقل بقليل من حد المنصة */
export const TOTAL_UPLOAD_LIMIT_MB = 5;
/** الحد الأقصى لملف واحد (ميجابايت) — مطابق لحد الخادم في lib/files.ts */
export const SINGLE_FILE_LIMIT_MB = 10;
/** أبعاد أقصى للصورة بعد الضغط */
const MAX_IMAGE_DIM = 1600;
/** جودة JPEG بعد الضغط */
const JPEG_QUALITY = 0.72;
/** الصور الأصغر من هذا الحجم تُرسل كما هي (بايت) */
const SKIP_COMPRESSION_BYTES = 250 * 1024;

export function formatKb(bytes: number): string {
  if (bytes >= 1024 * 1024) return `${(bytes / (1024 * 1024)).toFixed(1)}MB`;
  return `${Math.max(1, Math.round(bytes / 1024))}KB`;
}

export function isImageFile(file: File): boolean {
  return /^image\/(jpeg|jpg|png|webp)$/i.test(file.type) || /\.(jpe?g|png|webp)$/i.test(file.name);
}

/**
 * يضغط صور JPG/PNG/WEBP عبر <canvas> (تصغير الأبعاد + JPEG بجودة معتدلة)
 * ويُعيد ملف PDF أو الصورة الصغيرة كما هي. يعيد الملف الأصلي عند أي خطأ.
 * الاسم يبقى بامتداد .jpg بعد الضغط ليطابق قائمة MIME المسموحة في الخادم.
 */
export async function compressForUpload(file: File): Promise<File> {
  try {
    if (!isImageFile(file) || file.size <= SKIP_COMPRESSION_BYTES) return file;
    if (/\.png$/i.test(file.name) && file.size <= 400 * 1024) return file; // PNG صغير يُترك (نصوص/مخططات)

    const bitmap = await createImageBitmap(file);
    const scale = Math.min(1, MAX_IMAGE_DIM / Math.max(bitmap.width, bitmap.height));
    const w = Math.max(1, Math.round(bitmap.width * scale));
    const h = Math.max(1, Math.round(bitmap.height * scale));

    const canvas = document.createElement("canvas");
    canvas.width = w;
    canvas.height = h;
    const ctx = canvas.getContext("2d");
    if (!ctx) return file;
    ctx.imageSmoothingEnabled = true;
    ctx.imageSmoothingQuality = "high";
    ctx.drawImage(bitmap, 0, 0, w, h);
    bitmap.close?.();

    const blob = await new Promise<Blob | null>((resolve) =>
      canvas.toBlob((b) => resolve(b), "image/jpeg", JPEG_QUALITY)
    );
    if (!blob || blob.size === 0) return file;

    // لا معنى للاحتفاظ بنتيجة أكبر من الأصل
    if (blob.size >= file.size) return file;

    const baseName = file.name.replace(/\.[^.]+$/, "") || "document";
    const compressed = new File([blob], `${baseName}.jpg`, { type: "image/jpeg", lastModified: Date.now() });
    return compressed;
  } catch {
    return file; // أي فشل في الضغط لا يمنع الرفع الأصلي
  }
}

/**
 * يستبدل ملفات حقل الإدخال بالنسخة المضغوطة (DataTransfer)
 * حتى يحمل إرسال النموذج الأصلي الملفات المضغوطة دون تدخل يدوي.
 * يُعيد الملف النهائي (المضغوط أو الأصلي).
 */
export async function compressInputFile(input: HTMLInputElement, onDone?: (file: File) => void): Promise<File | null> {
  const file = input.files?.[0];
  if (!file) return null;
  const compressed = await compressForUpload(file);
  if (compressed !== file) {
    try {
      const dt = new DataTransfer();
      dt.items.add(compressed);
      input.files = dt.files;
    } catch {
      // متصفحات نادرة لا تدعم تعيين files — يُرفع الأصل كما هو
    }
  }
  onDone?.(compressed);
  return compressed;
}
