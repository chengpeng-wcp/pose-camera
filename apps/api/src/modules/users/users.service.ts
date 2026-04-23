import { Injectable, NotFoundException } from '@nestjs/common';

import { PrismaService } from 'src/prisma/prisma.service';

@Injectable()
export class UsersService {
  constructor(private readonly prisma: PrismaService) {}

  async getCurrentUser() {
    const user = await this.prisma.user.findFirst({
      orderBy: { createdAt: 'asc' },
      select: {
        id: true,
        nickname: true,
        avatarUrl: true,
        membershipStatus: true,
        phone: true,
        deviceId: true,
      },
    });

    if (!user) {
      throw new NotFoundException('No user found');
    }

    return {
      ...user,
      membershipActive: user.membershipStatus === 'active',
    };
  }
}
