"use client";

// ============ نموذج فحص إرسال البريد (زر واحد) ============
// أداة تشخيص مؤقتة لمالك الموقع — تعمل عند MAIL_DEBUG=true فقط (السيرفر يرفض غير ذلك)

import { useActionState } from "react";
import { runMailTest, type MailTestState } from "@/app/mail-test/actions";
import { Button } from "@/components/ui/button";
import { Alert, AlertDescription } from "@/components/ui/alert";
import { Loader2, SendHorizontal, CheckCircle2, AlertCircle } from "lucide-react";

export function MailTestForm() {
  const [state, action, pending] = useActionState(runMailTest, undefined);

  return (
    <form action={action} className="space-y-4">
      {state?.message && (
        <Alert variant={state.ok ? "default" : "destructive"} className="py-2.5">
          {state.ok ? <CheckCircle2 className="h-4 w-4 text-teal-600" /> : <AlertCircle className="h-4 w-4" />}
          <AlertDescription className="text-xs font-medium leading-relaxed">
            {state.message}
            {state.detail && (
              <span dir="ltr" className="mt-1.5 block rounded bg-muted px-2 py-1 text-[10px] font-mono text-muted-foreground break-all">
                {state.detail}
              </span>
            )}
          </AlertDescription>
        </Alert>
      )}
      <Button type="submit" className="w-full font-bold gap-2 h-11" disabled={pending}>
        {pending ? <Loader2 className="h-4 w-4 animate-spin" /> : <SendHorizontal className="h-4 w-4" />}
        إرسال رسالة اختبار الآن
      </Button>
      <p className="text-[11px] text-muted-foreground text-center leading-relaxed">
        الرسالة تذهب إلى بريد المُرسِل نفسه فقط — إن فشل الإرسال يظهر السبب بالاسم مع نص رد Brevo الخام
        (انسخه وشاركه مع مساعدك إن لم يكن الحل واضحاً)
      </p>
    </form>
  );
}
