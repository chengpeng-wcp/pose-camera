import { Injectable } from '@nestjs/common';

import { PrismaService } from 'src/prisma/prisma.service';

@Injectable()
export class ReferenceTemplatesService {
  constructor(private readonly prisma: PrismaService) {}

  async findAll() {
    const templates = await this.prisma.referenceTemplate.findMany({
      where: { status: 'published' },
      orderBy: { createdAt: 'asc' },
      select: {
        id: true,
        title: true,
        imageUrl: true,
        outlineJson: true,
        keypointsJson: true,
        sourceType: true,
        createdAt: true,
      },
    });

    return { items: templates };
  }
}
