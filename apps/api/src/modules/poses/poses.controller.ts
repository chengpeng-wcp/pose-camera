import { Controller, Get, Query } from '@nestjs/common';

import { PosesService } from './poses.service';

@Controller('poses')
export class PosesController {
  constructor(private readonly posesService: PosesService) {}

  @Get()
  findAll(@Query('categoryId') categoryId?: string) {
    return this.posesService.findAll(categoryId);
  }
}
