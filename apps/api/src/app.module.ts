import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';

import { HealthController } from './common/health.controller';
import { PrismaModule } from './prisma/prisma.module';
import { CategoriesModule } from './modules/categories/categories.module';
import { FavoritesModule } from './modules/favorites/favorites.module';
import { PosesModule } from './modules/poses/poses.module';
import { UploadsModule } from './modules/uploads/uploads.module';
import { UsersModule } from './modules/users/users.module';
import { ReferenceTemplatesModule } from './modules/reference-templates/reference-templates.module';

@Module({
  imports: [
    ConfigModule.forRoot({
      isGlobal: true,
      envFilePath: '.env',
    }),
    PrismaModule,
    UsersModule,
    CategoriesModule,
    PosesModule,
    FavoritesModule,
    UploadsModule,
    ReferenceTemplatesModule,
  ],
  controllers: [HealthController],
})
export class AppModule {}
