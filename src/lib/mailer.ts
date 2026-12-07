// ============ مرسل البريد الإلكتروني — Brevo (مجاني بالكامل) ============
// يرسل رمز استعادة كلمة المرور إلى بريد صاحب الحساب مباشرة.
// يعمل عبر HTTP API بـ fetch فقط — بلا أي حزمة إضافية (لا nodemailer)
// ولا يعمل شيئاً ما لم تُضبط متغيرات BREVO_API_KEY و MAIL_FROM_EMAIL.
//
// الخطة المجانية في Brevo: 300 رسالة في اليوم (تتجدد يومياً، بلا بطاقة ائتمانية).
// التوثيق: developers.brevo.com — POST /v3/smtp/email مع ترويسة api-key.

const BREVO_SEND_URL = "https://api.brevo.com/v3/smtp/email";

/** هل مزود البريد مضبوط؟ (يقرأ المتغيرات وقت التنفيذ — لا يُخزَّن مسبقاً) */
export function isMailConfigured(): boolean {
  return Boolean(process.env.BREVO_API_KEY && process.env.MAIL_FROM_EMAIL);
}

/** فحص تشخيصي مؤقت لمالك الموقع: عند MAIL_DEBUG=true تُعرض أسباب فشل الإرسال
 *  في رسالة الخطأ وفي أداة /mail-test — أزله بعد انتهاء الفحص (افتراضياً معطّل) */
export function isMailDebug(): boolean {
  return process.env.MAIL_DEBUG === "true";
}

/** اسم المرسل المعروض في رأس الرسالة (اختياري — افتراضي: منصة مراسي) */
export function mailFromName(): string {
  return process.env.MAIL_FROM_NAME || "منصة مراسي";
}

export type MailErrorKind = "mail_not_configured" | "brevo_rejected" | "network";

export type MailSendResult =
  | { ok: true }
  | { ok: false; error: MailErrorKind; httpStatus?: number; brevoCode?: string; brevoMessage?: string };

/** صياغة سبب الفشل بالعربية — تُعرض فقط عند MAIL_DEBUG=true (تشخيص المالك) */
export function describeMailFailure(r: {
  ok: false;
  error: MailErrorKind;
  httpStatus?: number;
  brevoCode?: string;
  brevoMessage?: string;
}): string {
  if (r.error === "mail_not_configured") {
    return "متغيرات مزود البريد غير مضبوطة — BREVO_API_KEY أو MAIL_FROM_EMAIL ناقص في متغيرات الموقع";
  }
  if (r.error === "network") {
    return "موقعك لم يتمكن من الوصول إلى خدمة Brevo الآن (اتصال) — أعد المحاولة بعد قليل";
  }
  const s = r.httpStatus;
  if (s === 401) {
    return "Brevo يرفض مفتاح API (401) — قيمة BREVO_API_KEY في متغيرات الموقع غير مطابقة للمفتاح؛ انسخه كاملاً من صفحة SMTP & API (يبدأ بـ xkeysib-) وأعد النشر";
  }
  if (s === 403) {
    return "Brevo يحجب الإرسال من حسابك (403) — غالباً حساب جديد قيد المراجعة أو ناقص التنشيط: أكمل بيانات حسابك في brevo.com (الملف الشخصي وبيانات الشركة) ثم أعد المحاولة بعد ساعة";
  }
  if (s === 400) {
    return "Brevo رفض الطلب (400) — غالباً بريد المُرسِل غير مؤكد أو غير مطابق: أكّد بريد المُرسِل في Brevo (رابط التأكيد في بريدك) وتأكد أن MAIL_FROM_EMAIL يطابقه تماماً";
  }
  return `Brevo رفض الطلب (رمز HTTP ${s ?? "غير معروف"}) — راجع تفاصيل الرفض مع مساعدك`;
}

/** إرسال رسالة عبر Brevo — بلا استثناءات خارجية، النتيجة تحمل النجاح أو سبب الفشل */
export async function sendMail(opts: {
  to: string;
  subject: string;
  html: string;
  text: string;
}): Promise<MailSendResult> {
  const apiKey = process.env.BREVO_API_KEY;
  const from = process.env.MAIL_FROM_EMAIL;
  if (!apiKey || !from) return { ok: false, error: "mail_not_configured" };

  try {
    const res = await fetch(BREVO_SEND_URL, {
      method: "POST",
      headers: {
        "api-key": apiKey,
        "content-type": "application/json; charset=utf-8",
        accept: "application/json",
      },
      body: JSON.stringify({
        sender: { name: mailFromName(), email: from },
        to: [{ email: opts.to }],
        subject: opts.subject,
        htmlContent: opts.html,
        textContent: opts.text,
      }),
    });

    if (!res.ok) {
      // تفاصيل الرفض تُطبع في سجل الخادم فقط (لا تُعاد للمتصفح كي لا تسرّب شيئاً)
      // — وتظهر لصاحب الموقع في أداة /mail-test فقط عند MAIL_DEBUG=true
      const detail = await res.text().catch(() => "");
      console.error(`[mailer] رفض Brevo الطلب (${res.status}): ${detail.slice(0, 300)}`);
      let brevoCode: string | undefined;
      let brevoMessage: string | undefined;
      try {
        const j = JSON.parse(detail) as { code?: unknown; message?: unknown };
        if (typeof j.code === "string") brevoCode = j.code;
        if (typeof j.message === "string") brevoMessage = j.message;
      } catch {
        /* جسم غير JSON — يبقى التفصيل في سجل الخادم فقط */
      }
      return { ok: false, error: "brevo_rejected", httpStatus: res.status, brevoCode, brevoMessage };
    }
    return { ok: true };
  } catch (err) {
    console.error("[mailer] تعذّر الاتصال بمزود البريد:", err);
    return { ok: false, error: "network" };
  }
}

/** بناء رسالة رمز التحقق (عربية RTL) — النص والنسخة HTML معاً */
export function buildOtpEmail(code: string, minutes: number): {
  subject: string;
  html: string;
  text: string;
} {
  const digits = code.replace(/\D/g, "") || code;
  const subject = `رمز استعادة كلمة المرور — منصة مراسي (${digits})`;
  const text =
    `رمز التحقق الخاص بك في منصة مراسي: ${digits}\n` +
    `الرمز صالح لمدة ${minutes} دقيقة من الآن.\n` +
    `إن لم تطلب استعادة كلمة المرور فتجاهل هذه الرسالة، ولا تشارك الرمز مع أي أحد.`;
  const html = `<!DOCTYPE html>
<html lang="ar" dir="rtl">
<body style="margin:0;padding:24px;background:#f2f5f5;font-family:Tahoma,Arial,sans-serif;">
<div style="max-width:480px;margin:auto;background:#ffffff;border:1px solid #e2e8e8;border-radius:12px;padding:28px;direction:rtl;text-align:right;">
<h2 style="margin:0 0 12px;font-size:18px;color:#0f766e;">استعادة كلمة المرور — منصة مراسي</h2>
<p style="margin:0 0 16px;font-size:14px;color:#334155;line-height:1.8;">رمز التحقق الخاص بك لإعادة تعيين كلمة المرور:</p>
<div style="margin:0 0 16px;padding:14px;background:#ecfdf5;border:1px solid #a7f3d0;border-radius:10px;text-align:center;">
<span style="font-size:30px;font-weight:bold;letter-spacing:8px;color:#065f46;direction:ltr;display:inline-block;">${digits}</span>
</div>
<p style="margin:0 0 8px;font-size:13px;color:#475569;line-height:1.8;">الرمز صالح لمدة ${minutes} دقيقة من الآن.</p>
<p style="margin:0;font-size:12px;color:#94a3b8;line-height:1.8;">إن لم تطلب استعادة كلمة المرور فتجاهل هذه الرسالة، ولا تشارك الرمز مع أي أحد.</p>
</div>
</body>
</html>`;
  return { subject, html, text };
}
