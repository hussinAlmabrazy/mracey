// ============ حذف مكتب نهائياً مع كل تبعاته (منطق مشترك) ============
// يستخدمه أكشن مدير المنصة (deleteOffice) وسكربتات الصيانة معاً.
// لا يستورد أي وحدة خادم — يستقبل عميل Prisma جاهزاً من المتصل.
import type { PrismaClient } from "@prisma/client";

export type OfficeDeleteReport = {
  officeName: string;
  officeSlug: string;
  users: number;
  customers: number;
  requests: number;
  shipments: number;
  services: number;
  payments: number;
  invoices: number;
  costItems: number;
  notifications: number;
  messageLogs: number;
  auditLogs: number;
  templates: number;
  licenses: number;
  fileChunks: number;
  passwordResets: number;
};

/**
 * حذف المكتب نهائياً بكل بياناته: مستخدموه وعملاؤه وطلباته وشحناته وماليته
 * وخدماته وقوالب إشعاراته وسجلات تدقيقه وتراخيصه وأسعار صرفه ومرفقاته
 * المكدّسة داخل القاعدة (FileChunk بمفاتيح {officeId}/...).
 *
 * الترتيب آمن للعلاقات الخارجية (حذف الأبناء قبل الآباء) — لا يعتمد على
 * سلوك التتالي الضمني، ويعمل على SQLite المحلي وTurso السحابي معاً.
 *
 * ملاحظة: لا يكتب سجل التدقيق — المتصل مسؤول عنه بعد النجاح
 * (بـ officeId=null كي يبقى السجل بعد حذف سجلات المكتب نفسها).
 */
export async function deleteOfficeTree(prisma: PrismaClient, officeId: string): Promise<OfficeDeleteReport> {
  const office = await prisma.office.findUnique({ where: { id: officeId } });
  if (!office) throw new Error("المكتب غير موجود");

  // جمع معرفات الطلب (سجل الحالات لا يملك عمود officeId)
  const reqIds = (await prisma.request.findMany({ where: { officeId }, select: { id: true } })).map((r) => r.id);
  // جمع معرفات الحسابات (رموز استعادة كلمة المرور تشير إليها بنص لا بعلاقة)
  const userIds = (await prisma.user.findMany({ where: { officeId }, select: { id: true } })).map((u) => u.id);
  const customerIds = (await prisma.customer.findMany({ where: { officeId }, select: { id: true } })).map((c) => c.id);

  const n = {
    users: userIds.length,
    customers: customerIds.length,
    requests: reqIds.length,
  };

  // 1) الإشعارات وسجلات الرسائل وسجلات التدقيق الخاصة بالمكتب
  const notifications = await prisma.notification.deleteMany({ where: { officeId } });
  const messageLogs = await prisma.messageLog.deleteMany({ where: { officeId } });
  const auditLogs = await prisma.auditLog.deleteMany({ where: { officeId } });

  // 2) المهام والمالية (بنود التكاليف والمدفوعات والفواتير)
  const tasks = await prisma.task.deleteMany({ where: { officeId } });
  const costItems = await prisma.costItem.deleteMany({ where: { officeId } });
  const payments = await prisma.payment.deleteMany({ where: { officeId } });
  const invoices = await prisma.invoice.deleteMany({ where: { officeId } });

  // 3) محتوى الطلبات: التعليقات والمستندات وسجل الحالات، ثم الشحنات (تتتالى بنودها وخطواتها وقوائمها) ثم الطلبات نفسها
  await prisma.comment.deleteMany({ where: { officeId } });
  await prisma.requestDocument.deleteMany({ where: { officeId } });
  if (reqIds.length) await prisma.requestStatusHistory.deleteMany({ where: { requestId: { in: reqIds } } });
  const shipments = await prisma.shipment.deleteMany({ where: { officeId } });
  await prisma.request.deleteMany({ where: { officeId } });

  // 4) رموز استعادة كلمة المرور للحسابات المحذوفة
  let passwordResets = 0;
  if (userIds.length) {
    const r1 = await prisma.passwordReset.deleteMany({ where: { accountType: "USER", accountId: { in: userIds } } });
    passwordResets += r1.count;
  }
  if (customerIds.length) {
    const r2 = await prisma.passwordReset.deleteMany({ where: { accountType: "CUSTOMER", accountId: { in: customerIds } } });
    passwordResets += r2.count;
  }

  // 5) العملاء ثم مستخدمو المكتب
  await prisma.customer.deleteMany({ where: { officeId } });
  await prisma.user.deleteMany({ where: { officeId } });

  // 6) الكتالوج: الخدمات (تتتالى مستنداتها ومراحلها وحقولها) ثم التصنيفات
  const services = await prisma.service.deleteMany({ where: { officeId } });
  await prisma.serviceCategory.deleteMany({ where: { officeId } });

  // 7) قوالب الإشعارات وأسعار الصرف والتراخيص
  const templates = await prisma.notificationTemplate.deleteMany({ where: { officeId } });
  await prisma.exchangeRate.deleteMany({ where: { officeId } });
  const licenses = await prisma.license.deleteMany({ where: { officeId } });

  // 8) المرفقات المكدّسة داخل القاعدة (مفاتيح {officeId}/folder/...)
  const fileChunks = await prisma.fileChunk.deleteMany({ where: { path: { startsWith: `${officeId}/` } } });

  // 9) المكتب نفسه
  await prisma.office.delete({ where: { id: officeId } });

  return {
    officeName: office.name,
    officeSlug: office.slug,
    users: n.users,
    customers: n.customers,
    requests: n.requests,
    shipments: shipments.count,
    services: services.count,
    payments: payments.count,
    invoices: invoices.count,
    costItems: costItems.count,
    notifications: notifications.count,
    messageLogs: messageLogs.count,
    auditLogs: auditLogs.count,
    templates: templates.count,
    licenses: licenses.count,
    fileChunks: fileChunks.count,
    passwordResets,
  };
}
