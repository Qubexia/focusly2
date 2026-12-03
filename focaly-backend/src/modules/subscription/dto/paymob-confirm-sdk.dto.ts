import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsIn, IsNotEmpty, IsOptional, IsString, MaxLength } from 'class-validator';

export class PaymobConfirmSdkDto {
  /** Ignored: what was bought comes from the recorded checkout. Kept for old apps. */
  @ApiPropertyOptional({ enum: ['monthly', 'yearly'], deprecated: true })
  @IsOptional()
  @IsIn(['monthly', 'yearly'])
  plan?: 'monthly' | 'yearly';

  @ApiProperty({ description: 'Paymob transaction id from native SDK callback' })
  @IsString()
  @IsNotEmpty()
  @MaxLength(64)
  transactionId!: string;
}
