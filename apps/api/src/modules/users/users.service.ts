import { Injectable } from '@nestjs/common';

@Injectable()
export class UsersService {
  getCurrentUser() {
    return {
      id: 'demo-user',
      nickname: 'Pose鸭用户',
      membershipActive: false,
    };
  }
}
