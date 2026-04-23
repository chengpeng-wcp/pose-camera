import { Module } from '@nestjs/common';

import { PosesController } from './poses.controller';
import { PosesService } from './poses.service';

@Module({
  controllers: [PosesController],
  providers: [PosesService],
  exports: [PosesService],
})
export class PosesModule {}
