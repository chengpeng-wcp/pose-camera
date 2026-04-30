import { Injectable } from '@nestjs/common';

import { PrismaService } from 'src/prisma/prisma.service';

@Injectable()
export class PosesService {
  constructor(private readonly prisma: PrismaService) {}

  async findAll(categoryId?: string) {
    const poses = await this.prisma.pose.findMany({
      where: {
        status: 'published',
        ...(categoryId
          ? {
              categories: {
                some: {
                  categoryId,
                },
              },
            }
          : {}),
      },
      orderBy: [{ isFeatured: 'desc' }, { createdAt: 'asc' }],
      include: {
        categories: {
          include: {
            category: {
              select: {
                id: true,
                name: true,
                type: true,
              },
            },
          },
        },
        keypoints: {
          orderBy: { version: 'desc' },
          take: 1,
          select: {
            version: true,
            keypointsJson: true,
            outlineJson: true,
          },
        },
      },
    });

    return {
      categoryId: categoryId ?? null,
      items: poses.map((pose) => ({
        id: pose.id,
        title: pose.title,
        description: pose.description,
        tips: pose.tips,
        level: this.mapDifficultyToLevel(pose.difficulty),
        difficulty: pose.difficulty,
        coverUrl: pose.coverUrl,
        sampleImageUrl: pose.sampleImageUrl,
        peopleCount: pose.peopleCount,
        isFeatured: pose.isFeatured,
        categories: pose.categories.map((relation) => relation.category),
        keypointVersion: pose.keypoints[0]?.version ?? null,
        keypoints: this.keypointsForClient(pose.keypoints[0]?.keypointsJson),
        outline: pose.keypoints[0]?.outlineJson ?? null,
      })),
    };
  }

  /** MVP：双人等结构在库内可能是 { primary, secondary }，客户端只消费关节数组。 */
  private keypointsForClient(raw: unknown): unknown[] | null {
    if (raw == null) {
      return null;
    }
    if (Array.isArray(raw)) {
      return raw;
    }
    if (typeof raw === 'object' && raw !== null && 'primary' in raw) {
      const primary = (raw as { primary?: unknown }).primary;
      return Array.isArray(primary) ? primary : null;
    }
    return null;
  }

  private mapDifficultyToLevel(difficulty: number) {
    if (difficulty <= 1) {
      return 'basic';
    }

    if (difficulty === 2) {
      return 'intermediate';
    }

    return 'advanced';
  }
}
