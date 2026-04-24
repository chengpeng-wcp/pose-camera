import { Controller, Get } from '@nestjs/common';

import { ReferenceTemplatesService } from './reference-templates.service';

@Controller('reference-templates')
export class ReferenceTemplatesController {
  constructor(
    private readonly referenceTemplatesService: ReferenceTemplatesService,
  ) {}

  @Get()
  findAll() {
    return this.referenceTemplatesService.findAll();
  }
}
