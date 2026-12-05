import { CallHandler, ExecutionContext } from '@nestjs/common';
import { lastValueFrom, of } from 'rxjs';

import { TransformInterceptor } from '../../../src/common/interceptors/transform.interceptor';

/** Credential hashes must never reach a client, whichever endpoint returns them. */
describe('Response secrets', () => {
  const run = (data: unknown): Promise<unknown> =>
    lastValueFrom(
      new TransformInterceptor().intercept(
        {} as ExecutionContext,
        {
          handle: () => of(data),
        } as CallHandler,
      ),
    );

  it('drops passwordHash from a user, including a mongoose document', async () => {
    const doc = {
      toObject: () => ({ _id: 'u1', email: 'a@b.c', passwordHash: '$argon2id$x' }),
    };

    const out = (await run({ user: doc, tokens: { accessToken: 't' } })) as {
      user: Record<string, unknown>;
    };

    expect(out.user).toEqual({ id: 'u1', email: 'a@b.c' });
  });

  it('drops refreshTokenHash from session lists', async () => {
    const out = (await run([{ _id: 's1', refreshTokenHash: 'h', deviceId: 'd' }])) as unknown[];

    expect(out).toEqual([{ id: 's1', deviceId: 'd' }]);
  });
});
