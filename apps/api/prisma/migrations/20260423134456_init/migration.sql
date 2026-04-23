-- CreateEnum
CREATE TYPE "CategoryType" AS ENUM ('scene', 'people_count', 'style');

-- CreateEnum
CREATE TYPE "PoseStatus" AS ENUM ('draft', 'published', 'archived');

-- CreateEnum
CREATE TYPE "TemplateSourceType" AS ENUM ('official', 'user_upload');

-- CreateEnum
CREATE TYPE "MembershipStatus" AS ENUM ('inactive', 'active', 'expired');

-- CreateTable
CREATE TABLE "User" (
    "id" TEXT NOT NULL,
    "phone" TEXT,
    "openid" TEXT,
    "deviceId" TEXT,
    "nickname" TEXT NOT NULL,
    "avatarUrl" TEXT,
    "membershipStatus" "MembershipStatus" NOT NULL DEFAULT 'inactive',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "User_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "PoseCategory" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "type" "CategoryType" NOT NULL,
    "sortOrder" INTEGER NOT NULL DEFAULT 0,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "PoseCategory_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Pose" (
    "id" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "coverUrl" TEXT,
    "sampleImageUrl" TEXT,
    "description" TEXT,
    "tips" TEXT,
    "peopleCount" INTEGER NOT NULL DEFAULT 1,
    "difficulty" INTEGER NOT NULL DEFAULT 1,
    "isFeatured" BOOLEAN NOT NULL DEFAULT false,
    "status" "PoseStatus" NOT NULL DEFAULT 'draft',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Pose_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "PoseCategoryRelation" (
    "id" TEXT NOT NULL,
    "poseId" TEXT NOT NULL,
    "categoryId" TEXT NOT NULL,

    CONSTRAINT "PoseCategoryRelation_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "PoseKeypoint" (
    "id" TEXT NOT NULL,
    "poseId" TEXT NOT NULL,
    "version" INTEGER NOT NULL DEFAULT 1,
    "keypointsJson" JSONB NOT NULL,
    "outlineJson" JSONB,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "PoseKeypoint_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Favorite" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "poseId" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Favorite_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ReferenceTemplate" (
    "id" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "imageUrl" TEXT NOT NULL,
    "outlineJson" JSONB,
    "keypointsJson" JSONB,
    "sourceType" "TemplateSourceType" NOT NULL DEFAULT 'official',
    "status" "PoseStatus" NOT NULL DEFAULT 'draft',
    "creatorId" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "ReferenceTemplate_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "User_phone_key" ON "User"("phone");

-- CreateIndex
CREATE UNIQUE INDEX "User_openid_key" ON "User"("openid");

-- CreateIndex
CREATE UNIQUE INDEX "User_deviceId_key" ON "User"("deviceId");

-- CreateIndex
CREATE UNIQUE INDEX "PoseCategoryRelation_poseId_categoryId_key" ON "PoseCategoryRelation"("poseId", "categoryId");

-- CreateIndex
CREATE UNIQUE INDEX "Favorite_userId_poseId_key" ON "Favorite"("userId", "poseId");

-- AddForeignKey
ALTER TABLE "PoseCategoryRelation" ADD CONSTRAINT "PoseCategoryRelation_poseId_fkey" FOREIGN KEY ("poseId") REFERENCES "Pose"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PoseCategoryRelation" ADD CONSTRAINT "PoseCategoryRelation_categoryId_fkey" FOREIGN KEY ("categoryId") REFERENCES "PoseCategory"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PoseKeypoint" ADD CONSTRAINT "PoseKeypoint_poseId_fkey" FOREIGN KEY ("poseId") REFERENCES "Pose"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Favorite" ADD CONSTRAINT "Favorite_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Favorite" ADD CONSTRAINT "Favorite_poseId_fkey" FOREIGN KEY ("poseId") REFERENCES "Pose"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ReferenceTemplate" ADD CONSTRAINT "ReferenceTemplate_creatorId_fkey" FOREIGN KEY ("creatorId") REFERENCES "User"("id") ON DELETE SET NULL ON UPDATE CASCADE;
