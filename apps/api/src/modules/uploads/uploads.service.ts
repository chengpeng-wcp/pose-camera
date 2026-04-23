import { Injectable } from '@nestjs/common';

@Injectable()
export class UploadsService {
  signUpload() {
    return {
      uploadUrl: 'https://example.com/upload',
      method: 'PUT',
    };
  }
}
