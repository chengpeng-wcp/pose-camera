import {
  CategoryType,
  MembershipStatus,
  PoseStatus,
  PrismaClient,
  TemplateSourceType,
} from '@prisma/client';

const prisma = new PrismaClient();

const keypointsBase = [
  { name: 'nose', x: 0.5, y: 0.16, score: 0.98 },
  { name: 'leftShoulder', x: 0.4, y: 0.3, score: 0.96 },
  { name: 'rightShoulder', x: 0.6, y: 0.3, score: 0.96 },
  { name: 'leftHip', x: 0.44, y: 0.52, score: 0.94 },
  { name: 'rightHip', x: 0.56, y: 0.52, score: 0.94 },
  { name: 'leftKnee', x: 0.42, y: 0.72, score: 0.91 },
  { name: 'rightKnee', x: 0.58, y: 0.72, score: 0.91 },
  { name: 'leftAnkle', x: 0.4, y: 0.92, score: 0.89 },
  { name: 'rightAnkle', x: 0.6, y: 0.92, score: 0.89 },
];

async function main() {
  await prisma.$transaction([
    prisma.favorite.deleteMany(),
    prisma.poseKeypoint.deleteMany(),
    prisma.poseCategoryRelation.deleteMany(),
    prisma.referenceTemplate.deleteMany(),
    prisma.pose.deleteMany(),
    prisma.poseCategory.deleteMany(),
    prisma.user.deleteMany(),
  ]);

  const user = await prisma.user.create({
    data: {
      id: 'demo-user',
      phone: '13800000000',
      deviceId: 'ios-simulator-demo',
      nickname: 'Pose鸭体验用户',
      avatarUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&w=256&q=80',
      membershipStatus: MembershipStatus.active,
    },
  });

  const categories = await Promise.all([
    prisma.poseCategory.create({
      data: {
        id: 'scene-travel',
        name: '旅行 / 打卡',
        type: CategoryType.scene,
        sortOrder: 1,
      },
    }),
    prisma.poseCategory.create({
      data: {
        id: 'scene-cafe',
        name: '探店 / 咖啡馆',
        type: CategoryType.scene,
        sortOrder: 2,
      },
    }),
    prisma.poseCategory.create({
      data: {
        id: 'style-japanese',
        name: '日系',
        type: CategoryType.style,
        sortOrder: 3,
      },
    }),
    prisma.poseCategory.create({
      data: {
        id: 'style-natural',
        name: '自然感',
        type: CategoryType.style,
        sortOrder: 4,
      },
    }),
    prisma.poseCategory.create({
      data: {
        id: 'people-1',
        name: '单人',
        type: CategoryType.people_count,
        sortOrder: 5,
      },
    }),
    prisma.poseCategory.create({
      data: {
        id: 'people-2',
        name: '双人',
        type: CategoryType.people_count,
        sortOrder: 6,
      },
    }),
  ]);

  const categoryIds = new Set(categories.map((category) => category.id));

  const poses = [
    {
      id: 'pose-001',
      title: '雪山活力 Pose',
      description: '面向镜头轻微侧身，一手抬起制造旅行打卡的动势。',
      tips: '拍摄时让人物站在画面右侧，给背景留出层次。',
      coverUrl:
        'https://images.unsplash.com/photo-1516589178581-6cd7833ae3b2?auto=format&fit=crop&w=900&q=80',
      sampleImageUrl:
        'https://images.unsplash.com/photo-1516589178581-6cd7833ae3b2?auto=format&fit=crop&w=1200&q=80',
      peopleCount: 1,
      difficulty: 1,
      isFeatured: true,
      status: PoseStatus.published,
      categoryIds: ['scene-travel', 'style-natural', 'people-1'],
      keypointsJson: keypointsBase,
      outlineJson: {
        segments: [
          ['leftShoulder', 'rightShoulder'],
          ['leftShoulder', 'leftHip'],
          ['rightShoulder', 'rightHip'],
          ['leftHip', 'rightHip'],
        ],
      },
    },
    {
      id: 'pose-002',
      title: '咖啡馆侧坐 Pose',
      description: '坐姿偏向镜头外侧，手部自然放在桌面，适合探店氛围。',
      tips: '相机略微俯拍，桌面道具可以丰富前景。',
      coverUrl:
        'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?auto=format&fit=crop&w=900&q=80',
      sampleImageUrl:
        'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?auto=format&fit=crop&w=1200&q=80',
      peopleCount: 1,
      difficulty: 2,
      isFeatured: true,
      status: PoseStatus.published,
      categoryIds: ['scene-cafe', 'style-japanese', 'people-1'],
      keypointsJson: keypointsBase.map((point) =>
        point.name.includes('Shoulder') ? { ...point, y: point.y + 0.03 } : point,
      ),
      outlineJson: {
        segments: [
          ['nose', 'leftShoulder'],
          ['nose', 'rightShoulder'],
          ['leftHip', 'leftKnee'],
          ['rightHip', 'rightKnee'],
        ],
      },
    },
    {
      id: 'pose-003',
      title: '街头回眸 Pose',
      description: '身体向前行进，头部回看镜头，适合抓拍式街拍。',
      tips: '快门尽量快一些，人物与背景形成透视线会更出片。',
      coverUrl:
        'https://images.unsplash.com/photo-1483985988355-763728e1935b?auto=format&fit=crop&w=900&q=80',
      sampleImageUrl:
        'https://images.unsplash.com/photo-1483985988355-763728e1935b?auto=format&fit=crop&w=1200&q=80',
      peopleCount: 1,
      difficulty: 2,
      isFeatured: false,
      status: PoseStatus.published,
      categoryIds: ['scene-travel', 'style-natural', 'people-1'],
      keypointsJson: keypointsBase.map((point) =>
        point.name === 'nose' ? { ...point, x: 0.46 } : point,
      ),
      outlineJson: {
        segments: [
          ['leftShoulder', 'leftHip'],
          ['rightShoulder', 'rightHip'],
          ['leftKnee', 'leftAnkle'],
          ['rightKnee', 'rightAnkle'],
        ],
      },
    },
    {
      id: 'pose-004',
      title: '情侣并肩散步 Pose',
      description: '双人并肩向前，轻微回头，适合旅行和情侣日常记录。',
      tips: '两个人肩膀尽量保持同一水平线，画面更整齐。',
      coverUrl:
        'https://images.unsplash.com/photo-1516589091380-5d601e5c1f46?auto=format&fit=crop&w=900&q=80',
      sampleImageUrl:
        'https://images.unsplash.com/photo-1516589091380-5d601e5c1f46?auto=format&fit=crop&w=1200&q=80',
      peopleCount: 2,
      difficulty: 3,
      isFeatured: false,
      status: PoseStatus.published,
      categoryIds: ['scene-travel', 'style-natural', 'people-2'],
      keypointsJson: {
        primary: keypointsBase,
        secondary: keypointsBase.map((point) => ({ ...point, x: point.x + 0.18 })),
      },
      outlineJson: {
        groups: 2,
      },
    },
  ];

  for (const pose of poses) {
    for (const categoryId of pose.categoryIds) {
      if (!categoryIds.has(categoryId)) {
        throw new Error(`Unknown category id in seed data: ${categoryId}`);
      }
    }

    await prisma.pose.create({
      data: {
        id: pose.id,
        title: pose.title,
        description: pose.description,
        tips: pose.tips,
        coverUrl: pose.coverUrl,
        sampleImageUrl: pose.sampleImageUrl,
        peopleCount: pose.peopleCount,
        difficulty: pose.difficulty,
        isFeatured: pose.isFeatured,
        status: pose.status,
        categories: {
          create: pose.categoryIds.map((categoryId) => ({
            category: {
              connect: { id: categoryId },
            },
          })),
        },
        keypoints: {
          create: {
            version: 1,
            keypointsJson: pose.keypointsJson,
            outlineJson: pose.outlineJson,
          },
        },
      },
    });
  }

  await prisma.favorite.create({
    data: {
      id: 'favorite-001',
      userId: user.id,
      poseId: 'pose-001',
    },
  });

  await prisma.referenceTemplate.createMany({
    data: [
      {
        id: 'template-001',
        title: '海边举手参考图',
        imageUrl:
          'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=1200&q=80',
        outlineJson: {
          opacity: 0.65,
          anchor: 'center',
        },
        keypointsJson: keypointsBase,
        sourceType: TemplateSourceType.official,
        status: PoseStatus.published,
      },
      {
        id: 'template-002',
        title: '咖啡店窗边参考图',
        imageUrl:
          'https://images.unsplash.com/photo-1509042239860-f550ce710b93?auto=format&fit=crop&w=1200&q=80',
        outlineJson: {
          opacity: 0.58,
          anchor: 'bottom-center',
        },
        keypointsJson: keypointsBase.map((point) =>
          point.name === 'nose' ? { ...point, x: 0.48, y: 0.18 } : point,
        ),
        sourceType: TemplateSourceType.official,
        status: PoseStatus.published,
      },
      {
        id: 'template-003',
        title: '用户上传双人旅行参考图',
        imageUrl:
          'https://images.unsplash.com/photo-1522673607200-164d1b6ce486?auto=format&fit=crop&w=1200&q=80',
        outlineJson: {
          opacity: 0.7,
          anchor: 'center',
        },
        keypointsJson: {
          primary: keypointsBase,
          secondary: keypointsBase.map((point) => ({ ...point, x: point.x + 0.16 })),
        },
        sourceType: TemplateSourceType.user_upload,
        status: PoseStatus.published,
        creatorId: user.id,
      },
    ],
  });

  console.log(
    JSON.stringify(
      {
        users: 1,
        categories: categories.length,
        poses: poses.length,
        favorites: 1,
        referenceTemplates: 3,
      },
      null,
      2,
    ),
  );
}

main()
  .catch((error) => {
    console.error(error);
    process.exitCode = 1;
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
