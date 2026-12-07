-- تفريغ قاعدة بيانات منصة مراسي (مخطط + بيانات)
-- المصدر: db/custom.db — يُولّد عبر: bun scripts/db-dump.ts
PRAGMA foreign_keys=OFF;
BEGIN TRANSACTION;

CREATE TABLE "AuditLog" (
    "id" TEXT NOT NULL PRIMARY KEY,
    "officeId" TEXT,
    "actorType" TEXT NOT NULL DEFAULT 'STAFF',
    "actorId" TEXT,
    "actorName" TEXT NOT NULL,
    "action" TEXT NOT NULL,
    "entityType" TEXT NOT NULL,
    "entityId" TEXT,
    "details" TEXT,
    "createdAt" DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "AuditLog_officeId_fkey" FOREIGN KEY ("officeId") REFERENCES "Office" ("id") ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE TABLE "ChecklistItem" (
    "id" TEXT NOT NULL PRIMARY KEY,
    "shipmentId" TEXT NOT NULL,
    "label" TEXT NOT NULL,
    "isDone" BOOLEAN NOT NULL DEFAULT false,
    "sortOrder" INTEGER NOT NULL DEFAULT 0,
    "doneAt" DATETIME,
    CONSTRAINT "ChecklistItem_shipmentId_fkey" FOREIGN KEY ("shipmentId") REFERENCES "Shipment" ("id") ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE TABLE "Comment" (
    "id" TEXT NOT NULL PRIMARY KEY,
    "requestId" TEXT NOT NULL,
    "officeId" TEXT NOT NULL,
    "authorType" TEXT NOT NULL,
    "authorName" TEXT NOT NULL,
    "body" TEXT NOT NULL,
    "isInternal" BOOLEAN NOT NULL DEFAULT false,
    "createdAt" DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "Comment_requestId_fkey" FOREIGN KEY ("requestId") REFERENCES "Request" ("id") ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE TABLE "CostItem" (
    "id" TEXT NOT NULL PRIMARY KEY,
    "officeId" TEXT NOT NULL,
    "requestId" TEXT NOT NULL,
    "category" TEXT NOT NULL DEFAULT 'OTHER',
    "label" TEXT NOT NULL,
    "amount" REAL NOT NULL,
    "currency" TEXT NOT NULL DEFAULT 'YER',
    "exchangeRate" REAL NOT NULL DEFAULT 1,
    "amountBase" REAL NOT NULL DEFAULT 0,
    "isOfficeFee" BOOLEAN NOT NULL DEFAULT false,
    "note" TEXT,
    "createdByName" TEXT,
    "createdAt" DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "CostItem_officeId_fkey" FOREIGN KEY ("officeId") REFERENCES "Office" ("id") ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT "CostItem_requestId_fkey" FOREIGN KEY ("requestId") REFERENCES "Request" ("id") ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE TABLE "Customer" (
    "id" TEXT NOT NULL PRIMARY KEY,
    "officeId" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "customerType" TEXT NOT NULL DEFAULT 'INDIVIDUAL',
    "taxNumber" TEXT,
    "crNumber" TEXT,
    "phone" TEXT,
    "whatsapp" TEXT,
    "email" TEXT,
    "address" TEXT,
    "passwordHash" TEXT,
    "lastLoginAt" DATETIME,
    "createdAt" DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" DATETIME NOT NULL,
    CONSTRAINT "Customer_officeId_fkey" FOREIGN KEY ("officeId") REFERENCES "Office" ("id") ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE TABLE "ExchangeRate" (
    "id" TEXT NOT NULL PRIMARY KEY,
    "officeId" TEXT NOT NULL,
    "currency" TEXT NOT NULL,
    "rate" REAL NOT NULL,
    "updatedAt" DATETIME NOT NULL,
    CONSTRAINT "ExchangeRate_officeId_fkey" FOREIGN KEY ("officeId") REFERENCES "Office" ("id") ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE TABLE "FileChunk" (
    "id" TEXT NOT NULL PRIMARY KEY,
    "path" TEXT NOT NULL,
    "idx" INTEGER NOT NULL,
    "data" TEXT NOT NULL
);
CREATE TABLE "FormField" (
    "id" TEXT NOT NULL PRIMARY KEY,
    "serviceId" TEXT NOT NULL,
    "key" TEXT NOT NULL,
    "label" TEXT NOT NULL,
    "type" TEXT NOT NULL DEFAULT 'TEXT',
    "options" TEXT,
    "isRequired" BOOLEAN NOT NULL DEFAULT false,
    "placeholder" TEXT,
    "sortOrder" INTEGER NOT NULL DEFAULT 0,
    "createdAt" DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "FormField_serviceId_fkey" FOREIGN KEY ("serviceId") REFERENCES "Service" ("id") ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE TABLE "HSCode" (
    "id" TEXT NOT NULL PRIMARY KEY,
    "code" TEXT NOT NULL,
    "descriptionAr" TEXT NOT NULL,
    "descriptionEn" TEXT,
    "unit" TEXT,
    "dutyRate" REAL NOT NULL DEFAULT 0,
    "salesTaxRate" REAL NOT NULL DEFAULT 0,
    "otherTaxRate" REAL NOT NULL DEFAULT 0,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "updatedAt" DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE "Invoice" (
    "id" TEXT NOT NULL PRIMARY KEY,
    "officeId" TEXT NOT NULL,
    "customerId" TEXT NOT NULL,
    "requestId" TEXT,
    "invoiceNumber" TEXT NOT NULL,
    "items" TEXT NOT NULL,
    "subtotal" REAL NOT NULL DEFAULT 0,
    "total" REAL NOT NULL DEFAULT 0,
    "currency" TEXT NOT NULL DEFAULT 'YER',
    "status" TEXT NOT NULL DEFAULT 'DRAFT',
    "issueDate" DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "dueDate" DATETIME,
    "note" TEXT,
    "createdAt" DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "Invoice_officeId_fkey" FOREIGN KEY ("officeId") REFERENCES "Office" ("id") ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT "Invoice_customerId_fkey" FOREIGN KEY ("customerId") REFERENCES "Customer" ("id") ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT "Invoice_requestId_fkey" FOREIGN KEY ("requestId") REFERENCES "Request" ("id") ON DELETE SET NULL ON UPDATE CASCADE
);
CREATE TABLE "License" (
    "id" TEXT NOT NULL PRIMARY KEY,
    "officeId" TEXT NOT NULL,
    "key" TEXT NOT NULL,
    "planId" TEXT,
    "durationDays" INTEGER NOT NULL DEFAULT 365,
    "startDate" DATETIME,
    "endDate" DATETIME,
    "status" TEXT NOT NULL DEFAULT 'PENDING',
    "activatedAt" DATETIME,
    "note" TEXT,
    "createdAt" DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "License_officeId_fkey" FOREIGN KEY ("officeId") REFERENCES "Office" ("id") ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT "License_planId_fkey" FOREIGN KEY ("planId") REFERENCES "Plan" ("id") ON DELETE SET NULL ON UPDATE CASCADE
);
CREATE TABLE "MessageLog" (
    "id" TEXT NOT NULL PRIMARY KEY,
    "officeId" TEXT NOT NULL,
    "requestId" TEXT,
    "channel" TEXT NOT NULL,
    "recipient" TEXT NOT NULL,
    "subject" TEXT,
    "body" TEXT NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'SENT',
    "error" TEXT,
    "attempts" INTEGER NOT NULL DEFAULT 1,
    "sentAt" DATETIME,
    "createdAt" DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "MessageLog_officeId_fkey" FOREIGN KEY ("officeId") REFERENCES "Office" ("id") ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT "MessageLog_requestId_fkey" FOREIGN KEY ("requestId") REFERENCES "Request" ("id") ON DELETE SET NULL ON UPDATE CASCADE
);
CREATE TABLE "Notification" (
    "id" TEXT NOT NULL PRIMARY KEY,
    "officeId" TEXT NOT NULL,
    "recipientType" TEXT NOT NULL DEFAULT 'CUSTOMER',
    "customerId" TEXT,
    "userId" TEXT,
    "requestId" TEXT,
    "title" TEXT NOT NULL,
    "body" TEXT NOT NULL,
    "link" TEXT,
    "isRead" BOOLEAN NOT NULL DEFAULT false,
    "createdAt" DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "Notification_officeId_fkey" FOREIGN KEY ("officeId") REFERENCES "Office" ("id") ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT "Notification_requestId_fkey" FOREIGN KEY ("requestId") REFERENCES "Request" ("id") ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE TABLE "NotificationTemplate" (
    "id" TEXT NOT NULL PRIMARY KEY,
    "officeId" TEXT,
    "event" TEXT NOT NULL,
    "channel" TEXT NOT NULL DEFAULT 'WHATSAPP',
    "subject" TEXT,
    "body" TEXT NOT NULL,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" DATETIME NOT NULL,
    CONSTRAINT "NotificationTemplate_officeId_fkey" FOREIGN KEY ("officeId") REFERENCES "Office" ("id") ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE TABLE "Office" (
    "id" TEXT NOT NULL PRIMARY KEY,
    "name" TEXT NOT NULL,
    "slug" TEXT NOT NULL,
    "logoPath" TEXT,
    "activityType" TEXT NOT NULL DEFAULT 'BOTH',
    "phone" TEXT,
    "whatsapp" TEXT,
    "email" TEXT,
    "address" TEXT,
    "city" TEXT,
    "managerName" TEXT,
    "brandColor" TEXT NOT NULL DEFAULT '#0F766E',
    "workingHours" TEXT,
    "about" TEXT,
    "holidays" TEXT,
    "status" TEXT NOT NULL DEFAULT 'PENDING',
    "reqCounter" INTEGER NOT NULL DEFAULT 0,
    "storageUsedMb" REAL NOT NULL DEFAULT 0,
    "createdAt" DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" DATETIME NOT NULL
);
CREATE TABLE "PasswordReset" (
    "id" TEXT NOT NULL PRIMARY KEY,
    "accountType" TEXT NOT NULL,
    "accountId" TEXT NOT NULL,
    "officeId" TEXT,
    "codeHash" TEXT NOT NULL,
    "expiresAt" DATETIME NOT NULL,
    "attempts" INTEGER NOT NULL DEFAULT 0,
    "usedAt" DATETIME,
    "createdAt" DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE "Payment" (
    "id" TEXT NOT NULL PRIMARY KEY,
    "officeId" TEXT NOT NULL,
    "customerId" TEXT NOT NULL,
    "requestId" TEXT,
    "amount" REAL NOT NULL,
    "currency" TEXT NOT NULL DEFAULT 'YER',
    "exchangeRate" REAL NOT NULL DEFAULT 1,
    "amountBase" REAL NOT NULL DEFAULT 0,
    "method" TEXT NOT NULL DEFAULT 'CASH',
    "reference" TEXT,
    "note" TEXT,
    "attachmentPath" TEXT,
    "receivedByName" TEXT,
    "createdAt" DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "Payment_officeId_fkey" FOREIGN KEY ("officeId") REFERENCES "Office" ("id") ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT "Payment_customerId_fkey" FOREIGN KEY ("customerId") REFERENCES "Customer" ("id") ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT "Payment_requestId_fkey" FOREIGN KEY ("requestId") REFERENCES "Request" ("id") ON DELETE SET NULL ON UPDATE CASCADE
);
CREATE TABLE "Plan" (
    "id" TEXT NOT NULL PRIMARY KEY,
    "name" TEXT NOT NULL,
    "description" TEXT,
    "maxUsers" INTEGER NOT NULL DEFAULT 5,
    "maxStorageMb" INTEGER NOT NULL DEFAULT 2048,
    "maxMonthlyReqs" INTEGER NOT NULL DEFAULT 100,
    "whatsappEnabled" BOOLEAN NOT NULL DEFAULT false,
    "priceMonthly" REAL NOT NULL DEFAULT 0,
    "priceYearly" REAL NOT NULL DEFAULT 0,
    "isDefault" BOOLEAN NOT NULL DEFAULT false,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE "PlatformSetting" (
    "id" TEXT NOT NULL PRIMARY KEY,
    "key" TEXT NOT NULL,
    "value" TEXT NOT NULL,
    "updatedAt" DATETIME NOT NULL
);
CREATE TABLE "RegulatoryStep" (
    "id" TEXT NOT NULL PRIMARY KEY,
    "shipmentId" TEXT NOT NULL,
    "type" TEXT NOT NULL DEFAULT 'OTHER',
    "title" TEXT NOT NULL,
    "scheduledAt" DATETIME,
    "result" TEXT,
    "notes" TEXT,
    "attachmentPath" TEXT,
    "status" TEXT NOT NULL DEFAULT 'PENDING',
    "createdAt" DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" DATETIME NOT NULL,
    CONSTRAINT "RegulatoryStep_shipmentId_fkey" FOREIGN KEY ("shipmentId") REFERENCES "Shipment" ("id") ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE TABLE "Request" (
    "id" TEXT NOT NULL PRIMARY KEY,
    "officeId" TEXT NOT NULL,
    "requestNumber" TEXT NOT NULL,
    "customerId" TEXT NOT NULL,
    "serviceId" TEXT NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'DRAFT',
    "currentStageId" TEXT,
    "trackingCode" TEXT NOT NULL,
    "formData" TEXT,
    "estimatedDays" INTEGER,
    "acceptedAt" DATETIME,
    "expectedCompletion" DATETIME,
    "completedAt" DATETIME,
    "deliveredAt" DATETIME,
    "rejectedReason" TEXT,
    "missingDeadline" DATETIME,
    "completionNotified" DATETIME,
    "currency" TEXT NOT NULL DEFAULT 'YER',
    "rating" INTEGER,
    "assignedToId" TEXT,
    "createdByStaffId" TEXT,
    "createdAt" DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" DATETIME NOT NULL,
    CONSTRAINT "Request_officeId_fkey" FOREIGN KEY ("officeId") REFERENCES "Office" ("id") ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT "Request_customerId_fkey" FOREIGN KEY ("customerId") REFERENCES "Customer" ("id") ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT "Request_serviceId_fkey" FOREIGN KEY ("serviceId") REFERENCES "Service" ("id") ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT "Request_assignedToId_fkey" FOREIGN KEY ("assignedToId") REFERENCES "User" ("id") ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT "Request_createdByStaffId_fkey" FOREIGN KEY ("createdByStaffId") REFERENCES "User" ("id") ON DELETE SET NULL ON UPDATE CASCADE
);
CREATE TABLE "RequestDocument" (
    "id" TEXT NOT NULL PRIMARY KEY,
    "requestId" TEXT NOT NULL,
    "officeId" TEXT NOT NULL,
    "requiredDocId" TEXT,
    "name" TEXT NOT NULL,
    "fileName" TEXT,
    "filePath" TEXT,
    "fileSize" INTEGER,
    "mimeType" TEXT,
    "version" INTEGER NOT NULL DEFAULT 1,
    "status" TEXT NOT NULL DEFAULT 'UPLOADED',
    "reviewNote" TEXT,
    "uploadedByType" TEXT NOT NULL DEFAULT 'CUSTOMER',
    "uploadedByName" TEXT,
    "createdAt" DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" DATETIME NOT NULL,
    CONSTRAINT "RequestDocument_requestId_fkey" FOREIGN KEY ("requestId") REFERENCES "Request" ("id") ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE TABLE "RequestStatusHistory" (
    "id" TEXT NOT NULL PRIMARY KEY,
    "requestId" TEXT NOT NULL,
    "fromStatus" TEXT,
    "toStatus" TEXT NOT NULL,
    "stageId" TEXT,
    "stageName" TEXT,
    "note" TEXT,
    "isVisible" BOOLEAN NOT NULL DEFAULT true,
    "attachmentPath" TEXT,
    "actorType" TEXT NOT NULL DEFAULT 'STAFF',
    "actorName" TEXT,
    "createdAt" DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "RequestStatusHistory_requestId_fkey" FOREIGN KEY ("requestId") REFERENCES "Request" ("id") ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE TABLE "Service" (
    "id" TEXT NOT NULL PRIMARY KEY,
    "officeId" TEXT NOT NULL,
    "categoryId" TEXT,
    "name" TEXT NOT NULL,
    "description" TEXT,
    "icon" TEXT,
    "price" REAL,
    "priceLabel" TEXT,
    "currency" TEXT NOT NULL DEFAULT 'YER',
    "estimatedDays" INTEGER NOT NULL DEFAULT 7,
    "isClearance" BOOLEAN NOT NULL DEFAULT false,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "sortOrder" INTEGER NOT NULL DEFAULT 0,
    "createdAt" DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" DATETIME NOT NULL,
    CONSTRAINT "Service_officeId_fkey" FOREIGN KEY ("officeId") REFERENCES "Office" ("id") ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT "Service_categoryId_fkey" FOREIGN KEY ("categoryId") REFERENCES "ServiceCategory" ("id") ON DELETE SET NULL ON UPDATE CASCADE
);
CREATE TABLE "ServiceCategory" (
    "id" TEXT NOT NULL PRIMARY KEY,
    "officeId" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "icon" TEXT,
    "sortOrder" INTEGER NOT NULL DEFAULT 0,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "ServiceCategory_officeId_fkey" FOREIGN KEY ("officeId") REFERENCES "Office" ("id") ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE TABLE "ServiceRequiredDocument" (
    "id" TEXT NOT NULL PRIMARY KEY,
    "serviceId" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "description" TEXT,
    "isMandatory" BOOLEAN NOT NULL DEFAULT true,
    "allowedFormats" TEXT NOT NULL DEFAULT 'PDF,JPG,PNG',
    "maxSizeMb" INTEGER NOT NULL DEFAULT 10,
    "sortOrder" INTEGER NOT NULL DEFAULT 0,
    "createdAt" DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "ServiceRequiredDocument_serviceId_fkey" FOREIGN KEY ("serviceId") REFERENCES "Service" ("id") ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE TABLE "ServiceStage" (
    "id" TEXT NOT NULL PRIMARY KEY,
    "serviceId" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "sortOrder" INTEGER NOT NULL DEFAULT 0,
    "isVisibleToClient" BOOLEAN NOT NULL DEFAULT true,
    "notifyClient" BOOLEAN NOT NULL DEFAULT false,
    "createdAt" DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "ServiceStage_serviceId_fkey" FOREIGN KEY ("serviceId") REFERENCES "Service" ("id") ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE TABLE "Shipment" (
    "id" TEXT NOT NULL PRIMARY KEY,
    "requestId" TEXT NOT NULL,
    "officeId" TEXT NOT NULL,
    "billOfLadingNo" TEXT,
    "containerNos" TEXT,
    "containerType" TEXT,
    "supplierName" TEXT,
    "importerName" TEXT,
    "originCountry" TEXT,
    "arrivalPort" TEXT,
    "carrier" TEXT,
    "arrivalDate" DATETIME,
    "declarationNo" TEXT,
    "goodsType" TEXT,
    "weight" REAL,
    "packagesCount" INTEGER,
    "value" REAL,
    "currency" TEXT NOT NULL DEFAULT 'USD',
    "releasePermitNo" TEXT,
    "releasePermitAt" DATETIME,
    "releasePermitPath" TEXT,
    "createdAt" DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" DATETIME NOT NULL,
    CONSTRAINT "Shipment_requestId_fkey" FOREIGN KEY ("requestId") REFERENCES "Request" ("id") ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT "Shipment_officeId_fkey" FOREIGN KEY ("officeId") REFERENCES "Office" ("id") ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE TABLE "ShipmentItem" (
    "id" TEXT NOT NULL PRIMARY KEY,
    "shipmentId" TEXT NOT NULL,
    "description" TEXT NOT NULL,
    "hsCodeId" TEXT,
    "hsCodeText" TEXT,
    "originCountry" TEXT,
    "quantity" REAL,
    "unit" TEXT,
    "weight" REAL,
    "value" REAL,
    "currency" TEXT NOT NULL DEFAULT 'USD',
    "dutyRate" REAL,
    "createdAt" DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "ShipmentItem_shipmentId_fkey" FOREIGN KEY ("shipmentId") REFERENCES "Shipment" ("id") ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT "ShipmentItem_hsCodeId_fkey" FOREIGN KEY ("hsCodeId") REFERENCES "HSCode" ("id") ON DELETE SET NULL ON UPDATE CASCADE
);
CREATE TABLE "Task" (
    "id" TEXT NOT NULL PRIMARY KEY,
    "officeId" TEXT NOT NULL,
    "requestId" TEXT,
    "title" TEXT NOT NULL,
    "note" TEXT,
    "dueAt" DATETIME,
    "assigneeId" TEXT,
    "isDone" BOOLEAN NOT NULL DEFAULT false,
    "doneAt" DATETIME,
    "createdByName" TEXT,
    "createdAt" DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "Task_requestId_fkey" FOREIGN KEY ("requestId") REFERENCES "Request" ("id") ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT "Task_assigneeId_fkey" FOREIGN KEY ("assigneeId") REFERENCES "User" ("id") ON DELETE SET NULL ON UPDATE CASCADE
);
CREATE TABLE "User" (
    "id" TEXT NOT NULL PRIMARY KEY,
    "officeId" TEXT,
    "email" TEXT NOT NULL,
    "phone" TEXT,
    "name" TEXT NOT NULL,
    "passwordHash" TEXT,
    "role" TEXT NOT NULL,
    "permissions" TEXT,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "invitedBy" TEXT,
    "lastLoginAt" DATETIME,
    "createdAt" DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" DATETIME NOT NULL,
    CONSTRAINT "User_officeId_fkey" FOREIGN KEY ("officeId") REFERENCES "Office" ("id") ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE INDEX "AuditLog_officeId_createdAt_idx" ON "AuditLog"("officeId", "createdAt");
CREATE INDEX "Customer_officeId_email_idx" ON "Customer"("officeId", "email");
CREATE INDEX "Customer_officeId_phone_idx" ON "Customer"("officeId", "phone");
CREATE UNIQUE INDEX "ExchangeRate_officeId_currency_key" ON "ExchangeRate"("officeId", "currency");
CREATE INDEX "FileChunk_path_idx" ON "FileChunk"("path");
CREATE UNIQUE INDEX "FileChunk_path_idx_key" ON "FileChunk"("path", "idx");
CREATE UNIQUE INDEX "HSCode_code_key" ON "HSCode"("code");
CREATE UNIQUE INDEX "Invoice_invoiceNumber_key" ON "Invoice"("invoiceNumber");
CREATE UNIQUE INDEX "License_key_key" ON "License"("key");
CREATE UNIQUE INDEX "NotificationTemplate_officeId_event_channel_key" ON "NotificationTemplate"("officeId", "event", "channel");
CREATE INDEX "Notification_officeId_recipientType_customerId_idx" ON "Notification"("officeId", "recipientType", "customerId");
CREATE INDEX "Notification_officeId_recipientType_userId_idx" ON "Notification"("officeId", "recipientType", "userId");
CREATE UNIQUE INDEX "Office_slug_key" ON "Office"("slug");
CREATE INDEX "PasswordReset_accountType_accountId_createdAt_idx" ON "PasswordReset"("accountType", "accountId", "createdAt");
CREATE UNIQUE INDEX "PlatformSetting_key_key" ON "PlatformSetting"("key");
CREATE INDEX "RequestDocument_requestId_name_idx" ON "RequestDocument"("requestId", "name");
CREATE UNIQUE INDEX "Request_requestNumber_key" ON "Request"("requestNumber");
CREATE UNIQUE INDEX "Request_trackingCode_key" ON "Request"("trackingCode");
CREATE UNIQUE INDEX "Shipment_requestId_key" ON "Shipment"("requestId");
CREATE UNIQUE INDEX "User_email_key" ON "User"("email");

INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvmvzsom0016qdpgn12q9hnf', NULL, 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'LOGIN', 'USER', 'cmvmtjxyz0000qdb737e0me50', NULL, 1792875856631);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvo5cboi0001rio1piescr93', NULL, 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'LOGIN', 'USER', 'cmvmtjxyz0000qdb737e0me50', NULL, 1792952023843);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvo5d0510003rio1lnaujs7p', NULL, 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'LOGIN', 'USER', 'cmvmtjxyz0000qdb737e0me50', NULL, 1792952055541);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvo5i2t50005rio1vmdi04xo', NULL, 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'LOGIN', 'USER', 'cmvmtjxyz0000qdb737e0me50', NULL, 1792952292281);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvo6s86t0016rio10kmjrxx4', NULL, 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'LOGIN', 'USER', 'cmvmtjxyz0000qdb737e0me50', NULL, 1792954445429);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvo72ujs0018rio1lqs7y98n', NULL, 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'LOGIN', 'USER', 'cmvmtjxyz0000qdb737e0me50', NULL, 1792954940968);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvo7cyj00001ric7xyjq485h', NULL, 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'LOGIN', 'USER', 'cmvmtjxyz0000qdb737e0me50', NULL, 1792955412684);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvo7etqq000cric7noh4fa63', NULL, 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'LOGIN', 'USER', 'cmvmtjxyz0000qdb737e0me50', NULL, 1792955499794);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvo7kxuu000eric70wtzxzkf', NULL, 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'LOGIN', 'USER', 'cmvmtjxyz0000qdb737e0me50', NULL, 1792955785062);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvo8aq8o0001rix3ofb5lai5', NULL, 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'LOGIN', 'USER', 'cmvmtjxyz0000qdb737e0me50', NULL, 1792956988249);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvo8bluo0003rix3x14zo7zm', NULL, 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'LOGIN', 'USER', 'cmvmtjxyz0000qdb737e0me50', NULL, 1792957029216);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvo8ukxw000erix3u4ckjw7t', NULL, 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'LOGIN', 'USER', 'cmvmtjxyz0000qdb737e0me50', NULL, 1792957914500);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvo8wh70000nrix3ww36lcua', 'cmvo8wh6w000frix3hjatqzed', 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'CREATE', 'Office', 'cmvo8wh6w000frix3hjatqzed', '{"name":"بن خليل للسفريات و السياحة و  الخدمات اللوجستية","slug":"benkalal-com","licenseKey":"MRX-NRUN-Y87B-DNS7","plan":"الأعمال"}', 1792958002957);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvo91qkt001rrix39qpkyss3', 'cmvo8wh6w000frix3hjatqzed', 'STAFF', NULL, 'بن خليل', 'LICENSE', 'Office', 'cmvo8wh6w000frix3hjatqzed', '{"key":"MRX-NRUN-Y87B-DNS7","activated":true}', 1792958248397);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvo9n6z0001trix3jf8jz19w', NULL, 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'LOGIN', 'USER', 'cmvmtjxyz0000qdb737e0me50', NULL, 1792959249421);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvo9nfcv001vrix31wwy9sfb', NULL, 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'LOGIN', 'USER', 'cmvmtjxyz0000qdb737e0me50', NULL, 1792959260287);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvo9nvxv001xrix343z7b07h', 'cmvo8wh6w000frix3hjatqzed', 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'IMPERSONATE', 'Office', 'cmvo8wh6w000frix3hjatqzed', '{"target":"بن خليل"}', 1792959281780);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvo9oihu002frix3me4tvn5q', 'cmvo8wh6w000frix3hjatqzed', 'STAFF', 'cmvo91qkb000prix3zxs93z2a', 'بن خليل', 'CREATE', 'Service', 'cmvo9oihs0021rix31f9yw3vm', '{"fromTemplate":"تذاكر طيران دولية"}', 1792959311010);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvo9os2j002zrix3xgkys83m', 'cmvo8wh6w000frix3hjatqzed', 'STAFF', 'cmvo91qkb000prix3zxs93z2a', 'بن خليل', 'CREATE', 'Service', 'cmvo9os2h002jrix3t9321igt', '{"fromTemplate":"حزمة العمرة"}', 1792959323420);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvo9oyg7003frix3eocji50u', 'cmvo8wh6w000frix3hjatqzed', 'STAFF', 'cmvo91qkb000prix3zxs93z2a', 'بن خليل', 'CREATE', 'Service', 'cmvo9oyg50031rix3mnwcejc5', '{"fromTemplate":"حجز فنادق"}', 1792959331688);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvo9pajp003zrix31xmaymrw', 'cmvo8wh6w000frix3hjatqzed', 'STAFF', 'cmvo91qkb000prix3zxs93z2a', 'بن خليل', 'CREATE', 'Service', 'cmvo9pajn003jrix32lkga7ai', '{"fromTemplate":"تأشيرة سياحية"}', 1792959347366);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvoamb9u004mrix3bngpyxso', NULL, 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'LOGIN', 'USER', 'cmvmtjxyz0000qdb737e0me50', NULL, 1792960887955);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvoamo2o004orix3ux3opcqe', 'cmvo8wh6w000frix3hjatqzed', 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'IMPERSONATE', 'Office', 'cmvo8wh6w000frix3hjatqzed', '{"target":"بن خليل"}', 1792960904544);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvoan6g8004srix3i505lem2', 'cmvo8wh6w000frix3hjatqzed', 'STAFF', 'cmvo91qkb000prix3zxs93z2a', 'بن خليل', 'CREATE', 'Service', 'cmvoan6g5004qrix3j8vxtkke', '{"name":"نقل بري وتوصيل المطار"}', 1792960928360);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvoao4ts004wrix375tjmh6y', 'cmvo8wh6w000frix3hjatqzed', 'CUSTOMER', 'cmvoao4tq004urix39yz6h0xh', 'عميل اختبار مراسي', 'CREATE', 'Customer', 'cmvoao4tq004urix39yz6h0xh', '{"registered":true}', 1792960972912);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvoayd94005frix3iiv0myo1', NULL, 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'LOGIN', 'USER', 'cmvmtjxyz0000qdb737e0me50', NULL, 1792961450392);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvoayiw3005hrix3uao15cfd', NULL, 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'LOGOUT', 'USER', 'cmvmtjxyz0000qdb737e0me50', NULL, 1792961457699);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvob036q005jrix31ml7aj6g', NULL, 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'LOGOUT', 'USER', 'cmvmtjxyz0000qdb737e0me50', NULL, 1792961530659);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvobalry005trix36qkpyto3', 'cmvo8wh6w000frix3hjatqzed', 'STAFF', 'cmvo91qkb000prix3zxs93z2a', 'بن خليل', 'CREATE', 'Service', 'cmvobalrx005rrix33kwm7opd', '{"name":"تجديد ب"}', 1792962021311);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvobefe1005vrix3gjwzxj7e', 'cmvo8wh6w000frix3hjatqzed', 'STAFF', 'cmvo91qkb000prix3zxs93z2a', 'بن خليل', 'LOGOUT', 'USER', 'cmvo91qkb000prix3zxs93z2a', NULL, 1792962199657);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvobnehb0001riyxdevnunwb', NULL, 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'LOGIN', 'USER', 'cmvmtjxyz0000qdb737e0me50', NULL, 1792962618384);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvqwrrr30001ptuykzq3h0jt', NULL, 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'LOGIN', 'USER', 'cmvmtjxyz0000qdb737e0me50', NULL, 1793119026495);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvqx00gr0007ptuy1m228xnw', NULL, 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'LOGIN', 'USER', 'cmvmtjxyz0000qdb737e0me50', NULL, 1793119411035);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvqypos8002cptuyr2u67wsr', 'cmvo8wh6w000frix3hjatqzed', 'STAFF', 'cmvo91qkb000prix3zxs93z2a', 'بن خليل', 'LOGIN', 'USER', 'cmvo91qkb000prix3zxs93z2a', NULL, 1793122288569);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvqz086y002gptuy7iz2lcg4', 'cmvo8wh6w000frix3hjatqzed', 'STAFF', 'cmvo91qkb000prix3zxs93z2a', 'بن خليل', 'CREATE', 'User', 'cmvqz086x002eptuyfxyra3al', '{"name":"علي احمد","role":"BROKER"}', 1793122780283);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvqz28la002iptuyeddv65j5', NULL, 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'LOGIN', 'USER', 'cmvmtjxyz0000qdb737e0me50', NULL, 1793122874110);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvqz3n7q002kptuyu9m8swos', NULL, 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'LOGOUT', 'USER', 'cmvmtjxyz0000qdb737e0me50', NULL, 1793122939718);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvqz3v5g002mptuyrcq4npud', NULL, 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'LOGIN', 'USER', 'cmvmtjxyz0000qdb737e0me50', NULL, 1793122950005);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvqz9gua002qptuyiox4latb', 'cmvo8wh6w000frix3hjatqzed', 'CUSTOMER', 'cmvqz9gu8002optuyawowni9a', 'العمدة للاستيراد', 'CREATE', 'Customer', 'cmvqz9gu8002optuyawowni9a', '{"registered":true}', 1793123211395);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvqzmwi4002sptuy1r5a4jz7', NULL, 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'LOGIN', 'USER', 'cmvmtjxyz0000qdb737e0me50', NULL, 1793123838220);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvr0ftc6002wptuy2wzexfw4', NULL, 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'UPDATE', 'Plan', 'cmvmtjxz50003qdb7u0m885xj', '{"name":"الأعمال","description":"للمكاتب الكبيرة متعددة الفروع","maxUsers":100,"maxStorageMb":20480,"maxMonthlyReqs":2000,"whatsappEnabled":true,"priceMonthly":150,"priceYearly":1500}', 1793125187142);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvr0g1fl002yptuyyz32hghk', NULL, 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'UPDATE', 'Plan', 'cmvmtjxz50003qdb7u0m885xj', '{"name":"الأعمال","description":"للمكاتب الكبيرة متعددة الفروع","maxUsers":100,"maxStorageMb":20480,"maxMonthlyReqs":2000,"whatsappEnabled":true,"priceMonthly":200,"priceYearly":1500}', 1793125197634);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvr0gd5p0030ptuyktq73uxc', NULL, 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'UPDATE', 'Plan', 'cmvmtjxz50003qdb7u0m885xj', '{"name":"الأعمال","description":"للمكاتب الكبيرة متعددة الفروع","maxUsers":100,"maxStorageMb":20480,"maxMonthlyReqs":2000,"whatsappEnabled":true,"priceMonthly":250,"priceYearly":1500}', 1793125212829);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvr0ndwz0032ptuyb42y7rjt', NULL, 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'UPDATE', 'Plan', 'cmvmtjxz50003qdb7u0m885xj', '{"name":"الأعمال","description":"للمكاتب الكبيرة متعددة الفروع","maxUsers":100,"maxStorageMb":20480,"maxMonthlyReqs":2000,"whatsappEnabled":true,"priceMonthly":100000,"priceYearly":1500}', 1793125540403);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvr10bv50034ptuyxgzqtpm3', NULL, 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'LOGOUT', 'USER', 'cmvmtjxyz0000qdb737e0me50', NULL, 1793126144273);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvr1clmw0036ptuy9qr6c3dn', NULL, 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'LOGIN', 'USER', 'cmvmtjxyz0000qdb737e0me50', NULL, 1793126716808);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvr1gwtn0038ptuy70qinuxy', NULL, 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'UPDATE', 'User', 'cmvmtjxyz0000qdb737e0me50', '{"emailChanged":true,"from":"admin@marsaa.ye","to":"newadmin@marsaa.ye"}', 1793126917931);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvr1hagy003aptuyszk5yfc5', NULL, 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'UPDATE', 'User', 'cmvmtjxyz0000qdb737e0me50', '{"passwordChanged":true}', 1793126935618);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvr1hhyz003cptuyepk6ej9g', NULL, 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'LOGOUT', 'USER', 'cmvmtjxyz0000qdb737e0me50', NULL, 1793126945339);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvr1hp4e003eptuy6c1k1nvl', NULL, 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'LOGIN', 'USER', 'cmvmtjxyz0000qdb737e0me50', NULL, 1793126954607);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvr1iic9003gptuyfawc90nm', NULL, 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'UPDATE', 'User', 'cmvmtjxyz0000qdb737e0me50', '{"emailChanged":true,"from":"newadmin@marsaa.ye","to":"admin@marsaa.ye"}', 1793126992473);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvr1isa1003iptuyjgb3i0ys', NULL, 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'UPDATE', 'User', 'cmvmtjxyz0000qdb737e0me50', '{"passwordChanged":true}', 1793127005353);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvr1j4gi003kptuy01j50cy2', NULL, 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'LOGOUT', 'USER', 'cmvmtjxyz0000qdb737e0me50', NULL, 1793127021139);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvr1j9s7003mptuy63xp2mp9', NULL, 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'LOGIN', 'USER', 'cmvmtjxyz0000qdb737e0me50', NULL, 1793127028039);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvr4iiuu0001pttxfnsz4mhu', NULL, 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'LOGIN', 'USER', 'cmvmtjxyz0000qdb737e0me50', NULL, '2026-10-27T20:13:51.991+00:00');
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvshsclq0001q1w0uj56z61j', 'cmvo8wh6w000frix3hjatqzed', 'STAFF', 'cmvo91qkb000prix3zxs93z2a', 'بن خليل', 'LOGIN', 'USER', 'cmvo91qkb000prix3zxs93z2a', NULL, 1793214791630);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvshul510003q1w0hvj957q2', 'cmvo8wh6w000frix3hjatqzed', 'STAFF', 'cmvo91qkb000prix3zxs93z2a', 'بن خليل', 'LOGOUT', 'USER', 'cmvo91qkb000prix3zxs93z2a', NULL, 1793214896005);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvshxn5o0005q1w0n06pnl5l', 'cmvo8wh6w000frix3hjatqzed', 'STAFF', 'cmvo91qkb000prix3zxs93z2a', 'بن خليل', 'LOGIN', 'USER', 'cmvo91qkb000prix3zxs93z2a', NULL, 1793215038588);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvshy8z90007q1w0ag6hpr4w', 'cmvo8wh6w000frix3hjatqzed', 'STAFF', 'cmvo91qkb000prix3zxs93z2a', 'بن خليل', 'LOGOUT', 'USER', 'cmvo91qkb000prix3zxs93z2a', NULL, 1793215066869);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvshz6dm0009q1w0qp87d6hi', NULL, 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'LOGIN', 'USER', 'cmvmtjxyz0000qdb737e0me50', NULL, 1793215110154);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvsi27kh000bq1w0wz4mvgew', NULL, 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'UPDATE', 'User', 'cmvmtjxyz0000qdb737e0me50', '{"emailChanged":true,"from":"admin@marsaa.ye","to":"hussin99q@gmail.com"}', 1793215251665);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvsi2n1o000dq1w0yin329df', NULL, 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'UPDATE', 'User', 'cmvmtjxyz0000qdb737e0me50', '{"passwordChanged":true}', 1793215271725);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmvsj8n8r000jq1w0c1mkozhl', NULL, 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'LOGOUT', 'USER', 'cmvmtjxyz0000qdb737e0me50', NULL, 1793217231531);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmwmlo4u30007siwrr46c0iap', NULL, 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'PASSWORD_RESET', 'User', 'cmvmtjxyz0000qdb737e0me50', '{"via":"otp"}', 1795035298684);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmwmlop130009siwr17l4fl9n', NULL, 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'LOGIN', 'USER', 'cmvmtjxyz0000qdb737e0me50', NULL, 1795035324856);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmwmlqppi000bsiwrsfqn5tpl', NULL, 'SUPER_ADMIN', 'cmvmtjxyz0000qdb737e0me50', 'مدير منصة مراسي', 'LOGOUT', 'USER', 'cmvmtjxyz0000qdb737e0me50', NULL, 1795035419046);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmwsadj130005r4wq0yf00q60', 'cmwsacgl10001r484t96m2u94', 'STAFF', 'cmwsacgn30007r48402k6nsbl', 'أحمد عبدالله', 'LOGIN', 'USER', 'cmwsacgn30007r48402k6nsbl', NULL, 1795379125144);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmwsadz990007r4wqtfrgzyk1', 'cmwsacgl10001r484t96m2u94', 'CUSTOMER', 'cmwsacgw3004pr484qht2i9ej', 'شركة النور للتجارة والاستيراد', 'LOGIN', 'Customer', 'cmwsacgw3004pr484qht2i9ej', NULL, 1795379146174);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmwsae9nt0009r4wqbxlkdy64', NULL, 'SUPER_ADMIN', 'cmwsacgky0000r48475ru1i3a', 'مدير منصة مراسي', 'LOGIN', 'USER', 'cmwsacgky0000r48475ru1i3a', NULL, 1795379159657);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmwv23ocz0001liwlly9l82vh', 'cmwsacgl10001r484t96m2u94', 'CUSTOMER', 'cmwsacgw3004pr484qht2i9ej', 'شركة النور للتجارة والاستيراد', 'LOGIN', 'Customer', 'cmwsacgw3004pr484qht2i9ej', NULL, 1795546627091);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmwv2ab1u0003liwlgiarywtu', 'cmwsacgl10001r484t96m2u94', 'CUSTOMER', 'cmwsacgw3004pr484qht2i9ej', 'شركة النور للتجارة والاستيراد', 'LOGIN', 'Customer', 'cmwsacgw3004pr484qht2i9ej', NULL, 1795546936434);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmwv2bkbs0005liwlauf05yl0', 'cmwsacgl10001r484t96m2u94', 'CUSTOMER', 'cmwsacgw3004pr484qht2i9ej', 'شركة النور للتجارة والاستيراد', 'LOGIN', 'Customer', 'cmwsacgw3004pr484qht2i9ej', NULL, 1795546995112);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmwv2ckkm0007liwljsigc6c4', 'cmwsacgl10001r484t96m2u94', 'CUSTOMER', 'cmwsacgw3004pr484qht2i9ej', 'شركة النور للتجارة والاستيراد', 'LOGIN', 'Customer', 'cmwsacgw3004pr484qht2i9ej', NULL, 1795547042086);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmwv2d7y00009liwletj1anv7', 'cmwsacgl10001r484t96m2u94', 'CUSTOMER', 'cmwsacgw3004pr484qht2i9ej', 'شركة النور للتجارة والاستيراد', 'LOGIN', 'Customer', 'cmwsacgw3004pr484qht2i9ej', NULL, 1795547072376);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmwv2ec6b000bliwl6vo5jlyo', 'cmwsacgl10001r484t96m2u94', 'CUSTOMER', 'cmwsacgw3004pr484qht2i9ej', 'شركة النور للتجارة والاستيراد', 'LOGIN', 'Customer', 'cmwsacgw3004pr484qht2i9ej', NULL, 1795547124516);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmwv2fymn000dliwl5stys1np', 'cmwsacgl10001r484t96m2u94', 'CUSTOMER', 'cmwsacgw3004pr484qht2i9ej', 'شركة النور للتجارة والاستيراد', 'LOGIN', 'Customer', 'cmwsacgw3004pr484qht2i9ej', NULL, 1795547200272);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmwv2huf2000fliwlxektfmtw', 'cmwsacgl10001r484t96m2u94', 'CUSTOMER', 'cmwsacgw3004pr484qht2i9ej', 'شركة النور للتجارة والاستيراد', 'LOGIN', 'Customer', 'cmwsacgw3004pr484qht2i9ej', NULL, 1795547288127);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmwv2k71o000hliwloqkskx0u', 'cmwsacgl10001r484t96m2u94', 'CUSTOMER', 'cmwsacgw3004pr484qht2i9ej', 'شركة النور للتجارة والاستيراد', 'LOGIN', 'Customer', 'cmwsacgw3004pr484qht2i9ej', NULL, 1795547397804);
INSERT INTO "AuditLog" ("id", "officeId", "actorType", "actorId", "actorName", "action", "entityType", "entityId", "details", "createdAt") VALUES ('cmwv2kd8g0018liwlkw0rq290', 'cmwsacgl10001r484t96m2u94', 'CUSTOMER', NULL, 'شركة النور للتجارة والاستيراد', 'VIEW_FILE', 'FILE', 'cmwsacgl10001r484t96m2u94/requests/cmwv2kaez000jliwl9ianfrn9/ddb9829d4322d3b4c2612da4.pdf', '{"via":"api"}', 1795547405824);
INSERT INTO "ChecklistItem" ("id", "shipmentId", "label", "isDone", "sortOrder", "doneAt") VALUES ('cmwsacgwe005ar484sqji3onx', 'cmwsacgwe0053r4843lpjw4ld', 'الفاتورة التجارية', 1, 0, 1794860675719);
INSERT INTO "ChecklistItem" ("id", "shipmentId", "label", "isDone", "sortOrder", "doneAt") VALUES ('cmwsacgwe005br4843gd5tw7n', 'cmwsacgwe0053r4843lpjw4ld', 'بوليصة الشحن', 1, 1, 1794860675719);
INSERT INTO "ChecklistItem" ("id", "shipmentId", "label", "isDone", "sortOrder", "doneAt") VALUES ('cmwsacgwe005cr484vksmeqmz', 'cmwsacgwe0053r4843lpjw4ld', 'قائمة التعبئة', 1, 2, 1794860675719);
INSERT INTO "ChecklistItem" ("id", "shipmentId", "label", "isDone", "sortOrder", "doneAt") VALUES ('cmwsacgwe005dr484bk4e96py', 'cmwsacgwe0053r4843lpjw4ld', 'شهادة المنشأ', 1, 3, 1794860675719);
INSERT INTO "ChecklistItem" ("id", "shipmentId", "label", "isDone", "sortOrder", "doneAt") VALUES ('cmwsacgwe005er484emz51p5v', 'cmwsacgwe0053r4843lpjw4ld', 'إذن التسليم', 1, 4, 1794947075719);
INSERT INTO "ChecklistItem" ("id", "shipmentId", "label", "isDone", "sortOrder", "doneAt") VALUES ('cmwsacgwe005fr484u2275g5v', 'cmwsacgwe0053r4843lpjw4ld', 'سداد الرسوم والضرائب', 0, 5, NULL);
INSERT INTO "ChecklistItem" ("id", "shipmentId", "label", "isDone", "sortOrder", "doneAt") VALUES ('cmwsacgwe005gr4843z9rndmk', 'cmwsacgwe0053r4843lpjw4ld', 'إذن الإفراج النهائي', 0, 6, NULL);
INSERT INTO "Comment" ("id", "requestId", "officeId", "authorType", "authorName", "body", "isInternal", "createdAt") VALUES ('cmwsacgx4006kr48441u1bon2', 'cmwsacgx1006cr484ex6abt0s', 'cmwsacgl10001r484t96m2u94', 'STAFF', 'سارة حسن', 'تم إدخال الطلب نيابةً عن العميل عبر الهاتف — بانتظار حضورهم للمستندات الورقية.', 0, 1795206275719);
INSERT INTO "CostItem" ("id", "officeId", "requestId", "category", "label", "amount", "currency", "exchangeRate", "amountBase", "isOfficeFee", "note", "createdByName", "createdAt") VALUES ('cmwsacgwn005pr484l4819vfx', 'cmwsacgl10001r484t96m2u94', 'cmwsacgwh005ir48476c55117', 'REGULATORY', 'رسوم تجديد البطاقة الضريبية', 12000, 'YER', 1, 12000, 0, NULL, 'سارة حسن', 1795033475719);
INSERT INTO "CostItem" ("id", "officeId", "requestId", "category", "label", "amount", "currency", "exchangeRate", "amountBase", "isOfficeFee", "note", "createdByName", "createdAt") VALUES ('cmwsacgwn005qr4841rxjvc4i', 'cmwsacgl10001r484t96m2u94', 'cmwsacgwh005ir48476c55117', 'OFFICE_FEE', 'أتعاب المكتب — تجديد بطاقة ضريبية', 15000, 'YER', 1, 15000, 1, NULL, 'سارة حسن', 1795033475719);
INSERT INTO "Customer" ("id", "officeId", "name", "customerType", "taxNumber", "crNumber", "phone", "whatsapp", "email", "address", "passwordHash", "lastLoginAt", "createdAt", "updatedAt") VALUES ('cmvqz9gu8002optuyawowni9a', 'cmvo8wh6w000frix3hjatqzed', 'العمدة للاستيراد', 'COMPANY', NULL, NULL, '323232323', '3322332334', 'client@alnoor.ye', 'لحج', '$2b$10$nBFkHGohiKgfp5FdJiqQ9eT6PVymLgc0puZRmxM1l0vyRGM00N9TS', NULL, 1793123211393, 1793123211393);
INSERT INTO "Customer" ("id", "officeId", "name", "customerType", "taxNumber", "crNumber", "phone", "whatsapp", "email", "address", "passwordHash", "lastLoginAt", "createdAt", "updatedAt") VALUES ('cmwsacgw3004pr484qht2i9ej', 'cmwsacgl10001r484t96m2u94', 'شركة النور للتجارة والاستيراد', 'COMPANY', '3001234567', '12345', '+967 77 200 3000', '+967 77 200 3000', 'client@alnoor.ye', 'عدن - المنصورة', '$2b$10$pkUAPxFjGFgmO.oUW59ecOyYhaPSFNPtpfXoxpeHuP4JUqeRlgiUm', 1795547397802, 1795379075715, 1795547397803);
INSERT INTO "Customer" ("id", "officeId", "name", "customerType", "taxNumber", "crNumber", "phone", "whatsapp", "email", "address", "passwordHash", "lastLoginAt", "createdAt", "updatedAt") VALUES ('cmwsacgw4004rr48428e5c8oy', 'cmwsacgl10001r484t96m2u94', 'محمد سالم باعوم', 'INDIVIDUAL', NULL, NULL, '+967 71 111 2222', '+967 71 111 2222', 'mohammed@mail.com', 'عدن - خور مكسر', '$2b$10$pkUAPxFjGFgmO.oUW59ecOyYhaPSFNPtpfXoxpeHuP4JUqeRlgiUm', NULL, 1795379075716, 1795379075716);
INSERT INTO "Customer" ("id", "officeId", "name", "customerType", "taxNumber", "crNumber", "phone", "whatsapp", "email", "address", "passwordHash", "lastLoginAt", "createdAt", "updatedAt") VALUES ('cmwsacgw5004tr484p78tnuth', 'cmwsacgl10001r484t96m2u94', 'شركة الأمل للمواد الغذائية', 'COMPANY', '3007654321', '67890', '+967 77 900 8000', '+967 77 900 8000', NULL, 'عدن - كريتر', NULL, NULL, 1795379075717, 1795379075717);
INSERT INTO "ExchangeRate" ("id", "officeId", "currency", "rate", "updatedAt") VALUES ('cmvo8wh6y000irix3iruwydqa', 'cmvo8wh6w000frix3hjatqzed', 'USD', 1590, 1792958002955);
INSERT INTO "ExchangeRate" ("id", "officeId", "currency", "rate", "updatedAt") VALUES ('cmvo8wh6y000jrix3u3iwbqvz', 'cmvo8wh6w000frix3hjatqzed', 'SAR', 424, 1792958002955);
INSERT INTO "ExchangeRate" ("id", "officeId", "currency", "rate", "updatedAt") VALUES ('cmwsacgl40004r4849h08obx1', 'cmwsacgl10001r484t96m2u94', 'USD', 1590, 1795379075320);
INSERT INTO "ExchangeRate" ("id", "officeId", "currency", "rate", "updatedAt") VALUES ('cmwsacgl40005r484ehxpb18i', 'cmwsacgl10001r484t96m2u94', 'SAR', 424, 1795379075320);
INSERT INTO "FormField" ("id", "serviceId", "key", "label", "type", "options", "isRequired", "placeholder", "sortOrder", "createdAt") VALUES ('cmvo9oihs0028rix3syo5mc98', 'cmvo9oihs0021rix31f9yw3vm', 'from', 'مدينة/مطار المغادرة', 'TEXT', NULL, 1, 'مثل: عدن أو صنعاء', 0, 1792959311008);
INSERT INTO "FormField" ("id", "serviceId", "key", "label", "type", "options", "isRequired", "placeholder", "sortOrder", "createdAt") VALUES ('cmvo9oihs0029rix3ezupjcr6', 'cmvo9oihs0021rix31f9yw3vm', 'to', 'الوجهة النهائية', 'TEXT', NULL, 1, NULL, 1, 1792959311008);
INSERT INTO "FormField" ("id", "serviceId", "key", "label", "type", "options", "isRequired", "placeholder", "sortOrder", "createdAt") VALUES ('cmvo9oihs002arix31i8yecwg', 'cmvo9oihs0021rix31f9yw3vm', 'depart_date', 'تاريخ المغادرة', 'DATE', NULL, 1, NULL, 2, 1792959311008);
INSERT INTO "FormField" ("id", "serviceId", "key", "label", "type", "options", "isRequired", "placeholder", "sortOrder", "createdAt") VALUES ('cmvo9oihs002brix3dkph48gu', 'cmvo9oihs0021rix31f9yw3vm', 'return_date', 'تاريخ العودة (إن وجد)', 'DATE', NULL, 0, NULL, 3, 1792959311008);
INSERT INTO "FormField" ("id", "serviceId", "key", "label", "type", "options", "isRequired", "placeholder", "sortOrder", "createdAt") VALUES ('cmvo9oihs002crix3vilpcldd', 'cmvo9oihs0021rix31f9yw3vm', 'passengers', 'عدد المسافرين', 'NUMBER', NULL, 1, NULL, 4, 1792959311008);
INSERT INTO "FormField" ("id", "serviceId", "key", "label", "type", "options", "isRequired", "placeholder", "sortOrder", "createdAt") VALUES ('cmvo9oihs002drix3mofima56', 'cmvo9oihs0021rix31f9yw3vm', 'cabin', 'درجة المقعد', 'SELECT', 'اقتصادي,اقتصادي مميز,أعمال,أولى', 1, NULL, 5, 1792959311008);
INSERT INTO "FormField" ("id", "serviceId", "key", "label", "type", "options", "isRequired", "placeholder", "sortOrder", "createdAt") VALUES ('cmvo9os2i002trix351tk97el', 'cmvo9os2h002jrix3t9321igt', 'package_type', 'نوع الباقة', 'SELECT', 'اقتصادية,أربع نجوم,خمس نجوم,VIP', 1, NULL, 0, 1792959323418);
INSERT INTO "FormField" ("id", "serviceId", "key", "label", "type", "options", "isRequired", "placeholder", "sortOrder", "createdAt") VALUES ('cmvo9os2i002urix3vrj13x9o', 'cmvo9os2h002jrix3t9321igt', 'departure_city', 'مدينة المغادرة', 'TEXT', NULL, 1, NULL, 1, 1792959323418);
INSERT INTO "FormField" ("id", "serviceId", "key", "label", "type", "options", "isRequired", "placeholder", "sortOrder", "createdAt") VALUES ('cmvo9os2i002vrix3i3mjtxnm', 'cmvo9os2h002jrix3t9321igt', 'adults', 'عدد البالغين', 'NUMBER', NULL, 1, NULL, 2, 1792959323418);
INSERT INTO "FormField" ("id", "serviceId", "key", "label", "type", "options", "isRequired", "placeholder", "sortOrder", "createdAt") VALUES ('cmvo9os2i002wrix31rm5gz5e', 'cmvo9os2h002jrix3t9321igt', 'children', 'عدد الأطفال', 'NUMBER', NULL, 0, NULL, 3, 1792959323418);
INSERT INTO "FormField" ("id", "serviceId", "key", "label", "type", "options", "isRequired", "placeholder", "sortOrder", "createdAt") VALUES ('cmvo9os2i002xrix39trtmt9c', 'cmvo9os2h002jrix3t9321igt', 'room_type', 'نوع الغرفة', 'SELECT', 'ثنائية,ثلاثية,رباعية', 1, NULL, 4, 1792959323418);
INSERT INTO "FormField" ("id", "serviceId", "key", "label", "type", "options", "isRequired", "placeholder", "sortOrder", "createdAt") VALUES ('cmvo9oyg50038rix30q4dftp1', 'cmvo9oyg50031rix3mnwcejc5', 'city', 'المدينة', 'TEXT', NULL, 1, NULL, 0, 1792959331685);
INSERT INTO "FormField" ("id", "serviceId", "key", "label", "type", "options", "isRequired", "placeholder", "sortOrder", "createdAt") VALUES ('cmvo9oyg50039rix33fsah288', 'cmvo9oyg50031rix3mnwcejc5', 'check_in', 'تاريخ الوصول', 'DATE', NULL, 1, NULL, 1, 1792959331685);
INSERT INTO "FormField" ("id", "serviceId", "key", "label", "type", "options", "isRequired", "placeholder", "sortOrder", "createdAt") VALUES ('cmvo9oyg5003arix3dh7ykedt', 'cmvo9oyg50031rix3mnwcejc5', 'check_out', 'تاريخ المغادرة', 'DATE', NULL, 1, NULL, 2, 1792959331685);
INSERT INTO "FormField" ("id", "serviceId", "key", "label", "type", "options", "isRequired", "placeholder", "sortOrder", "createdAt") VALUES ('cmvo9oyg5003brix36fcpyly1', 'cmvo9oyg50031rix3mnwcejc5', 'rooms', 'عدد الغرف', 'NUMBER', NULL, 1, NULL, 3, 1792959331685);
INSERT INTO "FormField" ("id", "serviceId", "key", "label", "type", "options", "isRequired", "placeholder", "sortOrder", "createdAt") VALUES ('cmvo9oyg5003crix3grvvi35h', 'cmvo9oyg50031rix3mnwcejc5', 'guests', 'عدد الضيوف', 'NUMBER', NULL, 1, NULL, 4, 1792959331685);
INSERT INTO "FormField" ("id", "serviceId", "key", "label", "type", "options", "isRequired", "placeholder", "sortOrder", "createdAt") VALUES ('cmvo9oyg5003drix3sxzlgduc', 'cmvo9oyg50031rix3mnwcejc5', 'stars', 'فئة الفندق', 'SELECT', 'ثلاث نجوم,أربع نجوم,خمس نجوم,شقة فندقية', 1, NULL, 5, 1792959331685);
INSERT INTO "FormField" ("id", "serviceId", "key", "label", "type", "options", "isRequired", "placeholder", "sortOrder", "createdAt") VALUES ('cmvo9pajo003urix3u56b1109', 'cmvo9pajn003jrix32lkga7ai', 'destination', 'دولة الوجهة', 'TEXT', NULL, 1, NULL, 0, 1792959347364);
INSERT INTO "FormField" ("id", "serviceId", "key", "label", "type", "options", "isRequired", "placeholder", "sortOrder", "createdAt") VALUES ('cmvo9pajo003vrix3umek6fwy', 'cmvo9pajn003jrix32lkga7ai', 'visa_type', 'نوع التأشيرة', 'SELECT', 'سياحية,زيارة عائلية,زيارة تجارية قصيرة,علاجية', 1, NULL, 1, 1792959347364);
INSERT INTO "FormField" ("id", "serviceId", "key", "label", "type", "options", "isRequired", "placeholder", "sortOrder", "createdAt") VALUES ('cmvo9pajo003wrix3oeut9uxv', 'cmvo9pajn003jrix32lkga7ai', 'entries', 'عدد مرات الدخول', 'SELECT', 'دخول واحد,دخول متعدد', 1, NULL, 2, 1792959347364);
INSERT INTO "FormField" ("id", "serviceId", "key", "label", "type", "options", "isRequired", "placeholder", "sortOrder", "createdAt") VALUES ('cmvo9pajo003xrix3a9cenu1b', 'cmvo9pajn003jrix32lkga7ai', 'travelers', 'عدد المتقدمين', 'NUMBER', NULL, 1, NULL, 3, 1792959347364);
INSERT INTO "FormField" ("id", "serviceId", "key", "label", "type", "options", "isRequired", "placeholder", "sortOrder", "createdAt") VALUES ('cmwsacgt4000xr484xsrzw6jp', 'cmwsacgt4000hr4847iymdoz1', 'bl_number', 'رقم بوليصة الشحن', 'TEXT', NULL, 1, NULL, 0, 1795379075609);
INSERT INTO "FormField" ("id", "serviceId", "key", "label", "type", "options", "isRequired", "placeholder", "sortOrder", "createdAt") VALUES ('cmwsacgt4000yr484k7ylywgh', 'cmwsacgt4000hr4847iymdoz1', 'container_no', 'رقم الحاوية', 'TEXT', NULL, 1, 'مثل: MSCU1234567', 1, 1795379075609);
INSERT INTO "FormField" ("id", "serviceId", "key", "label", "type", "options", "isRequired", "placeholder", "sortOrder", "createdAt") VALUES ('cmwsacgt4000zr484todxlr8e', 'cmwsacgt4000hr4847iymdoz1', 'goods_desc', 'وصف البضاعة', 'TEXTAREA', NULL, 1, NULL, 2, 1795379075609);
INSERT INTO "FormField" ("id", "serviceId", "key", "label", "type", "options", "isRequired", "placeholder", "sortOrder", "createdAt") VALUES ('cmwsacgt40010r484wj62gf8g', 'cmwsacgt4000hr4847iymdoz1', 'supplier', 'اسم المورد', 'TEXT', NULL, 0, NULL, 3, 1795379075609);
INSERT INTO "FormField" ("id", "serviceId", "key", "label", "type", "options", "isRequired", "placeholder", "sortOrder", "createdAt") VALUES ('cmwsacgt40011r484mslrflsm', 'cmwsacgt4000hr4847iymdoz1', 'origin', 'بلد المنشأ', 'SELECT', 'الصين,الهند,الإمارات,تركيا,السعودية,أخرى', 1, NULL, 4, 1795379075609);
INSERT INTO "FormField" ("id", "serviceId", "key", "label", "type", "options", "isRequired", "placeholder", "sortOrder", "createdAt") VALUES ('cmwsacgt50012r484r5lv0g27', 'cmwsacgt4000hr4847iymdoz1', 'arrival_date', 'تاريخ الوصول', 'DATE', NULL, 0, NULL, 5, 1795379075609);
INSERT INTO "FormField" ("id", "serviceId", "key", "label", "type", "options", "isRequired", "placeholder", "sortOrder", "createdAt") VALUES ('cmwsacgt7001kr484ez4twhbg', 'cmwsacgt70014r484rycq6gs6', 'bl_number', 'رقم بوليصة الشحن', 'TEXT', NULL, 1, NULL, 0, 1795379075611);
INSERT INTO "FormField" ("id", "serviceId", "key", "label", "type", "options", "isRequired", "placeholder", "sortOrder", "createdAt") VALUES ('cmwsacgt7001lr484lsr33xqy', 'cmwsacgt70014r484rycq6gs6', 'container_no', 'رقم الحاوية', 'TEXT', NULL, 1, NULL, 1, 1795379075611);
INSERT INTO "FormField" ("id", "serviceId", "key", "label", "type", "options", "isRequired", "placeholder", "sortOrder", "createdAt") VALUES ('cmwsacgt7001mr484x4yt5igx', 'cmwsacgt70014r484rycq6gs6', 'goods_desc', 'وصف البضاعة', 'TEXTAREA', NULL, 1, NULL, 2, 1795379075611);
INSERT INTO "FormField" ("id", "serviceId", "key", "label", "type", "options", "isRequired", "placeholder", "sortOrder", "createdAt") VALUES ('cmwsacgt7001nr4844aia61e4', 'cmwsacgt70014r484rycq6gs6', 'supplier', 'اسم المورد', 'TEXT', NULL, 0, NULL, 3, 1795379075611);
INSERT INTO "FormField" ("id", "serviceId", "key", "label", "type", "options", "isRequired", "placeholder", "sortOrder", "createdAt") VALUES ('cmwsacgt7001or4848ycs7v8i', 'cmwsacgt70014r484rycq6gs6', 'origin', 'بلد المنشأ', 'SELECT', 'الصين,الهند,الإمارات,تركيا,السعودية,أخرى', 1, NULL, 4, 1795379075611);
INSERT INTO "FormField" ("id", "serviceId", "key", "label", "type", "options", "isRequired", "placeholder", "sortOrder", "createdAt") VALUES ('cmwsacgt7001pr484a1jtwurf', 'cmwsacgt70014r484rycq6gs6', 'arrival_date', 'تاريخ الوصول', 'DATE', NULL, 0, NULL, 5, 1795379075611);
INSERT INTO "FormField" ("id", "serviceId", "key", "label", "type", "options", "isRequired", "placeholder", "sortOrder", "createdAt") VALUES ('cmwsacgta0027r484fb8shanp', 'cmwsacgta001rr484fk5q2hdr', 'bl_number', 'رقم بوليصة الشحن', 'TEXT', NULL, 1, NULL, 0, 1795379075614);
INSERT INTO "FormField" ("id", "serviceId", "key", "label", "type", "options", "isRequired", "placeholder", "sortOrder", "createdAt") VALUES ('cmwsacgta0028r484yas59908', 'cmwsacgta001rr484fk5q2hdr', 'goods_desc', 'وصف البضاعة', 'TEXTAREA', NULL, 1, NULL, 1, 1795379075614);
INSERT INTO "FormField" ("id", "serviceId", "key", "label", "type", "options", "isRequired", "placeholder", "sortOrder", "createdAt") VALUES ('cmwsacgta0029r484nf0lyedj', 'cmwsacgta001rr484fk5q2hdr', 'weight', 'الوزن التقريبي (كجم)', 'NUMBER', NULL, 0, NULL, 2, 1795379075614);
INSERT INTO "FormField" ("id", "serviceId", "key", "label", "type", "options", "isRequired", "placeholder", "sortOrder", "createdAt") VALUES ('cmwsacgtc002kr484bujzecgt', 'cmwsacgtc002br484i9l42qym', 'goods_desc', 'وصف البضاعة', 'TEXTAREA', NULL, 1, NULL, 0, 1795379075617);
INSERT INTO "FormField" ("id", "serviceId", "key", "label", "type", "options", "isRequired", "placeholder", "sortOrder", "createdAt") VALUES ('cmwsacgtc002lr484hg5vxnuf', 'cmwsacgtc002br484i9l42qym', 'hs_code', 'رمز النظام المنسق HS (إن وجد)', 'TEXT', NULL, 0, NULL, 1, 1795379075617);
INSERT INTO "FormField" ("id", "serviceId", "key", "label", "type", "options", "isRequired", "placeholder", "sortOrder", "createdAt") VALUES ('cmwsacgtf0030r484zrz9m6cf', 'cmwsacgtf002nr4849bn4twrs', 'bl_number', 'رقم بوليصة الشحن', 'TEXT', NULL, 1, NULL, 0, 1795379075619);
INSERT INTO "FormField" ("id", "serviceId", "key", "label", "type", "options", "isRequired", "placeholder", "sortOrder", "createdAt") VALUES ('cmwsacgtf0031r4840mdp324i', 'cmwsacgtf002nr4849bn4twrs', 'destination', 'الوجهة النهائية', 'TEXT', NULL, 1, NULL, 1, 1795379075619);
INSERT INTO "FormField" ("id", "serviceId", "key", "label", "type", "options", "isRequired", "placeholder", "sortOrder", "createdAt") VALUES ('cmwsacgtk003er484s1y91zg6', 'cmwsacgtj0035r484hadjj0ht', 'tax_number', 'الرقم الضريبي', 'TEXT', NULL, 1, NULL, 0, 1795379075624);
INSERT INTO "FormField" ("id", "serviceId", "key", "label", "type", "options", "isRequired", "placeholder", "sortOrder", "createdAt") VALUES ('cmwsacgtk003fr484no053zn8', 'cmwsacgtj0035r484hadjj0ht', 'owner_name', 'اسم المالك / المنشأة', 'TEXT', NULL, 1, NULL, 1, 1795379075624);
INSERT INTO "FormField" ("id", "serviceId", "key", "label", "type", "options", "isRequired", "placeholder", "sortOrder", "createdAt") VALUES ('cmwsacgtl003qr484qsr99bqu', 'cmwsacgtl003hr484r4nzdp2d', 'activity', 'النشاط التجاري', 'TEXT', NULL, 1, NULL, 0, 1795379075626);
INSERT INTO "FormField" ("id", "serviceId", "key", "label", "type", "options", "isRequired", "placeholder", "sortOrder", "createdAt") VALUES ('cmwsacgtl003rr484wh4v10dm', 'cmwsacgtl003hr484r4nzdp2d', 'entity_name', 'اسم المنشأة', 'TEXT', NULL, 1, NULL, 1, 1795379075626);
INSERT INTO "HSCode" ("id", "code", "descriptionAr", "descriptionEn", "unit", "dutyRate", "salesTaxRate", "otherTaxRate", "isActive", "updatedAt") VALUES ('cmvmtjxz60004qdb7jbx62zh4', '030199', 'أسماك حية أخرى', 'Live fish, other', 'كجم', 5, 5, 0, 1, 1792871757762);
INSERT INTO "HSCode" ("id", "code", "descriptionAr", "descriptionEn", "unit", "dutyRate", "salesTaxRate", "otherTaxRate", "isActive", "updatedAt") VALUES ('cmvmtjxz70005qdb7ps2pp3ng', '100590', 'ذرة (ذرة صفراء) غير مطحونة', 'Maize (corn), other', 'كجم', 5, 5, 0, 1, 1792871757763);
INSERT INTO "HSCode" ("id", "code", "descriptionAr", "descriptionEn", "unit", "dutyRate", "salesTaxRate", "otherTaxRate", "isActive", "updatedAt") VALUES ('cmvmtjxz80006qdb7o2wei1kv', '100630', 'أرز شبه مبيّض أو مبيّض بالكامل', 'Semi-milled or wholly milled rice', 'كجم', 5, 5, 0, 1, 1792871757764);
INSERT INTO "HSCode" ("id", "code", "descriptionAr", "descriptionEn", "unit", "dutyRate", "salesTaxRate", "otherTaxRate", "isActive", "updatedAt") VALUES ('cmvmtjxz90007qdb7ypeqhrzj', '110100', 'دقيق قمح', 'Wheat flour', 'كجم', 5, 5, 0, 1, 1792871757765);
INSERT INTO "HSCode" ("id", "code", "descriptionAr", "descriptionEn", "unit", "dutyRate", "salesTaxRate", "otherTaxRate", "isActive", "updatedAt") VALUES ('cmvmtjxz90008qdb7ghvl8fb1', '170199', 'سكر قصب أو بنجر مكرر آخر', 'Cane or beet sugar, refined', 'كجم', 20, 5, 0, 1, 1792871757766);
INSERT INTO "HSCode" ("id", "code", "descriptionAr", "descriptionEn", "unit", "dutyRate", "salesTaxRate", "otherTaxRate", "isActive", "updatedAt") VALUES ('cmvmtjxza0009qdb74ww6we6m', '151110', 'زيت نخيل الخام', 'Palm oil, crude', 'لتر', 5, 5, 0, 1, 1792871757767);
INSERT INTO "HSCode" ("id", "code", "descriptionAr", "descriptionEn", "unit", "dutyRate", "salesTaxRate", "otherTaxRate", "isActive", "updatedAt") VALUES ('cmvmtjxzb000aqdb73a7va8jc', '170210', 'سكر جلوكوز في صورة صلبة', 'Glucose in solid form', 'كجم', 15, 5, 0, 1, 1792871757768);
INSERT INTO "HSCode" ("id", "code", "descriptionAr", "descriptionEn", "unit", "dutyRate", "salesTaxRate", "otherTaxRate", "isActive", "updatedAt") VALUES ('cmvmtjxzc000bqdb79te6d5bw', '190211', 'معكرونة غير مطبوخة', 'Uncooked pasta', 'كجم', 15, 5, 0, 1, 1792871757769);
INSERT INTO "HSCode" ("id", "code", "descriptionAr", "descriptionEn", "unit", "dutyRate", "salesTaxRate", "otherTaxRate", "isActive", "updatedAt") VALUES ('cmvmtjxzd000cqdb7zcqwi3gz', '210690', 'مستحضرات غذائية غير محددة', 'Food preparations n.e.s.', 'كجم', 20, 5, 0, 1, 1792871757770);
INSERT INTO "HSCode" ("id", "code", "descriptionAr", "descriptionEn", "unit", "dutyRate", "salesTaxRate", "otherTaxRate", "isActive", "updatedAt") VALUES ('cmvmtjxze000dqdb76paqrunr', '220210', 'مياه معدنية ومشروبات غير كحولية', 'Waters & non-alcoholic beverages', 'لتر', 20, 5, 0, 1, 1792871757771);
INSERT INTO "HSCode" ("id", "code", "descriptionAr", "descriptionEn", "unit", "dutyRate", "salesTaxRate", "otherTaxRate", "isActive", "updatedAt") VALUES ('cmvmtjxzg000eqdb7zkyhviz1', '240220', 'سجائر تحتوي تبغاً', 'Cigarettes containing tobacco', 'ألف حبة', 100, 20, 0, 1, 1792871757772);
INSERT INTO "HSCode" ("id", "code", "descriptionAr", "descriptionEn", "unit", "dutyRate", "salesTaxRate", "otherTaxRate", "isActive", "updatedAt") VALUES ('cmvmtjxzh000fqdb7qwp92yc7', '252329', 'أسمنت بورتلاندي آخر', 'Other Portland cement', 'كجم', 10, 5, 0, 1, 1792871757773);
INSERT INTO "HSCode" ("id", "code", "descriptionAr", "descriptionEn", "unit", "dutyRate", "salesTaxRate", "otherTaxRate", "isActive", "updatedAt") VALUES ('cmvmtjxzi000gqdb7e8hcqir6', '271019', 'زيوت نفطية أخرى (سولار/ديزل)', 'Other petroleum oils', 'لتر', 5, 5, 0, 1, 1792871757774);
INSERT INTO "HSCode" ("id", "code", "descriptionAr", "descriptionEn", "unit", "dutyRate", "salesTaxRate", "otherTaxRate", "isActive", "updatedAt") VALUES ('cmvmtjxzi000hqdb7fnhs9yfe', '300490', 'أدوية معبأة للبيع بالتجزئة', 'Medicaments, packaged', 'كجم', 5, 0, 0, 1, 1792871757775);
INSERT INTO "HSCode" ("id", "code", "descriptionAr", "descriptionEn", "unit", "dutyRate", "salesTaxRate", "otherTaxRate", "isActive", "updatedAt") VALUES ('cmvmtjxzk000iqdb7grnpjgy3', '330499', 'مستحضرات تجميل أخرى', 'Beauty preparations n.e.s.', 'كجم', 25, 5, 0, 1, 1792871757776);
INSERT INTO "HSCode" ("id", "code", "descriptionAr", "descriptionEn", "unit", "dutyRate", "salesTaxRate", "otherTaxRate", "isActive", "updatedAt") VALUES ('cmvmtjxzk000jqdb7p26mj3y3', '340250', 'منظفات ومواد تلميع', 'Preparations for washing/cleaning', 'كجم', 20, 5, 0, 1, 1792871757777);
INSERT INTO "HSCode" ("id", "code", "descriptionAr", "descriptionEn", "unit", "dutyRate", "salesTaxRate", "otherTaxRate", "isActive", "updatedAt") VALUES ('cmvmtjxzl000kqdb7ravb328m', '380891', 'مبيدات حشرية', 'Insecticides', 'كجم', 5, 5, 0, 1, 1792871757777);
INSERT INTO "HSCode" ("id", "code", "descriptionAr", "descriptionEn", "unit", "dutyRate", "salesTaxRate", "otherTaxRate", "isActive", "updatedAt") VALUES ('cmvmtjxzl000lqdb7ygh3lk28', '392010', 'صفائح وأغشية من بلاستيك البولي إيثيلين', 'Plates/sheets of polymers of ethylene', 'كجم', 15, 5, 0, 1, 1792871757778);
INSERT INTO "HSCode" ("id", "code", "descriptionAr", "descriptionEn", "unit", "dutyRate", "salesTaxRate", "otherTaxRate", "isActive", "updatedAt") VALUES ('cmvmtjxzm000mqdb7ysjohi4z', '392321', 'أكياس من البلاستيك', 'Sacks and bags of plastics', 'كجم', 15, 5, 0, 1, 1792871757779);
INSERT INTO "HSCode" ("id", "code", "descriptionAr", "descriptionEn", "unit", "dutyRate", "salesTaxRate", "otherTaxRate", "isActive", "updatedAt") VALUES ('cmvmtjxzn000nqdb7d0mbx1nj', '401110', 'إطارات مطاطية جديدة للسيارات', 'New pneumatic tyres, cars', 'قطعة', 15, 5, 0, 1, 1792871757779);
INSERT INTO "HSCode" ("id", "code", "descriptionAr", "descriptionEn", "unit", "dutyRate", "salesTaxRate", "otherTaxRate", "isActive", "updatedAt") VALUES ('cmvmtjxzn000oqdb75h6c7vyb', '481910', 'كراتين من الورق المقوى', 'Cartons of corrugated paper', 'كجم', 15, 5, 0, 1, 1792871757780);
INSERT INTO "HSCode" ("id", "code", "descriptionAr", "descriptionEn", "unit", "dutyRate", "salesTaxRate", "otherTaxRate", "isActive", "updatedAt") VALUES ('cmvmtjxzo000pqdb7bxzlv8f0', '520512', 'غزل قطني مفرد', 'Single cotton yarn', 'كجم', 15, 5, 0, 1, 1792871757780);
INSERT INTO "HSCode" ("id", "code", "descriptionAr", "descriptionEn", "unit", "dutyRate", "salesTaxRate", "otherTaxRate", "isActive", "updatedAt") VALUES ('cmvmtjxzo000qqdb7899tw35f', '540761', 'أقمشة من نسج البوليستر', 'Woven fabrics of polyester', 'متر', 20, 5, 0, 1, 1792871757781);
INSERT INTO "HSCode" ("id", "code", "descriptionAr", "descriptionEn", "unit", "dutyRate", "salesTaxRate", "otherTaxRate", "isActive", "updatedAt") VALUES ('cmvmtjxzq000rqdb7q340ylel', '610910', 'تيشيرتات قطنية موصولة', 'T-shirts, cotton, knitted', 'قطعة', 20, 5, 0, 1, 1792871757783);
INSERT INTO "HSCode" ("id", "code", "descriptionAr", "descriptionEn", "unit", "dutyRate", "salesTaxRate", "otherTaxRate", "isActive", "updatedAt") VALUES ('cmvmtjxzr000sqdb78um81crm', '640399', 'أحذية بأسطح من الجلد الطبيعي', 'Footwear, leather uppers', 'زوج', 25, 5, 0, 1, 1792871757784);
INSERT INTO "HSCode" ("id", "code", "descriptionAr", "descriptionEn", "unit", "dutyRate", "salesTaxRate", "otherTaxRate", "isActive", "updatedAt") VALUES ('cmvmtjxzs000tqdb7n8tw0n9g', '701090', 'أوعية زجاجية للمواد الغذائية', 'Glass containers for food', 'كجم', 15, 5, 0, 1, 1792871757785);
INSERT INTO "HSCode" ("id", "code", "descriptionAr", "descriptionEn", "unit", "dutyRate", "salesTaxRate", "otherTaxRate", "isActive", "updatedAt") VALUES ('cmvmtjxzu000uqdb7h7286nw5', '720851', 'منتجات مسطحة من حديد غير مطلي', 'Flat-rolled iron, non-alloy steel', 'كجم', 10, 5, 0, 1, 1792871757786);
INSERT INTO "HSCode" ("id", "code", "descriptionAr", "descriptionEn", "unit", "dutyRate", "salesTaxRate", "otherTaxRate", "isActive", "updatedAt") VALUES ('cmvmtjxzv000vqdb7t5c71yby', '730890', 'منشآت وأجزاء من حديد للمباني', 'Structures/parts of iron', 'كجم', 10, 5, 0, 1, 1792871757788);
INSERT INTO "HSCode" ("id", "code", "descriptionAr", "descriptionEn", "unit", "dutyRate", "salesTaxRate", "otherTaxRate", "isActive", "updatedAt") VALUES ('cmvmtjxzw000wqdb7pegk1bm9', '731815', 'براغي ومسامير من حديد أو فولاذ', 'Bolts and screws', 'كجم', 10, 5, 0, 1, 1792871757789);
INSERT INTO "HSCode" ("id", "code", "descriptionAr", "descriptionEn", "unit", "dutyRate", "salesTaxRate", "otherTaxRate", "isActive", "updatedAt") VALUES ('cmvmtjxzx000xqdb7h8v9kfap', '841370', 'مضخات طرد مركزي للسوائل', 'Centrifugal pumps', 'قطعة', 10, 5, 0, 1, 1792871757790);
INSERT INTO "HSCode" ("id", "code", "descriptionAr", "descriptionEn", "unit", "dutyRate", "salesTaxRate", "otherTaxRate", "isActive", "updatedAt") VALUES ('cmvmtjxzy000yqdb7y52oj29t', '841581', 'أجهزة تكييف هوائية', 'Air conditioners', 'قطعة', 15, 5, 0, 1, 1792871757790);
INSERT INTO "HSCode" ("id", "code", "descriptionAr", "descriptionEn", "unit", "dutyRate", "salesTaxRate", "otherTaxRate", "isActive", "updatedAt") VALUES ('cmvmtjxzy000zqdb7z0mquk1a', '847130', 'أجهزة معالجة بيانات محمولة (حاسوب)', 'Portable data processing machines', 'قطعة', 5, 5, 0, 1, 1792871757791);
INSERT INTO "HSCode" ("id", "code", "descriptionAr", "descriptionEn", "unit", "dutyRate", "salesTaxRate", "otherTaxRate", "isActive", "updatedAt") VALUES ('cmvmtjxzz0010qdb7c08y8gt2', '851713', 'هواتف ذكية', 'Smartphones', 'قطعة', 5, 5, 0, 1, 1792871757791);
INSERT INTO "HSCode" ("id", "code", "descriptionAr", "descriptionEn", "unit", "dutyRate", "salesTaxRate", "otherTaxRate", "isActive", "updatedAt") VALUES ('cmvmtjy000011qdb7934bu350', '853400', 'لوحات دوائر مطبوعة', 'Printed circuits', 'كجم', 5, 5, 0, 1, 1792871757793);
INSERT INTO "HSCode" ("id", "code", "descriptionAr", "descriptionEn", "unit", "dutyRate", "salesTaxRate", "otherTaxRate", "isActive", "updatedAt") VALUES ('cmvmtjy010012qdb7xvritx6p', '854140', 'خلايا شمسية ووحدات كهروضوئية', 'Photovoltaic cells/modules', 'قطعة', 5, 5, 0, 1, 1792871757793);
INSERT INTO "HSCode" ("id", "code", "descriptionAr", "descriptionEn", "unit", "dutyRate", "salesTaxRate", "otherTaxRate", "isActive", "updatedAt") VALUES ('cmvmtjy010013qdb7u69kznp5', '870323', 'سيارات ركوب سعة 1500-3000 سم³', 'Motor cars 1500-3000cc', 'قطعة', 25, 5, 0, 1, 1792871757794);
INSERT INTO "HSCode" ("id", "code", "descriptionAr", "descriptionEn", "unit", "dutyRate", "salesTaxRate", "otherTaxRate", "isActive", "updatedAt") VALUES ('cmvmtjy020014qdb7808vjjr2', '870421', 'شاحنات نقل بضائع', 'Goods transport vehicles', 'قطعة', 25, 5, 0, 1, 1792871757794);
INSERT INTO "HSCode" ("id", "code", "descriptionAr", "descriptionEn", "unit", "dutyRate", "salesTaxRate", "otherTaxRate", "isActive", "updatedAt") VALUES ('cmvmtjy030015qdb7nj7qv4hv', '870899', 'قطع غيار السيارات الأخرى', 'Motor vehicle parts n.e.s.', 'كجم', 15, 5, 0, 1, 1792871757795);
INSERT INTO "HSCode" ("id", "code", "descriptionAr", "descriptionEn", "unit", "dutyRate", "salesTaxRate", "otherTaxRate", "isActive", "updatedAt") VALUES ('cmvmtjy030016qdb7supbznre', '940360', 'أثاث خشبي آخر', 'Other wooden furniture', 'قطعة', 25, 5, 0, 1, 1792871757796);
INSERT INTO "HSCode" ("id", "code", "descriptionAr", "descriptionEn", "unit", "dutyRate", "salesTaxRate", "otherTaxRate", "isActive", "updatedAt") VALUES ('cmvmtjy040017qdb7ldyzo8vk', '940511', 'ثريات كهربائية', 'Electrical chandeliers', 'قطعة', 20, 5, 0, 1, 1792871757796);
INSERT INTO "HSCode" ("id", "code", "descriptionAr", "descriptionEn", "unit", "dutyRate", "salesTaxRate", "otherTaxRate", "isActive", "updatedAt") VALUES ('cmvmtjy050018qdb7zadtfrel', '320810', 'دهانات وطلاءات', 'Paints and varnishes', 'كجم', 20, 5, 0, 1, 1792871757797);
INSERT INTO "HSCode" ("id", "code", "descriptionAr", "descriptionEn", "unit", "dutyRate", "salesTaxRate", "otherTaxRate", "isActive", "updatedAt") VALUES ('cmvmtjy050019qdb7msimxgku', '350610', 'مواد لاصقة', 'Adhesives', 'كجم', 15, 5, 0, 1, 1792871757798);
INSERT INTO "HSCode" ("id", "code", "descriptionAr", "descriptionEn", "unit", "dutyRate", "salesTaxRate", "otherTaxRate", "isActive", "updatedAt") VALUES ('cmvmtjy06001aqdb7d6cr43rl', '381600', 'مواد كيميائية صناعية أخرى', 'Other industrial chemicals', 'كجم', 10, 5, 0, 1, 1792871757799);
INSERT INTO "HSCode" ("id", "code", "descriptionAr", "descriptionEn", "unit", "dutyRate", "salesTaxRate", "otherTaxRate", "isActive", "updatedAt") VALUES ('cmvmtjy08001bqdb7pbsy6cfs', '760110', 'ألومنيوم غير مطلي', 'Aluminium, not alloyed', 'كجم', 10, 5, 0, 1, 1792871757800);
INSERT INTO "HSCode" ("id", "code", "descriptionAr", "descriptionEn", "unit", "dutyRate", "salesTaxRate", "otherTaxRate", "isActive", "updatedAt") VALUES ('cmvmtjy09001cqdb7uz7cvs3v', '691010', 'أحواض ومغاسل خزفية', 'Ceramic sinks/washbasins', 'قطعة', 20, 5, 0, 1, 1792871757801);
INSERT INTO "HSCode" ("id", "code", "descriptionAr", "descriptionEn", "unit", "dutyRate", "salesTaxRate", "otherTaxRate", "isActive", "updatedAt") VALUES ('cmvmtjy0a001dqdb77l4zfflp', '630260', 'مناشف مطبخ وحمام من قطن', 'Terry towels of cotton', 'كجم', 20, 5, 0, 1, 1792871757803);
INSERT INTO "Invoice" ("id", "officeId", "customerId", "requestId", "invoiceNumber", "items", "subtotal", "total", "currency", "status", "issueDate", "dueDate", "note", "createdAt") VALUES ('cmwsacgwo005ur4844m7gdt5d', 'cmwsacgl10001r484t96m2u94', 'cmwsacgw3004pr484qht2i9ej', 'cmwsacgwh005ir48476c55117', 'INV-2026-0001', '[{"label":"رسوم تجديد البطاقة الضريبية","amount":12000},{"label":"أتعاب المكتب — تجديد بطاقة ضريبية","amount":15000}]', 27000, 27000, 'YER', 'PAID', 1795119875719, NULL, NULL, 1795379075737);
INSERT INTO "License" ("id", "officeId", "key", "planId", "durationDays", "startDate", "endDate", "status", "activatedAt", "note", "createdAt") VALUES ('cmvo8wh6x000hrix3sni9t05x', 'cmvo8wh6w000frix3hjatqzed', 'MRX-NRUN-Y87B-DNS7', 'cmvmtjxz50003qdb7u0m885xj', 3, 1792958248299, 1793217448299, 'ACTIVE', 1792958248299, NULL, 1792958002954);
INSERT INTO "License" ("id", "officeId", "key", "planId", "durationDays", "startDate", "endDate", "status", "activatedAt", "note", "createdAt") VALUES ('cmwsacgl30003r484u406bie4', 'cmwsacgl10001r484t96m2u94', 'MRX-DEMO-2026-RED1', 'cmvmtjxz40002qdb78vjgmhr3', 365, 1795379075318, 1823027075318, 'ACTIVE', 1795379075318, NULL, 1795379075319);
INSERT INTO "MessageLog" ("id", "officeId", "requestId", "channel", "recipient", "subject", "body", "status", "error", "attempts", "sentAt", "createdAt") VALUES ('cmvo8wh6z000lrix3s33p1uzi', 'cmvo8wh6w000frix3hjatqzed', NULL, 'EMAIL', 'supportaldalal@gmail.com', 'دعوة تفعيل مكتب بن خليل للسفريات و السياحة و  الخدمات اللوجستية — منصة مراسي', 'السيد/ة بن خليل،

تم إنشاء حساب مكتبكم «بن خليل للسفريات و السياحة و  الخدمات اللوجستية» على منصة مراسي.

مفتاح التفعيل: MRX-NRUN-Y87B-DNS7
رابط التفعيل: /activate

يرجى الاحتفاظ بالمفتاح بسرّية وتفعيل الحساب خلال مدة صلاحية الترخيص (3 يوماً).

مع التقدير،
إدارة منصة مراسي', 'SENT', NULL, 1, 1792958002955, 1792958002956);
INSERT INTO "MessageLog" ("id", "officeId", "requestId", "channel", "recipient", "subject", "body", "status", "error", "attempts", "sentAt", "createdAt") VALUES ('cmvoapetx0053rix3xeg1v4lb', 'cmvo8wh6w000frix3hjatqzed', NULL, 'INAPP', 'فريق المكتب', 'طلب جديد وارد 📩', 'طلب BENK-2026-0001 من العميل عميل اختبار مراسي لخدمة نقل بري وتوصيل المطار.', 'SENT', NULL, 1, 1792961032532, 1792961032533);
INSERT INTO "MessageLog" ("id", "officeId", "requestId", "channel", "recipient", "subject", "body", "status", "error", "attempts", "sentAt", "createdAt") VALUES ('cmvoapeu20055rix3qarzgit6', 'cmvo8wh6w000frix3hjatqzed', NULL, 'EMAIL', 'غير متوفر', 'طلب جديد BENK-2026-0001', 'عميلنا الكريم عميل اختبار مراسي،
تم استلام طلبكم رقم BENK-2026-0001 لخدمة نقل بري وتوصيل المطار وسيبدأ فريقنا بمراجعته فوراً.
رابط التتبع: /track/f233f4e48dcbe8d8be0c51e60ae025ae', 'SENT', NULL, 1, 1792961032537, 1792961032538);
INSERT INTO "MessageLog" ("id", "officeId", "requestId", "channel", "recipient", "subject", "body", "status", "error", "attempts", "sentAt", "createdAt") VALUES ('cmvoapeu50059rix3sfada2hq', 'cmvo8wh6w000frix3hjatqzed', NULL, 'INAPP', 'عميل اختبار مراسي', 'طلب جديد وارد', 'ورد طلب جديد BENK-2026-0001 من العميل عميل اختبار مراسي لخدمة نقل بري وتوصيل المطار.', 'SENT', NULL, 1, 1792961032540, 1792961032541);
INSERT INTO "MessageLog" ("id", "officeId", "requestId", "channel", "recipient", "subject", "body", "status", "error", "attempts", "sentAt", "createdAt") VALUES ('cmvoapeu7005brix3qz37h4b0', 'cmvo8wh6w000frix3hjatqzed', NULL, 'WHATSAPP', 'غير متوفر', NULL, 'عميلنا الكريم عميل اختبار مراسي، تم استلام طلبكم BENK-2026-0001 (نقل بري وتوصيل المطار). تابعوه عبر: /track/f233f4e48dcbe8d8be0c51e60ae025ae', 'SENT', NULL, 1, 1792961032543, 1792961032544);
INSERT INTO "NotificationTemplate" ("id", "officeId", "event", "channel", "subject", "body", "isActive", "createdAt", "updatedAt") VALUES ('cmvo91qkd000rrix36sz82fyp', 'cmvo8wh6w000frix3hjatqzed', 'NEW_REQUEST', 'INAPP', 'طلب جديد وارد', 'ورد طلب جديد {{request_number}} من العميل {{client_name}} لخدمة {{service_name}}.', 1, 1792958248381, 1792958248381);
INSERT INTO "NotificationTemplate" ("id", "officeId", "event", "channel", "subject", "body", "isActive", "createdAt", "updatedAt") VALUES ('cmvo91qke000trix31gfqy2hv', 'cmvo8wh6w000frix3hjatqzed', 'NEW_REQUEST', 'EMAIL', 'طلب جديد {{request_number}}', 'عميلنا الكريم {{client_name}}،
تم استلام طلبكم رقم {{request_number}} لخدمة {{service_name}} وسيبدأ فريقنا بمراجعته فوراً.
رابط التتبع: {{track_link}}', 1, 1792958248382, 1792958248382);
INSERT INTO "NotificationTemplate" ("id", "officeId", "event", "channel", "subject", "body", "isActive", "createdAt", "updatedAt") VALUES ('cmvo91qkf000vrix31718e8nl', 'cmvo8wh6w000frix3hjatqzed', 'NEW_REQUEST', 'WHATSAPP', NULL, 'عميلنا الكريم {{client_name}}، تم استلام طلبكم {{request_number}} ({{service_name}}). تابعوه عبر: {{track_link}}', 1, 1792958248384, 1792958248384);
INSERT INTO "NotificationTemplate" ("id", "officeId", "event", "channel", "subject", "body", "isActive", "createdAt", "updatedAt") VALUES ('cmvo91qkg000xrix3lcvty1ho', 'cmvo8wh6w000frix3hjatqzed', 'MISSING_DOCS', 'INAPP', 'استكمال مستندات ناقصة', 'طلبكم {{request_number}} بحاجة إلى استكمال المستندات التالية: {{missing_docs}}. الموعد النهائي: {{deadline}}', 1, 1792958248385, 1792958248385);
INSERT INTO "NotificationTemplate" ("id", "officeId", "event", "channel", "subject", "body", "isActive", "createdAt", "updatedAt") VALUES ('cmvo91qkh000zrix39iuw6lso', 'cmvo8wh6w000frix3hjatqzed', 'MISSING_DOCS', 'WHATSAPP', NULL, 'عميلنا الكريم {{client_name}}، لاستكمال طلبكم {{request_number}} يلزم رفع: {{missing_docs}} قبل {{deadline}}. ارفعوها من: {{track_link}}', 1, 1792958248386, 1792958248386);
INSERT INTO "NotificationTemplate" ("id", "officeId", "event", "channel", "subject", "body", "isActive", "createdAt", "updatedAt") VALUES ('cmvo91qki0011rix3mqxddaqe', 'cmvo8wh6w000frix3hjatqzed', 'ACCEPTED', 'INAPP', 'تم قبول طلبكم', 'تم قبول طلبكم {{request_number}}. المدة المتوقعة للإنجاز: {{estimated_days}} يوم عمل، والتاريخ المتوقع: {{expected_date}}.', 1, 1792958248387, 1792958248387);
INSERT INTO "NotificationTemplate" ("id", "officeId", "event", "channel", "subject", "body", "isActive", "createdAt", "updatedAt") VALUES ('cmvo91qkj0013rix3qocupb8j', 'cmvo8wh6w000frix3hjatqzed', 'ACCEPTED', 'WHATSAPP', NULL, 'عميلنا الكريم {{client_name}}، تم قبول طلبكم {{request_number}} ({{service_name}}). المدة المتوقعة {{estimated_days}} يوم عمل — التسليم المتوقع: {{expected_date}}', 1, 1792958248387, 1792958248387);
INSERT INTO "NotificationTemplate" ("id", "officeId", "event", "channel", "subject", "body", "isActive", "createdAt", "updatedAt") VALUES ('cmvo91qkk0015rix38r17u66t', 'cmvo8wh6w000frix3hjatqzed', 'REJECTED', 'INAPP', 'تم رفض الطلب', 'نعتذر، تم رفض طلبكم {{request_number}} للسبب التالي: {{reason}}', 1, 1792958248389, 1792958248389);
INSERT INTO "NotificationTemplate" ("id", "officeId", "event", "channel", "subject", "body", "isActive", "createdAt", "updatedAt") VALUES ('cmvo91qkl0017rix352e7pjkw', 'cmvo8wh6w000frix3hjatqzed', 'STAGE_CHANGE', 'INAPP', 'تحديث حالة الطلب', 'طلبكم {{request_number}} انتقل إلى مرحلة: {{stage_name}}.', 1, 1792958248390, 1792958248390);
INSERT INTO "NotificationTemplate" ("id", "officeId", "event", "channel", "subject", "body", "isActive", "createdAt", "updatedAt") VALUES ('cmvo91qkm0019rix3pggdc36j', 'cmvo8wh6w000frix3hjatqzed', 'STAGE_CHANGE', 'WHATSAPP', NULL, 'تحديث طلبكم {{request_number}}: {{stage_name}} — {{track_link}}', 1, 1792958248391, 1792958248391);
INSERT INTO "NotificationTemplate" ("id", "officeId", "event", "channel", "subject", "body", "isActive", "createdAt", "updatedAt") VALUES ('cmvo91qkn001brix3h4wk42ks', 'cmvo8wh6w000frix3hjatqzed', 'COMPLETED', 'INAPP', 'اكتملت معاملتكم 🎉', 'اكتمل تنفيذ طلبكم {{request_number}} ({{service_name}}). المستندات النهائية متاحة عبر رابط التتبع: {{track_link}}', 1, 1792958248392, 1792958248392);
INSERT INTO "NotificationTemplate" ("id", "officeId", "event", "channel", "subject", "body", "isActive", "createdAt", "updatedAt") VALUES ('cmvo91qko001drix39gw8m4wc', 'cmvo8wh6w000frix3hjatqzed', 'COMPLETED', 'WHATSAPP', NULL, 'عميلنا الكريم {{client_name}}، اكتملت معاملتكم {{request_number}} ✅ المستندات النهائية وتفاصيل الاستلام: {{track_link}}', 1, 1792958248392, 1792958248392);
INSERT INTO "NotificationTemplate" ("id", "officeId", "event", "channel", "subject", "body", "isActive", "createdAt", "updatedAt") VALUES ('cmvo91qkp001frix3bi9lox3o', 'cmvo8wh6w000frix3hjatqzed', 'COMPLETED', 'EMAIL', 'اكتمال المعاملة {{request_number}}', 'عميلنا الكريم {{client_name}}،
يسرنا إبلاغكم باكتمال معاملتكم {{request_number}} لخدمة {{service_name}}.
يمكنكم تحميل المستندات النهائية وتفاصيل الاستلام عبر: {{track_link}}
شكراً لثقتكم.', 1, 1792958248393, 1792958248393);
INSERT INTO "NotificationTemplate" ("id", "officeId", "event", "channel", "subject", "body", "isActive", "createdAt", "updatedAt") VALUES ('cmvo91qkp001hrix37lagxqs1', 'cmvo8wh6w000frix3hjatqzed', 'ASSIGNED', 'INAPP', 'تكليف بطلب جديد', 'تم إسناد الطلب {{request_number}} إليكم.', 1, 1792958248394, 1792958248394);
INSERT INTO "NotificationTemplate" ("id", "officeId", "event", "channel", "subject", "body", "isActive", "createdAt", "updatedAt") VALUES ('cmvo91qkq001jrix3vo9tokpt', 'cmvo8wh6w000frix3hjatqzed', 'DELAYED', 'INAPP', 'تأخر عن المدة المتوقعة', 'الطلب {{request_number}} تجاوز التاريخ المتوقع للإنجاز {{expected_date}}.', 1, 1792958248395, 1792958248395);
INSERT INTO "NotificationTemplate" ("id", "officeId", "event", "channel", "subject", "body", "isActive", "createdAt", "updatedAt") VALUES ('cmvo91qkr001lrix36okg3we8', 'cmvo8wh6w000frix3hjatqzed', 'PAYMENT_DUE', 'INAPP', 'استحقاق دفعة', 'الطلب {{request_number}}: المتبقي المستحق {{remaining}}.', 1, 1792958248395, 1792958248395);
INSERT INTO "NotificationTemplate" ("id", "officeId", "event", "channel", "subject", "body", "isActive", "createdAt", "updatedAt") VALUES ('cmwsacgto003tr4847a9ldy0c', 'cmwsacgl10001r484t96m2u94', 'NEW_REQUEST', 'INAPP', 'طلب جديد وارد', 'ورد طلب جديد {{request_number}} من العميل {{client_name}} لخدمة {{service_name}}.', 1, 1795379075628, 1795379075628);
INSERT INTO "NotificationTemplate" ("id", "officeId", "event", "channel", "subject", "body", "isActive", "createdAt", "updatedAt") VALUES ('cmwsacgtp003vr484clhz1c6w', 'cmwsacgl10001r484t96m2u94', 'NEW_REQUEST', 'EMAIL', 'طلب جديد {{request_number}}', 'عميلنا الكريم {{client_name}}،
تم استلام طلبكم رقم {{request_number}} لخدمة {{service_name}} وسيبدأ فريقنا بمراجعته فوراً.
رابط التتبع: {{track_link}}', 1, 1795379075630, 1795379075630);
INSERT INTO "NotificationTemplate" ("id", "officeId", "event", "channel", "subject", "body", "isActive", "createdAt", "updatedAt") VALUES ('cmwsacgtq003xr4842w80319i', 'cmwsacgl10001r484t96m2u94', 'NEW_REQUEST', 'WHATSAPP', NULL, 'عميلنا الكريم {{client_name}}، تم استلام طلبكم {{request_number}} ({{service_name}}). تابعوه عبر: {{track_link}}', 1, 1795379075631, 1795379075631);
INSERT INTO "NotificationTemplate" ("id", "officeId", "event", "channel", "subject", "body", "isActive", "createdAt", "updatedAt") VALUES ('cmwsacgtr003zr484thtoay6w', 'cmwsacgl10001r484t96m2u94', 'MISSING_DOCS', 'INAPP', 'استكمال مستندات ناقصة', 'طلبكم {{request_number}} بحاجة إلى استكمال المستندات التالية: {{missing_docs}}. الموعد النهائي: {{deadline}}', 1, 1795379075632, 1795379075632);
INSERT INTO "NotificationTemplate" ("id", "officeId", "event", "channel", "subject", "body", "isActive", "createdAt", "updatedAt") VALUES ('cmwsacgts0041r48416kbhg5k', 'cmwsacgl10001r484t96m2u94', 'MISSING_DOCS', 'WHATSAPP', NULL, 'عميلنا الكريم {{client_name}}، لاستكمال طلبكم {{request_number}} يلزم رفع: {{missing_docs}} قبل {{deadline}}. ارفعوها من: {{track_link}}', 1, 1795379075633, 1795379075633);
INSERT INTO "NotificationTemplate" ("id", "officeId", "event", "channel", "subject", "body", "isActive", "createdAt", "updatedAt") VALUES ('cmwsacgtt0043r484ma5ljfwx', 'cmwsacgl10001r484t96m2u94', 'ACCEPTED', 'INAPP', 'تم قبول طلبكم', 'تم قبول طلبكم {{request_number}}. المدة المتوقعة للإنجاز: {{estimated_days}} يوم عمل، والتاريخ المتوقع: {{expected_date}}.', 1, 1795379075633, 1795379075633);
INSERT INTO "NotificationTemplate" ("id", "officeId", "event", "channel", "subject", "body", "isActive", "createdAt", "updatedAt") VALUES ('cmwsacgtt0045r484zyg9xder', 'cmwsacgl10001r484t96m2u94', 'ACCEPTED', 'WHATSAPP', NULL, 'عميلنا الكريم {{client_name}}، تم قبول طلبكم {{request_number}} ({{service_name}}). المدة المتوقعة {{estimated_days}} يوم عمل — التسليم المتوقع: {{expected_date}}', 1, 1795379075634, 1795379075634);
INSERT INTO "NotificationTemplate" ("id", "officeId", "event", "channel", "subject", "body", "isActive", "createdAt", "updatedAt") VALUES ('cmwsacgtv0047r4843m0izpdw', 'cmwsacgl10001r484t96m2u94', 'REJECTED', 'INAPP', 'تم رفض الطلب', 'نعتذر، تم رفض طلبكم {{request_number}} للسبب التالي: {{reason}}', 1, 1795379075636, 1795379075636);
INSERT INTO "NotificationTemplate" ("id", "officeId", "event", "channel", "subject", "body", "isActive", "createdAt", "updatedAt") VALUES ('cmwsacgtx0049r484426g634p', 'cmwsacgl10001r484t96m2u94', 'STAGE_CHANGE', 'INAPP', 'تحديث حالة الطلب', 'طلبكم {{request_number}} انتقل إلى مرحلة: {{stage_name}}.', 1, 1795379075638, 1795379075638);
INSERT INTO "NotificationTemplate" ("id", "officeId", "event", "channel", "subject", "body", "isActive", "createdAt", "updatedAt") VALUES ('cmwsacgtz004br484gx0egbaj', 'cmwsacgl10001r484t96m2u94', 'STAGE_CHANGE', 'WHATSAPP', NULL, 'تحديث طلبكم {{request_number}}: {{stage_name}} — {{track_link}}', 1, 1795379075640, 1795379075640);
INSERT INTO "NotificationTemplate" ("id", "officeId", "event", "channel", "subject", "body", "isActive", "createdAt", "updatedAt") VALUES ('cmwsacgu0004dr484s3gd7app', 'cmwsacgl10001r484t96m2u94', 'COMPLETED', 'INAPP', 'اكتملت معاملتكم 🎉', 'اكتمل تنفيذ طلبكم {{request_number}} ({{service_name}}). المستندات النهائية متاحة عبر رابط التتبع: {{track_link}}', 1, 1795379075640, 1795379075640);
INSERT INTO "NotificationTemplate" ("id", "officeId", "event", "channel", "subject", "body", "isActive", "createdAt", "updatedAt") VALUES ('cmwsacgu1004fr484723p27av', 'cmwsacgl10001r484t96m2u94', 'COMPLETED', 'WHATSAPP', NULL, 'عميلنا الكريم {{client_name}}، اكتملت معاملتكم {{request_number}} ✅ المستندات النهائية وتفاصيل الاستلام: {{track_link}}', 1, 1795379075641, 1795379075641);
INSERT INTO "NotificationTemplate" ("id", "officeId", "event", "channel", "subject", "body", "isActive", "createdAt", "updatedAt") VALUES ('cmwsacgu1004hr484nl5e8cgs', 'cmwsacgl10001r484t96m2u94', 'COMPLETED', 'EMAIL', 'اكتمال المعاملة {{request_number}}', 'عميلنا الكريم {{client_name}}،
يسرنا إبلاغكم باكتمال معاملتكم {{request_number}} لخدمة {{service_name}}.
يمكنكم تحميل المستندات النهائية وتفاصيل الاستلام عبر: {{track_link}}
شكراً لثقتكم.', 1, 1795379075642, 1795379075642);
INSERT INTO "NotificationTemplate" ("id", "officeId", "event", "channel", "subject", "body", "isActive", "createdAt", "updatedAt") VALUES ('cmwsacgu2004jr484hc0yxmgm', 'cmwsacgl10001r484t96m2u94', 'ASSIGNED', 'INAPP', 'تكليف بطلب جديد', 'تم إسناد الطلب {{request_number}} إليكم.', 1, 1795379075643, 1795379075643);
INSERT INTO "NotificationTemplate" ("id", "officeId", "event", "channel", "subject", "body", "isActive", "createdAt", "updatedAt") VALUES ('cmwsacgu3004lr484qcsu7a28', 'cmwsacgl10001r484t96m2u94', 'DELAYED', 'INAPP', 'تأخر عن المدة المتوقعة', 'الطلب {{request_number}} تجاوز التاريخ المتوقع للإنجاز {{expected_date}}.', 1, 1795379075644, 1795379075644);
INSERT INTO "NotificationTemplate" ("id", "officeId", "event", "channel", "subject", "body", "isActive", "createdAt", "updatedAt") VALUES ('cmwsacgu4004nr4841vnzke4p', 'cmwsacgl10001r484t96m2u94', 'PAYMENT_DUE', 'INAPP', 'استحقاق دفعة', 'الطلب {{request_number}}: المتبقي المستحق {{remaining}}.', 1, 1795379075644, 1795379075644);
INSERT INTO "Office" ("id", "name", "slug", "logoPath", "activityType", "phone", "whatsapp", "email", "address", "city", "managerName", "brandColor", "workingHours", "about", "holidays", "status", "reqCounter", "storageUsedMb", "createdAt", "updatedAt") VALUES ('cmvo8wh6w000frix3hjatqzed', 'بن خليل للسفريات و السياحة و  الخدمات اللوجستية', 'benkalal-com', NULL, 'TRAVEL', '772210310', NULL, 'supportaldalal@gmail.com', NULL, 'عدن', 'بن خليل', '#0F766E', NULL, NULL, NULL, 'ACTIVE', 0, 0, 1792958002952, 1795376787986);
INSERT INTO "Office" ("id", "name", "slug", "logoPath", "activityType", "phone", "whatsapp", "email", "address", "city", "managerName", "brandColor", "workingHours", "about", "holidays", "status", "reqCounter", "storageUsedMb", "createdAt", "updatedAt") VALUES ('cmwsacgl10001r484t96m2u94', 'مكتب البحر الأحمر للتخليص الجمركي', 'red-sea', NULL, 'CLEARANCE', '+967 77 123 4567', '+967 77 123 4567', 'info@redsea-clearance.ye', 'عدن - كريتر - الشارع العام', 'عدن', 'أحمد عبدالله', '#0F766E', 'السبت - الخميس: 8 صباحاً - 4 عصراً', 'مكتب مخلص جمركي معتمد بخبرة تفوق 15 عاماً في تخليص البضائع عبر ميناء عدن والمنافذ البرية. نقدم خدمات التدقيق المستندي، التصنيف الجمركي، ومتابعة الإفراج النهائي باحترافية وسرعة.', NULL, 'ACTIVE', 6, 0, 1795379075317, 1795547402167);
INSERT INTO "Payment" ("id", "officeId", "customerId", "requestId", "amount", "currency", "exchangeRate", "amountBase", "method", "reference", "note", "attachmentPath", "receivedByName", "createdAt") VALUES ('cmwsacgwn005sr484rg1wedg7', 'cmwsacgl10001r484t96m2u94', 'cmwsacgw3004pr484qht2i9ej', 'cmwsacgwh005ir48476c55117', 27000, 'YER', 1, 27000, 'CASH', 'CASH-0021', NULL, NULL, 'فاطمة المحاسب', 1795206275719);
INSERT INTO "Plan" ("id", "name", "description", "maxUsers", "maxStorageMb", "maxMonthlyReqs", "whatsappEnabled", "priceMonthly", "priceYearly", "isDefault", "isActive", "createdAt") VALUES ('cmvmtjxz20001qdb7u9rj0nyb', 'الأساسية', 'للمكاتب الصغيرة والناشئة', 3, 1024, 50, 0, 35, 350, 1, 1, 1792871757758);
INSERT INTO "Plan" ("id", "name", "description", "maxUsers", "maxStorageMb", "maxMonthlyReqs", "whatsappEnabled", "priceMonthly", "priceYearly", "isDefault", "isActive", "createdAt") VALUES ('cmvmtjxz40002qdb78vjgmhr3', 'الاحترافية', 'للمكاتب النشطة في التخليص', 8, 5120, 300, 1, 75, 750, 0, 1, 1792871757760);
INSERT INTO "Plan" ("id", "name", "description", "maxUsers", "maxStorageMb", "maxMonthlyReqs", "whatsappEnabled", "priceMonthly", "priceYearly", "isDefault", "isActive", "createdAt") VALUES ('cmvmtjxz50003qdb7u0m885xj', 'الأعمال', 'للمكاتب الكبيرة متعددة الفروع', 100, 20480, 2000, 1, 100000, 1500, 0, 1, 1792871757761);
INSERT INTO "PlatformSetting" ("id", "key", "value", "updatedAt") VALUES ('cmvmtjycz008gqdb7uj90x35k', 'platform_name', 'منصة مراسي', 1792871758259);
INSERT INTO "PlatformSetting" ("id", "key", "value", "updatedAt") VALUES ('cmvmtjyd0008hqdb7zspno3n7', 'platform_tagline', 'منصة إدارة مكاتب السفر والتخليص الجمركي', 1792871758260);
INSERT INTO "PlatformSetting" ("id", "key", "value", "updatedAt") VALUES ('cmvmtjyd0008iqdb74ul7e0xc', 'email_provider', 'محاكاة (سجل الإرسال) — جاهز للربط بمزود SMTP', 1792871758261);
INSERT INTO "PlatformSetting" ("id", "key", "value", "updatedAt") VALUES ('cmvmtjyd1008jqdb7r6iovj3d', 'whatsapp_provider', 'محاكاة (سجل الإرسال) — جاهز للربط بـ WhatsApp Business API', 1792871758262);
INSERT INTO "PlatformSetting" ("id", "key", "value", "updatedAt") VALUES ('cmvmtjyd2008kqdb7nbh4vztv', 'backup_daily', 'مفعّل', 1792871758262);
INSERT INTO "RegulatoryStep" ("id", "shipmentId", "type", "title", "scheduledAt", "result", "notes", "attachmentPath", "status", "createdAt", "updatedAt") VALUES ('cmwsacgwe0057r484bn5u3rws', 'cmwsacgwe0053r4843lpjw4ld', 'DECLARATION', 'فتح البيان الجمركي رقم ADN-2026-45231', 1794947075719, 'PASS', 'تم الفتح بنجاح', NULL, 'DONE', 1795379075727, 1795379075727);
INSERT INTO "RegulatoryStep" ("id", "shipmentId", "type", "title", "scheduledAt", "result", "notes", "attachmentPath", "status", "createdAt", "updatedAt") VALUES ('cmwsacgwe0058r48415wf91z7', 'cmwsacgwe0053r4843lpjw4ld', 'INSPECTION', 'لجنة الكشف والمعاينة — ميناء عدن', 1795119875719, 'PASS', 'لا توجد ملاحظات، البضاعة مطابقة', NULL, 'DONE', 1795379075727, 1795379075727);
INSERT INTO "RegulatoryStep" ("id", "shipmentId", "type", "title", "scheduledAt", "result", "notes", "attachmentPath", "status", "createdAt", "updatedAt") VALUES ('cmwsacgwe0059r484je6jtsa3', 'cmwsacgwe0053r4843lpjw4ld', 'STANDARDS', 'فحص هيئة المواصفات — الأرز والسكر', 1795465475719, NULL, 'بانتظار نتيجة المختبر', NULL, 'PENDING', 1795379075727, 1795379075727);
INSERT INTO "Request" ("id", "officeId", "requestNumber", "customerId", "serviceId", "status", "currentStageId", "trackingCode", "formData", "estimatedDays", "acceptedAt", "expectedCompletion", "completedAt", "deliveredAt", "rejectedReason", "missingDeadline", "completionNotified", "currency", "rating", "assignedToId", "createdByStaffId", "createdAt", "updatedAt") VALUES ('cmwsacgw9004vr484pan4l92w', 'cmwsacgl10001r484t96m2u94', 'RED-2026-0001', 'cmwsacgw3004pr484qht2i9ej', 'cmwsacgt4000hr4847iymdoz1', 'IN_PROGRESS', 'cmwsacgt4000sr4848o8e9cm3', '2e225e7028c1a12f666e0e30f9b035e3', '{"bl_number":"MSCU-2026-118342","container_no":"MSCU1234567","goods_desc":"مواد غذائية متنوعة: أرز بسمتي، سكر، زيت طعام","supplier":"Golden Rice Trading Co.","origin":"الهند","arrival_date":"2026-11-15"}', 7, 1794860675719, 1795638275719, NULL, NULL, NULL, NULL, NULL, 'YER', NULL, 'cmwsacgr1000br4846se155bs', NULL, 1794687875719, 1795379075722);
INSERT INTO "Request" ("id", "officeId", "requestNumber", "customerId", "serviceId", "status", "currentStageId", "trackingCode", "formData", "estimatedDays", "acceptedAt", "expectedCompletion", "completedAt", "deliveredAt", "rejectedReason", "missingDeadline", "completionNotified", "currency", "rating", "assignedToId", "createdByStaffId", "createdAt", "updatedAt") VALUES ('cmwsacgwh005ir48476c55117', 'cmwsacgl10001r484t96m2u94', 'RED-2026-0002', 'cmwsacgw3004pr484qht2i9ej', 'cmwsacgtj0035r484hadjj0ht', 'DELIVERED', 'cmwsacgtk003dr484clg5wuhs', '7a29c417ea062d0f70de7ff8a74d3188', '{"tax_number":"3001234567","owner_name":"شركة النور للتجارة"}', 3, 1794860675719, 1795292675719, 1795292675719, 1795379075719, NULL, NULL, 1795292675719, 'YER', 5, NULL, NULL, 1794687875719, 1795379075729);
INSERT INTO "Request" ("id", "officeId", "requestNumber", "customerId", "serviceId", "status", "currentStageId", "trackingCode", "formData", "estimatedDays", "acceptedAt", "expectedCompletion", "completedAt", "deliveredAt", "rejectedReason", "missingDeadline", "completionNotified", "currency", "rating", "assignedToId", "createdByStaffId", "createdAt", "updatedAt") VALUES ('cmwsacgwq005wr484rysiai4w', 'cmwsacgl10001r484t96m2u94', 'RED-2026-0003', 'cmwsacgw4004rr48428e5c8oy', 'cmwsacgta001rr484fk5q2hdr', 'AWAITING_CLIENT', 'cmwsacgta0020r4843j7tonis', 'c3087cb0995bdcf70c03daca928b5379', '{"bl_number":"AWB-116-88213455","goods_desc":"قطع غيار سيارات متنوعة","weight":"1200"}', 6, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'YER', NULL, NULL, NULL, 1794687875719, 1795379075738);
INSERT INTO "Request" ("id", "officeId", "requestNumber", "customerId", "serviceId", "status", "currentStageId", "trackingCode", "formData", "estimatedDays", "acceptedAt", "expectedCompletion", "completedAt", "deliveredAt", "rejectedReason", "missingDeadline", "completionNotified", "currency", "rating", "assignedToId", "createdByStaffId", "createdAt", "updatedAt") VALUES ('cmwsacgww0064r484e7ldso57', 'cmwsacgl10001r484t96m2u94', 'RED-2026-0004', 'cmwsacgw5004tr484p78tnuth', 'cmwsacgtc002br484i9l42qym', 'SUBMITTED', NULL, '08cc08d6652d2c596e1dca0049b1e169', '{"goods_desc":"أجهزة تكييف سبليت 1.5 طن","hs_code":"841581"}', 5, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'YER', NULL, NULL, NULL, 1794687875719, 1795379075745);
INSERT INTO "Request" ("id", "officeId", "requestNumber", "customerId", "serviceId", "status", "currentStageId", "trackingCode", "formData", "estimatedDays", "acceptedAt", "expectedCompletion", "completedAt", "deliveredAt", "rejectedReason", "missingDeadline", "completionNotified", "currency", "rating", "assignedToId", "createdByStaffId", "createdAt", "updatedAt") VALUES ('cmwsacgx1006cr484ex6abt0s', 'cmwsacgl10001r484t96m2u94', 'RED-2026-0005', 'cmwsacgw5004tr484p78tnuth', 'cmwsacgt4000hr4847iymdoz1', 'ACCEPTED', 'cmwsacgt4000pr484tgyjiktm', 'ba0d83ec8ae58cf15f2280ac99ba2217', '{"bl_number":"CMAU-2026-77120","container_no":"CMAU7712330","goods_desc":"مواد بناء: أسمنت وألواح","supplier":"Building Materials Co.","origin":"الإمارات"}', 7, 1794860675719, 1795638275719, NULL, NULL, NULL, NULL, NULL, 'YER', NULL, NULL, 'cmwsacgp20009r48430oz7inx', 1794687875719, 1795379075750);
INSERT INTO "RequestDocument" ("id", "requestId", "officeId", "requiredDocId", "name", "fileName", "filePath", "fileSize", "mimeType", "version", "status", "reviewNote", "uploadedByType", "uploadedByName", "createdAt", "updatedAt") VALUES ('cmwsacgx5006mr4847w6jxmkm', 'cmwsacgw9004vr484pan4l92w', 'cmwsacgl10001r484t96m2u94', NULL, 'الفاتورة التجارية', NULL, NULL, NULL, NULL, 1, 'APPROVED', NULL, 'CUSTOMER', 'بوابة العميل', 1795379075754, 1795379075754);
INSERT INTO "RequestDocument" ("id", "requestId", "officeId", "requiredDocId", "name", "fileName", "filePath", "fileSize", "mimeType", "version", "status", "reviewNote", "uploadedByType", "uploadedByName", "createdAt", "updatedAt") VALUES ('cmwsacgx6006or484kfw7xscq', 'cmwsacgw9004vr484pan4l92w', 'cmwsacgl10001r484t96m2u94', NULL, 'بوليصة الشحن', NULL, NULL, NULL, NULL, 1, 'APPROVED', NULL, 'CUSTOMER', 'بوابة العميل', 1795379075755, 1795379075755);
INSERT INTO "RequestDocument" ("id", "requestId", "officeId", "requiredDocId", "name", "fileName", "filePath", "fileSize", "mimeType", "version", "status", "reviewNote", "uploadedByType", "uploadedByName", "createdAt", "updatedAt") VALUES ('cmwsacgx7006qr484hnk92re4', 'cmwsacgw9004vr484pan4l92w', 'cmwsacgl10001r484t96m2u94', NULL, 'قائمة التعبئة', NULL, NULL, NULL, NULL, 1, 'APPROVED', NULL, 'CUSTOMER', 'بوابة العميل', 1795379075755, 1795379075755);
INSERT INTO "RequestDocument" ("id", "requestId", "officeId", "requiredDocId", "name", "fileName", "filePath", "fileSize", "mimeType", "version", "status", "reviewNote", "uploadedByType", "uploadedByName", "createdAt", "updatedAt") VALUES ('cmwsacgx8006sr484v1sadiy3', 'cmwsacgw9004vr484pan4l92w', 'cmwsacgl10001r484t96m2u94', NULL, 'شهادة المنشأ', NULL, NULL, NULL, NULL, 1, 'APPROVED', NULL, 'CUSTOMER', 'بوابة العميل', 1795379075756, 1795379075756);
INSERT INTO "RequestDocument" ("id", "requestId", "officeId", "requiredDocId", "name", "fileName", "filePath", "fileSize", "mimeType", "version", "status", "reviewNote", "uploadedByType", "uploadedByName", "createdAt", "updatedAt") VALUES ('cmwsacgx9006ur484e5x8q9tt', 'cmwsacgw9004vr484pan4l92w', 'cmwsacgl10001r484t96m2u94', NULL, 'إذن التسليم', NULL, NULL, NULL, NULL, 1, 'UPLOADED', NULL, 'CUSTOMER', 'بوابة العميل', 1795379075757, 1795379075757);
INSERT INTO "RequestDocument" ("id", "requestId", "officeId", "requiredDocId", "name", "fileName", "filePath", "fileSize", "mimeType", "version", "status", "reviewNote", "uploadedByType", "uploadedByName", "createdAt", "updatedAt") VALUES ('cmwsacgx9006wr484gkc9yx40', 'cmwsacgw9004vr484pan4l92w', 'cmwsacgl10001r484t96m2u94', NULL, 'السجل التجاري للمستورد', NULL, NULL, NULL, NULL, 1, 'APPROVED', NULL, 'CUSTOMER', 'بوابة العميل', 1795379075758, 1795379075758);
INSERT INTO "RequestDocument" ("id", "requestId", "officeId", "requiredDocId", "name", "fileName", "filePath", "fileSize", "mimeType", "version", "status", "reviewNote", "uploadedByType", "uploadedByName", "createdAt", "updatedAt") VALUES ('cmwsacgxa006yr4845u4nlw5y', 'cmwsacgw9004vr484pan4l92w', 'cmwsacgl10001r484t96m2u94', NULL, 'البطاقة الضريبية للمستورد', NULL, NULL, NULL, NULL, 1, 'APPROVED', NULL, 'CUSTOMER', 'بوابة العميل', 1795379075758, 1795379075758);
INSERT INTO "RequestDocument" ("id", "requestId", "officeId", "requiredDocId", "name", "fileName", "filePath", "fileSize", "mimeType", "version", "status", "reviewNote", "uploadedByType", "uploadedByName", "createdAt", "updatedAt") VALUES ('cmwsacgxb0070r484zj403v67', 'cmwsacgwh005ir48476c55117', 'cmwsacgl10001r484t96m2u94', NULL, 'صورة البطاقة الضريبية الحالية', NULL, NULL, NULL, NULL, 1, 'APPROVED', NULL, 'CUSTOMER', 'بوابة العميل', 1795379075759, 1795379075759);
INSERT INTO "RequestDocument" ("id", "requestId", "officeId", "requiredDocId", "name", "fileName", "filePath", "fileSize", "mimeType", "version", "status", "reviewNote", "uploadedByType", "uploadedByName", "createdAt", "updatedAt") VALUES ('cmwsacgxb0072r484l92eiz1u', 'cmwsacgwh005ir48476c55117', 'cmwsacgl10001r484t96m2u94', NULL, 'السجل التجاري ساري المفعول', NULL, NULL, NULL, NULL, 1, 'APPROVED', NULL, 'CUSTOMER', 'بوابة العميل', 1795379075760, 1795379075760);
INSERT INTO "RequestStatusHistory" ("id", "requestId", "fromStatus", "toStatus", "stageId", "stageName", "note", "isVisible", "attachmentPath", "actorType", "actorName", "createdAt") VALUES ('cmwsacgwa004xr484w50t78r2', 'cmwsacgw9004vr484pan4l92w', NULL, 'SUBMITTED', NULL, NULL, 'تم إرسال الطلب من قبل العميل', 1, NULL, 'CUSTOMER', 'بوابة العميل', 1794687875719);
INSERT INTO "RequestStatusHistory" ("id", "requestId", "fromStatus", "toStatus", "stageId", "stageName", "note", "isVisible", "attachmentPath", "actorType", "actorName", "createdAt") VALUES ('cmwsacgwb004zr484mjn71h2h', 'cmwsacgw9004vr484pan4l92w', 'SUBMITTED', 'UNDER_REVIEW', NULL, NULL, NULL, 1, NULL, 'STAFF', 'سارة حسن', 1794687875719);
INSERT INTO "RequestStatusHistory" ("id", "requestId", "fromStatus", "toStatus", "stageId", "stageName", "note", "isVisible", "attachmentPath", "actorType", "actorName", "createdAt") VALUES ('cmwsacgwc0051r484l49fkrmq', 'cmwsacgw9004vr484pan4l92w', 'UNDER_REVIEW', 'IN_PROGRESS', NULL, NULL, NULL, 1, NULL, 'STAFF', 'سارة حسن', 1794687875719);
INSERT INTO "RequestStatusHistory" ("id", "requestId", "fromStatus", "toStatus", "stageId", "stageName", "note", "isVisible", "attachmentPath", "actorType", "actorName", "createdAt") VALUES ('cmwsacgwi005kr48435gr0z9w', 'cmwsacgwh005ir48476c55117', NULL, 'SUBMITTED', NULL, NULL, 'تم إرسال الطلب من قبل العميل', 1, NULL, 'CUSTOMER', 'بوابة العميل', 1794687875719);
INSERT INTO "RequestStatusHistory" ("id", "requestId", "fromStatus", "toStatus", "stageId", "stageName", "note", "isVisible", "attachmentPath", "actorType", "actorName", "createdAt") VALUES ('cmwsacgwj005mr4849l9yfodc', 'cmwsacgwh005ir48476c55117', 'SUBMITTED', 'UNDER_REVIEW', NULL, NULL, NULL, 1, NULL, 'STAFF', 'سارة حسن', 1794687875719);
INSERT INTO "RequestStatusHistory" ("id", "requestId", "fromStatus", "toStatus", "stageId", "stageName", "note", "isVisible", "attachmentPath", "actorType", "actorName", "createdAt") VALUES ('cmwsacgwj005or4846zthbtvm', 'cmwsacgwh005ir48476c55117', 'UNDER_REVIEW', 'DELIVERED', NULL, NULL, NULL, 1, NULL, 'STAFF', 'سارة حسن', 1794687875719);
INSERT INTO "RequestStatusHistory" ("id", "requestId", "fromStatus", "toStatus", "stageId", "stageName", "note", "isVisible", "attachmentPath", "actorType", "actorName", "createdAt") VALUES ('cmwsacgwr005yr484ebh8a0fy', 'cmwsacgwq005wr484rysiai4w', NULL, 'SUBMITTED', NULL, NULL, 'تم إرسال الطلب من قبل العميل', 1, NULL, 'CUSTOMER', 'بوابة العميل', 1794687875719);
INSERT INTO "RequestStatusHistory" ("id", "requestId", "fromStatus", "toStatus", "stageId", "stageName", "note", "isVisible", "attachmentPath", "actorType", "actorName", "createdAt") VALUES ('cmwsacgwr0060r4848gzc1vdc', 'cmwsacgwq005wr484rysiai4w', 'SUBMITTED', 'UNDER_REVIEW', NULL, NULL, NULL, 1, NULL, 'STAFF', 'سارة حسن', 1794687875719);
INSERT INTO "RequestStatusHistory" ("id", "requestId", "fromStatus", "toStatus", "stageId", "stageName", "note", "isVisible", "attachmentPath", "actorType", "actorName", "createdAt") VALUES ('cmwsacgwu0062r48428ng17yx', 'cmwsacgwq005wr484rysiai4w', 'UNDER_REVIEW', 'AWAITING_CLIENT', NULL, NULL, NULL, 1, NULL, 'STAFF', 'سارة حسن', 1794687875719);
INSERT INTO "RequestStatusHistory" ("id", "requestId", "fromStatus", "toStatus", "stageId", "stageName", "note", "isVisible", "attachmentPath", "actorType", "actorName", "createdAt") VALUES ('cmwsacgwx0066r484gxpcwcg6', 'cmwsacgww0064r484e7ldso57', NULL, 'SUBMITTED', NULL, NULL, 'تم إرسال الطلب من قبل العميل', 1, NULL, 'CUSTOMER', 'بوابة العميل', 1794687875719);
INSERT INTO "RequestStatusHistory" ("id", "requestId", "fromStatus", "toStatus", "stageId", "stageName", "note", "isVisible", "attachmentPath", "actorType", "actorName", "createdAt") VALUES ('cmwsacgwy0068r484la9g43nd', 'cmwsacgww0064r484e7ldso57', 'SUBMITTED', 'UNDER_REVIEW', NULL, NULL, NULL, 1, NULL, 'STAFF', 'سارة حسن', 1794687875719);
INSERT INTO "RequestStatusHistory" ("id", "requestId", "fromStatus", "toStatus", "stageId", "stageName", "note", "isVisible", "attachmentPath", "actorType", "actorName", "createdAt") VALUES ('cmwsacgx0006ar4848dtf4411', 'cmwsacgww0064r484e7ldso57', 'UNDER_REVIEW', 'SUBMITTED', NULL, NULL, 'تم إرسال الطلب من قبل العميل', 1, NULL, 'CUSTOMER', 'بوابة العميل', 1794687875719);
INSERT INTO "RequestStatusHistory" ("id", "requestId", "fromStatus", "toStatus", "stageId", "stageName", "note", "isVisible", "attachmentPath", "actorType", "actorName", "createdAt") VALUES ('cmwsacgx2006er484qqj8ol9l', 'cmwsacgx1006cr484ex6abt0s', NULL, 'SUBMITTED', NULL, NULL, 'تم إرسال الطلب من قبل العميل', 1, NULL, 'CUSTOMER', 'بوابة العميل', 1794687875719);
INSERT INTO "RequestStatusHistory" ("id", "requestId", "fromStatus", "toStatus", "stageId", "stageName", "note", "isVisible", "attachmentPath", "actorType", "actorName", "createdAt") VALUES ('cmwsacgx3006gr484eksko9c4', 'cmwsacgx1006cr484ex6abt0s', 'SUBMITTED', 'UNDER_REVIEW', NULL, NULL, NULL, 1, NULL, 'STAFF', 'سارة حسن', 1794687875719);
INSERT INTO "RequestStatusHistory" ("id", "requestId", "fromStatus", "toStatus", "stageId", "stageName", "note", "isVisible", "attachmentPath", "actorType", "actorName", "createdAt") VALUES ('cmwsacgx3006ir484b2a4r8an', 'cmwsacgx1006cr484ex6abt0s', 'UNDER_REVIEW', 'ACCEPTED', NULL, NULL, NULL, 1, NULL, 'STAFF', 'سارة حسن', 1794687875719);
INSERT INTO "Service" ("id", "officeId", "categoryId", "name", "description", "icon", "price", "priceLabel", "currency", "estimatedDays", "isClearance", "isActive", "sortOrder", "createdAt", "updatedAt") VALUES ('cmvo9oihs0021rix31f9yw3vm', 'cmvo8wh6w000frix3hjatqzed', 'cmvo9oihq001zrix3qzvtzfne', 'تذاكر طيران دولية', 'حجز وإصدار تذاكر الطيران لأفضل المسارات والأسعار، مع إمكانية التغيير والاسترجاع وفق أنظمة شركات الطيران.', 'plane', NULL, 'حسب الوجهة والموسم', 'YER', 2, 0, 1, 0, 1792959311008, 1792959311008);
INSERT INTO "Service" ("id", "officeId", "categoryId", "name", "description", "icon", "price", "priceLabel", "currency", "estimatedDays", "isClearance", "isActive", "sortOrder", "createdAt", "updatedAt") VALUES ('cmvo9os2h002jrix3t9321igt', 'cmvo8wh6w000frix3hjatqzed', 'cmvo9os2f002hrix3qr3xooc8', 'حزمة العمرة', 'باقة عمرة متكاملة: التأشيرة وتذاكر الطيران والإقامة والتنقل بين المشاعر مع إشراف متفرغ طوال الرحلة.', 'umrah', NULL, 'حسب الباقة والموسم', 'YER', 14, 0, 1, 0, 1792959323418, 1792959323418);
INSERT INTO "Service" ("id", "officeId", "categoryId", "name", "description", "icon", "price", "priceLabel", "currency", "estimatedDays", "isClearance", "isActive", "sortOrder", "createdAt", "updatedAt") VALUES ('cmvo9oyg50031rix3mnwcejc5', 'cmvo8wh6w000frix3hjatqzed', 'cmvo9oihq001zrix3qzvtzfne', 'حجز فنادق', 'حجز غرف الفنادق والشقق الفندقية حول العالم بأسعار تفضيلية مع قسيمة إقامة مؤكدة.', 'hotel', NULL, 'حسب المدينة والفندق', 'YER', 1, 0, 1, 0, 1792959331685, 1792959331685);
INSERT INTO "Service" ("id", "officeId", "categoryId", "name", "description", "icon", "price", "priceLabel", "currency", "estimatedDays", "isClearance", "isActive", "sortOrder", "createdAt", "updatedAt") VALUES ('cmvo9pajn003jrix32lkga7ai', 'cmvo8wh6w000frix3hjatqzed', 'cmvo9pajl003hrix3zrh5a96k', 'تأشيرة سياحية', 'تجهيز ملف طلب التأشيرة السياحية كاملاً والتقديم لدى السفارات والقنصليات ومتابعة النتيجة حتى استلام الجواز.', 'visa', NULL, 'حسب الدولة ونوع التأشيرة', 'YER', 15, 0, 1, 0, 1792959347364, 1792959347364);
INSERT INTO "Service" ("id", "officeId", "categoryId", "name", "description", "icon", "price", "priceLabel", "currency", "estimatedDays", "isClearance", "isActive", "sortOrder", "createdAt", "updatedAt") VALUES ('cmvoan6g5004qrix3j8vxtkke', 'cmvo8wh6w000frix3hjatqzed', 'cmvo9oihq001zrix3qzvtzfne', 'نقل بري وتوصيل المطار', 'تنظيم النقل البري بين المدن ومركبات توصيل من وإلى المطار مع سائق خاص', NULL, 35000, NULL, 'YER', 3, 0, 1, 4, 1792960928358, 1792960928358);
INSERT INTO "Service" ("id", "officeId", "categoryId", "name", "description", "icon", "price", "priceLabel", "currency", "estimatedDays", "isClearance", "isActive", "sortOrder", "createdAt", "updatedAt") VALUES ('cmvobalrx005rrix33kwm7opd', 'cmvo8wh6w000frix3hjatqzed', NULL, 'تجديد ب', NULL, NULL, NULL, 'حسب الطلب', 'YER', 7, 1, 1, 5, 1792962021309, 1792962021309);
INSERT INTO "Service" ("id", "officeId", "categoryId", "name", "description", "icon", "price", "priceLabel", "currency", "estimatedDays", "isClearance", "isActive", "sortOrder", "createdAt", "updatedAt") VALUES ('cmwsacgt4000hr4847iymdoz1', 'cmwsacgl10001r484t96m2u94', 'cmwsacgt2000fr484oryurpj6', 'تخليص حاوية 20 قدم', 'خدمة التخليص الجمركي الكاملة لحاوية 20 قدماً من ميناء عدن أو المنافذ، تشمل التدقيق المستندي والتصنيف والبيان الجمركي والمعاينة والإفراج.', 'container', NULL, 'حسب الطلب', 'YER', 7, 1, 1, 0, 1795379075609, 1795379075609);
INSERT INTO "Service" ("id", "officeId", "categoryId", "name", "description", "icon", "price", "priceLabel", "currency", "estimatedDays", "isClearance", "isActive", "sortOrder", "createdAt", "updatedAt") VALUES ('cmwsacgt70014r484rycq6gs6', 'cmwsacgl10001r484t96m2u94', 'cmwsacgt2000fr484oryurpj6', 'تخليص حاوية 40 قدم', 'خدمة التخليص الجمركي الكاملة لحاوية 40 قدماً من ميناء عدن أو المنافذ البرية.', 'container', NULL, 'حسب الطلب', 'YER', 8, 1, 1, 0, 1795379075611, 1795379075611);
INSERT INTO "Service" ("id", "officeId", "categoryId", "name", "description", "icon", "price", "priceLabel", "currency", "estimatedDays", "isClearance", "isActive", "sortOrder", "createdAt", "updatedAt") VALUES ('cmwsacgta001rr484fk5q2hdr', 'cmwsacgl10001r484t96m2u94', 'cmwsacgt2000fr484oryurpj6', 'تخليص بضائع عامة (LCL)', 'تخليص البضائع المجمعة والشحنات الجزئية من ميناء عدن أو المطارات.', 'package', NULL, 'حسب الطلب', 'YER', 6, 1, 1, 0, 1795379075614, 1795379075614);
INSERT INTO "Service" ("id", "officeId", "categoryId", "name", "description", "icon", "price", "priceLabel", "currency", "estimatedDays", "isClearance", "isActive", "sortOrder", "createdAt", "updatedAt") VALUES ('cmwsacgtc002br484i9l42qym', 'cmwsacgl10001r484t96m2u94', 'cmwsacgt2000fr484oryurpj6', 'فحص مطابقة المواصفات والمقاييس', 'إجراءات الفحص ومطابقة المواصفات لدى هيئة المواصفات والمقاييس ومعالجة القيود الفنية.', 'shield-check', NULL, 'حسب الطلب', 'YER', 5, 1, 1, 0, 1795379075617, 1795379075617);
INSERT INTO "Service" ("id", "officeId", "categoryId", "name", "description", "icon", "price", "priceLabel", "currency", "estimatedDays", "isClearance", "isActive", "sortOrder", "createdAt", "updatedAt") VALUES ('cmwsacgtf002nr4849bn4twrs', 'cmwsacgl10001r484t96m2u94', 'cmwsacgt2000fr484oryurpj6', 'ترانزيت (عبور)', 'إجراءات الترانزيت والعبور للبضائع العابرة عبر المنافذ اليمنية.', 'route', NULL, 'حسب الطلب', 'YER', 4, 1, 1, 0, 1795379075619, 1795379075619);
INSERT INTO "Service" ("id", "officeId", "categoryId", "name", "description", "icon", "price", "priceLabel", "currency", "estimatedDays", "isClearance", "isActive", "sortOrder", "createdAt", "updatedAt") VALUES ('cmwsacgtj0035r484hadjj0ht', 'cmwsacgl10001r484t96m2u94', 'cmwsacgti0033r484fw85sg7m', 'تجديد البطاقة الضريبية', 'تجديد البطاقة الضريبية لدى مصلحة الضرائب – فرع عدن، مع متابعة كافة المراحل حتى الاستلام.', 'receipt', 15000, NULL, 'YER', 3, 0, 1, 0, 1795379075624, 1795379075624);
INSERT INTO "Service" ("id", "officeId", "categoryId", "name", "description", "icon", "price", "priceLabel", "currency", "estimatedDays", "isClearance", "isActive", "sortOrder", "createdAt", "updatedAt") VALUES ('cmwsacgtl003hr484r4nzdp2d', 'cmwsacgl10001r484t96m2u94', 'cmwsacgti0033r484fw85sg7m', 'استخراج / تجديد السجل التجاري', 'إجراءات استخراج أو تجديد السجل التجاري لدى وزارة الصناعة والتجارة.', 'file-badge', 20000, NULL, 'YER', 5, 0, 1, 0, 1795379075626, 1795379075626);
INSERT INTO "ServiceCategory" ("id", "officeId", "name", "icon", "sortOrder", "isActive", "createdAt") VALUES ('cmvo9oihq001zrix3qzvtzfne', 'cmvo8wh6w000frix3hjatqzed', 'السفر والطيران', NULL, 0, 1, 1792959311006);
INSERT INTO "ServiceCategory" ("id", "officeId", "name", "icon", "sortOrder", "isActive", "createdAt") VALUES ('cmvo9os2f002hrix3qr3xooc8', 'cmvo8wh6w000frix3hjatqzed', 'الحج والعمرة', NULL, 1, 1, 1792959323416);
INSERT INTO "ServiceCategory" ("id", "officeId", "name", "icon", "sortOrder", "isActive", "createdAt") VALUES ('cmvo9pajl003hrix3zrh5a96k', 'cmvo8wh6w000frix3hjatqzed', 'التأشيرات', NULL, 2, 1, 1792959347362);
INSERT INTO "ServiceCategory" ("id", "officeId", "name", "icon", "sortOrder", "isActive", "createdAt") VALUES ('cmwsacgt2000fr484oryurpj6', 'cmwsacgl10001r484t96m2u94', 'التخليص الجمركي', NULL, 0, 1, 1795379075607);
INSERT INTO "ServiceCategory" ("id", "officeId", "name", "icon", "sortOrder", "isActive", "createdAt") VALUES ('cmwsacgti0033r484fw85sg7m', 'cmwsacgl10001r484t96m2u94', 'وثائق تجارية وضريبية', NULL, 1, 1, 1795379075623);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmvo9oihs0022rix3t5u4f3us', 'cmvo9oihs0021rix31f9yw3vm', 'جواز سفر ساري المفعول (6 أشهر)', 'صورة صفحة البيانات', 1, 'PDF,JPG,PNG', 10, 0, 1792959311008);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmvo9os2h002krix3vc3erxke', 'cmvo9os2h002jrix3t9321igt', 'جواز سفر ساري المفعول (6 أشهر)', 'صورة صفحة البيانات', 1, 'PDF,JPG,PNG', 10, 0, 1792959323418);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmvo9os2h002lrix3re4mkne8', 'cmvo9os2h002jrix3t9321igt', 'صورة شخصية بخلفية بيضاء', 'مقاس 4×6 حديثة', 1, 'PDF,JPG,PNG', 10, 1, 1792959323418);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmvo9os2h002mrix3ug17uqt3', 'cmvo9os2h002jrix3t9321igt', 'شهادة التطعيم (حمى الوادي المتصدع)', NULL, 1, 'PDF,JPG,PNG', 10, 2, 1792959323418);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmvo9os2h002nrix3xvy9nwo2', 'cmvo9os2h002jrix3t9321igt', 'تعريف عائلي للنساء المصطحبات (إن وجد)', NULL, 0, 'PDF,JPG,PNG', 10, 3, 1792959323418);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmvo9oyg50032rix3h9q7f6rt', 'cmvo9oyg50031rix3mnwcejc5', 'جواز سفر ساري المفعول (6 أشهر)', 'صورة صفحة البيانات', 1, 'PDF,JPG,PNG', 10, 0, 1792959331685);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmvo9pajn003krix3up9q4ha6', 'cmvo9pajn003jrix32lkga7ai', 'جواز سفر ساري المفعول (6 أشهر)', 'صورة صفحة البيانات', 1, 'PDF,JPG,PNG', 10, 0, 1792959347364);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmvo9pajn003lrix349imzv7p', 'cmvo9pajn003jrix32lkga7ai', 'صورة شخصية بخلفية بيضاء', 'مقاس 4×6 حديثة', 1, 'PDF,JPG,PNG', 10, 1, 1792959347364);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmvo9pajn003mrix38s102qcv', 'cmvo9pajn003jrix32lkga7ai', 'كشف حساب بنكي (آخر 6 أشهر)', NULL, 1, 'PDF,JPG,PNG', 10, 2, 1792959347364);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmvo9pajo003nrix3c7mkr37y', 'cmvo9pajn003jrix32lkga7ai', 'تعريف بالعمل أو بالراتب', NULL, 1, 'PDF,JPG,PNG', 10, 3, 1792959347364);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmvo9pajo003orix3nvw8lsrk', 'cmvo9pajn003jrix32lkga7ai', 'حجز فندق وتذاكر ذهاب وعودة', NULL, 0, 'PDF,JPG,PNG', 10, 4, 1792959347364);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmwsacgt4000ir484pfvi780n', 'cmwsacgt4000hr4847iymdoz1', 'الفاتورة التجارية', 'Invoice موقّعة من المورد', 1, 'PDF,JPG,PNG', 10, 0, 1795379075609);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmwsacgt4000jr4843ylbdfyy', 'cmwsacgt4000hr4847iymdoz1', 'بوليصة الشحن', 'Bill of Lading / Airway Bill', 0, 'PDF,JPG,PNG', 10, 1, 1795379075609);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmwsacgt4000kr4843j20221x', 'cmwsacgt4000hr4847iymdoz1', 'قائمة التعبئة', 'Packing List', 0, 'PDF,JPG,PNG', 10, 2, 1795379075609);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmwsacgt4000lr484cft8yuu0', 'cmwsacgt4000hr4847iymdoz1', 'شهادة المنشأ', NULL, 0, 'PDF,JPG,PNG', 10, 3, 1795379075609);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmwsacgt4000mr484vtkoe8er', 'cmwsacgt4000hr4847iymdoz1', 'إذن التسليم', 'Delivery Order من وكيل الشحن', 0, 'PDF,JPG,PNG', 10, 4, 1795379075609);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmwsacgt4000nr484omcwu3eg', 'cmwsacgt4000hr4847iymdoz1', 'السجل التجاري للمستورد', NULL, 1, 'PDF,JPG,PNG', 10, 5, 1795379075609);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmwsacgt4000or484qeenwi2n', 'cmwsacgt4000hr4847iymdoz1', 'البطاقة الضريبية للمستورد', NULL, 0, 'PDF,JPG,PNG', 10, 6, 1795379075609);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmwsacgt70015r4847pgsvhw8', 'cmwsacgt70014r484rycq6gs6', 'الفاتورة التجارية', 'Invoice موقّعة من المورد', 1, 'PDF,JPG,PNG', 10, 0, 1795379075611);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmwsacgt70016r484zqgpg1qo', 'cmwsacgt70014r484rycq6gs6', 'بوليصة الشحن', 'Bill of Lading / Airway Bill', 0, 'PDF,JPG,PNG', 10, 1, 1795379075611);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmwsacgt70017r4846yb5qduw', 'cmwsacgt70014r484rycq6gs6', 'قائمة التعبئة', 'Packing List', 0, 'PDF,JPG,PNG', 10, 2, 1795379075611);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmwsacgt70018r484bq8j63rs', 'cmwsacgt70014r484rycq6gs6', 'شهادة المنشأ', NULL, 0, 'PDF,JPG,PNG', 10, 3, 1795379075611);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmwsacgt70019r484atfnnpfy', 'cmwsacgt70014r484rycq6gs6', 'إذن التسليم', 'Delivery Order من وكيل الشحن', 0, 'PDF,JPG,PNG', 10, 4, 1795379075611);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmwsacgt7001ar484z0ibyxqq', 'cmwsacgt70014r484rycq6gs6', 'السجل التجاري للمستورد', NULL, 1, 'PDF,JPG,PNG', 10, 5, 1795379075611);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmwsacgt7001br484az4qcfr1', 'cmwsacgt70014r484rycq6gs6', 'البطاقة الضريبية للمستورد', NULL, 0, 'PDF,JPG,PNG', 10, 6, 1795379075611);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmwsacgta001sr484tv6hxs39', 'cmwsacgta001rr484fk5q2hdr', 'الفاتورة التجارية', 'Invoice موقّعة من المورد', 1, 'PDF,JPG,PNG', 10, 0, 1795379075614);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmwsacgta001tr4844te784c8', 'cmwsacgta001rr484fk5q2hdr', 'بوليصة الشحن', 'Bill of Lading / Airway Bill', 0, 'PDF,JPG,PNG', 10, 1, 1795379075614);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmwsacgta001ur48436l6x8gd', 'cmwsacgta001rr484fk5q2hdr', 'قائمة التعبئة', 'Packing List', 0, 'PDF,JPG,PNG', 10, 2, 1795379075614);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmwsacgta001vr4845rucqzlw', 'cmwsacgta001rr484fk5q2hdr', 'شهادة المنشأ', NULL, 0, 'PDF,JPG,PNG', 10, 3, 1795379075614);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmwsacgta001wr484hq5phobq', 'cmwsacgta001rr484fk5q2hdr', 'إذن التسليم', 'Delivery Order من وكيل الشحن', 0, 'PDF,JPG,PNG', 10, 4, 1795379075614);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmwsacgta001xr48491ieouj0', 'cmwsacgta001rr484fk5q2hdr', 'السجل التجاري للمستورد', NULL, 1, 'PDF,JPG,PNG', 10, 5, 1795379075614);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmwsacgta001yr4844nhgzvxg', 'cmwsacgta001rr484fk5q2hdr', 'البطاقة الضريبية للمستورد', NULL, 0, 'PDF,JPG,PNG', 10, 6, 1795379075614);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmwsacgtc002cr484c4drmdw7', 'cmwsacgtc002br484i9l42qym', 'الفاتورة التجارية', NULL, 1, 'PDF,JPG,PNG', 10, 0, 1795379075617);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmwsacgtc002dr484lpmsn7zn', 'cmwsacgtc002br484i9l42qym', 'شهادة المنشأ', NULL, 1, 'PDF,JPG,PNG', 10, 1, 1795379075617);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmwsacgtc002er484uiwk0vb1', 'cmwsacgtc002br484i9l42qym', 'شهادة المطابقة إن وجدت', NULL, 0, 'PDF,JPG,PNG', 10, 2, 1795379075617);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmwsacgtf002or4842wiopld4', 'cmwsacgtf002nr4849bn4twrs', 'الفاتورة التجارية', 'Invoice موقّعة من المورد', 1, 'PDF,JPG,PNG', 10, 0, 1795379075619);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmwsacgtf002pr484yjj0bddd', 'cmwsacgtf002nr4849bn4twrs', 'بوليصة الشحن', 'Bill of Lading / Airway Bill', 0, 'PDF,JPG,PNG', 10, 1, 1795379075619);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmwsacgtf002qr484x1hb2o4i', 'cmwsacgtf002nr4849bn4twrs', 'قائمة التعبئة', 'Packing List', 0, 'PDF,JPG,PNG', 10, 2, 1795379075619);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmwsacgtf002rr484ma3nkq56', 'cmwsacgtf002nr4849bn4twrs', 'شهادة المنشأ', NULL, 0, 'PDF,JPG,PNG', 10, 3, 1795379075619);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmwsacgtf002sr484udi1w82h', 'cmwsacgtf002nr4849bn4twrs', 'إذن التسليم', 'Delivery Order من وكيل الشحن', 0, 'PDF,JPG,PNG', 10, 4, 1795379075619);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmwsacgtf002tr484i2bu6zty', 'cmwsacgtf002nr4849bn4twrs', 'السجل التجاري للمستورد', NULL, 1, 'PDF,JPG,PNG', 10, 5, 1795379075619);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmwsacgtf002ur48472yvv78h', 'cmwsacgtf002nr4849bn4twrs', 'البطاقة الضريبية للمستورد', NULL, 0, 'PDF,JPG,PNG', 10, 6, 1795379075619);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmwsacgtj0036r4847hxgfpnw', 'cmwsacgtj0035r484hadjj0ht', 'صورة البطاقة الضريبية الحالية', NULL, 1, 'PDF,JPG,PNG', 10, 0, 1795379075624);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmwsacgtk0037r484qsysvtfp', 'cmwsacgtj0035r484hadjj0ht', 'السجل التجاري ساري المفعول', NULL, 1, 'PDF,JPG,PNG', 10, 1, 1795379075624);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmwsacgtk0038r484ks4dvpjy', 'cmwsacgtj0035r484hadjj0ht', 'إقرار الدخل السنوي', NULL, 0, 'PDF,JPG,PNG', 10, 2, 1795379075624);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmwsacgtl003ir4847e9qk144', 'cmwsacgtl003hr484r4nzdp2d', 'صورة هوية المالك', NULL, 1, 'PDF,JPG,PNG', 10, 0, 1795379075626);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmwsacgtl003jr484x92a9r80', 'cmwsacgtl003hr484r4nzdp2d', 'صورة السجل التجاري السابق (للتجديد)', NULL, 0, 'PDF,JPG,PNG', 10, 1, 1795379075626);
INSERT INTO "ServiceRequiredDocument" ("id", "serviceId", "name", "description", "isMandatory", "allowedFormats", "maxSizeMb", "sortOrder", "createdAt") VALUES ('cmwsacgtl003kr4840j6not6z', 'cmwsacgtl003hr484r4nzdp2d', 'عقد الإيجار أو ملكية المحل', NULL, 1, 'PDF,JPG,PNG', 10, 2, 1795379075626);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmvo9oihs0023rix3csa23b5l', 'cmvo9oihs0021rix31f9yw3vm', 'استلام الطلب', 0, 1, 0, 1792959311008);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmvo9oihs0024rix3u5pc7jb0', 'cmvo9oihs0021rix31f9yw3vm', 'تحديد أفضل رحلة', 1, 1, 0, 1792959311008);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmvo9oihs0025rix3lhavwa1w', 'cmvo9oihs0021rix31f9yw3vm', 'تأكيد الحجز', 2, 1, 0, 1792959311008);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmvo9oihs0026rix3rnxvbcby', 'cmvo9oihs0021rix31f9yw3vm', 'إصدار التذكرة', 3, 1, 0, 1792959311008);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmvo9oihs0027rix302qvpq4z', 'cmvo9oihs0021rix31f9yw3vm', 'التسليم', 4, 1, 1, 1792959311008);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmvo9os2i002orix3nv2n1yhm', 'cmvo9os2h002jrix3t9321igt', 'الحجز والتسجيل', 0, 1, 0, 1792959323418);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmvo9os2i002prix3kqxeof84', 'cmvo9os2h002jrix3t9321igt', 'استكمال المستندات', 1, 1, 0, 1792959323418);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmvo9os2i002qrix3mhz6kkqn', 'cmvo9os2h002jrix3t9321igt', 'إصدار التأشيرة', 2, 1, 0, 1792959323418);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmvo9os2i002rrix3w111z847', 'cmvo9os2h002jrix3t9321igt', 'تأكيد الطيران والإقامة', 3, 1, 0, 1792959323418);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmvo9os2i002srix3013fkeah', 'cmvo9os2h002jrix3t9321igt', 'جاهز للسفر', 4, 1, 1, 1792959323418);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmvo9oyg50033rix3ltrtuq9j', 'cmvo9oyg50031rix3mnwcejc5', 'استلام الطلب', 0, 1, 0, 1792959331685);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmvo9oyg50034rix3fjxvczjl', 'cmvo9oyg50031rix3mnwcejc5', 'اختيار الفندق', 1, 1, 0, 1792959331685);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmvo9oyg50035rix3fnpkpm42', 'cmvo9oyg50031rix3mnwcejc5', 'تأكيد الحجز', 2, 1, 0, 1792959331685);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmvo9oyg50036rix3wel2nybq', 'cmvo9oyg50031rix3mnwcejc5', 'إصدار قسيمة الإقامة', 3, 1, 0, 1792959331685);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmvo9oyg50037rix3wn2v2trs', 'cmvo9oyg50031rix3mnwcejc5', 'التسليم', 4, 1, 1, 1792959331685);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmvo9pajo003prix3jnwjzg2e', 'cmvo9pajn003jrix32lkga7ai', 'استلام الطلب', 0, 1, 0, 1792959347364);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmvo9pajo003qrix3y4kiwxkr', 'cmvo9pajn003jrix32lkga7ai', 'تجهيز ملف المتقدم', 1, 1, 0, 1792959347364);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmvo9pajo003rrix3seypy29s', 'cmvo9pajn003jrix32lkga7ai', 'تقديم الطلب للسفارة', 2, 1, 0, 1792959347364);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmvo9pajo003srix3it93m3zt', 'cmvo9pajn003jrix32lkga7ai', 'المتابعة مع السفارة', 3, 1, 0, 1792959347364);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmvo9pajo003trix3cezlfbk9', 'cmvo9pajn003jrix32lkga7ai', 'استلام الجواز بالتأشيرة', 4, 1, 1, 1792959347364);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmwsacgt4000pr484tgyjiktm', 'cmwsacgt4000hr4847iymdoz1', 'قيد التدقيق المستندي', 0, 1, 0, 1795379075609);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmwsacgt4000qr484u01g1r9p', 'cmwsacgt4000hr4847iymdoz1', 'تصنيف البضاعة (HS Code)', 1, 1, 0, 1795379075609);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmwsacgt4000rr484vn40g02k', 'cmwsacgt4000hr4847iymdoz1', 'فتح البيان الجمركي', 2, 1, 0, 1795379075609);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmwsacgt4000sr4848o8e9cm3', 'cmwsacgt4000hr4847iymdoz1', 'لجنة الكشف والمعاينة', 3, 1, 0, 1795379075609);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmwsacgt4000tr484rehlvr29', 'cmwsacgt4000hr4847iymdoz1', 'مطابقة المواصفات والقيود الفنية', 4, 1, 0, 1795379075609);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmwsacgt4000ur484c3t85gn4', 'cmwsacgt4000hr4847iymdoz1', 'احتساب وسداد الرسوم والضرائب', 5, 1, 0, 1795379075609);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmwsacgt4000vr4848vz5b13h', 'cmwsacgt4000hr4847iymdoz1', 'استخراج إذن الإفراج النهائي', 6, 1, 0, 1795379075609);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmwsacgt4000wr484r25ng879', 'cmwsacgt4000hr4847iymdoz1', 'جاهز للاستلام / مكتمل', 7, 1, 1, 1795379075609);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmwsacgt7001cr484k9f6itbx', 'cmwsacgt70014r484rycq6gs6', 'قيد التدقيق المستندي', 0, 1, 0, 1795379075611);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmwsacgt7001dr4843wflndqt', 'cmwsacgt70014r484rycq6gs6', 'تصنيف البضاعة (HS Code)', 1, 1, 0, 1795379075611);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmwsacgt7001er4840zkpfsdx', 'cmwsacgt70014r484rycq6gs6', 'فتح البيان الجمركي', 2, 1, 0, 1795379075611);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmwsacgt7001fr4849psvdcqg', 'cmwsacgt70014r484rycq6gs6', 'لجنة الكشف والمعاينة', 3, 1, 0, 1795379075611);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmwsacgt7001gr484oq4m0a3k', 'cmwsacgt70014r484rycq6gs6', 'مطابقة المواصفات والقيود الفنية', 4, 1, 0, 1795379075611);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmwsacgt7001hr4848cssbsj5', 'cmwsacgt70014r484rycq6gs6', 'احتساب وسداد الرسوم والضرائب', 5, 1, 0, 1795379075611);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmwsacgt7001ir48407qz8m8e', 'cmwsacgt70014r484rycq6gs6', 'استخراج إذن الإفراج النهائي', 6, 1, 0, 1795379075611);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmwsacgt7001jr484abvrqpxu', 'cmwsacgt70014r484rycq6gs6', 'جاهز للاستلام / مكتمل', 7, 1, 1, 1795379075611);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmwsacgta001zr484oj3zygfh', 'cmwsacgta001rr484fk5q2hdr', 'قيد التدقيق المستندي', 0, 1, 0, 1795379075614);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmwsacgta0020r4843j7tonis', 'cmwsacgta001rr484fk5q2hdr', 'تصنيف البضاعة (HS Code)', 1, 1, 0, 1795379075614);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmwsacgta0021r484iawhogct', 'cmwsacgta001rr484fk5q2hdr', 'فتح البيان الجمركي', 2, 1, 0, 1795379075614);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmwsacgta0022r484hjkhlxgd', 'cmwsacgta001rr484fk5q2hdr', 'لجنة الكشف والمعاينة', 3, 1, 0, 1795379075614);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmwsacgta0023r484stt6wqzt', 'cmwsacgta001rr484fk5q2hdr', 'مطابقة المواصفات والقيود الفنية', 4, 1, 0, 1795379075614);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmwsacgta0024r484fqev3u4v', 'cmwsacgta001rr484fk5q2hdr', 'احتساب وسداد الرسوم والضرائب', 5, 1, 0, 1795379075614);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmwsacgta0025r484ptq4rfv3', 'cmwsacgta001rr484fk5q2hdr', 'استخراج إذن الإفراج النهائي', 6, 1, 0, 1795379075614);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmwsacgta0026r484g7b6fwhw', 'cmwsacgta001rr484fk5q2hdr', 'جاهز للاستلام / مكتمل', 7, 1, 1, 1795379075614);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmwsacgtc002fr484gei4ljmu', 'cmwsacgtc002br484i9l42qym', 'استلام الطلب', 0, 1, 0, 1795379075617);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmwsacgtc002gr484jakrp406', 'cmwsacgtc002br484i9l42qym', 'مراجعة المستندات', 1, 1, 0, 1795379075617);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmwsacgtc002hr484tsru9835', 'cmwsacgtc002br484i9l42qym', 'تقديم الفحص', 2, 1, 0, 1795379075617);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmwsacgtc002ir484e2jepur6', 'cmwsacgtc002br484i9l42qym', 'نتيجة الفحص', 3, 1, 0, 1795379075617);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmwsacgtc002jr484zgs3n911', 'cmwsacgtc002br484i9l42qym', 'مكتمل', 4, 1, 1, 1795379075617);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmwsacgtf002vr484c7cpnu1b', 'cmwsacgtf002nr4849bn4twrs', 'استلام الطلب', 0, 1, 0, 1795379075619);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmwsacgtf002wr484xyt0vv0n', 'cmwsacgtf002nr4849bn4twrs', 'التدقيق المستندي', 1, 1, 0, 1795379075619);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmwsacgtf002xr48472jo10nv', 'cmwsacgtf002nr4849bn4twrs', 'إصدار بيان الترانزيت', 2, 1, 0, 1795379075619);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmwsacgtf002yr4848gqtg5q5', 'cmwsacgtf002nr4849bn4twrs', 'تأمين العبور', 3, 1, 0, 1795379075619);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmwsacgtf002zr48492wyo06y', 'cmwsacgtf002nr4849bn4twrs', 'مكتمل', 4, 1, 1, 1795379075619);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmwsacgtk0039r484qlmual6d', 'cmwsacgtj0035r484hadjj0ht', 'استلام الطلب', 0, 1, 0, 1795379075624);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmwsacgtk003ar484515utzf4', 'cmwsacgtj0035r484hadjj0ht', 'مراجعة المستندات', 1, 1, 0, 1795379075624);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmwsacgtk003br4845indxamd', 'cmwsacgtj0035r484hadjj0ht', 'تقديم الطلب لمصلحة الضرائب', 2, 1, 0, 1795379075624);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmwsacgtk003cr484i33t4fsr', 'cmwsacgtj0035r484hadjj0ht', 'سداد الرسوم', 3, 1, 0, 1795379075624);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmwsacgtk003dr484clg5wuhs', 'cmwsacgtj0035r484hadjj0ht', 'جاهز للاستلام', 4, 1, 1, 1795379075624);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmwsacgtl003lr484hvqyjdm1', 'cmwsacgtl003hr484r4nzdp2d', 'استلام الطلب', 0, 1, 0, 1795379075626);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmwsacgtl003mr48454fke0av', 'cmwsacgtl003hr484r4nzdp2d', 'تجهيز المستندات', 1, 1, 0, 1795379075626);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmwsacgtl003nr484br0b2hbk', 'cmwsacgtl003hr484r4nzdp2d', 'تقديم الطلب', 2, 1, 0, 1795379075626);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmwsacgtl003or484kpdxyrhs', 'cmwsacgtl003hr484r4nzdp2d', 'المتابعة', 3, 1, 0, 1795379075626);
INSERT INTO "ServiceStage" ("id", "serviceId", "name", "sortOrder", "isVisibleToClient", "notifyClient", "createdAt") VALUES ('cmwsacgtl003pr484a1jve3tv', 'cmwsacgtl003hr484r4nzdp2d', 'جاهز للاستلام', 4, 1, 1, 1795379075626);
INSERT INTO "Shipment" ("id", "requestId", "officeId", "billOfLadingNo", "containerNos", "containerType", "supplierName", "importerName", "originCountry", "arrivalPort", "carrier", "arrivalDate", "declarationNo", "goodsType", "weight", "packagesCount", "value", "currency", "releasePermitNo", "releasePermitAt", "releasePermitPath", "createdAt", "updatedAt") VALUES ('cmwsacgwe0053r4843lpjw4ld', 'cmwsacgw9004vr484pan4l92w', 'cmwsacgl10001r484t96m2u94', 'MSCU-2026-118342', 'MSCU1234567', '20FT', 'Golden Rice Trading Co.', 'شركة النور للتجارة والاستيراد', 'الهند', 'ميناء عدن', 'MSC', 1794774275719, 'ADN-2026-45231', 'مواد غذائية', 18500, 850, 42000, 'USD', NULL, NULL, NULL, 1795379075727, 1795379075727);
INSERT INTO "ShipmentItem" ("id", "shipmentId", "description", "hsCodeId", "hsCodeText", "originCountry", "quantity", "unit", "weight", "value", "currency", "dutyRate", "createdAt") VALUES ('cmwsacgwe0055r484qu5hw6w8', 'cmwsacgwe0053r4843lpjw4ld', 'أرز بسمتي هندي فاخر', 'cmvmtjxz80006qdb7o2wei1kv', '100630', 'الهند', 600, 'شوال', 12000, 24000, 'USD', 5, 1795379075727);
INSERT INTO "ShipmentItem" ("id", "shipmentId", "description", "hsCodeId", "hsCodeText", "originCountry", "quantity", "unit", "weight", "value", "currency", "dutyRate", "createdAt") VALUES ('cmwsacgwe0056r4840yr941mo', 'cmwsacgwe0053r4843lpjw4ld', 'سكر أبيض مكرر', 'cmvmtjxz90008qdb7ghvl8fb1', '170199', 'البرازيل', 250, 'شوال', 5000, 13000, 'USD', 20, 1795379075727);
INSERT INTO "User" ("id", "officeId", "email", "phone", "name", "passwordHash", "role", "permissions", "isActive", "invitedBy", "lastLoginAt", "createdAt", "updatedAt") VALUES ('cmvmtjxyz0000qdb737e0me50', NULL, 'hussin99q@gmail.com', NULL, 'مدير منصة مراسي', '$2b$10$gBReCY13Jqp/YpGfky9j8eV/4bNDt5iTHU.8Y0fM5zWQpfltEHxO.', 'SUPER_ADMIN', NULL, 1, NULL, '2026-10-27T20:12:11.831+00:00', 1792871757755, 1795035298682);
INSERT INTO "User" ("id", "officeId", "email", "phone", "name", "passwordHash", "role", "permissions", "isActive", "invitedBy", "lastLoginAt", "createdAt", "updatedAt") VALUES ('cmvo91qkb000prix3zxs93z2a', 'cmvo8wh6w000frix3hjatqzed', 'supportaldalal@gmail.com', NULL, 'بن خليل', '$2b$10$z7WCeWaO2M4KohX9LM00q.DhGoPhMMFIpb8zSFbJeA.a1D00SbjyO', 'OFFICE_ADMIN', NULL, 1, NULL, 1793215038582, 1792958248379, 1793215038583);
INSERT INTO "User" ("id", "officeId", "email", "phone", "name", "passwordHash", "role", "permissions", "isActive", "invitedBy", "lastLoginAt", "createdAt", "updatedAt") VALUES ('cmvqz086x002eptuyfxyra3al', 'cmvo8wh6w000frix3hjatqzed', 'huss@gmail.com', NULL, 'علي احمد', '$2b$10$CKMLbDMwxO7BocTVhLj9UOcC/8dIe.e/ERNT7FXeTfMpRlEDXdPVa', 'BROKER', NULL, 1, 'بن خليل', NULL, 1793122780281, 1793122780281);
INSERT INTO "User" ("id", "officeId", "email", "phone", "name", "passwordHash", "role", "permissions", "isActive", "invitedBy", "lastLoginAt", "createdAt", "updatedAt") VALUES ('cmwsacgky0000r48475ru1i3a', NULL, 'admin@marsaa.ye', NULL, 'مدير منصة مراسي', '$2b$10$tYX6NldYwmtIhwSKD/lNY.e5Z2GgFxO3T7993ulTRs1YtWgzKLypC', 'SUPER_ADMIN', NULL, 1, NULL, NULL, 1795379075315, 1795379075315);
INSERT INTO "User" ("id", "officeId", "email", "phone", "name", "passwordHash", "role", "permissions", "isActive", "invitedBy", "lastLoginAt", "createdAt", "updatedAt") VALUES ('cmwsacgn30007r48402k6nsbl', 'cmwsacgl10001r484t96m2u94', 'admin@redsea-clearance.ye', '+967 77 123 4567', 'أحمد عبدالله', '$2b$10$Lw3b0j6165NeMKASBWH5NufStcthOwda6yP3agqRv9CCpLHYN8PXC', 'OFFICE_ADMIN', NULL, 1, NULL, 1795379125133, 1795379075391, 1795379125134);
INSERT INTO "User" ("id", "officeId", "email", "phone", "name", "passwordHash", "role", "permissions", "isActive", "invitedBy", "lastLoginAt", "createdAt", "updatedAt") VALUES ('cmwsacgp20009r48430oz7inx', 'cmwsacgl10001r484t96m2u94', 'sara@redsea-clearance.ye', '+967 71 234 5678', 'سارة حسن', '$2b$10$8dl7I.kBchCRFwj6AlJeJuN85X7eN2GbewbO7efVxwct4x3g/kvDS', 'STAFF', NULL, 1, NULL, NULL, 1795379075462, 1795379075462);
INSERT INTO "User" ("id", "officeId", "email", "phone", "name", "passwordHash", "role", "permissions", "isActive", "invitedBy", "lastLoginAt", "createdAt", "updatedAt") VALUES ('cmwsacgr1000br4846se155bs', 'cmwsacgl10001r484t96m2u94', 'broker@redsea-clearance.ye', '+967 73 345 6789', 'علي المخلص', '$2b$10$EIh9dH65YoVcJFqz.Lck8OVjnPX9z8/O.u4U4dfvdSTFDSy0aY16W', 'BROKER', NULL, 1, NULL, NULL, 1795379075533, 1795379075533);
INSERT INTO "User" ("id", "officeId", "email", "phone", "name", "passwordHash", "role", "permissions", "isActive", "invitedBy", "lastLoginAt", "createdAt", "updatedAt") VALUES ('cmwsacgt1000dr484jujorl3o', 'cmwsacgl10001r484t96m2u94', 'accountant@redsea-clearance.ye', '+967 77 456 7890', 'فاطمة المحاسب', '$2b$10$ddt1hrLoVPBollyuvbfWPOrK6S9g2FFcYpKgS4vPT1s.1828OkonK', 'ACCOUNTANT', NULL, 1, NULL, NULL, 1795379075605, 1795379075605);

COMMIT;
