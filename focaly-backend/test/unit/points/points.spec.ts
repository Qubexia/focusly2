import { PlatformSettingsService } from '../../../src/modules/platform-settings/platform-settings.service';
import { PointsService } from '../../../src/modules/points/points.service';
import { UsersRepository } from '../../../src/modules/users/users.repository';

describe('PointsService', () => {
  let settings: { resolve: jest.Mock };
  let users: { updateOne: jest.Mock };
  let service: PointsService;

  beforeEach(() => {
    settings = {
      resolve: jest.fn().mockResolvedValue({ pointsPerSession: 10, pointsPerChapter: 25 }),
    };
    users = { updateOne: jest.fn().mockResolvedValue(undefined) };
    service = new PointsService(
      settings as unknown as PlatformSettingsService,
      users as unknown as UsersRepository,
    );
  });

  it('adds the configured points to the user total', async () => {
    await expect(service.award('user-1', 'chapter')).resolves.toBe(25);
    expect(users.updateOne).toHaveBeenCalledWith({ _id: 'user-1' }, { $inc: { totalPoints: 25 } });

    await expect(service.award('user-1', 'session')).resolves.toBe(10);
    expect(users.updateOne).toHaveBeenLastCalledWith(
      { _id: 'user-1' },
      { $inc: { totalPoints: 10 } },
    );
  });

  it('does nothing when the admin set the reward to 0', async () => {
    settings.resolve.mockResolvedValue({ pointsPerSession: 0, pointsPerChapter: 0 });
    await expect(service.award('user-1', 'session')).resolves.toBe(0);
    expect(users.updateOne).not.toHaveBeenCalled();
  });

  it('never throws when the write fails', async () => {
    users.updateOne.mockRejectedValue(new Error('db down'));
    await expect(service.award('user-1', 'chapter')).resolves.toBe(0);
  });
});
