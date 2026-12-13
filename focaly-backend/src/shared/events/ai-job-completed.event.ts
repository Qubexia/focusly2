export class AiJobCompletedEvent {
  constructor(
    public readonly userId: string,
    public readonly jobId: string,
    public readonly subjectId: string,
    public readonly artifactIds: string[],
    /** What the job produced (study_pack, quiz, ...). */
    public readonly jobType: string = 'study_pack',
    /** Language of the generated material, used for the notification text. */
    public readonly lang: 'ar' | 'en' = 'en',
  ) {}
}
