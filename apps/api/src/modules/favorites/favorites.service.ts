import { Injectable } from '@nestjs/common';

@Injectable()
export class FavoritesService {
  findAll() {
    return [
      {
        id: 'favorite-001',
        poseId: 'pose-001',
        userId: 'demo-user',
      },
    ];
  }
}
