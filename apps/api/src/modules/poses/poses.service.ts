import { Injectable } from '@nestjs/common';

@Injectable()
export class PosesService {
  findAll(categoryId?: string) {
    return {
      categoryId: categoryId ?? null,
      items: [
        {
          id: 'pose-001',
          title: '雪山活力 pose',
          level: 'basic',
          coverUrl: '/assets/poses/pose-001.jpg',
          peopleCount: 1,
        },
        {
          id: 'pose-002',
          title: '咖啡馆侧坐 pose',
          level: 'advanced',
          coverUrl: '/assets/poses/pose-002.jpg',
          peopleCount: 1,
        },
      ],
    };
  }
}
