import { Module } from '@nestjs/common';

import { ReferenceTemplatesController } from './reference-templates.controller';
import { ReferenceTemplatesService } from './reference-templates.service';

@Module({
  controllers: [ReferenceTemplatesController],
  providers: [ReferenceTemplatesService],
})
export class ReferenceTemplatesModule {}
