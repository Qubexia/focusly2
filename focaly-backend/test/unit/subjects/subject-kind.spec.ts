import { SubjectsRepository } from '../../../src/modules/subjects/subjects.repository';

describe('SubjectsRepository.findAllByUser kind filter', () => {
  let find: jest.Mock;
  let repo: SubjectsRepository;

  beforeEach(() => {
    const exec = jest.fn().mockResolvedValue([]);
    const sort = jest.fn().mockReturnValue({ exec });
    find = jest.fn().mockReturnValue({ sort });
    repo = new SubjectsRepository({ find } as never);
  });

  it('defaults to academic, which includes subjects created before kind existed', async () => {
    await repo.findAllByUser('user-1');
    expect(find).toHaveBeenCalledWith({
      userId: 'user-1',
      isArchived: false,
      kind: { $ne: 'skill' },
    });
  });

  it('returns only skill courses for kind=skill', async () => {
    await repo.findAllByUser('user-1', false, 'skill');
    expect(find).toHaveBeenCalledWith({ userId: 'user-1', isArchived: false, kind: 'skill' });
  });

  it('applies no kind filter for kind=all', async () => {
    await repo.findAllByUser('user-1', true, 'all');
    expect(find).toHaveBeenCalledWith({ userId: 'user-1' });
  });
});
