import { randomUUID } from 'crypto';

import {
  BadRequestException,
  Body,
  Controller,
  Get,
  HttpException,
  HttpStatus,
  NotFoundException,
  Param,
  Patch,
  Post,
  Query,
  UseGuards,
  UseInterceptors,
} from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { isValidObjectId } from 'mongoose';

import { CurrentUser, CurrentUserPayload } from '../../common/decorators/current-user.decorator';
import { Roles } from '../../common/decorators/roles.decorator';
import { RolesGuard } from '../../common/guards/roles.guard';
import { AdminAuditInterceptor } from '../../common/interceptors/admin-audit.interceptor';
import { CoinPackagesRepository } from '../coins/coin-packages.repository';
import { CoinsService } from '../coins/coins.service';
import {
  AdjustCoinsDto,
  CreateCoinPackageDto,
  ListCoinTransactionsQueryDto,
  UpdateCoinPackageDto,
} from '../coins/dto/coins.dto';
import { CoinPackageDocument } from '../coins/schemas/coin-package.schema';
import { UsersRepository } from '../users/users.repository';

function packageView(pkg: CoinPackageDocument) {
  return {
    id: pkg._id.toString(),
    nameAr: pkg.nameAr,
    nameEn: pkg.nameEn,
    coins: pkg.coins,
    priceCents: pkg.priceCents,
    badge: pkg.badge,
    sortOrder: pkg.sortOrder,
    isActive: pkg.isActive,
    createdAt: pkg.createdAt,
    updatedAt: pkg.updatedAt,
  };
}

@ApiTags('Admin / Coins')
@ApiBearerAuth('bearerAccess')
@Roles('admin')
@UseGuards(RolesGuard)
@UseInterceptors(AdminAuditInterceptor)
@Controller({ path: 'admin/coins', version: '1' })
export class AdminCoinsController {
  constructor(
    private readonly coins: CoinsService,
    private readonly packages: CoinPackagesRepository,
    private readonly usersRepo: UsersRepository,
  ) {}

  @Get('packages')
  async listPackages() {
    return (await this.packages.listAll()).map(packageView);
  }

  @Post('packages')
  async createPackage(@Body() dto: CreateCoinPackageDto) {
    const pkg = await this.packages.create({
      nameAr: dto.nameAr.trim(),
      nameEn: dto.nameEn.trim(),
      coins: dto.coins,
      priceCents: dto.priceCents,
      badge: dto.badge?.trim() || null,
      sortOrder: dto.sortOrder ?? 0,
      isActive: dto.isActive ?? true,
    });
    return packageView(pkg);
  }

  /**
   * Packages are never deleted — past purchases point at them. Set
   * `isActive: false` to take one off the store.
   */
  @Patch('packages/:id')
  async updatePackage(@Param('id') id: string, @Body() dto: UpdateCoinPackageDto) {
    const update: UpdateCoinPackageDto = { ...dto };
    if (update.nameAr !== undefined) update.nameAr = update.nameAr.trim();
    if (update.nameEn !== undefined) update.nameEn = update.nameEn.trim();
    if (update.badge !== undefined) update.badge = update.badge?.trim() || null;

    const pkg = await this.packages.update(id, update);
    if (!pkg) throw new NotFoundException({ message: 'Package not found.' });
    return packageView(pkg);
  }

  @Get('users/:userId')
  async userWallet(@Param('userId') userId: string, @Query() query: ListCoinTransactionsQueryDto) {
    await this.assertUserExists(userId);
    const [balance, transactions] = await Promise.all([
      this.coins.getBalance(userId),
      this.coins.listTransactions(userId, query.limit, query.cursor),
    ]);
    return { balance, ...transactions };
  }

  @Post('users/:userId/adjust')
  async adjust(
    @CurrentUser() admin: CurrentUserPayload,
    @Param('userId') userId: string,
    @Body() dto: AdjustCoinsDto,
  ) {
    await this.assertUserExists(userId);
    // Make sure the gift lands first, so it cannot later stack on an adjustment
    // that was meant to replace it.
    await this.coins.ensureWelcomeCoins(userId);
    try {
      const result = await this.coins.adminAdjust({
        userId,
        amount: dto.amount,
        reason: dto.reason.trim(),
        actorId: admin.id,
        idempotencyKey: `admin:${randomUUID()}`,
      });
      return { balance: result.balance };
    } catch (error) {
      if (
        error instanceof HttpException &&
        error.getStatus() === Number(HttpStatus.PAYMENT_REQUIRED)
      ) {
        const balance = await this.coins.getBalance(userId);
        throw new BadRequestException({
          message: `Cannot remove ${-dto.amount} coins: the user only has ${balance}.`,
          details: { balance },
        });
      }
      throw error;
    }
  }

  private async assertUserExists(userId: string): Promise<void> {
    if (!isValidObjectId(userId) || !(await this.usersRepo.findActiveById(userId))) {
      throw new NotFoundException({ message: 'User not found.' });
    }
  }
}
