import { createHash, randomInt, randomUUID } from 'crypto';

import {
  ConflictException,
  ForbiddenException,
  Inject,
  Injectable,
  NotFoundException,
  UnauthorizedException,
  forwardRef,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { InjectModel } from '@nestjs/mongoose';
import type { Request } from 'express';
import type Redis from 'ioredis';
import { Model } from 'mongoose';

import { CurrentUserPayload } from '../../common/decorators/current-user.decorator';
import { ERROR_CODES } from '../../common/dto/api-response';
import { MAILER, Mailer } from '../../infrastructure/mailer/mailer.module';
import { REDIS_CLIENT } from '../../infrastructure/redis/redis.tokens';
import { SubscriptionsService } from '../subscription/subscriptions.service';
import { UsersRepository } from '../users/users.repository';

import { AuthSessionsRepository } from './auth-sessions.repository';
import {
  ForgotPasswordDto,
  GoogleLoginDto,
  LoginDto,
  RefreshDto,
  RegisterDto,
  ResetPasswordDto,
  VerifyEmailDto,
  VerifyResetOtpDto,
} from './dto';
import { GoogleAuthService } from './google-auth.service';
import { JwtService, RefreshTokenClaims, TokenPairResult } from './jwt.service';
import { PasswordService } from './password.service';
import { AuditLog, AuditLogDocument } from './schemas/audit-log.schema';
import { AuthSession } from './schemas/auth-session.schema';
import { buildVerificationEmail } from './templates/email-verification.template';
import { buildPasswordResetEmail } from './templates/password-reset.template';
import { buildVerifyResultPage } from './templates/verify-email-result.template';

const RESET_OTP_TTL_SECONDS = 600;
const RESET_OTP_MAX_ATTEMPTS = 5;
const RESET_TOKEN_TTL_SECONDS = 900;

interface ResetOtpRecord {
  userId: string;
  otpHash: string;
  attempts: number;
}

export interface RequestMeta {
  ip?: string | null;
  userAgent?: string | null;
  requestId?: string | null;
}

@Injectable()
export class AuthService {
  constructor(
    private readonly usersRepository: UsersRepository,
    private readonly authSessionsRepository: AuthSessionsRepository,
    private readonly jwtService: JwtService,
    private readonly passwordService: PasswordService,
    private readonly googleAuthService: GoogleAuthService,
    @Inject(MAILER) private readonly mailer: Mailer,
    @Inject(REDIS_CLIENT) private readonly redis: Redis,
    @InjectModel(AuditLog.name) private readonly auditLogModel: Model<AuditLogDocument>,
    private readonly config: ConfigService,
    @Inject(forwardRef(() => SubscriptionsService))
    private readonly subscriptionsService: SubscriptionsService,
  ) {}

  async register(
    dto: RegisterDto,
    meta: RequestMeta,
    deviceId?: string,
  ): Promise<{ user: unknown; tokens: TokenPairResult }> {
    const existingUser = await this.usersRepository.findActiveByEmail(dto.email);
    if (existingUser) {
      throw new ConflictException({
        code: ERROR_CODES.CONFLICT,
        message: 'A user with that email already exists.',
      });
    }

    const passwordHash = await this.passwordService.hash(dto.password);
    const user = await this.usersRepository.create({
      email: dto.email,
      passwordHash,
      name: dto.name,
      emailVerified: false,
    });

    const userId = getDocumentId(user);
    await this.sendEmailToken(userId, user.email, 'verify-email');
    const tokens = await this.issueSessionTokens(
      {
        id: userId,
        email: user.email,
        role: user.role,
        plan: user.plan,
        premiumUntil: user.premiumUntil,
        emailVerified: user.emailVerified,
      },
      {
        deviceId: deviceId ?? `signup-${randomUUID()}`,
        fcmToken: null,
        ip: meta.ip ?? null,
        userAgent: meta.userAgent ?? null,
      },
    );

    return { user, tokens };
  }

  async login(
    dto: LoginDto,
    meta: RequestMeta,
  ): Promise<{ user: unknown; tokens: TokenPairResult }> {
    const user = await this.usersRepository.findActiveByEmail(dto.email);
    if (!user?.passwordHash) {
      throw this.unauthorized('Email or password is invalid.');
    }

    const valid = await this.passwordService.verify(user.passwordHash, dto.password);
    if (!valid) {
      throw this.unauthorized('Email or password is invalid.');
    }

    if (user.isBanned) {
      throw this.suspended();
    }

    const userId = getDocumentId(user);
    const tokens = await this.issueSessionTokens(
      {
        id: userId,
        email: user.email,
        role: user.role,
        plan: user.plan,
        premiumUntil: user.premiumUntil,
        emailVerified: user.emailVerified,
      },
      {
        deviceId: dto.deviceId,
        fcmToken: dto.fcmToken ?? null,
        ip: meta.ip ?? null,
        userAgent: meta.userAgent ?? null,
      },
    );

    return { user, tokens };
  }

  async googleLogin(
    dto: GoogleLoginDto,
    meta: RequestMeta,
  ): Promise<{ user: unknown; tokens: TokenPairResult }> {
    const profile = await this.googleAuthService.verifyIdToken(dto.idToken);
    let user = await this.usersRepository.findActiveByGoogleId(profile.googleId);

    if (!user && profile.emailVerified) {
      user = await this.usersRepository.findActiveByEmail(profile.email);
      if (user) {
        user = await this.usersRepository.updateById(getDocumentId(user), {
          $set: {
            googleId: profile.googleId,
            emailVerified: true,
            avatarUrl: user.avatarUrl ?? profile.picture ?? null,
          },
        });
      }
    }

    if (!user) {
      user = await this.usersRepository.create({
        email: profile.email,
        passwordHash: null,
        name: profile.name,
        googleId: profile.googleId,
        avatarUrl: profile.picture ?? null,
        emailVerified: profile.emailVerified,
      });
    }

    if (user.isBanned) {
      throw this.suspended();
    }

    const userId = getDocumentId(user);
    const tokens = await this.issueSessionTokens(
      {
        id: userId,
        email: user.email,
        role: user.role,
        plan: user.plan,
        premiumUntil: user.premiumUntil,
        emailVerified: user.emailVerified,
      },
      {
        deviceId: dto.deviceId,
        fcmToken: dto.fcmToken ?? null,
        ip: meta.ip ?? null,
        userAgent: meta.userAgent ?? null,
      },
    );

    return { user, tokens };
  }

  async refresh(
    dto: RefreshDto,
    claims: RefreshTokenClaims,
    meta: RequestMeta,
  ): Promise<TokenPairResult> {
    if (claims.deviceId !== dto.deviceId) {
      throw this.unauthorized('Refresh token does not match this device.');
    }

    const session = await this.authSessionsRepository.findActiveById(claims.sessionId);
    if (!session || session.userId.toString() !== claims.sub || session.family !== claims.family) {
      throw this.unauthorized('Refresh token is invalid or expired.');
    }

    const isCurrentToken = await this.passwordService.verify(
      session.refreshTokenHash,
      dto.refreshToken,
    );
    if (!isCurrentToken) {
      const consumedKey = this.getConsumedRefreshKey(claims.family, claims.jti);
      const wasConsumed = await this.redis.get(consumedKey);
      if (wasConsumed) {
        await this.authSessionsRepository.revokeFamily(claims.sub, claims.family);
        await this.recordRefreshReuse(claims, meta);
      }
      throw this.unauthorized('Refresh token is invalid or expired.');
    }

    await this.redis.set(
      this.getConsumedRefreshKey(claims.family, claims.jti),
      '1',
      'EX',
      this.jwtService.getRefreshTtlSeconds(),
    );

    const user = await this.usersRepository.findActiveById(claims.sub);
    if (!user) {
      throw this.unauthorized('User no longer exists.');
    }

    // A ban applied after login must end the session now — otherwise the
    // existing refresh token keeps minting access tokens for its full lifetime.
    if (user.isBanned) {
      await this.authSessionsRepository.revokeAllByUserId(claims.sub);
      throw this.suspended();
    }

    await this.subscriptionsService.syncUserPlanFromSubscription(claims.sub);
    const syncedUser = await this.usersRepository.findActiveById(claims.sub);
    if (!syncedUser) {
      throw this.unauthorized('User no longer exists.');
    }

    const tokens = this.jwtService.signTokenPair(
      {
        id: getDocumentId(syncedUser),
        email: syncedUser.email,
        role: syncedUser.role,
        plan: syncedUser.plan,
        premiumUntil: syncedUser.premiumUntil,
        emailVerified: syncedUser.emailVerified,
      },
      getDocumentId(session),
      dto.deviceId,
      claims.family,
    );
    const refreshTokenHash = await this.passwordService.hash(tokens.refreshToken);
    await this.authSessionsRepository.updateRefreshToken(
      getDocumentId(session),
      refreshTokenHash,
      this.buildSessionExpiry(tokens.refreshExpiresIn),
    );

    await this.usersRepository.updateOne(
      { _id: getDocumentId(user) },
      { $set: { lastActiveAt: new Date() } },
    );
    return tokens;
  }

  async logout(user: CurrentUserPayload): Promise<void> {
    await this.authSessionsRepository.revokeById(user.id, user.sessionId);
  }

  async logoutAll(user: CurrentUserPayload): Promise<void> {
    await this.authSessionsRepository.revokeAllByUserId(user.id);
  }

  async forgotPassword(dto: ForgotPasswordDto): Promise<void> {
    const email = dto.email.trim().toLowerCase();
    const user = await this.usersRepository.findActiveByEmail(email);
    if (!user) {
      return;
    }

    const otp = String(randomInt(100_000, 1_000_000));
    const record: ResetOtpRecord = {
      userId: getDocumentId(user),
      otpHash: this.hashOtp(otp, email),
      attempts: 0,
    };

    await this.redis.set(
      this.getResetOtpKey(email),
      JSON.stringify(record),
      'EX',
      RESET_OTP_TTL_SECONDS,
    );
    await this.mailer.send(buildPasswordResetEmail(user.email, otp));
  }

  async verifyResetOtp(dto: VerifyResetOtpDto): Promise<{ resetToken: string }> {
    const email = dto.email.trim().toLowerCase();
    const redisKey = this.getResetOtpKey(email);
    const raw = await this.redis.get(redisKey);
    if (!raw) {
      throw this.unauthorized('OTP is invalid or expired.');
    }

    let record: ResetOtpRecord;
    try {
      record = JSON.parse(raw) as ResetOtpRecord;
    } catch {
      await this.redis.del(redisKey);
      throw this.unauthorized('OTP is invalid or expired.');
    }

    if (record.attempts >= RESET_OTP_MAX_ATTEMPTS) {
      await this.redis.del(redisKey);
      throw this.unauthorized('Too many invalid OTP attempts. Request a new code.');
    }

    const otpHash = this.hashOtp(dto.otp, email);
    if (otpHash !== record.otpHash) {
      record.attempts += 1;
      const ttl = await this.redis.ttl(redisKey);
      if (ttl > 0) {
        await this.redis.set(redisKey, JSON.stringify(record), 'EX', ttl);
      }
      throw this.unauthorized('OTP is invalid or expired.');
    }

    await this.redis.del(redisKey);

    const { token, jti, expiresIn } = this.jwtService.signEmailToken(
      {
        sub: record.userId,
        email,
        purpose: 'reset-password',
      },
      RESET_TOKEN_TTL_SECONDS,
    );
    await this.redis.set(
      this.getEmailTokenKey('reset-password', jti),
      record.userId,
      'EX',
      expiresIn,
    );

    return { resetToken: token };
  }

  async resetPassword(dto: ResetPasswordDto): Promise<void> {
    const payload = this.jwtService.verifyEmailToken(dto.token);
    if (payload.purpose !== 'reset-password') {
      throw this.unauthorized('Token is invalid or expired.');
    }

    const redisKey = this.getEmailTokenKey(payload.purpose, payload.jti);
    const exists = await this.redis.get(redisKey);
    if (!exists) {
      throw this.unauthorized('Token is invalid or expired.');
    }

    await this.redis.del(redisKey);
    const passwordHash = await this.passwordService.hash(dto.newPassword);
    await this.usersRepository.updateOne(
      { _id: payload.sub, isDeleted: false },
      { $set: { passwordHash, lastActiveAt: new Date() } },
    );
    await this.authSessionsRepository.revokeAllByUserId(payload.sub);
  }

  async verifyEmail(dto: VerifyEmailDto): Promise<void> {
    const payload = this.jwtService.verifyEmailToken(dto.token);
    if (payload.purpose !== 'verify-email') {
      throw this.unauthorized('Token is invalid or expired.');
    }

    const redisKey = this.getEmailTokenKey(payload.purpose, payload.jti);
    const exists = await this.redis.get(redisKey);
    if (!exists) {
      throw this.unauthorized('Token is invalid or expired.');
    }

    await this.redis.del(redisKey);
    await this.usersRepository.updateOne(
      { _id: payload.sub, isDeleted: false },
      { $set: { emailVerified: true, lastActiveAt: new Date() } },
    );
  }

  /**
   * Verifies an email token opened from the email link and returns a rendered
   * HTML page (success or failure) plus the HTTP status to respond with.
   * Never throws — a bad/expired token yields the failure page.
   */
  async verifyEmailFromLink(token: string): Promise<{ status: number; html: string }> {
    let ok = false;
    try {
      if (token) {
        await this.verifyEmail({ token });
        ok = true;
      }
    } catch {
      ok = false;
    }

    const appOpenUrl = this.config.get<string>('app.appOpenUrl') ?? 'zakerly://login';
    return { status: ok ? 200 : 400, html: buildVerifyResultPage(ok, appOpenUrl) };
  }

  async resendVerificationEmail(user: CurrentUserPayload): Promise<void> {
    const found = await this.usersRepository.findActiveById(user.id);
    if (!found) {
      throw new NotFoundException({
        code: ERROR_CODES.NOT_FOUND,
        message: 'User no longer exists.',
      });
    }
    if (found.emailVerified) {
      throw new ConflictException({
        code: ERROR_CODES.CONFLICT,
        message: 'Your email is already verified.',
      });
    }

    await this.sendEmailToken(getDocumentId(found), found.email, 'verify-email');
  }

  async listSessions(user: CurrentUserPayload): Promise<Array<Record<string, unknown>>> {
    const sessions = await this.authSessionsRepository.findActiveByUserId(user.id);
    return sessions.map((session) => {
      const publicFields: Partial<AuthSession> = session.toObject<AuthSession>();
      delete publicFields.refreshTokenHash;
      return { ...publicFields, current: getDocumentId(session) === user.sessionId };
    });
  }

  async revokeSession(user: CurrentUserPayload, sessionId: string): Promise<void> {
    const session = await this.authSessionsRepository.revokeById(user.id, sessionId);
    if (!session) {
      throw new NotFoundException({
        code: ERROR_CODES.NOT_FOUND,
        message: 'Session was not found.',
      });
    }
  }

  private async issueSessionTokens(
    user: {
      id: string;
      email: string;
      role: 'user' | 'admin';
      plan: 'free' | 'premium';
      premiumUntil?: Date | null;
      emailVerified: boolean;
    },
    sessionInput: {
      deviceId: string;
      fcmToken?: string | null;
      ip?: string | null;
      userAgent?: string | null;
    },
  ): Promise<TokenPairResult> {
    const family = randomUUID();
    const placeholderHash = await this.passwordService.hash(`pending-${family}`);
    const expiresAt = this.buildSessionExpiry(this.jwtService.getRefreshTtlSeconds());
    const session = await this.authSessionsRepository.upsertByUserDevice({
      userId: user.id,
      deviceId: sessionInput.deviceId,
      refreshTokenHash: placeholderHash,
      family,
      expiresAt,
      userAgent: sessionInput.userAgent ?? null,
      ip: sessionInput.ip ?? null,
      fcmToken: sessionInput.fcmToken ?? null,
    });

    const sessionId = getDocumentId(session);
    const tokens = this.jwtService.signTokenPair(user, sessionId, sessionInput.deviceId, family);
    const refreshTokenHash = await this.passwordService.hash(tokens.refreshToken);
    await this.authSessionsRepository.updateRefreshToken(sessionId, refreshTokenHash, expiresAt);
    await this.usersRepository.updateOne({ _id: user.id }, { $set: { lastActiveAt: new Date() } });
    return tokens;
  }

  private async sendEmailToken(
    userId: string,
    email: string,
    purpose: 'verify-email' | 'reset-password',
  ): Promise<string> {
    const { token, jti, expiresIn } = this.jwtService.signEmailToken({
      sub: userId,
      email,
      purpose,
    });
    await this.redis.set(this.getEmailTokenKey(purpose, jti), userId, 'EX', expiresIn);
    if (purpose === 'verify-email') {
      await this.mailer.send(buildVerificationEmail(email, this.buildVerifyEmailUrl(token)));
    }
    return token;
  }

  private buildSessionExpiry(ttlSeconds: number): Date {
    return new Date(Date.now() + ttlSeconds * 1000);
  }

  private getConsumedRefreshKey(family: string, jti: string): string {
    return `auth:refresh:consumed:${family}:${jti}`;
  }

  private getEmailTokenKey(purpose: string, jti: string): string {
    return `auth:email:${purpose}:${jti}`;
  }

  private getResetOtpKey(email: string): string {
    return `auth:reset-otp:${email}`;
  }

  private hashOtp(otp: string, email: string): string {
    return createHash('sha256').update(`${email}:${otp}`).digest('hex');
  }

  private buildVerifyEmailUrl(token: string): string {
    const explicit = this.config.get<string>('app.verifyEmailUrl') ?? '';
    const port = this.config.get<number>('app.port') ?? 5000;
    const base = explicit || `http://localhost:${port}/v1/auth/verify-email`;
    const separator = base.includes('?') ? '&' : '?';
    return `${base}${separator}token=${encodeURIComponent(token)}`;
  }

  private unauthorized(message: string): UnauthorizedException {
    return new UnauthorizedException({
      code: ERROR_CODES.UNAUTHORIZED,
      message,
    });
  }

  private suspended(): ForbiddenException {
    return new ForbiddenException({
      code: ERROR_CODES.ACCOUNT_SUSPENDED,
      message: 'This account has been suspended. Please contact support.',
    });
  }

  private async recordRefreshReuse(claims: RefreshTokenClaims, meta: RequestMeta): Promise<void> {
    await this.auditLogModel.create({
      userId: claims.sub,
      actor: 'user',
      eventType: 'auth.refresh.reuse',
      requestId: meta.requestId ?? null,
      ip: meta.ip ?? null,
      userAgent: meta.userAgent ?? null,
      data: { sessionId: claims.sessionId, family: claims.family, jti: claims.jti },
    });
  }
}

export function getRequestMeta(req: Request): RequestMeta {
  return {
    ip: req.ip,
    userAgent: req.get('user-agent') ?? null,
    requestId: (req as { id?: string }).id ?? null,
  };
}

function getDocumentId(doc: { _id?: unknown; id?: string }): string {
  if (typeof doc.id === 'string' && doc.id.length > 0) {
    return doc.id;
  }

  return String(doc._id);
}
