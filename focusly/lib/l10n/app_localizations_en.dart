// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get languageName => 'English';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSave => 'Save';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonClose => 'Close';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonDone => 'Done';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonNext => 'Next';

  @override
  String get commonBack => 'Back';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonLoading => 'Loading…';

  @override
  String get commonError => 'Something went wrong';

  @override
  String get commonSearch => 'Search';

  @override
  String get commonAdd => 'Add';

  @override
  String get commonYes => 'Yes';

  @override
  String get commonNo => 'No';

  @override
  String get commonOk => 'OK';

  @override
  String get commonSkip => 'Skip';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguageSection => 'Language';

  @override
  String get settingsLanguageTile => 'App language';

  @override
  String get languageSystemDefault => 'System default';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get settingsAccountSection => 'Account';

  @override
  String get settingsEditProfile => 'Edit profile';

  @override
  String get settingsAiNotes => 'AI Studio';

  @override
  String get settingsNotificationsSection => 'Notifications';

  @override
  String get settingsStudyReminders => 'Study reminders';

  @override
  String get settingsStreakAlerts => 'Streak alerts';

  @override
  String get settingsProductUpdates => 'Product updates';

  @override
  String get settingsNotificationsSaved => 'Notification preferences saved';

  @override
  String get settingsFocusSection => 'Focus';

  @override
  String get plannerSetDate => 'Select date';

  @override
  String get plannerRecurrence => 'Repeat';

  @override
  String get plannerRecurrenceOnce => 'Once';

  @override
  String get plannerRecurrenceDaily => 'Daily';

  @override
  String get plannerRecurrenceWeekly => 'Weekly';

  @override
  String get plannerRecurrenceDaysLabel => 'Repeat on';

  @override
  String get plannerRecurrenceEndLabel => 'Repeat until';

  @override
  String get plannerRecurrenceEndNever => 'No end date';

  @override
  String get plannerRecurrenceEndClear => 'Clear end date';

  @override
  String get subjectsStudyScheduleTitle => 'Study schedule';

  @override
  String get subjectsAddStudySchedule => 'Add study schedule';

  @override
  String get subjectsStudyScheduleEmpty => 'No study schedule yet';

  @override
  String get authRememberMe => 'Keep me signed in';

  @override
  String get settingsFocusMode => 'Focus mode';

  @override
  String get settingsFocusModeSubtitle => 'Reduce non-essential notifications';

  @override
  String get settingsActiveDevices => 'Active devices';

  @override
  String get settingsThisDevice => 'This device';

  @override
  String get settingsOtherDevice => 'Other device';

  @override
  String get settingsDangerZone => 'Danger zone';

  @override
  String get settingsLogOut => 'Log out';

  @override
  String get settingsDeleteAccount => 'Delete account';

  @override
  String get settingsDeleteAccountConfirmTitle => 'Delete account?';

  @override
  String get settingsDeleteAccountConfirmBody =>
      'This permanently removes your data. Type DELETE to confirm.';

  @override
  String get homeNavHome => 'Home';

  @override
  String get homeNavSchedule => 'Schedule';

  @override
  String get homeNavFocus => 'Focus';

  @override
  String get homeNavStats => 'Stats';

  @override
  String get homeNavProfile => 'Profile';

  @override
  String get homeNavPlanner => 'Planner';

  @override
  String get homeDefaultName => 'Student';

  @override
  String get homeGreetingMorning => 'Good Morning';

  @override
  String get homeGreetingAfternoon => 'Good Afternoon';

  @override
  String get homeGreetingEvening => 'Good Evening';

  @override
  String homeGreetingName(String name) {
    return 'Hey $name 👋';
  }

  @override
  String get homeSubjectsTitle => 'Your Subjects';

  @override
  String get homeSeeAll => 'See all';

  @override
  String get homeDashboardLoadErrorTitle => 'Could not load your dashboard';

  @override
  String get homeNoSubjectsTitle => 'No subjects yet';

  @override
  String get homeNoSubjectsSubtitle =>
      'Create your first subject to make the home screen useful and alive.';

  @override
  String get homeCreateSubject => 'Create Subject';

  @override
  String homeSubjectTargetMinutesDaily(int minutes) {
    return '· ${minutes}m/day';
  }

  @override
  String homeSubjectTargetMinutesWeekly(int minutes) {
    return '· ${minutes}m/week';
  }

  @override
  String get homeStudyOverview => 'Study overview';

  @override
  String get homeOverallProgress => 'Overall progress';

  @override
  String get homeOverviewLoading => 'Pulling your subjects and targets…';

  @override
  String get homeOverviewEmpty => 'Add subjects to start tracking progress.';

  @override
  String homeSubjectsCompleted(int completed, int total) {
    return '$completed of $total subjects completed';
  }

  @override
  String get homeFocusedToday => 'focused today';

  @override
  String homeSessionsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'sessions',
      one: 'session',
    );
    return '$_temp0';
  }

  @override
  String get homeStartFocus => 'Start Focus';

  @override
  String get homeDayStreak => 'Day streak';

  @override
  String get homeDailyTarget => 'Daily target';

  @override
  String get homeSubjectsStat => 'Subjects';

  @override
  String get homeUpcomingToday => 'Upcoming today';

  @override
  String get homeToday => 'Today';

  @override
  String get homeQuickActions => 'Quick Actions';

  @override
  String get homeQuickFocusLabel => 'Start Focus';

  @override
  String get homeQuickFocusSubtitle => 'Pomodoro timer';

  @override
  String get homeQuickAddTaskLabel => 'Add Study';

  @override
  String get homeQuickAddTaskSubtitle => 'Plan your day';

  @override
  String get homeQuickScheduleLabel => 'Schedule';

  @override
  String get homeQuickScheduleSubtitle => 'Study sessions';

  @override
  String get homeQuickAiNotesLabel => 'AI Studio';

  @override
  String get homeQuickAiNotesSubtitle => 'Summaries, quizzes and more';

  @override
  String get onboardingSlide1Title => 'Organize Your\nStudy Life';

  @override
  String get onboardingSlide1Subtitle =>
      'Manage subjects, schedules, tasks, and exams all in one place. Stay on top of every deadline.';

  @override
  String get onboardingSlide2Title => 'Deep Focus\nSessions';

  @override
  String get onboardingSlide2Subtitle =>
      'Use the Pomodoro timer to build laser-sharp focus. Track your study hours and build streaks.';

  @override
  String get onboardingSlide3Title => 'AI-Powered\nStudy Notes';

  @override
  String get onboardingSlide3Subtitle =>
      'Upload a lecture PDF and let AI turn it into a summary, flashcards, and practice questions.';

  @override
  String get onboardingGetStarted => 'Get Started';

  @override
  String get splashTagline => 'Study smarter. Stay focused.';

  @override
  String get aiNotesTitle => 'AI Studio';

  @override
  String get aiStudyPack => 'Study Pack';

  @override
  String get aiNotesStudio => 'AI Studio';

  @override
  String get aiNotesStudioSubtitle =>
      'Summaries, exams, quizzes and explanations from your own notes';

  @override
  String aiSubjectName(String subject) {
    return 'Subject: $subject';
  }

  @override
  String aiPacksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results',
      one: '1 result',
    );
    return '$_temp0';
  }

  @override
  String get aiYourSubject => 'Your subject';

  @override
  String get aiSubjectLabel => 'Subject';

  @override
  String get aiBrowsePacksTitle => 'Show results for';

  @override
  String get aiBrowsePacksSubtitle =>
      'Choose a subject to review AI summaries, flashcards, and quiz questions generated from your materials.';

  @override
  String get aiRecentPacksTitle => 'Recent study packs';

  @override
  String get aiRecentPacksSubtitle =>
      'Open any pack to review the summary, flashcards, and practice questions. Swipe or tap delete to remove one.';

  @override
  String get aiNoSubjectsMessage =>
      'Create a subject first, then generate AI notes for it.';

  @override
  String get aiGoToSubjects => 'Go to Subjects';

  @override
  String get aiNoNotesYet => 'Nothing here yet';

  @override
  String get aiNoNotesYetHint =>
      'Pick an action above and add your notes, a PDF or a lesson recording.';

  @override
  String get aiDeletePackTitle => 'Delete this result?';

  @override
  String get aiDeletePackMessage =>
      'This permanently removes this result and everything in it.';

  @override
  String get aiDeletePackTooltip => 'Delete result';

  @override
  String aiCardsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cards',
      one: '$count card',
    );
    return '$_temp0';
  }

  @override
  String aiQuestionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions',
      one: '$count question',
    );
    return '$_temp0';
  }

  @override
  String get aiReadyToReview => 'Ready to review';

  @override
  String aiMinRead(int minutes) {
    return '~$minutes min read';
  }

  @override
  String get aiSections => 'Sections';

  @override
  String get aiCards => 'Cards';

  @override
  String get aiQuiz => 'Quiz';

  @override
  String get aiTabSummary => 'Summary';

  @override
  String get aiTabCards => 'Cards';

  @override
  String get aiTabQuiz => 'Quiz';

  @override
  String aiSectionLabel(int number) {
    return 'Section $number';
  }

  @override
  String get aiNoSummaryTitle => 'No summary yet';

  @override
  String get aiNoSummaryMessage =>
      'Your AI summary will appear here once generated.';

  @override
  String get aiNoFlashcardsTitle => 'No flashcards yet';

  @override
  String get aiNoFlashcardsMessage =>
      'Flashcards will show up here once your pack is ready.';

  @override
  String get aiNoQuestionsTitle => 'No quiz questions yet';

  @override
  String get aiNoQuestionsMessage =>
      'Practice questions will appear here once generated.';

  @override
  String aiCardCounter(int current, int total) {
    return 'Card $current of $total';
  }

  @override
  String get aiQuestion => 'Question';

  @override
  String get aiAnswer => 'Answer';

  @override
  String get aiTapToRevealAnswer => 'Tap to reveal answer';

  @override
  String get aiTapToHideAnswer => 'Tap to hide answer';

  @override
  String get aiPrevious => 'Previous';

  @override
  String get aiShowAnswer => 'Show answer';

  @override
  String get aiHideAnswer => 'Hide answer';

  @override
  String get aiNoAnswerAvailable => 'No answer available.';

  @override
  String get analyticsTitle => 'Statistics';

  @override
  String get analyticsFocusTrend => 'Focus Trend';

  @override
  String get analyticsBySubject => 'By Subject';

  @override
  String get analyticsPerformanceScore => 'Performance Score';

  @override
  String get analyticsTotalFocusTime => 'Total Focus Time';

  @override
  String analyticsMinutesTotal(int minutes) {
    return '$minutes minutes total';
  }

  @override
  String get analyticsSessionsLabel => 'sessions';

  @override
  String analyticsDurationHours(int hours) {
    return '${hours}h';
  }

  @override
  String analyticsDurationHoursMinutes(int hours, int minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String analyticsDurationMinutes(int minutes) {
    return '${minutes}m';
  }

  @override
  String analyticsMinutesShort(int minutes) {
    return '$minutes m';
  }

  @override
  String analyticsPercent(int percent) {
    return '$percent%';
  }

  @override
  String get analyticsTasksDone => 'Tasks Done';

  @override
  String get analyticsDailyAvg => 'Daily Avg';

  @override
  String get analyticsScore => 'Score';

  @override
  String get analyticsUnlockDeeperInsights => 'Unlock deeper insights';

  @override
  String get analyticsUnlockFullInsights => 'Unlock Full Insights';

  @override
  String get analyticsReturnToCurrentWeek => 'Return to current week';

  @override
  String get analyticsRangeWeek => 'Week';

  @override
  String get analyticsRangeMonth => 'Month';

  @override
  String get analyticsRangeYear => 'Year';

  @override
  String get analyticsPerformance => 'Performance';

  @override
  String get analyticsSessions => 'Sessions';

  @override
  String get analyticsFocusMin => 'Focus min';

  @override
  String get analyticsNoSubjectData => 'No subject data for this range.';

  @override
  String get authLoginTitle => 'Welcome\nBack';

  @override
  String get authLoginSubtitle => 'Login to continue your focus journey.';

  @override
  String get authRegisterTitle => 'Create Account';

  @override
  String get authRegisterSubtitle =>
      'Start your journey to academic excellence';

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authEmailHint => 'your@email.com';

  @override
  String get authEmailRequired => 'Please enter your email';

  @override
  String get authEmailInvalid => 'Please enter a valid email';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authPasswordRequired => 'Please enter your password';

  @override
  String get authPasswordTooShort => 'Password must be at least 8 characters';

  @override
  String get authFullNameLabel => 'Full Name';

  @override
  String get authFullNameHint => 'John Doe';

  @override
  String get authNameRequired => 'Please enter your name';

  @override
  String get authConfirmPasswordLabel => 'Confirm Password';

  @override
  String get authConfirmPasswordHint => 'Repeat your password';

  @override
  String get authPasswordsMismatch => 'Passwords do not match';

  @override
  String get authForgotPasswordLink => 'Forgot Password?';

  @override
  String get authSignInButton => 'Sign In';

  @override
  String get authNoAccountPrompt => 'Don\'t have an account? ';

  @override
  String get authSignUpLink => 'Sign Up';

  @override
  String get authHaveAccountPrompt => 'Already have an account? ';

  @override
  String get authSignInLink => 'Sign In';

  @override
  String get authCreateAccountButton => 'Create Account';

  @override
  String get authContinueWithGoogle => 'Continue with Google';

  @override
  String get authOrDivider => 'OR';

  @override
  String get authForgotPasswordTitle => 'Reset\nPassword 🔑';

  @override
  String get authForgotPasswordSubtitle =>
      'Enter the email address associated with your account and we\'ll send you a one-time code to reset your password.';

  @override
  String get authSendResetLinkButton => 'Send Reset Link';

  @override
  String get authSendResetOtpButton => 'Send verification code';

  @override
  String get authCheckEmailTitle => 'Check Your Email';

  @override
  String authResetLinkSentTo(String email) {
    return 'We\'ve sent a password reset link to\n$email';
  }

  @override
  String get authBackToSignInButton => 'Back to Sign In';

  @override
  String get authOtpAppBar => 'Enter verification code';

  @override
  String authOtpSubtitle(String email) {
    return 'We sent a 6-digit code to\n$email';
  }

  @override
  String get authOtpLabel => 'Verification code';

  @override
  String get authOtpHint => '6-digit code';

  @override
  String get authOtpInvalidLength => 'Enter the 6-digit code';

  @override
  String get authOtpInvalid => 'Invalid or expired verification code.';

  @override
  String get authVerifyOtpButton => 'Verify code';

  @override
  String get authResendOtpButton => 'Resend code';

  @override
  String authResendOtpIn(int seconds) {
    return 'Resend code in ${seconds}s';
  }

  @override
  String get authOtpResent => 'A new verification code was sent.';

  @override
  String get authOtpResendError => 'Could not resend the code right now.';

  @override
  String get authResetPasswordAppBar => 'Reset password';

  @override
  String get authResetPasswordSubtitle =>
      'Choose a new password for your account.';

  @override
  String get authNewPasswordLabel => 'New password';

  @override
  String get authNewPasswordHint => 'At least 8 characters';

  @override
  String get authPasswordMinLength => 'Min 8 characters';

  @override
  String get authUpdatePasswordButton => 'Update password';

  @override
  String get authPasswordUpdated => 'Password updated. You can sign in now.';

  @override
  String get authResetLinkInvalid =>
      'Invalid or expired reset session. Please request a new code.';

  @override
  String get authVerifyEmailAppBar => 'Verify email';

  @override
  String get authEmailVerifiedSuccess => 'Email verified successfully!';

  @override
  String get authContinueToLoginButton => 'Continue to login';

  @override
  String get authVerifyFailed => 'Verification link is invalid or expired.';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsMarkAllRead => 'Mark all read';

  @override
  String get notificationsDeleteAllShown => 'Delete all shown';

  @override
  String get notificationsEmptyTitle => 'Your inbox is empty';

  @override
  String get notificationsEmptySubtitle =>
      'We will notify you about your study progress.';

  @override
  String get notificationsDeleteAllTitle => 'Delete all notifications?';

  @override
  String get notificationsDeleteAllMessage =>
      'Each notification will be removed from your inbox.';

  @override
  String get notificationsDeleteAllConfirm => 'Delete all';

  @override
  String get plannerTitle => 'Daily Planner';

  @override
  String get plannerTabTasks => 'Study';

  @override
  String get plannerTabRevisions => 'Revisions';

  @override
  String get plannerTabLectures => 'Lectures';

  @override
  String get plannerTabExams => 'Exams';

  @override
  String get plannerEmptyTasks => 'No tasks for this day.';

  @override
  String get plannerEmptyRevisions => 'No revisions for this day.';

  @override
  String get plannerEmptyLectures => 'No lectures for this day.';

  @override
  String get plannerEmptyExams => 'No exams for this day.';

  @override
  String get plannerAddNewPlan => 'Add New Plan';

  @override
  String get plannerCategory => 'Category';

  @override
  String get plannerDetails => 'Details';

  @override
  String get plannerTitleLabel => 'Title';

  @override
  String get plannerTitleHint => 'e.g., Mathematics Chapter 3';

  @override
  String get plannerTitleRequired => 'Required';

  @override
  String get plannerNotesLabel => 'Notes (Optional)';

  @override
  String get plannerNotesHint => 'Brief description...';

  @override
  String get plannerTime => 'Time';

  @override
  String get plannerSetTime => 'Set Time';

  @override
  String get plannerSubject => 'Subject';

  @override
  String get plannerSubjectSelect => 'Select';

  @override
  String get plannerSubjectGeneral => 'General';

  @override
  String get plannerSavePlan => 'Save Plan';

  @override
  String get plannerReminder => 'Reminder';

  @override
  String get plannerReminderOff => 'No reminder';

  @override
  String get plannerReminderAtTime => 'At time of event';

  @override
  String plannerReminderMinutesBefore(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes before',
      one: '1 minute before',
    );
    return '$_temp0';
  }

  @override
  String get plannerReminderHourBefore => '1 hour before';

  @override
  String get plannerReminderDayBefore => '1 day before';

  @override
  String plannerReminderNotificationTitle(String title) {
    return '⏰ Reminder: $title';
  }

  @override
  String plannerReminderNotificationBody(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Starts in $minutes minutes — get ready!',
      one: 'Starts in 1 minute — get ready!',
    );
    return '$_temp0';
  }

  @override
  String plannerDueNotificationTitle(String title) {
    return '📚 $title';
  }

  @override
  String get plannerDueNotificationBody => 'It\'s study time — let\'s go! ✨';

  @override
  String get plannerTypeTask => 'Study';

  @override
  String get plannerTypeRevision => 'Revision';

  @override
  String get plannerTypeLecture => 'Lecture';

  @override
  String get plannerTypeExam => 'Exam';

  @override
  String get pomodoroFocusTimer => 'Focus Timer';

  @override
  String get pomodoroPhaseFocus => 'FOCUS';

  @override
  String get pomodoroPhaseBreak => 'BREAK';

  @override
  String get pomodoroPhaseReady => 'READY';

  @override
  String get pomodoroGeneralFocus => 'General Focus';

  @override
  String get pomodoroGeneral => 'General';

  @override
  String get pomodoroFocus => 'Focus';

  @override
  String get pomodoroBreak => 'Break';

  @override
  String get pomodoroBreakModeLabel => 'Break style';

  @override
  String get pomodoroBreakModeCycles => 'Repeating cycles';

  @override
  String get pomodoroBreakModeMiddle => 'Break in the middle';

  @override
  String get pomodoroBreakModeMiddleHint =>
      'One break in the middle of the session; the rest is split into two study blocks.';

  @override
  String pomodoroMinutesShort(int minutes) {
    return '${minutes}m';
  }

  @override
  String pomodoroMinutesUnit(int minutes) {
    return '$minutes min';
  }

  @override
  String get pomodoroStartSession => 'Start Session';

  @override
  String get pomodoroStop => 'Stop';

  @override
  String get pomodoroResume => 'Resume';

  @override
  String get pomodoroPause => 'Pause';

  @override
  String get pomodoroSessionSetup => 'Session Setup';

  @override
  String get pomodoroSessionLength => 'Session';

  @override
  String pomodoroSessionProgress(int done, int total) {
    return '$done/$total min';
  }

  @override
  String get pomodoroBreakStartTitle => 'Break time';

  @override
  String get pomodoroBreakStartBody => 'Step away and recharge.';

  @override
  String get pomodoroFocusStartTitle => 'Back to focus';

  @override
  String get pomodoroFocusStartBody => 'Break\'s over — keep studying.';

  @override
  String get pomodoroSessionDoneTitle => 'Session complete!';

  @override
  String get pomodoroSessionDoneBody => 'You finished your full focus session.';

  @override
  String get pomodoroLocked => 'Locked';

  @override
  String get pomodoroSubject => 'Subject';

  @override
  String get pomodoroFocusTime => 'Focus Time';

  @override
  String get pomodoroSessions => 'Sessions';

  @override
  String get pomodoroTodaysSessions => 'Today\'s Sessions';

  @override
  String pomodoroSessionsTotal(int count) {
    return '$count total';
  }

  @override
  String get pomodoroNoSessionsToday => 'No sessions yet today';

  @override
  String pomodoroSessionMinutesStatus(int minutes, String status) {
    return '$minutes min · $status';
  }

  @override
  String get pomodoroStatusCompleted => 'Completed';

  @override
  String get pomodoroStatusAborted => 'Aborted';

  @override
  String get pomodoroStatusPaused => 'Paused';

  @override
  String get pomodoroStatusActive => 'Active';

  @override
  String get pomodoroHistoryTitle => 'Focus History';

  @override
  String get pomodoroHistoryLoadError => 'Could not load session history.';

  @override
  String get pomodoroHistoryEmpty => 'No focus sessions in the last 30 days.';

  @override
  String pomodoroMinutesFocus(int minutes) {
    return '$minutes min focus';
  }

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileSettings => 'Settings';

  @override
  String get profileSettingsSubtitle =>
      'Manage account actions and preferences.';

  @override
  String get profileOverviewTitle => 'Overview';

  @override
  String get profileOverviewSubtitle =>
      'A quick snapshot of your account and study pace.';

  @override
  String get profileTotalPoints => 'Total Points';

  @override
  String get profileCurrentStreak => 'Current Streak';

  @override
  String profileStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '$count day',
    );
    return '$_temp0';
  }

  @override
  String get profileFocusSessions => 'Focus Sessions';

  @override
  String get profilePlanStatus => 'Plan Status';

  @override
  String get profileFree => 'Free';

  @override
  String get profileAccountTitle => 'Account';

  @override
  String get profileAccountSubtitle =>
      'Email, verification, coins, and sign out.';

  @override
  String get profileEmailAddress => 'Email Address';

  @override
  String get profileNoEmail => 'No email available';

  @override
  String get profileCurrentPlan => 'Current Plan';

  @override
  String get profileDailyPlanner => 'Daily Planner';

  @override
  String get profileDailyPlannerSubtitle =>
      'Tasks, revisions, lectures, and exams.';

  @override
  String get profileAiNotes => 'AI Studio';

  @override
  String get profileAiNotesSubtitle => 'Generate summaries and flashcards.';

  @override
  String get profileLogout => 'Log Out';

  @override
  String get profileLogoutSubtitle => 'Sign out from this device.';

  @override
  String get profileLogoutTitle => 'Log out?';

  @override
  String get profileLogoutMessage =>
      'You will need to sign in again to access your study dashboard.';

  @override
  String get profileFreePlan => 'Free plan';

  @override
  String get profileDefaultName => 'Zakerly Student';

  @override
  String get profileVerified => 'Verified';

  @override
  String get profileUnverified => 'Unverified';

  @override
  String get profileHeroDescription =>
      'Your account is ready for focused sessions, structured planning, and long-term progress tracking.';

  @override
  String get profileEditProfile => 'Edit Profile';

  @override
  String get profileEditProfileSubtitle =>
      'Update your profile image, name, and security access.';

  @override
  String get profileVerification => 'Verification';

  @override
  String get profileVerificationPending =>
      'Pending — verify to secure your account.';

  @override
  String get profileResend => 'Resend';

  @override
  String get profileVerificationEmailSent =>
      'Verification email sent. Check your inbox.';

  @override
  String get profileVerificationEmailError =>
      'Could not send the email. Please try again.';

  @override
  String get profilePhotoAccessBlocked =>
      'Photo access is blocked. Please enable it from app settings.';

  @override
  String get profilePhotoAccessRequired =>
      'Photo access is required to choose an avatar.';

  @override
  String get profilePhotoLibraryError =>
      'Could not open your photo library right now.';

  @override
  String get profilePasswordResetSent =>
      'Password reset code sent to your email.';

  @override
  String get profilePasswordResetError =>
      'Could not send reset code right now.';

  @override
  String get profileChangePhoto => 'Change Photo';

  @override
  String get profileDisplayName => 'Display name';

  @override
  String get profileDisplayNameHint => 'Enter your full name';

  @override
  String get profileNameRequired => 'Name is required';

  @override
  String get profileNameTooShort => 'Name is too short';

  @override
  String get profileEmail => 'Email';

  @override
  String get profileEmailChangeUnavailable =>
      'Email change is not available yet.';

  @override
  String get profileSendPasswordReset => 'Reset password with code';

  @override
  String get profileSaveChanges => 'Save Changes';

  @override
  String get schedulesTitle => 'Study Schedule';

  @override
  String get schedulesEmptyMessage => 'No study sessions scheduled for today.';

  @override
  String get schedulesEmptyAddFirst => 'Add your first session';

  @override
  String get schedulesActionsTooltip => 'Schedule actions';

  @override
  String get schedulesDeleteDialogTitle => 'Delete schedule?';

  @override
  String schedulesDeleteDialogMessage(String title) {
    return '“$title” will be removed from your study schedule.';
  }

  @override
  String get schedulesCreateBlockTitle => 'Create Study Block';

  @override
  String get schedulesEditBlockTitle => 'Edit Study Block';

  @override
  String get schedulesSubjectLabel => 'Subject';

  @override
  String get schedulesSelectSubjectHint => 'Select Subject';

  @override
  String get schedulesFieldRequired => 'Required';

  @override
  String get schedulesBlockTitleLabel => 'Block Title';

  @override
  String get schedulesBlockTitleHint => 'e.g., Deep Work Session';

  @override
  String get schedulesSelectedDayLabel => 'Selected Day';

  @override
  String get schedulesTimeRangeLabel => 'Time Range';

  @override
  String schedulesStartsAt(String time) {
    return 'Starts at $time';
  }

  @override
  String schedulesEndsAt(String time) {
    return 'Ends at $time';
  }

  @override
  String get schedulesStartTimePastError =>
      'You cannot choose a start time before the current time.';

  @override
  String get schedulesEndAfterStartError =>
      'End time must be after start time.';

  @override
  String get schedulesDaysOfWeekLabel => 'Days of Week';

  @override
  String get schedulesRemindersLabel => 'Reminders';

  @override
  String get schedulesReminderAtStart => 'At start time';

  @override
  String schedulesReminderMinutesBefore(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes before',
      one: '1 minute before',
    );
    return '$_temp0';
  }

  @override
  String get schedulesCreateButton => 'Create Schedule';

  @override
  String get schedulesPastDayError =>
      'You cannot create a schedule for a past day.';

  @override
  String streaksDayStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count day streak',
      one: '$count day streak',
      zero: '$count day streak',
    );
    return '$_temp0';
  }

  @override
  String streaksBest(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '$count day',
      zero: '$count days',
    );
    return 'Best: $_temp0';
  }

  @override
  String get streaksTotalPoints => 'Total points';

  @override
  String get streaksLastActive => 'Last active';

  @override
  String get streaksMilestones => 'Milestones';

  @override
  String streaksMilestoneDays(int days) {
    return '${days}d';
  }

  @override
  String get subjectsTitle => 'Subjects';

  @override
  String get subjectsNewSubject => 'New Subject';

  @override
  String get subjectsHeroTitle => 'Build your study map';

  @override
  String get subjectsHeroSubtitle =>
      'Organize each subject with its own color, icon, and daily target.';

  @override
  String subjectsActiveCount(int count) {
    return '$count active subjects';
  }

  @override
  String get subjectsLoadErrorTitle => 'Could not load subjects';

  @override
  String get subjectsEmptyTitle => 'No subjects yet';

  @override
  String get subjectsEmptyDescription =>
      'Create your first subject to start tracking study progress and daily goals.';

  @override
  String get subjectsCreateSubject => 'Create Subject';

  @override
  String get subjectsEditSubject => 'Edit Subject';

  @override
  String get subjectsEditorSubtitle =>
      'Choose a subject name, a distinct icon, and a realistic daily goal.';

  @override
  String get subjectsEditSubjectSubtitle =>
      'Update the subject identity, color, icon, and daily target.';

  @override
  String get subjectsSubjectNameLabel => 'Subject Name';

  @override
  String get subjectsSubjectNameHint => 'Physics 101';

  @override
  String get subjectsNameRequired => 'Please enter a subject name';

  @override
  String get subjectsNameTooShort => 'Subject name is too short';

  @override
  String get subjectsColorLabel => 'Color';

  @override
  String get subjectsIconLabel => 'Icon';

  @override
  String get subjectsDailyTarget => 'Goal';

  @override
  String subjectsWeeklyTargetLabel(int minutes) {
    return '$minutes min weekly goal';
  }

  @override
  String get subjectsGoalTypeLabel => 'Goal type';

  @override
  String get subjectsGoalDaily => 'Daily';

  @override
  String get subjectsGoalWeekly => 'Weekly';

  @override
  String get subjectsGoalTarget => 'Target';

  @override
  String get subjectsGoalDaysLabel => 'Goal days (optional)';

  @override
  String get subjectsGoalDaysHint => 'Leave empty to count every day.';

  @override
  String subjectsDailyTargetLabel(int minutes) {
    return '$minutes min goal';
  }

  @override
  String subjectsMinutesValue(int minutes) {
    return '$minutes min';
  }

  @override
  String subjectsMinutesPlannedDaily(int minutes) {
    return '$minutes minutes planned every day';
  }

  @override
  String subjectsMinutesPlannedWeekly(int minutes) {
    return '$minutes minutes planned every week';
  }

  @override
  String get subjectsProgressLabel => 'Progress';

  @override
  String subjectsPercentValue(int percent) {
    return '$percent%';
  }

  @override
  String get subjectsSaveChanges => 'Save Changes';

  @override
  String get subjectsArchive => 'Archive';

  @override
  String get subjectsArchiveTitle => 'Archive subject?';

  @override
  String subjectsArchiveMessage(String name) {
    return '“$name” will be removed from the active subjects list.';
  }

  @override
  String get subjectsDetailTitle => 'Subject Detail';

  @override
  String get subjectsAddChapter => 'Add Chapter';

  @override
  String get subjectsChaptersHeader => 'Chapters';

  @override
  String get subjectsChaptersSubtitle =>
      'Track the units you have finished and keep momentum visible.';

  @override
  String get subjectsChaptersDone => 'Chapters Done';

  @override
  String get subjectsEditChapter => 'Edit Chapter';

  @override
  String get subjectsChapterTitleLabel => 'Chapter title';

  @override
  String get subjectsFieldRequired => 'This field is required';

  @override
  String get subjectsNoChaptersTitle => 'No chapters yet';

  @override
  String get subjectsNoChaptersDescription =>
      'Break the subject into clear chapters so progress becomes easier to track.';

  @override
  String get subjectsAddFirstChapter => 'Add First Chapter';

  @override
  String get subjectsAnalyzingPdf => 'Analyzing PDF…';

  @override
  String get subjectsChapterCompleted => 'Completed';

  @override
  String get subjectsChapterInProgress => 'In progress';

  @override
  String get subjectsAiStudyMaterialsTooltip => 'AI study materials';

  @override
  String get subjectsAiCardTitle => 'AI Study Materials';

  @override
  String get subjectsAiCardSubtitle =>
      'Upload a PDF and let AI build a summary, flashcards, and quiz.';

  @override
  String get subjectsAnalyzing => 'Analyzing…';

  @override
  String get subjectsUploadPdf => 'Upload PDF';

  @override
  String get subjectsView => 'View';

  @override
  String get subjectsAttachPdfHint => 'Attach a PDF (optional) for AI analysis';

  @override
  String get subjectsLanguageLabel => 'Language';

  @override
  String get subjectsSummaryLengthLabel => 'Summary length';

  @override
  String get subjectsAnalysisLanguageAuto => 'Auto';

  @override
  String get subjectsLengthShort => 'Short';

  @override
  String get subjectsLengthMedium => 'Medium';

  @override
  String get subjectsLengthDetailed => 'Detailed';

  @override
  String get subjectsAnalyzePdfTitle => 'Analyze PDF';

  @override
  String get subjectsAnalyzeWithAi => 'Analyze with AI';

  @override
  String get subjectsNoMaterials =>
      'No AI materials yet. Upload a PDF to generate them.';

  @override
  String get subscriptionPaymentNotCompleted => 'Payment was not completed.';

  @override
  String get aiLoadSubjectsFailed => 'Failed to load subjects.';

  @override
  String get aiStudyPackDeleted => 'Study pack deleted.';

  @override
  String get aiDeleteStudyPackFailed => 'Failed to delete study pack.';

  @override
  String get aiRateLimitReached => 'AI rate limit reached. Try again later.';

  @override
  String get analyticsLoadFailed => 'Failed to load analytics data.';

  @override
  String get authGoogleTokenFailed =>
      'Failed to get Google sign-in token. Please try again.';

  @override
  String get authGoogleSignInFailed =>
      'Google sign-in failed. Please try again.';

  @override
  String get authGoogleNotConfigured =>
      'Google sign-in is not configured for this build. Set GOOGLE_SERVER_CLIENT_ID.';

  @override
  String get authServerUnreachable =>
      'Cannot reach the server. Please check your internet connection and try again.';

  @override
  String get authGenericRetry => 'Something went wrong. Please try again.';

  @override
  String get homeLoadFailed => 'Failed to load home data.';

  @override
  String get notificationsLoadFailed => 'Failed to load notifications';

  @override
  String get plannerLoadFailed => 'Failed to load items for this date.';

  @override
  String get plannerCreateSuccess => 'Item created successfully!';

  @override
  String get plannerCreateFailed => 'Failed to create item.';

  @override
  String get plannerCompleteSuccess => 'Item completed! Points earned';

  @override
  String get plannerCompleteFailed => 'Failed to complete item.';

  @override
  String get plannerDeleteSuccess => 'Item deleted successfully.';

  @override
  String get plannerDeleteFailed => 'Failed to delete item.';

  @override
  String get pomodoroLoadFailed => 'Failed to load focus data.';

  @override
  String get pomodoroSessionStarted => 'Focus session started.';

  @override
  String get pomodoroSessionRestored => 'An active focus session was restored.';

  @override
  String get pomodoroStartFailed => 'Failed to start session.';

  @override
  String get pomodoroSessionPaused => 'Session paused.';

  @override
  String get pomodoroSessionResumed => 'Session resumed.';

  @override
  String get pomodoroSessionCompleted => 'Session completed successfully.';

  @override
  String get pomodoroSessionStopped => 'Session stopped.';

  @override
  String get pomodoroTimeUpTitle => 'Time is up!';

  @override
  String get pomodoroBreakOverBody => 'Great job! Take a well-deserved break.';

  @override
  String get schedulesLoadFailed => 'Failed to load schedules.';

  @override
  String get schedulesCreateSuccess => 'Schedule created successfully!';

  @override
  String get schedulesCreateFailed => 'Failed to create schedule.';

  @override
  String get schedulesEditSuccess => 'Schedule updated successfully!';

  @override
  String get schedulesUpdateFailed => 'Failed to update schedule.';

  @override
  String get schedulesCreateInvalidData =>
      'Failed to create schedule. Please check the selected data.';

  @override
  String get schedulesDeleteSuccess => 'Schedule deleted.';

  @override
  String get schedulesDeleteFailed => 'Failed to delete schedule.';

  @override
  String schedulesReminderNotificationTitle(String title) {
    return 'Study Reminder: $title';
  }

  @override
  String schedulesReminderNotificationBody(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Your study session starts in $minutes minutes.',
      one: 'Your study session starts in 1 minute.',
    );
    return '$_temp0';
  }

  @override
  String get streaksLoadFailed => 'Failed to load streak.';

  @override
  String get subjectsLoadFailed => 'Failed to load subjects.';

  @override
  String get subjectsCreateSuccess => 'Subject created successfully.';

  @override
  String get subjectsCreateFailed => 'Failed to create subject.';

  @override
  String get subjectsUpdateSuccess => 'Subject updated successfully.';

  @override
  String get subjectsUpdateFailed => 'Failed to update subject.';

  @override
  String get subjectsArchiveSuccess => 'Subject archived successfully.';

  @override
  String get subjectsArchiveFailed => 'Failed to archive subject.';

  @override
  String get subjectsDetailLoadFailed => 'Failed to load subject details';

  @override
  String get subjectsChapterAddedAnalyzing =>
      'Chapter added. Analyzing the PDF…';

  @override
  String get subjectsChapterAddedSuccess => 'Chapter added successfully.';

  @override
  String get subjectsChapterAddFailed => 'Failed to add chapter';

  @override
  String get subjectsChapterMaterialsReady =>
      'AI study materials are ready for this chapter.';

  @override
  String get subjectsMaterialsReady =>
      'AI study materials are ready for this subject.';

  @override
  String get subjectsAiJobFailed => 'AI job failed.';

  @override
  String get subjectsAiAnalysisTimedOut => 'AI analysis timed out.';

  @override
  String get subjectsChapterUpdateSuccess => 'Chapter updated successfully.';

  @override
  String get subjectsChapterUpdateFailed => 'Failed to update chapter';

  @override
  String get subjectsChapterUpdateFailedShort => 'Failed to update chapter.';

  @override
  String get subjectsAnalyzePdfFailed => 'Failed to analyze the PDF.';

  @override
  String get subscriptionPaymobUnavailable =>
      'Paymob payments are temporarily unavailable. Please try another method or try again later.';

  @override
  String get subscriptionPaymentRejected => 'Payment was rejected.';

  @override
  String get subscriptionPaymentFailed => 'Could not complete the payment.';

  @override
  String get subscriptionCheckoutFailed => 'Could not start Paymob checkout.';

  @override
  String get commonNotNow => 'Not now';

  @override
  String get coinsStoreTitle => 'Coins';

  @override
  String get coinsUnit => 'coins';

  @override
  String get coinsYourBalance => 'Your balance';

  @override
  String coinsBalanceSemantic(int balance) {
    return 'Your balance: $balance coins. Open the coin store';
  }

  @override
  String coinsAmount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count coins',
      one: '1 coin',
    );
    return '$_temp0';
  }

  @override
  String get coinsChoosePackage => 'Choose a package';

  @override
  String get coinsBestValue => 'Best value';

  @override
  String get coinsNoPackages =>
      'No packages are available right now. Please check back soon.';

  @override
  String get coinsLoadFailed =>
      'Could not load your coins. Check your connection and try again.';

  @override
  String get coinsStoreFootnote =>
      'Coins never expire. Every feature is open to everyone — coins are only spent when you use AI.';

  @override
  String get coinsWhatCostsTitle => 'What costs coins';

  @override
  String get coinsFeatureStudyPack => 'AI study pack';

  @override
  String get coinsFeatureAudio => 'Extra for audio files';

  @override
  String get coinsFree => 'Free';

  @override
  String get coinsFeatureFree => 'This is free right now.';

  @override
  String coinsCostNote(int cost, int balance) {
    return 'Costs $cost coins · You have $balance';
  }

  @override
  String get coinsNotEnoughTitle => 'Not enough coins';

  @override
  String coinsNotEnoughBody(int required, int balance) {
    return 'This needs $required coins and you have $balance. Top up to continue.';
  }

  @override
  String get coinsNotEnoughBodyGeneric =>
      'You don\'t have enough coins for this. Top up to continue.';

  @override
  String get coinsGetMore => 'Get coins';

  @override
  String coinsPurchaseSuccess(int coins) {
    return '$coins coins added to your balance.';
  }

  @override
  String get coinsPurchaseCredited =>
      'Payment received — your coins were added.';

  @override
  String get coinsPurchaseProcessing =>
      'Payment received. Your coins will appear in a moment.';

  @override
  String get coinsCompletePaymentInBrowser =>
      'Complete the payment in your browser, then come back to the app.';

  @override
  String get coinsVerifyEmailTitle => 'Verify your email first';

  @override
  String coinsVerifyEmailBody(String email) {
    return 'To keep payments safe, confirm your email before buying coins. We\'ll send a verification link to $email.';
  }

  @override
  String get coinsVerifyEmailSend => 'Send verification link';

  @override
  String get coinsHistoryTitle => 'Coin history';

  @override
  String get coinsHistoryEmpty => 'No coin activity yet.';

  @override
  String coinsBalanceAfter(int balance) {
    return 'Balance $balance';
  }

  @override
  String get coinsTxPurchase => 'Coins purchased';

  @override
  String get coinsTxWelcome => 'Welcome gift';

  @override
  String get coinsTxGrant => 'Gift from Zakerly';

  @override
  String get coinsTxSpend => 'AI feature';

  @override
  String get coinsTxRefund => 'Refund — request didn\'t complete';

  @override
  String get coinsTxAdjust => 'Adjusted by support';

  @override
  String get coinsTxOther => 'Coin change';

  @override
  String get coinsWalletTile => 'My coins';

  @override
  String coinsWalletTileSubtitle(int balance) {
    return '$balance coins · Buy more or see history';
  }

  @override
  String get aiBrandName => 'Zakerly';

  @override
  String get aiHubActionsTitle => 'What do you want to do?';

  @override
  String get aiTypeStudyPackTitle => 'Summarize for me';

  @override
  String get aiTypeStudyPackSubtitle =>
      'Summary, flashcards and practice questions';

  @override
  String get aiTypeExamTitle => 'Exam questions';

  @override
  String get aiTypeExamSubtitle =>
      'Questions like a real exam, with model answers';

  @override
  String get aiTypeQuizTitle => 'Quiz me';

  @override
  String get aiTypeQuizSubtitle => 'Multiple choice, graded instantly';

  @override
  String get aiTypeExplainTitle => 'Explain it';

  @override
  String get aiTypeExplainSubtitle => 'A simple explanation with examples';

  @override
  String get aiTypeSolveTitle => 'Solve it';

  @override
  String get aiTypeSolveSubtitle => 'Step-by-step solutions to your problems';

  @override
  String get aiRecentResultsTitle => 'Recent results';

  @override
  String get aiRecentResultsSubtitle =>
      'Everything you created for this subject. Swipe to delete.';

  @override
  String get aiCreateSubject => 'Subject';

  @override
  String get aiCreateMaterial => 'Your material';

  @override
  String get aiSourceCamera => 'Camera';

  @override
  String aiSourcePhotoLabel(int number) {
    return 'Photo $number';
  }

  @override
  String get aiSourceGallery => 'Photos';

  @override
  String get aiSourcePdf => 'PDF';

  @override
  String get aiSourceAudio => 'Audio';

  @override
  String get aiSourcesHint =>
      'Add up to 10 files: photos of your notes, PDFs or a lesson recording (up to 20 MB).';

  @override
  String get aiReuseSource => 'Using the same files as your earlier result.';

  @override
  String get aiQuestionLabelExplain => 'What should I explain?';

  @override
  String get aiQuestionLabelSolve => 'Write the problem';

  @override
  String get aiQuestionHintExplain =>
      'e.g. Explain Newton\'s second law with an example';

  @override
  String get aiQuestionHintSolve => 'e.g. Solve 2x + 5 = 17';

  @override
  String get aiQuestionOptionalWithFile =>
      'Optional if you attach a photo or file.';

  @override
  String get aiFocusLabel => 'Anything to focus on? (optional)';

  @override
  String get aiFocusHint => 'e.g. Only chapter 2';

  @override
  String get aiOptionLanguage => 'Language';

  @override
  String get aiLangAuto => 'Same as material';

  @override
  String get aiLangArabic => 'العربية';

  @override
  String get aiLangEnglish => 'English';

  @override
  String get aiLangFrench => 'Français';

  @override
  String get aiOptionDetail => 'Summary length';

  @override
  String get aiOptionCount => 'Number of questions';

  @override
  String aiAudioSurchargeNote(int cost) {
    return 'incl. +$cost for audio';
  }

  @override
  String get aiGenerateNow => 'Generate now';

  @override
  String aiCreateUploading(int current, int total) {
    return 'Uploading file $current of $total…';
  }

  @override
  String get aiWorkingStudyPack => 'Summarizing your material…';

  @override
  String get aiWorkingExam => 'Writing exam questions…';

  @override
  String get aiWorkingQuiz => 'Preparing your quiz…';

  @override
  String get aiWorkingExplain => 'Preparing a simple explanation…';

  @override
  String get aiWorkingSolve => 'Solving step by step…';

  @override
  String get aiCreateLeaveHint =>
      'This usually takes less than a minute. You can leave — the result will appear in your recent results.';

  @override
  String get aiErrorJobFailed =>
      'We couldn\'t finish this one. Your coins were refunded.';

  @override
  String get aiErrorTimedOut =>
      'This is taking longer than usual. Check your recent results in a few minutes.';

  @override
  String get aiErrorFileTooLarge =>
      'This file is too large. Audio up to 20 MB, photos up to 12 MB, PDF up to 25 MB.';

  @override
  String get aiErrorUnsupportedFile =>
      'This file type isn\'t supported. Use PDF, a photo (JPG, PNG) or audio (MP3, M4A, WAV, OGG).';

  @override
  String get aiErrorNoSource => 'Add at least one file first.';

  @override
  String get aiErrorNoSourceOrQuestion =>
      'Attach a file or write your question.';

  @override
  String get aiErrorUnavailable =>
      'AI is unavailable right now. Please try again later.';

  @override
  String get aiErrorConnection =>
      'Connection problem. Check your internet and try again.';

  @override
  String get aiTryAgain => 'Try again';

  @override
  String aiQuizProgress(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String aiQuizAnsweredCount(int answered, int total) {
    return '$answered/$total answered';
  }

  @override
  String get aiQuizPrevious => 'Previous';

  @override
  String get aiQuizNext => 'Next';

  @override
  String get aiQuizSubmit => 'Finish & grade';

  @override
  String get aiQuizUnansweredTitle => 'Some questions are unanswered';

  @override
  String aiQuizUnansweredBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You left $count questions unanswered. Submit anyway?',
      one: 'You left 1 question unanswered. Submit anyway?',
    );
    return '$_temp0';
  }

  @override
  String get aiQuizKeepAnswering => 'Keep answering';

  @override
  String get aiQuizSubmitFailed =>
      'Couldn\'t grade your answers. Check your connection and try again.';

  @override
  String get aiQuizEmpty => 'No questions here.';

  @override
  String get aiQuizResultTitle => 'Your result';

  @override
  String aiQuizScore(int score, int total) {
    return '$score / $total';
  }

  @override
  String get aiQuizResultExcellent =>
      'Excellent! You really know this material.';

  @override
  String get aiQuizResultGood => 'Good job! Review the questions you missed.';

  @override
  String get aiQuizResultKeepGoing =>
      'Keep going! Read the explanations, then try again.';

  @override
  String get aiQuizCorrect => 'Correct';

  @override
  String get aiQuizWrong => 'Wrong';

  @override
  String get aiQuizSkipped => 'Skipped';

  @override
  String get aiQuizReview => 'Review your answers';

  @override
  String get aiQuizNotAnswered => 'You didn\'t answer this one.';

  @override
  String get aiQuizRetry => 'Try again';

  @override
  String get aiQuizDone => 'Done';

  @override
  String get aiQuizMeOnThis => 'Quiz me on this';

  @override
  String get aiExamShowAnswers => 'Show all answers';

  @override
  String get aiExamHideAnswers => 'Hide answers';

  @override
  String get aiExamShowAnswer => 'Show answer';

  @override
  String get aiExamHideAnswer => 'Hide';

  @override
  String get aiExamModelAnswer => 'Model answer';

  @override
  String get aiExamTypeMcq => 'Multiple choice';

  @override
  String get aiExamTypeTrueFalse => 'True or false';

  @override
  String get aiExamTypeShort => 'Short answer';

  @override
  String get aiExamTypeEssay => 'Essay';

  @override
  String get aiYourQuestion => 'Your question';

  @override
  String get aiCopyText => 'Copy';

  @override
  String get aiCopied => 'Copied';

  @override
  String get aiAnswerTruncated => 'The answer was long, so it may end early.';

  @override
  String get aiDownloadPdf => 'Download PDF';

  @override
  String get aiPdfFailed => 'Couldn\'t create the PDF. Please try again.';

  @override
  String get aiPdfSummary => 'Summary';

  @override
  String get aiPdfFlashcards => 'Flashcards';

  @override
  String get aiPdfQuestions => 'Questions';

  @override
  String get aiPdfAnswer => 'Answer';

  @override
  String get aiPdfAnswerKey => 'Answer key';

  @override
  String get aiPdfExplanation => 'Why';

  @override
  String aiPdfPage(int page, int total) {
    return 'Page $page of $total';
  }

  @override
  String get homeSkillsBannerTitle => 'Learn a new skill';

  @override
  String get homeSkillsBannerSubtitle =>
      'Build your own course and track every lesson.';

  @override
  String get skillsTitle => 'My skills';

  @override
  String get skillsNewSkill => 'New skill';

  @override
  String get skillsHeroTitle => 'Learn something new';

  @override
  String get skillsHeroSubtitle =>
      'Turn any skill into a course with lessons, a schedule and AI help.';

  @override
  String skillsActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count skills',
      one: '1 skill',
      zero: 'No skills yet',
    );
    return '$_temp0';
  }

  @override
  String get skillsEmptyTitle => 'No skills yet';

  @override
  String get skillsEmptyDescription =>
      'Add something you want to learn, like guitar, drawing or coding, then split it into lessons.';

  @override
  String get skillsCreateSkill => 'Add skill';

  @override
  String get skillsEditSkill => 'Edit skill';

  @override
  String get skillsEditorSubtitle =>
      'Name the skill, describe your goal and pick a look.';

  @override
  String get skillsNameLabel => 'Skill name';

  @override
  String get skillsNameHint => 'e.g. Guitar';

  @override
  String get skillsDescriptionLabel => 'Your goal (optional)';

  @override
  String get skillsDescriptionHint => 'Play five songs by the summer';

  @override
  String get skillsCreateSuccess => 'Skill added.';

  @override
  String get skillsArchiveTitle => 'Archive skill?';

  @override
  String skillsArchiveMessage(String name) {
    return '“$name” will be removed from your skills.';
  }

  @override
  String get skillsIntroTitle => 'Learn a new skill';

  @override
  String get skillsIntroBody =>
      'Pick anything you want to learn and build a course around it.';

  @override
  String get skillsIntroLessons =>
      'Split it into lessons and tick them off one by one.';

  @override
  String get skillsIntroSchedule => 'Plan study sessions and get reminders.';

  @override
  String get skillsIntroAi =>
      'Use AI Studio to summarise, explain and quiz yourself.';

  @override
  String get skillsIntroPoints =>
      'Earn points for every lesson and session you finish.';

  @override
  String get skillsIntroStart => 'Get started';

  @override
  String get skillsLessonsHeader => 'Lessons';

  @override
  String get skillsLessonsSubtitle =>
      'Break the skill into small lessons and tick each one off.';

  @override
  String get skillsAddLesson => 'Add lesson';

  @override
  String get skillsAddFirstLesson => 'Add your first lesson';

  @override
  String get skillsNoLessonsTitle => 'No lessons yet';

  @override
  String get skillsNoLessonsDescription =>
      'Add the first lesson you want to learn.';

  @override
  String get skillsLessonTitleLabel => 'Lesson title';

  @override
  String get skillsLessonsDone => 'Lessons done';

  @override
  String get skillsAiToolsTitle => 'Learn with AI';

  @override
  String get skillsAiToolsSubtitle => 'Pick a tool to use with this skill.';

  @override
  String pointsEarnedToast(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: 'You earned $points points',
      one: 'You earned 1 point',
    );
    return '$_temp0';
  }

  @override
  String get homeChildrenBannerTitle => 'Follow your children';

  @override
  String get homeChildrenBannerSubtitle =>
      'Subjects, a weekly timetable and follow-up for each child.';

  @override
  String get childrenTitle => 'My children';

  @override
  String get childrenHeroTitle => 'Follow your children\'s studies';

  @override
  String get childrenHeroSubtitle =>
      'Add each child with their subjects and weekly timetable, then see how well they keep it.';

  @override
  String childrenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count children',
      one: '1 child',
      zero: 'No children yet',
    );
    return '$_temp0';
  }

  @override
  String get childrenAdd => 'Add child';

  @override
  String get childrenEmptyTitle => 'No children yet';

  @override
  String get childrenEmptyDescription =>
      'Add your child to organize their subjects, lessons and study time.';

  @override
  String get childrenLoadErrorTitle => 'Couldn\'t load this page';

  @override
  String get childrenEditorAddTitle => 'Add a child';

  @override
  String get childrenEditorEditTitle => 'Edit child';

  @override
  String get childrenNameLabel => 'Name';

  @override
  String get childrenNameHint => 'e.g. Sara';

  @override
  String get childrenNameRequired => 'Enter the child\'s name';

  @override
  String get childrenGradeLabel => 'Grade (optional)';

  @override
  String get childrenGradeHint => 'e.g. Grade 4';

  @override
  String get childrenColorLabel => 'Color';

  @override
  String childrenCreated(String name) {
    return '$name was added';
  }

  @override
  String get childrenUpdated => 'Changes saved';

  @override
  String childrenRemoveTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get childrenRemoveMessage =>
      'Their subjects are archived and their sessions and reminders stop.';

  @override
  String get childrenRemove => 'Remove';

  @override
  String childrenRemoved(String name) {
    return '$name was removed';
  }

  @override
  String childrenSubjectsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subjects',
      one: '1 subject',
      zero: 'No subjects',
    );
    return '$_temp0';
  }

  @override
  String get childTabSubjects => 'Subjects';

  @override
  String get childTabSchedule => 'Timetable';

  @override
  String get childTabProgress => 'Follow-up';

  @override
  String get childSubjectsEmptyTitle => 'No subjects yet';

  @override
  String childSubjectsEmptyDescription(String name) {
    return 'Add $name\'s school subjects to plan their study.';
  }

  @override
  String get childAddSubject => 'Add subject';

  @override
  String get childSubjectNameLabel => 'Subject name';

  @override
  String get childSubjectNameHint => 'e.g. Math';

  @override
  String get childSubjectAdded => 'Subject added';

  @override
  String get childScheduleEmptyTitle => 'The timetable is empty';

  @override
  String get childScheduleEmptyDescription =>
      'Add study sessions and lessons for each day of the week.';

  @override
  String get childScheduleNeedsSubject =>
      'Add a subject first, then build the timetable.';

  @override
  String get childAddEntry => 'Add to timetable';

  @override
  String get childEntryStudy => 'Study';

  @override
  String get childEntryLesson => 'Lesson';

  @override
  String get childEntryTypeLabel => 'Type';

  @override
  String get childEntryLocationLabel => 'Place (optional)';

  @override
  String get childEntryLocationHint => 'e.g. Center, online';

  @override
  String get childEntryTeacherLabel => 'Teacher (optional)';

  @override
  String get childEntryTeacherHint => 'Teacher\'s name';

  @override
  String get childEntryAdded => 'Added to the timetable';

  @override
  String get childEntryUpdated => 'Timetable updated';

  @override
  String get childEntryDeleteTitle => 'Delete from the timetable?';

  @override
  String childEntryDeleteMessage(String title) {
    return '\"$title\" will be removed from every week.';
  }

  @override
  String get childEntryDeleted => 'Removed from the timetable';

  @override
  String get childFreeDay => 'Free day';

  @override
  String get childProgressWeekTitle => 'Last 7 days';

  @override
  String childProgressSummary(int completed, int expected) {
    return '$completed of $expected sessions done';
  }

  @override
  String get childProgressNoData => 'No sessions were due in the last 7 days.';

  @override
  String get childProgressDone => 'Done';

  @override
  String get childProgressMissed => 'Missed';

  @override
  String get childTodayTitle => 'Today';

  @override
  String get childTodayEmpty => 'Nothing planned for today.';

  @override
  String get childMarkDone => 'Mark done';

  @override
  String get childMarkedDone => 'Marked as done';

  @override
  String get childMarkDoneNotYet => 'You can mark it once it starts.';

  @override
  String get aiAnswerDisclaimer =>
      'This answer was generated by AI and may contain mistakes. Check the steps and the final result before relying on it.';
}
