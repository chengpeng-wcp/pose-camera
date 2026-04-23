import { Injectable } from '@nestjs/common';

import { PrismaService } from 'src/prisma/prisma.service';

@Injectable()
export class FavoritesService {
  constructor(private readonly prisma: PrismaService) {}

  async findAll() {
    const favorites = await this.prisma.favorite.findMany({
      orderBy: { createdAt: 'desc' },
      include: {
        pose: {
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
          },
        },
      },
    });

    return favorites.map((favorite) => ({
      id: favorite.id,
      userId: favorite.userId,
      poseId: favorite.poseId,
      createdAt: favorite.createdAt,
      pose: favorite.pose
        ? {
            id: favorite.pose.id,
            title: favorite.pose.title,
            coverUrl: favorite.pose.coverUrl,
            sampleImageUrl: favorite.pose.sampleImageUrl,
            peopleCount: favorite.pose.peopleCount,
            difficulty: favorite.pose.difficulty,
            categories: favorite.pose.categories.map((relation) => relation.category),
          }
        : null,
    }));
  }
}
