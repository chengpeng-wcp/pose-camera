import { Injectable } from '@nestjs/common';

@Injectable()
export class CategoriesService {
  findAll() {
    return [
      { id: 'scene-travel', name: '旅行 / 打卡', type: 'scene' },
      { id: 'scene-cafe', name: '探店 / 咖啡馆', type: 'scene' },
      { id: 'style-japanese', name: '日系', type: 'style' },
    ];
  }
}
