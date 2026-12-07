"use client";

// ============ حوار تجديد الترخيص — خيارات المدة: شهر / 3 / 6 / سنة / سنتان ============
// المدة تبدأ من تاريخ اليوم (بطلب المالك) — لا تُضاف فوق المتبقي
// مشترك بين: صفحة تفاصيل المكتب (زر كامل) وجدول المكاتب (زر أيقونة)
import { useState } from "react";
import { toast } from "sonner";
import { updateLicense } from "@/app/actions/admin";
import { Button } from "@/components/ui/button";
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle, DialogTrigger } from "@/components/ui/dialog";
import { RotateCcw, Loader2, CalendarClock, AlertTriangle } from "lucide-react";
import { formatDateAr } from "@/lib/format";
import { LICENSE_RENEWAL_OPTIONS } from "@/lib/constants";

// (أزيلت computeNewEnd — المدة تبدأ من اليوم في كل الحالات)

export function LicenseRenewDialog({
  licenseId, licenseKey, endDate, officeName, disabled, variant = "button",
}: {
  licenseId: string;
  licenseKey?: string;
  endDate: Date | string | null;
  officeName?: string;
  disabled?: boolean;
  variant?: "button" | "icon";
}) {
  const [open, setOpen] = useState(false);
  const [busyDays, setBusyDays] = useState<number | null>(null);

  const renew = async (days: number) => {
    setBusyDays(days);
    try {
      const res = await updateLicense(licenseId, "renew", days);
      if (res.ok) {
        toast.success(res.message);
        setOpen(false);
      } else {
        toast.error(res.error || "تعذر تنفيذ التجديد");
      }
    } finally {
      setBusyDays(null);
    }
  };

  return (
    <Dialog open={open} onOpenChange={(v) => { if (!busyDays) setOpen(v); }}>
      <DialogTrigger asChild>
        {variant === "icon" ? (
          <Button variant="ghost" size="sm" className="h-7 w-7 p-0" title="تجديد الترخيص — شهر / 3 / 6 / سنة / سنتان" disabled={disabled}>
            <RotateCcw className="h-3.5 w-3.5 text-emerald-600" />
          </Button>
        ) : (
          <Button size="sm" variant="outline" className="gap-1.5 text-xs font-bold h-8 text-emerald-700 border-emerald-300 hover:bg-emerald-50" disabled={disabled}>
            <RotateCcw className="h-3.5 w-3.5" /> تجديد الترخيص
          </Button>
        )}
      </DialogTrigger>
      <DialogContent className="sm:max-w-md">
        <DialogHeader>
          <DialogTitle className="flex items-center gap-2 text-sm">
            <RotateCcw className="h-4 w-4 text-primary" /> تجديد الترخيص
          </DialogTitle>
          <DialogDescription className="text-xs leading-5">
            {licenseKey ? <><code className="nums" dir="ltr">{licenseKey}</code>{officeName ? ` — ${officeName}` : ""}<br /></> : null}
            {endDate
              ? <>ينتهي حالياً في <b className="nums">{formatDateAr(endDate)}</b> — اختر مدة التجديد، وتبدأ المدة الجديدة من اليوم:</>
              : "الترخيص غير مفعّل بعد — تبدأ المدة من اليوم:"}
          </DialogDescription>
        </DialogHeader>

        <div className="grid grid-cols-2 gap-2.5 pt-1">
          {LICENSE_RENEWAL_OPTIONS.map((opt) => {
            const newEnd = new Date(Date.now() + opt.days * 86400000); // المدة تبدأ من اليوم
            const busy = busyDays === opt.days;
            const wide = opt.days === 730; // السنتان — بطاقة عريضة مميزة في الصف الأخير
            const currentEnd = endDate ? new Date(endDate).getTime() : null;
            const shortens = currentEnd != null && newEnd.getTime() < currentEnd; // تنبيه: هذا الخيار يُنهي الترخيص قبل موعده الحالي
            return (
              <button
                key={opt.days}
                type="button"
                disabled={busyDays != null}
                onClick={() => renew(opt.days)}
                className={`rounded-xl border p-3 text-right space-y-1.5 disabled:opacity-50 transition-colors ${
                  wide
                    ? "col-span-2 border-emerald-200 bg-emerald-50/40 hover:border-emerald-400 hover:bg-emerald-100/60 dark:border-emerald-900 dark:bg-emerald-950/20"
                    : "border-border hover:border-emerald-300 hover:bg-emerald-50/50"
                }`}
              >
                <p className="text-sm font-extrabold">{opt.label}</p>
                <p className="text-[10px] text-muted-foreground nums">{opt.sub}</p>
                <p className="text-[10px] text-muted-foreground flex items-center gap-1">
                  <CalendarClock className="h-3 w-3 shrink-0" />
                  <span className="truncate nums">حتى {formatDateAr(newEnd)}</span>
                </p>
                {shortens && (
                  <p className="text-[10px] font-bold text-amber-600 dark:text-amber-500 flex items-center gap-1">
                    <AlertTriangle className="h-3 w-3 shrink-0" />
                    <span className="truncate">أقصر من المدة الحالية</span>
                  </p>
                )}
                {busy && <Loader2 className="h-3.5 w-3.5 animate-spin text-emerald-600" />}
              </button>
            );
          })}
        </div>

        <DialogFooter className="pt-1">
          <Button type="button" variant="outline" size="sm" className="text-xs font-bold h-8" onClick={() => setOpen(false)} disabled={busyDays != null}>
            إلغاء
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
