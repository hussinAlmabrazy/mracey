"use client";

// ============ حوار حذف المكتب نهائياً — لإطلاق المنصة نظيفة (إزالة المكاتب التجريبية) ============
// حذف لا رجعة فيه بكل بيانات المكتب — يتطلب كتابة اسم المكتب نفسه للتأكيد.
// مشترك بين: جدول المكاتب (زر أيقونة) وصفحة تفاصيل المكتب (زر أحمر كامل).
import { useState, useTransition } from "react";
import { useRouter } from "next/navigation";
import { toast } from "sonner";
import { deleteOffice } from "@/app/actions/admin";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle, DialogTrigger } from "@/components/ui/dialog";
import { Trash2, Loader2, TriangleAlert } from "lucide-react";

export function OfficeDeleteDialog({
  officeId, officeName, usersCount, customersCount, requestsCount, servicesCount, variant = "button", disabled, redirectAfter,
}: {
  officeId: string;
  officeName: string;
  usersCount?: number;
  customersCount?: number;
  requestsCount?: number;
  servicesCount?: number;
  disabled?: boolean;
  variant?: "button" | "icon";
  redirectAfter?: string;
}) {
  const [open, setOpen] = useState(false);
  const [typed, setTyped] = useState("");
  const [pending, startTransition] = useTransition();
  const router = useRouter();

  const confirmed = typed.trim() === officeName.trim() && typed.length > 0;

  const submit = () => {
    startTransition(async () => {
      const res = await deleteOffice(officeId, typed);
      if (res.ok) {
        toast.success(res.message);
        setOpen(false);
        setTyped("");
        // صفحة التفاصيل لمكتب محذوف لا وجود لها — التحويل لجدول المكاتب
        if (redirectAfter) router.push(redirectAfter);
      } else {
        toast.error(res.error || "تعذر تنفيذ الحذف");
      }
    });
  };

  return (
    <Dialog open={open} onOpenChange={(v) => { if (!pending) setOpen(v); }}>
      <DialogTrigger asChild>
        {variant === "icon" ? (
          <Button variant="ghost" size="sm" className="h-7 w-7 p-0" title="حذف المكتب نهائياً (مع كل بياناته)" disabled={disabled}>
            <Trash2 className="h-3.5 w-3.5 text-rose-600" />
          </Button>
        ) : (
          <Button size="sm" variant="outline" className="gap-1.5 text-xs font-bold h-8 text-rose-700 border-rose-300 hover:bg-rose-50" disabled={disabled}>
            <Trash2 className="h-3.5 w-3.5" /> حذف المكتب نهائياً
          </Button>
        )}
      </DialogTrigger>
      <DialogContent className="sm:max-w-md">
        <DialogHeader>
          <DialogTitle className="flex items-center gap-2 text-sm text-rose-700">
            <TriangleAlert className="h-4 w-4" /> حذف مكتب نهائياً — لا رجعة فيه
          </DialogTitle>
          <DialogDescription className="text-xs leading-5">
            سيُحذف مكتب <b>{officeName}</b> بكل بياناته نهائياً ولا يمكن استعادته.
          </DialogDescription>
        </DialogHeader>

        <div className="rounded-xl border border-rose-200 bg-rose-50/60 p-3.5 space-y-2">
          <p className="text-[11px] font-extrabold text-rose-800">ما سيُحذف مع المكتب:</p>
          <ul className="text-[11px] text-rose-700 space-y-1 list-disc pr-4 leading-5">
            {usersCount != null && <li>{usersCount} مستخدم (مدير/موظفون) — لن يعودوا قادرين على الدخول</li>}
            {customersCount != null && <li>{customersCount} عميل وكل طلباتهم ومستنداتهم</li>}
            {requestsCount != null && <li>{requestsCount} طلب بمراحله وشحناته ومعاملاته المالية</li>}
            {servicesCount != null && <li>{servicesCount} خدمة وقوالب الإشعارات وأسعار الصرف وسجلات المكتب</li>}
            <li>الترخيص والمفتاح (مفتاحات التتبع القديمة للعملاء ستتوقف)</li>
          </ul>
        </div>

        <div className="space-y-1.5 pt-1">
          <label className="text-xs font-bold">
            للتأكيد اكتب اسم المكتب <span className="text-rose-500">حرفياً</span>:
          </label>
          <Input
            value={typed}
            onChange={(e) => setTyped(e.target.value)}
            placeholder={officeName}
            className="h-9 text-xs"
            dir="auto"
          />
        </div>

        <DialogFooter className="gap-2">
          <Button type="button" variant="outline" onClick={() => setOpen(false)} disabled={pending}>إلغاء</Button>
          <Button
            type="button"
            variant="destructive"
            className="font-bold gap-1.5"
            disabled={!confirmed || pending}
            onClick={submit}
          >
            {pending ? <Loader2 className="h-4 w-4 animate-spin" /> : <Trash2 className="h-4 w-4" />}
            حذف نهائي لا رجعة فيه
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
