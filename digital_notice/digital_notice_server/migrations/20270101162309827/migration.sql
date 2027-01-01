BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "notice" (
    "id" bigserial PRIMARY KEY,
    "title" text NOT NULL,
    "description" text NOT NULL,
    "categoryId" bigint NOT NULL,
    "categoryName" text NOT NULL,
    "authorId" bigint NOT NULL,
    "authorName" text NOT NULL,
    "publishedAt" timestamp without time zone NOT NULL,
    "expiresAt" timestamp without time zone,
    "isPublished" boolean NOT NULL DEFAULT false,
    "isPinned" boolean NOT NULL DEFAULT false,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE INDEX "notice_category_idx" ON "notice" USING btree ("categoryId");
CREATE INDEX "notice_published_idx" ON "notice" USING btree ("isPublished", "isPinned", "publishedAt");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "notice_category" (
    "id" bigserial PRIMARY KEY,
    "name" text NOT NULL,
    "description" text,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE UNIQUE INDEX "notice_category_name_idx" ON "notice_category" USING btree ("name");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "user_profile" (
    "id" bigserial PRIMARY KEY,
    "name" text NOT NULL,
    "email" text NOT NULL,
    "passwordHash" text,
    "role" text NOT NULL DEFAULT 'user'::text,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE UNIQUE INDEX "user_profile_email_idx" ON "user_profile" USING btree ("email");


--
-- MIGRATION VERSION FOR digital_notice
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('digital_notice', '20270101162309827', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20270101162309827', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();


COMMIT;
