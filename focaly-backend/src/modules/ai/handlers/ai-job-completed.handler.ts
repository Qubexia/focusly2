import { Logger } from '@nestjs/common';
import { EventsHandler, IEventHandler } from '@nestjs/cqrs';

import { AiJobCompletedEvent } from '../../../shared/events/ai-job-completed.event';
import { NotificationsRepository } from '../../notifications/notifications.repository';

const TEXT: Record<'ar' | 'en', Record<string, { title: string; body: string }>> = {
  ar: {
    study_pack: { title: 'ملخصك جاهز', body: 'الملخص والبطاقات والأسئلة جاهزة للمذاكرة.' },
    exam_questions: {
      title: 'أسئلة الامتحان جاهزة',
      body: 'جهّزنا لك أسئلة امتحان بإجاباتها النموذجية.',
    },
    quiz: { title: 'الاختبار جاهز', body: 'اختبر نفسك الآن واعرف مستواك.' },
    explain: { title: 'الشرح جاهز', body: 'الشرح المبسّط الذي طلبته جاهز.' },
    solve: { title: 'الحل جاهز', body: 'الحل خطوة بخطوة جاهز.' },
  },
  en: {
    study_pack: {
      title: 'Your study pack is ready',
      body: 'Summary, flashcards and questions are ready.',
    },
    exam_questions: {
      title: 'Exam questions are ready',
      body: 'Your exam questions with model answers are ready.',
    },
    quiz: { title: 'Your quiz is ready', body: 'Test yourself now and see how you do.' },
    explain: {
      title: 'Your explanation is ready',
      body: 'The explanation you asked for is ready.',
    },
    solve: { title: 'Your solution is ready', body: 'The step-by-step solution is ready.' },
  },
};

@EventsHandler(AiJobCompletedEvent)
export class AiJobCompletedHandler implements IEventHandler<AiJobCompletedEvent> {
  private readonly logger = new Logger(AiJobCompletedHandler.name);

  constructor(private readonly notificationsRepo: NotificationsRepository) {}

  async handle(event: AiJobCompletedEvent): Promise<void> {
    if (!event.subjectId) return; // nothing was generated
    const text = TEXT[event.lang][event.jobType] ?? TEXT[event.lang].study_pack!;
    await this.notificationsRepo.create({
      userId: event.userId,
      type: 'system',
      title: text.title,
      body: text.body,
    });
    this.logger.log(`AI notification created for user ${event.userId}`);
  }
}
