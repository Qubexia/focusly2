import { ApiPropertyOptional } from '@nestjs/swagger';
import { IsIn, IsMongoId, IsOptional, IsString, Matches } from 'class-validator';

export class PaymobCheckoutDto {
  /** Coin package to buy. Required by every app version that knows about coins. */
  @ApiPropertyOptional({ example: '665f1c2e9b1e8a0012345678' })
  @IsOptional()
  @IsMongoId()
  packageId?: string;

  /**
   * Sent only by app versions from before coins. Premium plans are no longer
   * sold, so such a request is answered with APP_UPDATE_REQUIRED.
   */
  @ApiPropertyOptional({ enum: ['monthly', 'yearly'], deprecated: true })
  @IsOptional()
  @IsIn(['monthly', 'yearly'])
  plan?: 'monthly' | 'yearly';

  /** LAN/public URL the phone browser can reach (e.g. http://192.168.1.3:5000). */
  @ApiPropertyOptional({ example: 'http://192.168.1.3:5000' })
  @IsOptional()
  @IsString()
  @Matches(/^https?:\/\/.+/i)
  checkoutBaseUrl?: string;
}
