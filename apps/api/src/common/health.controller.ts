import { Controller, Get } from '@nestjs/common';

@Controller()
export class HealthController {
  @Get('health')
  getHealth() {
    return {
      status: 'ok',
      service: 'pose-camera-api',
      timestamp: new Date().toISOString(),
    };
  }
}
