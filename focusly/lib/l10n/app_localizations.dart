import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// Native name of this locale, shown in the language picker
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageName;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get commonNext;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get commonConfirm;

  /// No description provided for @commonLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get commonLoading;

  /// No description provided for @commonError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get commonError;

  /// No description provided for @commonSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get commonSearch;

  /// No description provided for @commonAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get commonAdd;

  /// No description provided for @commonYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get commonYes;

  /// No description provided for @commonNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get commonNo;

  /// No description provided for @commonOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// No description provided for @commonSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get commonSkip;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsLanguageSection.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageSection;

  /// No description provided for @settingsLanguageTile.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get settingsLanguageTile;

  /// No description provided for @languageSystemDefault.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get languageSystemDefault;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @settingsAccountSection.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccountSection;

  /// No description provided for @settingsEditProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get settingsEditProfile;

  /// No description provided for @settingsAiNotes.
  ///
  /// In en, this message translates to:
  /// **'AI Studio'**
  String get settingsAiNotes;

  /// No description provided for @settingsNotificationsSection.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotificationsSection;

  /// No description provided for @settingsStudyReminders.
  ///
  /// In en, this message translates to:
  /// **'Study reminders'**
  String get settingsStudyReminders;

  /// No description provided for @settingsStreakAlerts.
  ///
  /// In en, this message translates to:
  /// **'Streak alerts'**
  String get settingsStreakAlerts;

  /// No description provided for @settingsProductUpdates.
  ///
  /// In en, this message translates to:
  /// **'Product updates'**
  String get settingsProductUpdates;

  /// No description provided for @settingsNotificationsSaved.
  ///
  /// In en, this message translates to:
  /// **'Notification preferences saved'**
  String get settingsNotificationsSaved;

  /// No description provided for @settingsFocusSection.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get settingsFocusSection;

  /// No description provided for @plannerSetDate.
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get plannerSetDate;

  /// No description provided for @plannerRecurrence.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get plannerRecurrence;

  /// No description provided for @plannerRecurrenceOnce.
  ///
  /// In en, this message translates to:
  /// **'Once'**
  String get plannerRecurrenceOnce;

  /// No description provided for @plannerRecurrenceDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get plannerRecurrenceDaily;

  /// No description provided for @plannerRecurrenceWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get plannerRecurrenceWeekly;

  /// No description provided for @plannerRecurrenceDaysLabel.
  ///
  /// In en, this message translates to:
  /// **'Repeat on'**
  String get plannerRecurrenceDaysLabel;

  /// No description provided for @plannerRecurrenceEndLabel.
  ///
  /// In en, this message translates to:
  /// **'Repeat until'**
  String get plannerRecurrenceEndLabel;

  /// No description provided for @plannerRecurrenceEndNever.
  ///
  /// In en, this message translates to:
  /// **'No end date'**
  String get plannerRecurrenceEndNever;

  /// No description provided for @plannerRecurrenceEndClear.
  ///
  /// In en, this message translates to:
  /// **'Clear end date'**
  String get plannerRecurrenceEndClear;

  /// No description provided for @subjectsStudyScheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Study schedule'**
  String get subjectsStudyScheduleTitle;

  /// No description provided for @subjectsAddStudySchedule.
  ///
  /// In en, this message translates to:
  /// **'Add study schedule'**
  String get subjectsAddStudySchedule;

  /// No description provided for @subjectsStudyScheduleEmpty.
  ///
  /// In en, this message translates to:
  /// **'No study schedule yet'**
  String get subjectsStudyScheduleEmpty;

  /// No description provided for @authRememberMe.
  ///
  /// In en, this message translates to:
  /// **'Keep me signed in'**
  String get authRememberMe;

  /// No description provided for @settingsFocusMode.
  ///
  /// In en, this message translates to:
  /// **'Focus mode'**
  String get settingsFocusMode;

  /// No description provided for @settingsFocusModeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Reduce non-essential notifications'**
  String get settingsFocusModeSubtitle;

  /// No description provided for @settingsActiveDevices.
  ///
  /// In en, this message translates to:
  /// **'Active devices'**
  String get settingsActiveDevices;

  /// No description provided for @settingsThisDevice.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get settingsThisDevice;

  /// No description provided for @settingsOtherDevice.
  ///
  /// In en, this message translates to:
  /// **'Other device'**
  String get settingsOtherDevice;

  /// No description provided for @settingsDangerZone.
  ///
  /// In en, this message translates to:
  /// **'Danger zone'**
  String get settingsDangerZone;

  /// No description provided for @settingsLogOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get settingsLogOut;

  /// No description provided for @settingsDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get settingsDeleteAccount;

  /// No description provided for @settingsDeleteAccountConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account?'**
  String get settingsDeleteAccountConfirmTitle;

  /// No description provided for @settingsDeleteAccountConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently removes your data. Type DELETE to confirm.'**
  String get settingsDeleteAccountConfirmBody;

  /// No description provided for @homeNavHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeNavHome;

  /// No description provided for @homeNavSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get homeNavSchedule;

  /// No description provided for @homeNavFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get homeNavFocus;

  /// No description provided for @homeNavStats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get homeNavStats;

  /// No description provided for @homeNavProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get homeNavProfile;

  /// No description provided for @homeNavPlanner.
  ///
  /// In en, this message translates to:
  /// **'Planner'**
  String get homeNavPlanner;

  /// No description provided for @homeDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get homeDefaultName;

  /// No description provided for @homeGreetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good Morning'**
  String get homeGreetingMorning;

  /// No description provided for @homeGreetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good Afternoon'**
  String get homeGreetingAfternoon;

  /// No description provided for @homeGreetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good Evening'**
  String get homeGreetingEvening;

  /// No description provided for @homeGreetingName.
  ///
  /// In en, this message translates to:
  /// **'Hey {name} 👋'**
  String homeGreetingName(String name);

  /// No description provided for @homeSubjectsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Subjects'**
  String get homeSubjectsTitle;

  /// No description provided for @homeSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get homeSeeAll;

  /// No description provided for @homeDashboardLoadErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not load your dashboard'**
  String get homeDashboardLoadErrorTitle;

  /// No description provided for @homeNoSubjectsTitle.
  ///
  /// In en, this message translates to:
  /// **'No subjects yet'**
  String get homeNoSubjectsTitle;

  /// No description provided for @homeNoSubjectsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create your first subject to make the home screen useful and alive.'**
  String get homeNoSubjectsSubtitle;

  /// No description provided for @homeCreateSubject.
  ///
  /// In en, this message translates to:
  /// **'Create Subject'**
  String get homeCreateSubject;

  /// No description provided for @homeSubjectTargetMinutesDaily.
  ///
  /// In en, this message translates to:
  /// **'· {minutes}m/day'**
  String homeSubjectTargetMinutesDaily(int minutes);

  /// No description provided for @homeSubjectTargetMinutesWeekly.
  ///
  /// In en, this message translates to:
  /// **'· {minutes}m/week'**
  String homeSubjectTargetMinutesWeekly(int minutes);

  /// No description provided for @homeStudyOverview.
  ///
  /// In en, this message translates to:
  /// **'Study overview'**
  String get homeStudyOverview;

  /// No description provided for @homeOverallProgress.
  ///
  /// In en, this message translates to:
  /// **'Overall progress'**
  String get homeOverallProgress;

  /// No description provided for @homeOverviewLoading.
  ///
  /// In en, this message translates to:
  /// **'Pulling your subjects and targets…'**
  String get homeOverviewLoading;

  /// No description provided for @homeOverviewEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add subjects to start tracking progress.'**
  String get homeOverviewEmpty;

  /// No description provided for @homeSubjectsCompleted.
  ///
  /// In en, this message translates to:
  /// **'{completed} of {total} subjects completed'**
  String homeSubjectsCompleted(int completed, int total);

  /// No description provided for @homeFocusedToday.
  ///
  /// In en, this message translates to:
  /// **'focused today'**
  String get homeFocusedToday;

  /// No description provided for @homeSessionsLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{session} other{sessions}}'**
  String homeSessionsLabel(int count);

  /// No description provided for @homeStartFocus.
  ///
  /// In en, this message translates to:
  /// **'Start Focus'**
  String get homeStartFocus;

  /// No description provided for @homeDayStreak.
  ///
  /// In en, this message translates to:
  /// **'Day streak'**
  String get homeDayStreak;

  /// No description provided for @homeDailyTarget.
  ///
  /// In en, this message translates to:
  /// **'Daily target'**
  String get homeDailyTarget;

  /// No description provided for @homeSubjectsStat.
  ///
  /// In en, this message translates to:
  /// **'Subjects'**
  String get homeSubjectsStat;

  /// No description provided for @homeUpcomingToday.
  ///
  /// In en, this message translates to:
  /// **'Upcoming today'**
  String get homeUpcomingToday;

  /// No description provided for @homeToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get homeToday;

  /// No description provided for @homeQuickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get homeQuickActions;

  /// No description provided for @homeQuickFocusLabel.
  ///
  /// In en, this message translates to:
  /// **'Start Focus'**
  String get homeQuickFocusLabel;

  /// No description provided for @homeQuickFocusSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pomodoro timer'**
  String get homeQuickFocusSubtitle;

  /// No description provided for @homeQuickAddTaskLabel.
  ///
  /// In en, this message translates to:
  /// **'Add Study'**
  String get homeQuickAddTaskLabel;

  /// No description provided for @homeQuickAddTaskSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Plan your day'**
  String get homeQuickAddTaskSubtitle;

  /// No description provided for @homeQuickScheduleLabel.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get homeQuickScheduleLabel;

  /// No description provided for @homeQuickScheduleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Study sessions'**
  String get homeQuickScheduleSubtitle;

  /// No description provided for @homeQuickAiNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'AI Studio'**
  String get homeQuickAiNotesLabel;

  /// No description provided for @homeQuickAiNotesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Summaries, quizzes and more'**
  String get homeQuickAiNotesSubtitle;

  /// No description provided for @onboardingSlide1Title.
  ///
  /// In en, this message translates to:
  /// **'Organize Your\nStudy Life'**
  String get onboardingSlide1Title;

  /// No description provided for @onboardingSlide1Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage subjects, schedules, tasks, and exams all in one place. Stay on top of every deadline.'**
  String get onboardingSlide1Subtitle;

  /// No description provided for @onboardingSlide2Title.
  ///
  /// In en, this message translates to:
  /// **'Deep Focus\nSessions'**
  String get onboardingSlide2Title;

  /// No description provided for @onboardingSlide2Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Use the Pomodoro timer to build laser-sharp focus. Track your study hours and build streaks.'**
  String get onboardingSlide2Subtitle;

  /// No description provided for @onboardingSlide3Title.
  ///
  /// In en, this message translates to:
  /// **'AI-Powered\nStudy Notes'**
  String get onboardingSlide3Title;

  /// No description provided for @onboardingSlide3Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Upload a lecture PDF and let AI turn it into a summary, flashcards, and practice questions.'**
  String get onboardingSlide3Subtitle;

  /// No description provided for @onboardingGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get onboardingGetStarted;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Study smarter. Stay focused.'**
  String get splashTagline;

  /// No description provided for @aiNotesTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Studio'**
  String get aiNotesTitle;

  /// No description provided for @aiStudyPack.
  ///
  /// In en, this message translates to:
  /// **'Study Pack'**
  String get aiStudyPack;

  /// No description provided for @aiNotesStudio.
  ///
  /// In en, this message translates to:
  /// **'AI Studio'**
  String get aiNotesStudio;

  /// No description provided for @aiNotesStudioSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Summaries, exams, quizzes and explanations from your own notes'**
  String get aiNotesStudioSubtitle;

  /// No description provided for @aiSubjectName.
  ///
  /// In en, this message translates to:
  /// **'Subject: {subject}'**
  String aiSubjectName(String subject);

  /// No description provided for @aiPacksCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 result} other{{count} results}}'**
  String aiPacksCount(int count);

  /// No description provided for @aiYourSubject.
  ///
  /// In en, this message translates to:
  /// **'Your subject'**
  String get aiYourSubject;

  /// No description provided for @aiSubjectLabel.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get aiSubjectLabel;

  /// No description provided for @aiBrowsePacksTitle.
  ///
  /// In en, this message translates to:
  /// **'Show results for'**
  String get aiBrowsePacksTitle;

  /// No description provided for @aiBrowsePacksSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a subject to review AI summaries, flashcards, and quiz questions generated from your materials.'**
  String get aiBrowsePacksSubtitle;

  /// No description provided for @aiRecentPacksTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent study packs'**
  String get aiRecentPacksTitle;

  /// No description provided for @aiRecentPacksSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Open any pack to review the summary, flashcards, and practice questions. Swipe or tap delete to remove one.'**
  String get aiRecentPacksSubtitle;

  /// No description provided for @aiNoSubjectsMessage.
  ///
  /// In en, this message translates to:
  /// **'Create a subject first, then generate AI notes for it.'**
  String get aiNoSubjectsMessage;

  /// No description provided for @aiGoToSubjects.
  ///
  /// In en, this message translates to:
  /// **'Go to Subjects'**
  String get aiGoToSubjects;

  /// No description provided for @aiNoNotesYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get aiNoNotesYet;

  /// No description provided for @aiNoNotesYetHint.
  ///
  /// In en, this message translates to:
  /// **'Pick an action above and add your notes, a PDF or a lesson recording.'**
  String get aiNoNotesYetHint;

  /// No description provided for @aiDeletePackTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this result?'**
  String get aiDeletePackTitle;

  /// No description provided for @aiDeletePackMessage.
  ///
  /// In en, this message translates to:
  /// **'This permanently removes this result and everything in it.'**
  String get aiDeletePackMessage;

  /// No description provided for @aiDeletePackTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete result'**
  String get aiDeletePackTooltip;

  /// No description provided for @aiCardsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} card} other{{count} cards}}'**
  String aiCardsCount(int count);

  /// No description provided for @aiQuestionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} question} other{{count} questions}}'**
  String aiQuestionsCount(int count);

  /// No description provided for @aiReadyToReview.
  ///
  /// In en, this message translates to:
  /// **'Ready to review'**
  String get aiReadyToReview;

  /// No description provided for @aiMinRead.
  ///
  /// In en, this message translates to:
  /// **'~{minutes} min read'**
  String aiMinRead(int minutes);

  /// No description provided for @aiSections.
  ///
  /// In en, this message translates to:
  /// **'Sections'**
  String get aiSections;

  /// No description provided for @aiCards.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get aiCards;

  /// No description provided for @aiQuiz.
  ///
  /// In en, this message translates to:
  /// **'Quiz'**
  String get aiQuiz;

  /// No description provided for @aiTabSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get aiTabSummary;

  /// No description provided for @aiTabCards.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get aiTabCards;

  /// No description provided for @aiTabQuiz.
  ///
  /// In en, this message translates to:
  /// **'Quiz'**
  String get aiTabQuiz;

  /// No description provided for @aiSectionLabel.
  ///
  /// In en, this message translates to:
  /// **'Section {number}'**
  String aiSectionLabel(int number);

  /// No description provided for @aiNoSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'No summary yet'**
  String get aiNoSummaryTitle;

  /// No description provided for @aiNoSummaryMessage.
  ///
  /// In en, this message translates to:
  /// **'Your AI summary will appear here once generated.'**
  String get aiNoSummaryMessage;

  /// No description provided for @aiNoFlashcardsTitle.
  ///
  /// In en, this message translates to:
  /// **'No flashcards yet'**
  String get aiNoFlashcardsTitle;

  /// No description provided for @aiNoFlashcardsMessage.
  ///
  /// In en, this message translates to:
  /// **'Flashcards will show up here once your pack is ready.'**
  String get aiNoFlashcardsMessage;

  /// No description provided for @aiNoQuestionsTitle.
  ///
  /// In en, this message translates to:
  /// **'No quiz questions yet'**
  String get aiNoQuestionsTitle;

  /// No description provided for @aiNoQuestionsMessage.
  ///
  /// In en, this message translates to:
  /// **'Practice questions will appear here once generated.'**
  String get aiNoQuestionsMessage;

  /// No description provided for @aiCardCounter.
  ///
  /// In en, this message translates to:
  /// **'Card {current} of {total}'**
  String aiCardCounter(int current, int total);

  /// No description provided for @aiQuestion.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get aiQuestion;

  /// No description provided for @aiAnswer.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get aiAnswer;

  /// No description provided for @aiTapToRevealAnswer.
  ///
  /// In en, this message translates to:
  /// **'Tap to reveal answer'**
  String get aiTapToRevealAnswer;

  /// No description provided for @aiTapToHideAnswer.
  ///
  /// In en, this message translates to:
  /// **'Tap to hide answer'**
  String get aiTapToHideAnswer;

  /// No description provided for @aiPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get aiPrevious;

  /// No description provided for @aiShowAnswer.
  ///
  /// In en, this message translates to:
  /// **'Show answer'**
  String get aiShowAnswer;

  /// No description provided for @aiHideAnswer.
  ///
  /// In en, this message translates to:
  /// **'Hide answer'**
  String get aiHideAnswer;

  /// No description provided for @aiNoAnswerAvailable.
  ///
  /// In en, this message translates to:
  /// **'No answer available.'**
  String get aiNoAnswerAvailable;

  /// No description provided for @analyticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get analyticsTitle;

  /// No description provided for @analyticsFocusTrend.
  ///
  /// In en, this message translates to:
  /// **'Focus Trend'**
  String get analyticsFocusTrend;

  /// No description provided for @analyticsBySubject.
  ///
  /// In en, this message translates to:
  /// **'By Subject'**
  String get analyticsBySubject;

  /// No description provided for @analyticsPerformanceScore.
  ///
  /// In en, this message translates to:
  /// **'Performance Score'**
  String get analyticsPerformanceScore;

  /// No description provided for @analyticsTotalFocusTime.
  ///
  /// In en, this message translates to:
  /// **'Total Focus Time'**
  String get analyticsTotalFocusTime;

  /// No description provided for @analyticsMinutesTotal.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes total'**
  String analyticsMinutesTotal(int minutes);

  /// No description provided for @analyticsSessionsLabel.
  ///
  /// In en, this message translates to:
  /// **'sessions'**
  String get analyticsSessionsLabel;

  /// No description provided for @analyticsDurationHours.
  ///
  /// In en, this message translates to:
  /// **'{hours}h'**
  String analyticsDurationHours(int hours);

  /// No description provided for @analyticsDurationHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours}h {minutes}m'**
  String analyticsDurationHoursMinutes(int hours, int minutes);

  /// No description provided for @analyticsDurationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m'**
  String analyticsDurationMinutes(int minutes);

  /// No description provided for @analyticsMinutesShort.
  ///
  /// In en, this message translates to:
  /// **'{minutes} m'**
  String analyticsMinutesShort(int minutes);

  /// No description provided for @analyticsPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String analyticsPercent(int percent);

  /// No description provided for @analyticsTasksDone.
  ///
  /// In en, this message translates to:
  /// **'Tasks Done'**
  String get analyticsTasksDone;

  /// No description provided for @analyticsDailyAvg.
  ///
  /// In en, this message translates to:
  /// **'Daily Avg'**
  String get analyticsDailyAvg;

  /// No description provided for @analyticsScore.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get analyticsScore;

  /// No description provided for @analyticsUnlockDeeperInsights.
  ///
  /// In en, this message translates to:
  /// **'Unlock deeper insights'**
  String get analyticsUnlockDeeperInsights;

  /// No description provided for @analyticsUnlockFullInsights.
  ///
  /// In en, this message translates to:
  /// **'Unlock Full Insights'**
  String get analyticsUnlockFullInsights;

  /// No description provided for @analyticsReturnToCurrentWeek.
  ///
  /// In en, this message translates to:
  /// **'Return to current week'**
  String get analyticsReturnToCurrentWeek;

  /// No description provided for @analyticsRangeWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get analyticsRangeWeek;

  /// No description provided for @analyticsRangeMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get analyticsRangeMonth;

  /// No description provided for @analyticsRangeYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get analyticsRangeYear;

  /// No description provided for @analyticsPerformance.
  ///
  /// In en, this message translates to:
  /// **'Performance'**
  String get analyticsPerformance;

  /// No description provided for @analyticsSessions.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get analyticsSessions;

  /// No description provided for @analyticsFocusMin.
  ///
  /// In en, this message translates to:
  /// **'Focus min'**
  String get analyticsFocusMin;

  /// No description provided for @analyticsNoSubjectData.
  ///
  /// In en, this message translates to:
  /// **'No subject data for this range.'**
  String get analyticsNoSubjectData;

  /// No description provided for @authLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome\nBack'**
  String get authLoginTitle;

  /// No description provided for @authLoginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Login to continue your focus journey.'**
  String get authLoginSubtitle;

  /// No description provided for @authRegisterTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get authRegisterTitle;

  /// No description provided for @authRegisterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Start your journey to academic excellence'**
  String get authRegisterSubtitle;

  /// No description provided for @authEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmailLabel;

  /// No description provided for @authEmailHint.
  ///
  /// In en, this message translates to:
  /// **'your@email.com'**
  String get authEmailHint;

  /// No description provided for @authEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get authEmailRequired;

  /// No description provided for @authEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get authEmailInvalid;

  /// No description provided for @authPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPasswordLabel;

  /// No description provided for @authPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get authPasswordRequired;

  /// No description provided for @authPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get authPasswordTooShort;

  /// No description provided for @authFullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get authFullNameLabel;

  /// No description provided for @authFullNameHint.
  ///
  /// In en, this message translates to:
  /// **'John Doe'**
  String get authFullNameHint;

  /// No description provided for @authNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your name'**
  String get authNameRequired;

  /// No description provided for @authConfirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get authConfirmPasswordLabel;

  /// No description provided for @authConfirmPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Repeat your password'**
  String get authConfirmPasswordHint;

  /// No description provided for @authPasswordsMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get authPasswordsMismatch;

  /// No description provided for @authForgotPasswordLink.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get authForgotPasswordLink;

  /// No description provided for @authSignInButton.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get authSignInButton;

  /// No description provided for @authNoAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? '**
  String get authNoAccountPrompt;

  /// No description provided for @authSignUpLink.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get authSignUpLink;

  /// No description provided for @authHaveAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? '**
  String get authHaveAccountPrompt;

  /// No description provided for @authSignInLink.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get authSignInLink;

  /// No description provided for @authCreateAccountButton.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get authCreateAccountButton;

  /// No description provided for @authContinueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get authContinueWithGoogle;

  /// No description provided for @authOrDivider.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get authOrDivider;

  /// No description provided for @authForgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset\nPassword 🔑'**
  String get authForgotPasswordTitle;

  /// No description provided for @authForgotPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the email address associated with your account and we\'ll send you a one-time code to reset your password.'**
  String get authForgotPasswordSubtitle;

  /// No description provided for @authSendResetLinkButton.
  ///
  /// In en, this message translates to:
  /// **'Send Reset Link'**
  String get authSendResetLinkButton;

  /// No description provided for @authSendResetOtpButton.
  ///
  /// In en, this message translates to:
  /// **'Send verification code'**
  String get authSendResetOtpButton;

  /// No description provided for @authCheckEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Check Your Email'**
  String get authCheckEmailTitle;

  /// No description provided for @authResetLinkSentTo.
  ///
  /// In en, this message translates to:
  /// **'We\'ve sent a password reset link to\n{email}'**
  String authResetLinkSentTo(String email);

  /// No description provided for @authBackToSignInButton.
  ///
  /// In en, this message translates to:
  /// **'Back to Sign In'**
  String get authBackToSignInButton;

  /// No description provided for @authOtpAppBar.
  ///
  /// In en, this message translates to:
  /// **'Enter verification code'**
  String get authOtpAppBar;

  /// No description provided for @authOtpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit code to\n{email}'**
  String authOtpSubtitle(String email);

  /// No description provided for @authOtpLabel.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get authOtpLabel;

  /// No description provided for @authOtpHint.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get authOtpHint;

  /// No description provided for @authOtpInvalidLength.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code'**
  String get authOtpInvalidLength;

  /// No description provided for @authOtpInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid or expired verification code.'**
  String get authOtpInvalid;

  /// No description provided for @authVerifyOtpButton.
  ///
  /// In en, this message translates to:
  /// **'Verify code'**
  String get authVerifyOtpButton;

  /// No description provided for @authResendOtpButton.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get authResendOtpButton;

  /// No description provided for @authResendOtpIn.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {seconds}s'**
  String authResendOtpIn(int seconds);

  /// No description provided for @authOtpResent.
  ///
  /// In en, this message translates to:
  /// **'A new verification code was sent.'**
  String get authOtpResent;

  /// No description provided for @authOtpResendError.
  ///
  /// In en, this message translates to:
  /// **'Could not resend the code right now.'**
  String get authOtpResendError;

  /// No description provided for @authResetPasswordAppBar.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get authResetPasswordAppBar;

  /// No description provided for @authResetPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a new password for your account.'**
  String get authResetPasswordSubtitle;

  /// No description provided for @authNewPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get authNewPasswordLabel;

  /// No description provided for @authNewPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get authNewPasswordHint;

  /// No description provided for @authPasswordMinLength.
  ///
  /// In en, this message translates to:
  /// **'Min 8 characters'**
  String get authPasswordMinLength;

  /// No description provided for @authUpdatePasswordButton.
  ///
  /// In en, this message translates to:
  /// **'Update password'**
  String get authUpdatePasswordButton;

  /// No description provided for @authPasswordUpdated.
  ///
  /// In en, this message translates to:
  /// **'Password updated. You can sign in now.'**
  String get authPasswordUpdated;

  /// No description provided for @authResetLinkInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid or expired reset session. Please request a new code.'**
  String get authResetLinkInvalid;

  /// No description provided for @authVerifyEmailAppBar.
  ///
  /// In en, this message translates to:
  /// **'Verify email'**
  String get authVerifyEmailAppBar;

  /// No description provided for @authEmailVerifiedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Email verified successfully!'**
  String get authEmailVerifiedSuccess;

  /// No description provided for @authContinueToLoginButton.
  ///
  /// In en, this message translates to:
  /// **'Continue to login'**
  String get authContinueToLoginButton;

  /// No description provided for @authVerifyFailed.
  ///
  /// In en, this message translates to:
  /// **'Verification link is invalid or expired.'**
  String get authVerifyFailed;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get notificationsMarkAllRead;

  /// No description provided for @notificationsDeleteAllShown.
  ///
  /// In en, this message translates to:
  /// **'Delete all shown'**
  String get notificationsDeleteAllShown;

  /// No description provided for @notificationsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your inbox is empty'**
  String get notificationsEmptyTitle;

  /// No description provided for @notificationsEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'We will notify you about your study progress.'**
  String get notificationsEmptySubtitle;

  /// No description provided for @notificationsDeleteAllTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete all notifications?'**
  String get notificationsDeleteAllTitle;

  /// No description provided for @notificationsDeleteAllMessage.
  ///
  /// In en, this message translates to:
  /// **'Each notification will be removed from your inbox.'**
  String get notificationsDeleteAllMessage;

  /// No description provided for @notificationsDeleteAllConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete all'**
  String get notificationsDeleteAllConfirm;

  /// No description provided for @plannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Planner'**
  String get plannerTitle;

  /// No description provided for @plannerTabTasks.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get plannerTabTasks;

  /// No description provided for @plannerTabRevisions.
  ///
  /// In en, this message translates to:
  /// **'Revisions'**
  String get plannerTabRevisions;

  /// No description provided for @plannerTabLectures.
  ///
  /// In en, this message translates to:
  /// **'Lectures'**
  String get plannerTabLectures;

  /// No description provided for @plannerTabExams.
  ///
  /// In en, this message translates to:
  /// **'Exams'**
  String get plannerTabExams;

  /// No description provided for @plannerEmptyTasks.
  ///
  /// In en, this message translates to:
  /// **'No tasks for this day.'**
  String get plannerEmptyTasks;

  /// No description provided for @plannerEmptyRevisions.
  ///
  /// In en, this message translates to:
  /// **'No revisions for this day.'**
  String get plannerEmptyRevisions;

  /// No description provided for @plannerEmptyLectures.
  ///
  /// In en, this message translates to:
  /// **'No lectures for this day.'**
  String get plannerEmptyLectures;

  /// No description provided for @plannerEmptyExams.
  ///
  /// In en, this message translates to:
  /// **'No exams for this day.'**
  String get plannerEmptyExams;

  /// No description provided for @plannerAddNewPlan.
  ///
  /// In en, this message translates to:
  /// **'Add New Plan'**
  String get plannerAddNewPlan;

  /// No description provided for @plannerCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get plannerCategory;

  /// No description provided for @plannerDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get plannerDetails;

  /// No description provided for @plannerTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get plannerTitleLabel;

  /// No description provided for @plannerTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Mathematics Chapter 3'**
  String get plannerTitleHint;

  /// No description provided for @plannerTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get plannerTitleRequired;

  /// No description provided for @plannerNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes (Optional)'**
  String get plannerNotesLabel;

  /// No description provided for @plannerNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Brief description...'**
  String get plannerNotesHint;

  /// No description provided for @plannerTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get plannerTime;

  /// No description provided for @plannerSetTime.
  ///
  /// In en, this message translates to:
  /// **'Set Time'**
  String get plannerSetTime;

  /// No description provided for @plannerSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get plannerSubject;

  /// No description provided for @plannerSubjectSelect.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get plannerSubjectSelect;

  /// No description provided for @plannerSubjectGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get plannerSubjectGeneral;

  /// No description provided for @plannerSavePlan.
  ///
  /// In en, this message translates to:
  /// **'Save Plan'**
  String get plannerSavePlan;

  /// No description provided for @plannerReminder.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get plannerReminder;

  /// No description provided for @plannerReminderOff.
  ///
  /// In en, this message translates to:
  /// **'No reminder'**
  String get plannerReminderOff;

  /// No description provided for @plannerReminderAtTime.
  ///
  /// In en, this message translates to:
  /// **'At time of event'**
  String get plannerReminderAtTime;

  /// No description provided for @plannerReminderMinutesBefore.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{1 minute before} other{{minutes} minutes before}}'**
  String plannerReminderMinutesBefore(int minutes);

  /// No description provided for @plannerReminderHourBefore.
  ///
  /// In en, this message translates to:
  /// **'1 hour before'**
  String get plannerReminderHourBefore;

  /// No description provided for @plannerReminderDayBefore.
  ///
  /// In en, this message translates to:
  /// **'1 day before'**
  String get plannerReminderDayBefore;

  /// No description provided for @plannerReminderNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'⏰ Reminder: {title}'**
  String plannerReminderNotificationTitle(String title);

  /// No description provided for @plannerReminderNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{Starts in 1 minute — get ready!} other{Starts in {minutes} minutes — get ready!}}'**
  String plannerReminderNotificationBody(int minutes);

  /// No description provided for @plannerDueNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'📚 {title}'**
  String plannerDueNotificationTitle(String title);

  /// No description provided for @plannerDueNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'It\'s study time — let\'s go! ✨'**
  String get plannerDueNotificationBody;

  /// No description provided for @plannerTypeTask.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get plannerTypeTask;

  /// No description provided for @plannerTypeRevision.
  ///
  /// In en, this message translates to:
  /// **'Revision'**
  String get plannerTypeRevision;

  /// No description provided for @plannerTypeLecture.
  ///
  /// In en, this message translates to:
  /// **'Lecture'**
  String get plannerTypeLecture;

  /// No description provided for @plannerTypeExam.
  ///
  /// In en, this message translates to:
  /// **'Exam'**
  String get plannerTypeExam;

  /// No description provided for @pomodoroFocusTimer.
  ///
  /// In en, this message translates to:
  /// **'Focus Timer'**
  String get pomodoroFocusTimer;

  /// No description provided for @pomodoroPhaseFocus.
  ///
  /// In en, this message translates to:
  /// **'FOCUS'**
  String get pomodoroPhaseFocus;

  /// No description provided for @pomodoroPhaseBreak.
  ///
  /// In en, this message translates to:
  /// **'BREAK'**
  String get pomodoroPhaseBreak;

  /// No description provided for @pomodoroPhaseReady.
  ///
  /// In en, this message translates to:
  /// **'READY'**
  String get pomodoroPhaseReady;

  /// No description provided for @pomodoroGeneralFocus.
  ///
  /// In en, this message translates to:
  /// **'General Focus'**
  String get pomodoroGeneralFocus;

  /// No description provided for @pomodoroGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get pomodoroGeneral;

  /// No description provided for @pomodoroFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get pomodoroFocus;

  /// No description provided for @pomodoroBreak.
  ///
  /// In en, this message translates to:
  /// **'Break'**
  String get pomodoroBreak;

  /// No description provided for @pomodoroBreakModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Break style'**
  String get pomodoroBreakModeLabel;

  /// No description provided for @pomodoroBreakModeCycles.
  ///
  /// In en, this message translates to:
  /// **'Repeating cycles'**
  String get pomodoroBreakModeCycles;

  /// No description provided for @pomodoroBreakModeMiddle.
  ///
  /// In en, this message translates to:
  /// **'Break in the middle'**
  String get pomodoroBreakModeMiddle;

  /// No description provided for @pomodoroBreakModeMiddleHint.
  ///
  /// In en, this message translates to:
  /// **'One break in the middle of the session; the rest is split into two study blocks.'**
  String get pomodoroBreakModeMiddleHint;

  /// No description provided for @pomodoroMinutesShort.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m'**
  String pomodoroMinutesShort(int minutes);

  /// No description provided for @pomodoroMinutesUnit.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String pomodoroMinutesUnit(int minutes);

  /// No description provided for @pomodoroStartSession.
  ///
  /// In en, this message translates to:
  /// **'Start Session'**
  String get pomodoroStartSession;

  /// No description provided for @pomodoroStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get pomodoroStop;

  /// No description provided for @pomodoroResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get pomodoroResume;

  /// No description provided for @pomodoroPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pomodoroPause;

  /// No description provided for @pomodoroSessionSetup.
  ///
  /// In en, this message translates to:
  /// **'Session Setup'**
  String get pomodoroSessionSetup;

  /// No description provided for @pomodoroSessionLength.
  ///
  /// In en, this message translates to:
  /// **'Session'**
  String get pomodoroSessionLength;

  /// No description provided for @pomodoroSessionProgress.
  ///
  /// In en, this message translates to:
  /// **'{done}/{total} min'**
  String pomodoroSessionProgress(int done, int total);

  /// No description provided for @pomodoroBreakStartTitle.
  ///
  /// In en, this message translates to:
  /// **'Break time'**
  String get pomodoroBreakStartTitle;

  /// No description provided for @pomodoroBreakStartBody.
  ///
  /// In en, this message translates to:
  /// **'Step away and recharge.'**
  String get pomodoroBreakStartBody;

  /// No description provided for @pomodoroFocusStartTitle.
  ///
  /// In en, this message translates to:
  /// **'Back to focus'**
  String get pomodoroFocusStartTitle;

  /// No description provided for @pomodoroFocusStartBody.
  ///
  /// In en, this message translates to:
  /// **'Break\'s over — keep studying.'**
  String get pomodoroFocusStartBody;

  /// No description provided for @pomodoroSessionDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Session complete!'**
  String get pomodoroSessionDoneTitle;

  /// No description provided for @pomodoroSessionDoneBody.
  ///
  /// In en, this message translates to:
  /// **'You finished your full focus session.'**
  String get pomodoroSessionDoneBody;

  /// No description provided for @pomodoroLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get pomodoroLocked;

  /// No description provided for @pomodoroSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get pomodoroSubject;

  /// No description provided for @pomodoroFocusTime.
  ///
  /// In en, this message translates to:
  /// **'Focus Time'**
  String get pomodoroFocusTime;

  /// No description provided for @pomodoroSessions.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get pomodoroSessions;

  /// No description provided for @pomodoroTodaysSessions.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Sessions'**
  String get pomodoroTodaysSessions;

  /// No description provided for @pomodoroSessionsTotal.
  ///
  /// In en, this message translates to:
  /// **'{count} total'**
  String pomodoroSessionsTotal(int count);

  /// No description provided for @pomodoroNoSessionsToday.
  ///
  /// In en, this message translates to:
  /// **'No sessions yet today'**
  String get pomodoroNoSessionsToday;

  /// No description provided for @pomodoroSessionMinutesStatus.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min · {status}'**
  String pomodoroSessionMinutesStatus(int minutes, String status);

  /// No description provided for @pomodoroStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get pomodoroStatusCompleted;

  /// No description provided for @pomodoroStatusAborted.
  ///
  /// In en, this message translates to:
  /// **'Aborted'**
  String get pomodoroStatusAborted;

  /// No description provided for @pomodoroStatusPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get pomodoroStatusPaused;

  /// No description provided for @pomodoroStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get pomodoroStatusActive;

  /// No description provided for @pomodoroHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Focus History'**
  String get pomodoroHistoryTitle;

  /// No description provided for @pomodoroHistoryLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load session history.'**
  String get pomodoroHistoryLoadError;

  /// No description provided for @pomodoroHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No focus sessions in the last 30 days.'**
  String get pomodoroHistoryEmpty;

  /// No description provided for @pomodoroMinutesFocus.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min focus'**
  String pomodoroMinutesFocus(int minutes);

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @profileSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get profileSettings;

  /// No description provided for @profileSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage account actions and preferences.'**
  String get profileSettingsSubtitle;

  /// No description provided for @profileOverviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get profileOverviewTitle;

  /// No description provided for @profileOverviewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A quick snapshot of your account and study pace.'**
  String get profileOverviewSubtitle;

  /// No description provided for @profileTotalPoints.
  ///
  /// In en, this message translates to:
  /// **'Total Points'**
  String get profileTotalPoints;

  /// No description provided for @profileCurrentStreak.
  ///
  /// In en, this message translates to:
  /// **'Current Streak'**
  String get profileCurrentStreak;

  /// No description provided for @profileStreakDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} day} other{{count} days}}'**
  String profileStreakDays(int count);

  /// No description provided for @profileFocusSessions.
  ///
  /// In en, this message translates to:
  /// **'Focus Sessions'**
  String get profileFocusSessions;

  /// No description provided for @profilePlanStatus.
  ///
  /// In en, this message translates to:
  /// **'Plan Status'**
  String get profilePlanStatus;

  /// No description provided for @profileFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get profileFree;

  /// No description provided for @profileAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get profileAccountTitle;

  /// No description provided for @profileAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Email, verification, coins, and sign out.'**
  String get profileAccountSubtitle;

  /// No description provided for @profileEmailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get profileEmailAddress;

  /// No description provided for @profileNoEmail.
  ///
  /// In en, this message translates to:
  /// **'No email available'**
  String get profileNoEmail;

  /// No description provided for @profileCurrentPlan.
  ///
  /// In en, this message translates to:
  /// **'Current Plan'**
  String get profileCurrentPlan;

  /// No description provided for @profileDailyPlanner.
  ///
  /// In en, this message translates to:
  /// **'Daily Planner'**
  String get profileDailyPlanner;

  /// No description provided for @profileDailyPlannerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tasks, revisions, lectures, and exams.'**
  String get profileDailyPlannerSubtitle;

  /// No description provided for @profileAiNotes.
  ///
  /// In en, this message translates to:
  /// **'AI Studio'**
  String get profileAiNotes;

  /// No description provided for @profileAiNotesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Generate summaries and flashcards.'**
  String get profileAiNotesSubtitle;

  /// No description provided for @profileLogout.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get profileLogout;

  /// No description provided for @profileLogoutSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out from this device.'**
  String get profileLogoutSubtitle;

  /// No description provided for @profileLogoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get profileLogoutTitle;

  /// No description provided for @profileLogoutMessage.
  ///
  /// In en, this message translates to:
  /// **'You will need to sign in again to access your study dashboard.'**
  String get profileLogoutMessage;

  /// No description provided for @profileFreePlan.
  ///
  /// In en, this message translates to:
  /// **'Free plan'**
  String get profileFreePlan;

  /// No description provided for @profileDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Zakerly Student'**
  String get profileDefaultName;

  /// No description provided for @profileVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get profileVerified;

  /// No description provided for @profileUnverified.
  ///
  /// In en, this message translates to:
  /// **'Unverified'**
  String get profileUnverified;

  /// No description provided for @profileHeroDescription.
  ///
  /// In en, this message translates to:
  /// **'Your account is ready for focused sessions, structured planning, and long-term progress tracking.'**
  String get profileHeroDescription;

  /// No description provided for @profileEditProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get profileEditProfile;

  /// No description provided for @profileEditProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Update your profile image, name, and security access.'**
  String get profileEditProfileSubtitle;

  /// No description provided for @profileVerification.
  ///
  /// In en, this message translates to:
  /// **'Verification'**
  String get profileVerification;

  /// No description provided for @profileVerificationPending.
  ///
  /// In en, this message translates to:
  /// **'Pending — verify to secure your account.'**
  String get profileVerificationPending;

  /// No description provided for @profileResend.
  ///
  /// In en, this message translates to:
  /// **'Resend'**
  String get profileResend;

  /// No description provided for @profileVerificationEmailSent.
  ///
  /// In en, this message translates to:
  /// **'Verification email sent. Check your inbox.'**
  String get profileVerificationEmailSent;

  /// No description provided for @profileVerificationEmailError.
  ///
  /// In en, this message translates to:
  /// **'Could not send the email. Please try again.'**
  String get profileVerificationEmailError;

  /// No description provided for @profilePhotoAccessBlocked.
  ///
  /// In en, this message translates to:
  /// **'Photo access is blocked. Please enable it from app settings.'**
  String get profilePhotoAccessBlocked;

  /// No description provided for @profilePhotoAccessRequired.
  ///
  /// In en, this message translates to:
  /// **'Photo access is required to choose an avatar.'**
  String get profilePhotoAccessRequired;

  /// No description provided for @profilePhotoLibraryError.
  ///
  /// In en, this message translates to:
  /// **'Could not open your photo library right now.'**
  String get profilePhotoLibraryError;

  /// No description provided for @profilePasswordResetSent.
  ///
  /// In en, this message translates to:
  /// **'Password reset code sent to your email.'**
  String get profilePasswordResetSent;

  /// No description provided for @profilePasswordResetError.
  ///
  /// In en, this message translates to:
  /// **'Could not send reset code right now.'**
  String get profilePasswordResetError;

  /// No description provided for @profileChangePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change Photo'**
  String get profileChangePhoto;

  /// No description provided for @profileDisplayName.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get profileDisplayName;

  /// No description provided for @profileDisplayNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get profileDisplayNameHint;

  /// No description provided for @profileNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get profileNameRequired;

  /// No description provided for @profileNameTooShort.
  ///
  /// In en, this message translates to:
  /// **'Name is too short'**
  String get profileNameTooShort;

  /// No description provided for @profileEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get profileEmail;

  /// No description provided for @profileEmailChangeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Email change is not available yet.'**
  String get profileEmailChangeUnavailable;

  /// No description provided for @profileSendPasswordReset.
  ///
  /// In en, this message translates to:
  /// **'Reset password with code'**
  String get profileSendPasswordReset;

  /// No description provided for @profileSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get profileSaveChanges;

  /// No description provided for @schedulesTitle.
  ///
  /// In en, this message translates to:
  /// **'Study Schedule'**
  String get schedulesTitle;

  /// No description provided for @schedulesEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No study sessions scheduled for today.'**
  String get schedulesEmptyMessage;

  /// No description provided for @schedulesEmptyAddFirst.
  ///
  /// In en, this message translates to:
  /// **'Add your first session'**
  String get schedulesEmptyAddFirst;

  /// No description provided for @schedulesActionsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Schedule actions'**
  String get schedulesActionsTooltip;

  /// No description provided for @schedulesDeleteDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete schedule?'**
  String get schedulesDeleteDialogTitle;

  /// No description provided for @schedulesDeleteDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'“{title}” will be removed from your study schedule.'**
  String schedulesDeleteDialogMessage(String title);

  /// No description provided for @schedulesCreateBlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Study Block'**
  String get schedulesCreateBlockTitle;

  /// No description provided for @schedulesEditBlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Study Block'**
  String get schedulesEditBlockTitle;

  /// No description provided for @schedulesSubjectLabel.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get schedulesSubjectLabel;

  /// No description provided for @schedulesSelectSubjectHint.
  ///
  /// In en, this message translates to:
  /// **'Select Subject'**
  String get schedulesSelectSubjectHint;

  /// No description provided for @schedulesFieldRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get schedulesFieldRequired;

  /// No description provided for @schedulesBlockTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Block Title'**
  String get schedulesBlockTitleLabel;

  /// No description provided for @schedulesBlockTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Deep Work Session'**
  String get schedulesBlockTitleHint;

  /// No description provided for @schedulesSelectedDayLabel.
  ///
  /// In en, this message translates to:
  /// **'Selected Day'**
  String get schedulesSelectedDayLabel;

  /// No description provided for @schedulesTimeRangeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time Range'**
  String get schedulesTimeRangeLabel;

  /// No description provided for @schedulesStartsAt.
  ///
  /// In en, this message translates to:
  /// **'Starts at {time}'**
  String schedulesStartsAt(String time);

  /// No description provided for @schedulesEndsAt.
  ///
  /// In en, this message translates to:
  /// **'Ends at {time}'**
  String schedulesEndsAt(String time);

  /// No description provided for @schedulesStartTimePastError.
  ///
  /// In en, this message translates to:
  /// **'You cannot choose a start time before the current time.'**
  String get schedulesStartTimePastError;

  /// No description provided for @schedulesEndAfterStartError.
  ///
  /// In en, this message translates to:
  /// **'End time must be after start time.'**
  String get schedulesEndAfterStartError;

  /// No description provided for @schedulesDaysOfWeekLabel.
  ///
  /// In en, this message translates to:
  /// **'Days of Week'**
  String get schedulesDaysOfWeekLabel;

  /// No description provided for @schedulesRemindersLabel.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get schedulesRemindersLabel;

  /// No description provided for @schedulesReminderAtStart.
  ///
  /// In en, this message translates to:
  /// **'At start time'**
  String get schedulesReminderAtStart;

  /// No description provided for @schedulesReminderMinutesBefore.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{1 minute before} other{{minutes} minutes before}}'**
  String schedulesReminderMinutesBefore(int minutes);

  /// No description provided for @schedulesCreateButton.
  ///
  /// In en, this message translates to:
  /// **'Create Schedule'**
  String get schedulesCreateButton;

  /// No description provided for @schedulesPastDayError.
  ///
  /// In en, this message translates to:
  /// **'You cannot create a schedule for a past day.'**
  String get schedulesPastDayError;

  /// No description provided for @streaksDayStreak.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{{count} day streak} =1{{count} day streak} other{{count} day streak}}'**
  String streaksDayStreak(int count);

  /// No description provided for @streaksBest.
  ///
  /// In en, this message translates to:
  /// **'Best: {count, plural, =0{{count} days} =1{{count} day} other{{count} days}}'**
  String streaksBest(int count);

  /// No description provided for @streaksTotalPoints.
  ///
  /// In en, this message translates to:
  /// **'Total points'**
  String get streaksTotalPoints;

  /// No description provided for @streaksLastActive.
  ///
  /// In en, this message translates to:
  /// **'Last active'**
  String get streaksLastActive;

  /// No description provided for @streaksMilestones.
  ///
  /// In en, this message translates to:
  /// **'Milestones'**
  String get streaksMilestones;

  /// No description provided for @streaksMilestoneDays.
  ///
  /// In en, this message translates to:
  /// **'{days}d'**
  String streaksMilestoneDays(int days);

  /// No description provided for @subjectsTitle.
  ///
  /// In en, this message translates to:
  /// **'Subjects'**
  String get subjectsTitle;

  /// No description provided for @subjectsNewSubject.
  ///
  /// In en, this message translates to:
  /// **'New Subject'**
  String get subjectsNewSubject;

  /// No description provided for @subjectsHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Build your study map'**
  String get subjectsHeroTitle;

  /// No description provided for @subjectsHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Organize each subject with its own color, icon, and daily target.'**
  String get subjectsHeroSubtitle;

  /// No description provided for @subjectsActiveCount.
  ///
  /// In en, this message translates to:
  /// **'{count} active subjects'**
  String subjectsActiveCount(int count);

  /// No description provided for @subjectsLoadErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not load subjects'**
  String get subjectsLoadErrorTitle;

  /// No description provided for @subjectsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No subjects yet'**
  String get subjectsEmptyTitle;

  /// No description provided for @subjectsEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Create your first subject to start tracking study progress and daily goals.'**
  String get subjectsEmptyDescription;

  /// No description provided for @subjectsCreateSubject.
  ///
  /// In en, this message translates to:
  /// **'Create Subject'**
  String get subjectsCreateSubject;

  /// No description provided for @subjectsEditSubject.
  ///
  /// In en, this message translates to:
  /// **'Edit Subject'**
  String get subjectsEditSubject;

  /// No description provided for @subjectsEditorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a subject name, a distinct icon, and a realistic daily goal.'**
  String get subjectsEditorSubtitle;

  /// No description provided for @subjectsEditSubjectSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Update the subject identity, color, icon, and daily target.'**
  String get subjectsEditSubjectSubtitle;

  /// No description provided for @subjectsSubjectNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Subject Name'**
  String get subjectsSubjectNameLabel;

  /// No description provided for @subjectsSubjectNameHint.
  ///
  /// In en, this message translates to:
  /// **'Physics 101'**
  String get subjectsSubjectNameHint;

  /// No description provided for @subjectsNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a subject name'**
  String get subjectsNameRequired;

  /// No description provided for @subjectsNameTooShort.
  ///
  /// In en, this message translates to:
  /// **'Subject name is too short'**
  String get subjectsNameTooShort;

  /// No description provided for @subjectsColorLabel.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get subjectsColorLabel;

  /// No description provided for @subjectsIconLabel.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get subjectsIconLabel;

  /// No description provided for @subjectsDailyTarget.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get subjectsDailyTarget;

  /// No description provided for @subjectsWeeklyTargetLabel.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min weekly goal'**
  String subjectsWeeklyTargetLabel(int minutes);

  /// No description provided for @subjectsGoalTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Goal type'**
  String get subjectsGoalTypeLabel;

  /// No description provided for @subjectsGoalDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get subjectsGoalDaily;

  /// No description provided for @subjectsGoalWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get subjectsGoalWeekly;

  /// No description provided for @subjectsGoalTarget.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get subjectsGoalTarget;

  /// No description provided for @subjectsGoalDaysLabel.
  ///
  /// In en, this message translates to:
  /// **'Goal days (optional)'**
  String get subjectsGoalDaysLabel;

  /// No description provided for @subjectsGoalDaysHint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to count every day.'**
  String get subjectsGoalDaysHint;

  /// No description provided for @subjectsDailyTargetLabel.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min goal'**
  String subjectsDailyTargetLabel(int minutes);

  /// No description provided for @subjectsMinutesValue.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String subjectsMinutesValue(int minutes);

  /// No description provided for @subjectsMinutesPlannedDaily.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes planned every day'**
  String subjectsMinutesPlannedDaily(int minutes);

  /// No description provided for @subjectsMinutesPlannedWeekly.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes planned every week'**
  String subjectsMinutesPlannedWeekly(int minutes);

  /// No description provided for @subjectsProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get subjectsProgressLabel;

  /// No description provided for @subjectsPercentValue.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String subjectsPercentValue(int percent);

  /// No description provided for @subjectsSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get subjectsSaveChanges;

  /// No description provided for @subjectsArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get subjectsArchive;

  /// No description provided for @subjectsArchiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Archive subject?'**
  String get subjectsArchiveTitle;

  /// No description provided for @subjectsArchiveMessage.
  ///
  /// In en, this message translates to:
  /// **'“{name}” will be removed from the active subjects list.'**
  String subjectsArchiveMessage(String name);

  /// No description provided for @subjectsDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Subject Detail'**
  String get subjectsDetailTitle;

  /// No description provided for @subjectsAddChapter.
  ///
  /// In en, this message translates to:
  /// **'Add Chapter'**
  String get subjectsAddChapter;

  /// No description provided for @subjectsChaptersHeader.
  ///
  /// In en, this message translates to:
  /// **'Chapters'**
  String get subjectsChaptersHeader;

  /// No description provided for @subjectsChaptersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Track the units you have finished and keep momentum visible.'**
  String get subjectsChaptersSubtitle;

  /// No description provided for @subjectsChaptersDone.
  ///
  /// In en, this message translates to:
  /// **'Chapters Done'**
  String get subjectsChaptersDone;

  /// No description provided for @subjectsEditChapter.
  ///
  /// In en, this message translates to:
  /// **'Edit Chapter'**
  String get subjectsEditChapter;

  /// No description provided for @subjectsChapterTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Chapter title'**
  String get subjectsChapterTitleLabel;

  /// No description provided for @subjectsFieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get subjectsFieldRequired;

  /// No description provided for @subjectsNoChaptersTitle.
  ///
  /// In en, this message translates to:
  /// **'No chapters yet'**
  String get subjectsNoChaptersTitle;

  /// No description provided for @subjectsNoChaptersDescription.
  ///
  /// In en, this message translates to:
  /// **'Break the subject into clear chapters so progress becomes easier to track.'**
  String get subjectsNoChaptersDescription;

  /// No description provided for @subjectsAddFirstChapter.
  ///
  /// In en, this message translates to:
  /// **'Add First Chapter'**
  String get subjectsAddFirstChapter;

  /// No description provided for @subjectsAnalyzingPdf.
  ///
  /// In en, this message translates to:
  /// **'Analyzing PDF…'**
  String get subjectsAnalyzingPdf;

  /// No description provided for @subjectsChapterCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get subjectsChapterCompleted;

  /// No description provided for @subjectsChapterInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get subjectsChapterInProgress;

  /// No description provided for @subjectsAiStudyMaterialsTooltip.
  ///
  /// In en, this message translates to:
  /// **'AI study materials'**
  String get subjectsAiStudyMaterialsTooltip;

  /// No description provided for @subjectsAiCardTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Study Materials'**
  String get subjectsAiCardTitle;

  /// No description provided for @subjectsAiCardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Upload a PDF and let AI build a summary, flashcards, and quiz.'**
  String get subjectsAiCardSubtitle;

  /// No description provided for @subjectsAnalyzing.
  ///
  /// In en, this message translates to:
  /// **'Analyzing…'**
  String get subjectsAnalyzing;

  /// No description provided for @subjectsUploadPdf.
  ///
  /// In en, this message translates to:
  /// **'Upload PDF'**
  String get subjectsUploadPdf;

  /// No description provided for @subjectsView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get subjectsView;

  /// No description provided for @subjectsAttachPdfHint.
  ///
  /// In en, this message translates to:
  /// **'Attach a PDF (optional) for AI analysis'**
  String get subjectsAttachPdfHint;

  /// No description provided for @subjectsLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get subjectsLanguageLabel;

  /// No description provided for @subjectsSummaryLengthLabel.
  ///
  /// In en, this message translates to:
  /// **'Summary length'**
  String get subjectsSummaryLengthLabel;

  /// No description provided for @subjectsAnalysisLanguageAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get subjectsAnalysisLanguageAuto;

  /// No description provided for @subjectsLengthShort.
  ///
  /// In en, this message translates to:
  /// **'Short'**
  String get subjectsLengthShort;

  /// No description provided for @subjectsLengthMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get subjectsLengthMedium;

  /// No description provided for @subjectsLengthDetailed.
  ///
  /// In en, this message translates to:
  /// **'Detailed'**
  String get subjectsLengthDetailed;

  /// No description provided for @subjectsAnalyzePdfTitle.
  ///
  /// In en, this message translates to:
  /// **'Analyze PDF'**
  String get subjectsAnalyzePdfTitle;

  /// No description provided for @subjectsAnalyzeWithAi.
  ///
  /// In en, this message translates to:
  /// **'Analyze with AI'**
  String get subjectsAnalyzeWithAi;

  /// No description provided for @subjectsNoMaterials.
  ///
  /// In en, this message translates to:
  /// **'No AI materials yet. Upload a PDF to generate them.'**
  String get subjectsNoMaterials;

  /// No description provided for @subscriptionPaymentNotCompleted.
  ///
  /// In en, this message translates to:
  /// **'Payment was not completed.'**
  String get subscriptionPaymentNotCompleted;

  /// No description provided for @aiLoadSubjectsFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load subjects.'**
  String get aiLoadSubjectsFailed;

  /// No description provided for @aiStudyPackDeleted.
  ///
  /// In en, this message translates to:
  /// **'Study pack deleted.'**
  String get aiStudyPackDeleted;

  /// No description provided for @aiDeleteStudyPackFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete study pack.'**
  String get aiDeleteStudyPackFailed;

  /// No description provided for @aiRateLimitReached.
  ///
  /// In en, this message translates to:
  /// **'AI rate limit reached. Try again later.'**
  String get aiRateLimitReached;

  /// No description provided for @analyticsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load analytics data.'**
  String get analyticsLoadFailed;

  /// No description provided for @authGoogleTokenFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to get Google sign-in token. Please try again.'**
  String get authGoogleTokenFailed;

  /// No description provided for @authGoogleSignInFailed.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in failed. Please try again.'**
  String get authGoogleSignInFailed;

  /// No description provided for @authGoogleNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in is not configured for this build. Set GOOGLE_SERVER_CLIENT_ID.'**
  String get authGoogleNotConfigured;

  /// No description provided for @authServerUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach the server. Please check your internet connection and try again.'**
  String get authServerUnreachable;

  /// No description provided for @authGenericRetry.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get authGenericRetry;

  /// No description provided for @homeLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load home data.'**
  String get homeLoadFailed;

  /// No description provided for @notificationsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load notifications'**
  String get notificationsLoadFailed;

  /// No description provided for @plannerLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load items for this date.'**
  String get plannerLoadFailed;

  /// No description provided for @plannerCreateSuccess.
  ///
  /// In en, this message translates to:
  /// **'Item created successfully!'**
  String get plannerCreateSuccess;

  /// No description provided for @plannerCreateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to create item.'**
  String get plannerCreateFailed;

  /// No description provided for @plannerCompleteSuccess.
  ///
  /// In en, this message translates to:
  /// **'Item completed! Points earned'**
  String get plannerCompleteSuccess;

  /// No description provided for @plannerCompleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to complete item.'**
  String get plannerCompleteFailed;

  /// No description provided for @plannerDeleteSuccess.
  ///
  /// In en, this message translates to:
  /// **'Item deleted successfully.'**
  String get plannerDeleteSuccess;

  /// No description provided for @plannerDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete item.'**
  String get plannerDeleteFailed;

  /// No description provided for @pomodoroLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load focus data.'**
  String get pomodoroLoadFailed;

  /// No description provided for @pomodoroSessionStarted.
  ///
  /// In en, this message translates to:
  /// **'Focus session started.'**
  String get pomodoroSessionStarted;

  /// No description provided for @pomodoroSessionRestored.
  ///
  /// In en, this message translates to:
  /// **'An active focus session was restored.'**
  String get pomodoroSessionRestored;

  /// No description provided for @pomodoroStartFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to start session.'**
  String get pomodoroStartFailed;

  /// No description provided for @pomodoroSessionPaused.
  ///
  /// In en, this message translates to:
  /// **'Session paused.'**
  String get pomodoroSessionPaused;

  /// No description provided for @pomodoroSessionResumed.
  ///
  /// In en, this message translates to:
  /// **'Session resumed.'**
  String get pomodoroSessionResumed;

  /// No description provided for @pomodoroSessionCompleted.
  ///
  /// In en, this message translates to:
  /// **'Session completed successfully.'**
  String get pomodoroSessionCompleted;

  /// No description provided for @pomodoroSessionStopped.
  ///
  /// In en, this message translates to:
  /// **'Session stopped.'**
  String get pomodoroSessionStopped;

  /// No description provided for @pomodoroTimeUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Time is up!'**
  String get pomodoroTimeUpTitle;

  /// No description provided for @pomodoroBreakOverBody.
  ///
  /// In en, this message translates to:
  /// **'Great job! Take a well-deserved break.'**
  String get pomodoroBreakOverBody;

  /// No description provided for @schedulesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load schedules.'**
  String get schedulesLoadFailed;

  /// No description provided for @schedulesCreateSuccess.
  ///
  /// In en, this message translates to:
  /// **'Schedule created successfully!'**
  String get schedulesCreateSuccess;

  /// No description provided for @schedulesCreateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to create schedule.'**
  String get schedulesCreateFailed;

  /// No description provided for @schedulesEditSuccess.
  ///
  /// In en, this message translates to:
  /// **'Schedule updated successfully!'**
  String get schedulesEditSuccess;

  /// No description provided for @schedulesUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update schedule.'**
  String get schedulesUpdateFailed;

  /// No description provided for @schedulesCreateInvalidData.
  ///
  /// In en, this message translates to:
  /// **'Failed to create schedule. Please check the selected data.'**
  String get schedulesCreateInvalidData;

  /// No description provided for @schedulesDeleteSuccess.
  ///
  /// In en, this message translates to:
  /// **'Schedule deleted.'**
  String get schedulesDeleteSuccess;

  /// No description provided for @schedulesDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete schedule.'**
  String get schedulesDeleteFailed;

  /// No description provided for @schedulesReminderNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Study Reminder: {title}'**
  String schedulesReminderNotificationTitle(String title);

  /// No description provided for @schedulesReminderNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{Your study session starts in 1 minute.} other{Your study session starts in {minutes} minutes.}}'**
  String schedulesReminderNotificationBody(int minutes);

  /// No description provided for @streaksLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load streak.'**
  String get streaksLoadFailed;

  /// No description provided for @subjectsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load subjects.'**
  String get subjectsLoadFailed;

  /// No description provided for @subjectsCreateSuccess.
  ///
  /// In en, this message translates to:
  /// **'Subject created successfully.'**
  String get subjectsCreateSuccess;

  /// No description provided for @subjectsCreateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to create subject.'**
  String get subjectsCreateFailed;

  /// No description provided for @subjectsUpdateSuccess.
  ///
  /// In en, this message translates to:
  /// **'Subject updated successfully.'**
  String get subjectsUpdateSuccess;

  /// No description provided for @subjectsUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update subject.'**
  String get subjectsUpdateFailed;

  /// No description provided for @subjectsArchiveSuccess.
  ///
  /// In en, this message translates to:
  /// **'Subject archived successfully.'**
  String get subjectsArchiveSuccess;

  /// No description provided for @subjectsArchiveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to archive subject.'**
  String get subjectsArchiveFailed;

  /// No description provided for @subjectsDetailLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load subject details'**
  String get subjectsDetailLoadFailed;

  /// No description provided for @subjectsChapterAddedAnalyzing.
  ///
  /// In en, this message translates to:
  /// **'Chapter added. Analyzing the PDF…'**
  String get subjectsChapterAddedAnalyzing;

  /// No description provided for @subjectsChapterAddedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Chapter added successfully.'**
  String get subjectsChapterAddedSuccess;

  /// No description provided for @subjectsChapterAddFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to add chapter'**
  String get subjectsChapterAddFailed;

  /// No description provided for @subjectsChapterMaterialsReady.
  ///
  /// In en, this message translates to:
  /// **'AI study materials are ready for this chapter.'**
  String get subjectsChapterMaterialsReady;

  /// No description provided for @subjectsMaterialsReady.
  ///
  /// In en, this message translates to:
  /// **'AI study materials are ready for this subject.'**
  String get subjectsMaterialsReady;

  /// No description provided for @subjectsAiJobFailed.
  ///
  /// In en, this message translates to:
  /// **'AI job failed.'**
  String get subjectsAiJobFailed;

  /// No description provided for @subjectsAiAnalysisTimedOut.
  ///
  /// In en, this message translates to:
  /// **'AI analysis timed out.'**
  String get subjectsAiAnalysisTimedOut;

  /// No description provided for @subjectsChapterUpdateSuccess.
  ///
  /// In en, this message translates to:
  /// **'Chapter updated successfully.'**
  String get subjectsChapterUpdateSuccess;

  /// No description provided for @subjectsChapterUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update chapter'**
  String get subjectsChapterUpdateFailed;

  /// No description provided for @subjectsChapterUpdateFailedShort.
  ///
  /// In en, this message translates to:
  /// **'Failed to update chapter.'**
  String get subjectsChapterUpdateFailedShort;

  /// No description provided for @subjectsAnalyzePdfFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to analyze the PDF.'**
  String get subjectsAnalyzePdfFailed;

  /// No description provided for @subscriptionPaymobUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Paymob payments are temporarily unavailable. Please try another method or try again later.'**
  String get subscriptionPaymobUnavailable;

  /// No description provided for @subscriptionPaymentRejected.
  ///
  /// In en, this message translates to:
  /// **'Payment was rejected.'**
  String get subscriptionPaymentRejected;

  /// No description provided for @subscriptionPaymentFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not complete the payment.'**
  String get subscriptionPaymentFailed;

  /// No description provided for @subscriptionCheckoutFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not start Paymob checkout.'**
  String get subscriptionCheckoutFailed;

  /// No description provided for @commonNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get commonNotNow;

  /// No description provided for @coinsStoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Coins'**
  String get coinsStoreTitle;

  /// No description provided for @coinsUnit.
  ///
  /// In en, this message translates to:
  /// **'coins'**
  String get coinsUnit;

  /// No description provided for @coinsYourBalance.
  ///
  /// In en, this message translates to:
  /// **'Your balance'**
  String get coinsYourBalance;

  /// No description provided for @coinsBalanceSemantic.
  ///
  /// In en, this message translates to:
  /// **'Your balance: {balance} coins. Open the coin store'**
  String coinsBalanceSemantic(int balance);

  /// No description provided for @coinsAmount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 coin} other{{count} coins}}'**
  String coinsAmount(int count);

  /// No description provided for @coinsChoosePackage.
  ///
  /// In en, this message translates to:
  /// **'Choose a package'**
  String get coinsChoosePackage;

  /// No description provided for @coinsBestValue.
  ///
  /// In en, this message translates to:
  /// **'Best value'**
  String get coinsBestValue;

  /// No description provided for @coinsNoPackages.
  ///
  /// In en, this message translates to:
  /// **'No packages are available right now. Please check back soon.'**
  String get coinsNoPackages;

  /// No description provided for @coinsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your coins. Check your connection and try again.'**
  String get coinsLoadFailed;

  /// No description provided for @coinsStoreFootnote.
  ///
  /// In en, this message translates to:
  /// **'Coins never expire. Every feature is open to everyone — coins are only spent when you use AI.'**
  String get coinsStoreFootnote;

  /// No description provided for @coinsWhatCostsTitle.
  ///
  /// In en, this message translates to:
  /// **'What costs coins'**
  String get coinsWhatCostsTitle;

  /// No description provided for @coinsFeatureStudyPack.
  ///
  /// In en, this message translates to:
  /// **'AI study pack'**
  String get coinsFeatureStudyPack;

  /// No description provided for @coinsFeatureAudio.
  ///
  /// In en, this message translates to:
  /// **'Extra for audio files'**
  String get coinsFeatureAudio;

  /// No description provided for @coinsFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get coinsFree;

  /// No description provided for @coinsFeatureFree.
  ///
  /// In en, this message translates to:
  /// **'This is free right now.'**
  String get coinsFeatureFree;

  /// No description provided for @coinsCostNote.
  ///
  /// In en, this message translates to:
  /// **'Costs {cost} coins · You have {balance}'**
  String coinsCostNote(int cost, int balance);

  /// No description provided for @coinsNotEnoughTitle.
  ///
  /// In en, this message translates to:
  /// **'Not enough coins'**
  String get coinsNotEnoughTitle;

  /// No description provided for @coinsNotEnoughBody.
  ///
  /// In en, this message translates to:
  /// **'This needs {required} coins and you have {balance}. Top up to continue.'**
  String coinsNotEnoughBody(int required, int balance);

  /// No description provided for @coinsNotEnoughBodyGeneric.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have enough coins for this. Top up to continue.'**
  String get coinsNotEnoughBodyGeneric;

  /// No description provided for @coinsGetMore.
  ///
  /// In en, this message translates to:
  /// **'Get coins'**
  String get coinsGetMore;

  /// No description provided for @coinsPurchaseSuccess.
  ///
  /// In en, this message translates to:
  /// **'{coins} coins added to your balance.'**
  String coinsPurchaseSuccess(int coins);

  /// No description provided for @coinsPurchaseCredited.
  ///
  /// In en, this message translates to:
  /// **'Payment received — your coins were added.'**
  String get coinsPurchaseCredited;

  /// No description provided for @coinsPurchaseProcessing.
  ///
  /// In en, this message translates to:
  /// **'Payment received. Your coins will appear in a moment.'**
  String get coinsPurchaseProcessing;

  /// No description provided for @coinsCompletePaymentInBrowser.
  ///
  /// In en, this message translates to:
  /// **'Complete the payment in your browser, then come back to the app.'**
  String get coinsCompletePaymentInBrowser;

  /// No description provided for @coinsVerifyEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your email first'**
  String get coinsVerifyEmailTitle;

  /// No description provided for @coinsVerifyEmailBody.
  ///
  /// In en, this message translates to:
  /// **'To keep payments safe, confirm your email before buying coins. We\'ll send a verification link to {email}.'**
  String coinsVerifyEmailBody(String email);

  /// No description provided for @coinsVerifyEmailSend.
  ///
  /// In en, this message translates to:
  /// **'Send verification link'**
  String get coinsVerifyEmailSend;

  /// No description provided for @coinsHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Coin history'**
  String get coinsHistoryTitle;

  /// No description provided for @coinsHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No coin activity yet.'**
  String get coinsHistoryEmpty;

  /// No description provided for @coinsBalanceAfter.
  ///
  /// In en, this message translates to:
  /// **'Balance {balance}'**
  String coinsBalanceAfter(int balance);

  /// No description provided for @coinsTxPurchase.
  ///
  /// In en, this message translates to:
  /// **'Coins purchased'**
  String get coinsTxPurchase;

  /// No description provided for @coinsTxWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome gift'**
  String get coinsTxWelcome;

  /// No description provided for @coinsTxGrant.
  ///
  /// In en, this message translates to:
  /// **'Gift from Zakerly'**
  String get coinsTxGrant;

  /// No description provided for @coinsTxSpend.
  ///
  /// In en, this message translates to:
  /// **'AI feature'**
  String get coinsTxSpend;

  /// No description provided for @coinsTxRefund.
  ///
  /// In en, this message translates to:
  /// **'Refund — request didn\'t complete'**
  String get coinsTxRefund;

  /// No description provided for @coinsTxAdjust.
  ///
  /// In en, this message translates to:
  /// **'Adjusted by support'**
  String get coinsTxAdjust;

  /// No description provided for @coinsTxOther.
  ///
  /// In en, this message translates to:
  /// **'Coin change'**
  String get coinsTxOther;

  /// No description provided for @coinsWalletTile.
  ///
  /// In en, this message translates to:
  /// **'My coins'**
  String get coinsWalletTile;

  /// No description provided for @coinsWalletTileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{balance} coins · Buy more or see history'**
  String coinsWalletTileSubtitle(int balance);

  /// No description provided for @aiBrandName.
  ///
  /// In en, this message translates to:
  /// **'Zakerly'**
  String get aiBrandName;

  /// No description provided for @aiHubActionsTitle.
  ///
  /// In en, this message translates to:
  /// **'What do you want to do?'**
  String get aiHubActionsTitle;

  /// No description provided for @aiTypeStudyPackTitle.
  ///
  /// In en, this message translates to:
  /// **'Summarize for me'**
  String get aiTypeStudyPackTitle;

  /// No description provided for @aiTypeStudyPackSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Summary, flashcards and practice questions'**
  String get aiTypeStudyPackSubtitle;

  /// No description provided for @aiTypeExamTitle.
  ///
  /// In en, this message translates to:
  /// **'Exam questions'**
  String get aiTypeExamTitle;

  /// No description provided for @aiTypeExamSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Questions like a real exam, with model answers'**
  String get aiTypeExamSubtitle;

  /// No description provided for @aiTypeQuizTitle.
  ///
  /// In en, this message translates to:
  /// **'Quiz me'**
  String get aiTypeQuizTitle;

  /// No description provided for @aiTypeQuizSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Multiple choice, graded instantly'**
  String get aiTypeQuizSubtitle;

  /// No description provided for @aiTypeExplainTitle.
  ///
  /// In en, this message translates to:
  /// **'Explain it'**
  String get aiTypeExplainTitle;

  /// No description provided for @aiTypeExplainSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A simple explanation with examples'**
  String get aiTypeExplainSubtitle;

  /// No description provided for @aiTypeSolveTitle.
  ///
  /// In en, this message translates to:
  /// **'Solve it'**
  String get aiTypeSolveTitle;

  /// No description provided for @aiTypeSolveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Step-by-step solutions to your problems'**
  String get aiTypeSolveSubtitle;

  /// No description provided for @aiRecentResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent results'**
  String get aiRecentResultsTitle;

  /// No description provided for @aiRecentResultsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Everything you created for this subject. Swipe to delete.'**
  String get aiRecentResultsSubtitle;

  /// No description provided for @aiCreateSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get aiCreateSubject;

  /// No description provided for @aiCreateMaterial.
  ///
  /// In en, this message translates to:
  /// **'Your material'**
  String get aiCreateMaterial;

  /// No description provided for @aiSourceCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get aiSourceCamera;

  /// No description provided for @aiSourcePhotoLabel.
  ///
  /// In en, this message translates to:
  /// **'Photo {number}'**
  String aiSourcePhotoLabel(int number);

  /// No description provided for @aiSourceGallery.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get aiSourceGallery;

  /// No description provided for @aiSourcePdf.
  ///
  /// In en, this message translates to:
  /// **'PDF'**
  String get aiSourcePdf;

  /// No description provided for @aiSourceAudio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get aiSourceAudio;

  /// No description provided for @aiSourcesHint.
  ///
  /// In en, this message translates to:
  /// **'Add up to 10 files: photos of your notes, PDFs or a lesson recording (up to 20 MB).'**
  String get aiSourcesHint;

  /// No description provided for @aiReuseSource.
  ///
  /// In en, this message translates to:
  /// **'Using the same files as your earlier result.'**
  String get aiReuseSource;

  /// No description provided for @aiQuestionLabelExplain.
  ///
  /// In en, this message translates to:
  /// **'What should I explain?'**
  String get aiQuestionLabelExplain;

  /// No description provided for @aiQuestionLabelSolve.
  ///
  /// In en, this message translates to:
  /// **'Write the problem'**
  String get aiQuestionLabelSolve;

  /// No description provided for @aiQuestionHintExplain.
  ///
  /// In en, this message translates to:
  /// **'e.g. Explain Newton\'s second law with an example'**
  String get aiQuestionHintExplain;

  /// No description provided for @aiQuestionHintSolve.
  ///
  /// In en, this message translates to:
  /// **'e.g. Solve 2x + 5 = 17'**
  String get aiQuestionHintSolve;

  /// No description provided for @aiQuestionOptionalWithFile.
  ///
  /// In en, this message translates to:
  /// **'Optional if you attach a photo or file.'**
  String get aiQuestionOptionalWithFile;

  /// No description provided for @aiFocusLabel.
  ///
  /// In en, this message translates to:
  /// **'Anything to focus on? (optional)'**
  String get aiFocusLabel;

  /// No description provided for @aiFocusHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Only chapter 2'**
  String get aiFocusHint;

  /// No description provided for @aiOptionLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get aiOptionLanguage;

  /// No description provided for @aiLangAuto.
  ///
  /// In en, this message translates to:
  /// **'Same as material'**
  String get aiLangAuto;

  /// No description provided for @aiLangArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get aiLangArabic;

  /// No description provided for @aiLangEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get aiLangEnglish;

  /// No description provided for @aiLangFrench.
  ///
  /// In en, this message translates to:
  /// **'Français'**
  String get aiLangFrench;

  /// No description provided for @aiOptionDetail.
  ///
  /// In en, this message translates to:
  /// **'Summary length'**
  String get aiOptionDetail;

  /// No description provided for @aiOptionCount.
  ///
  /// In en, this message translates to:
  /// **'Number of questions'**
  String get aiOptionCount;

  /// No description provided for @aiAudioSurchargeNote.
  ///
  /// In en, this message translates to:
  /// **'incl. +{cost} for audio'**
  String aiAudioSurchargeNote(int cost);

  /// No description provided for @aiGenerateNow.
  ///
  /// In en, this message translates to:
  /// **'Generate now'**
  String get aiGenerateNow;

  /// No description provided for @aiCreateUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading file {current} of {total}…'**
  String aiCreateUploading(int current, int total);

  /// No description provided for @aiWorkingStudyPack.
  ///
  /// In en, this message translates to:
  /// **'Summarizing your material…'**
  String get aiWorkingStudyPack;

  /// No description provided for @aiWorkingExam.
  ///
  /// In en, this message translates to:
  /// **'Writing exam questions…'**
  String get aiWorkingExam;

  /// No description provided for @aiWorkingQuiz.
  ///
  /// In en, this message translates to:
  /// **'Preparing your quiz…'**
  String get aiWorkingQuiz;

  /// No description provided for @aiWorkingExplain.
  ///
  /// In en, this message translates to:
  /// **'Preparing a simple explanation…'**
  String get aiWorkingExplain;

  /// No description provided for @aiWorkingSolve.
  ///
  /// In en, this message translates to:
  /// **'Solving step by step…'**
  String get aiWorkingSolve;

  /// No description provided for @aiCreateLeaveHint.
  ///
  /// In en, this message translates to:
  /// **'This usually takes less than a minute. You can leave — the result will appear in your recent results.'**
  String get aiCreateLeaveHint;

  /// No description provided for @aiErrorJobFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t finish this one. Your coins were refunded.'**
  String get aiErrorJobFailed;

  /// No description provided for @aiErrorTimedOut.
  ///
  /// In en, this message translates to:
  /// **'This is taking longer than usual. Check your recent results in a few minutes.'**
  String get aiErrorTimedOut;

  /// No description provided for @aiErrorFileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This file is too large. Audio up to 20 MB, photos up to 12 MB, PDF up to 25 MB.'**
  String get aiErrorFileTooLarge;

  /// No description provided for @aiErrorUnsupportedFile.
  ///
  /// In en, this message translates to:
  /// **'This file type isn\'t supported. Use PDF, a photo (JPG, PNG) or audio (MP3, M4A, WAV, OGG).'**
  String get aiErrorUnsupportedFile;

  /// No description provided for @aiErrorNoSource.
  ///
  /// In en, this message translates to:
  /// **'Add at least one file first.'**
  String get aiErrorNoSource;

  /// No description provided for @aiErrorNoSourceOrQuestion.
  ///
  /// In en, this message translates to:
  /// **'Attach a file or write your question.'**
  String get aiErrorNoSourceOrQuestion;

  /// No description provided for @aiErrorUnavailable.
  ///
  /// In en, this message translates to:
  /// **'AI is unavailable right now. Please try again later.'**
  String get aiErrorUnavailable;

  /// No description provided for @aiErrorConnection.
  ///
  /// In en, this message translates to:
  /// **'Connection problem. Check your internet and try again.'**
  String get aiErrorConnection;

  /// No description provided for @aiTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get aiTryAgain;

  /// No description provided for @aiQuizProgress.
  ///
  /// In en, this message translates to:
  /// **'Question {current} of {total}'**
  String aiQuizProgress(int current, int total);

  /// No description provided for @aiQuizAnsweredCount.
  ///
  /// In en, this message translates to:
  /// **'{answered}/{total} answered'**
  String aiQuizAnsweredCount(int answered, int total);

  /// No description provided for @aiQuizPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get aiQuizPrevious;

  /// No description provided for @aiQuizNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get aiQuizNext;

  /// No description provided for @aiQuizSubmit.
  ///
  /// In en, this message translates to:
  /// **'Finish & grade'**
  String get aiQuizSubmit;

  /// No description provided for @aiQuizUnansweredTitle.
  ///
  /// In en, this message translates to:
  /// **'Some questions are unanswered'**
  String get aiQuizUnansweredTitle;

  /// No description provided for @aiQuizUnansweredBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You left 1 question unanswered. Submit anyway?} other{You left {count} questions unanswered. Submit anyway?}}'**
  String aiQuizUnansweredBody(int count);

  /// No description provided for @aiQuizKeepAnswering.
  ///
  /// In en, this message translates to:
  /// **'Keep answering'**
  String get aiQuizKeepAnswering;

  /// No description provided for @aiQuizSubmitFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t grade your answers. Check your connection and try again.'**
  String get aiQuizSubmitFailed;

  /// No description provided for @aiQuizEmpty.
  ///
  /// In en, this message translates to:
  /// **'No questions here.'**
  String get aiQuizEmpty;

  /// No description provided for @aiQuizResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Your result'**
  String get aiQuizResultTitle;

  /// No description provided for @aiQuizScore.
  ///
  /// In en, this message translates to:
  /// **'{score} / {total}'**
  String aiQuizScore(int score, int total);

  /// No description provided for @aiQuizResultExcellent.
  ///
  /// In en, this message translates to:
  /// **'Excellent! You really know this material.'**
  String get aiQuizResultExcellent;

  /// No description provided for @aiQuizResultGood.
  ///
  /// In en, this message translates to:
  /// **'Good job! Review the questions you missed.'**
  String get aiQuizResultGood;

  /// No description provided for @aiQuizResultKeepGoing.
  ///
  /// In en, this message translates to:
  /// **'Keep going! Read the explanations, then try again.'**
  String get aiQuizResultKeepGoing;

  /// No description provided for @aiQuizCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get aiQuizCorrect;

  /// No description provided for @aiQuizWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong'**
  String get aiQuizWrong;

  /// No description provided for @aiQuizSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get aiQuizSkipped;

  /// No description provided for @aiQuizReview.
  ///
  /// In en, this message translates to:
  /// **'Review your answers'**
  String get aiQuizReview;

  /// No description provided for @aiQuizNotAnswered.
  ///
  /// In en, this message translates to:
  /// **'You didn\'t answer this one.'**
  String get aiQuizNotAnswered;

  /// No description provided for @aiQuizRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get aiQuizRetry;

  /// No description provided for @aiQuizDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get aiQuizDone;

  /// No description provided for @aiQuizMeOnThis.
  ///
  /// In en, this message translates to:
  /// **'Quiz me on this'**
  String get aiQuizMeOnThis;

  /// No description provided for @aiExamShowAnswers.
  ///
  /// In en, this message translates to:
  /// **'Show all answers'**
  String get aiExamShowAnswers;

  /// No description provided for @aiExamHideAnswers.
  ///
  /// In en, this message translates to:
  /// **'Hide answers'**
  String get aiExamHideAnswers;

  /// No description provided for @aiExamShowAnswer.
  ///
  /// In en, this message translates to:
  /// **'Show answer'**
  String get aiExamShowAnswer;

  /// No description provided for @aiExamHideAnswer.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get aiExamHideAnswer;

  /// No description provided for @aiExamModelAnswer.
  ///
  /// In en, this message translates to:
  /// **'Model answer'**
  String get aiExamModelAnswer;

  /// No description provided for @aiExamTypeMcq.
  ///
  /// In en, this message translates to:
  /// **'Multiple choice'**
  String get aiExamTypeMcq;

  /// No description provided for @aiExamTypeTrueFalse.
  ///
  /// In en, this message translates to:
  /// **'True or false'**
  String get aiExamTypeTrueFalse;

  /// No description provided for @aiExamTypeShort.
  ///
  /// In en, this message translates to:
  /// **'Short answer'**
  String get aiExamTypeShort;

  /// No description provided for @aiExamTypeEssay.
  ///
  /// In en, this message translates to:
  /// **'Essay'**
  String get aiExamTypeEssay;

  /// No description provided for @aiYourQuestion.
  ///
  /// In en, this message translates to:
  /// **'Your question'**
  String get aiYourQuestion;

  /// No description provided for @aiCopyText.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get aiCopyText;

  /// No description provided for @aiCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get aiCopied;

  /// No description provided for @aiAnswerTruncated.
  ///
  /// In en, this message translates to:
  /// **'The answer was long, so it may end early.'**
  String get aiAnswerTruncated;

  /// No description provided for @aiDownloadPdf.
  ///
  /// In en, this message translates to:
  /// **'Download PDF'**
  String get aiDownloadPdf;

  /// No description provided for @aiPdfFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create the PDF. Please try again.'**
  String get aiPdfFailed;

  /// No description provided for @aiPdfSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get aiPdfSummary;

  /// No description provided for @aiPdfFlashcards.
  ///
  /// In en, this message translates to:
  /// **'Flashcards'**
  String get aiPdfFlashcards;

  /// No description provided for @aiPdfQuestions.
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get aiPdfQuestions;

  /// No description provided for @aiPdfAnswer.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get aiPdfAnswer;

  /// No description provided for @aiPdfAnswerKey.
  ///
  /// In en, this message translates to:
  /// **'Answer key'**
  String get aiPdfAnswerKey;

  /// No description provided for @aiPdfExplanation.
  ///
  /// In en, this message translates to:
  /// **'Why'**
  String get aiPdfExplanation;

  /// No description provided for @aiPdfPage.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {total}'**
  String aiPdfPage(int page, int total);

  /// No description provided for @homeSkillsBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Learn a new skill'**
  String get homeSkillsBannerTitle;

  /// No description provided for @homeSkillsBannerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Build your own course and track every lesson.'**
  String get homeSkillsBannerSubtitle;

  /// No description provided for @skillsTitle.
  ///
  /// In en, this message translates to:
  /// **'My skills'**
  String get skillsTitle;

  /// No description provided for @skillsNewSkill.
  ///
  /// In en, this message translates to:
  /// **'New skill'**
  String get skillsNewSkill;

  /// No description provided for @skillsHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Learn something new'**
  String get skillsHeroTitle;

  /// No description provided for @skillsHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Turn any skill into a course with lessons, a schedule and AI help.'**
  String get skillsHeroSubtitle;

  /// No description provided for @skillsActiveCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No skills yet} =1{1 skill} other{{count} skills}}'**
  String skillsActiveCount(int count);

  /// No description provided for @skillsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No skills yet'**
  String get skillsEmptyTitle;

  /// No description provided for @skillsEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Add something you want to learn, like guitar, drawing or coding, then split it into lessons.'**
  String get skillsEmptyDescription;

  /// No description provided for @skillsCreateSkill.
  ///
  /// In en, this message translates to:
  /// **'Add skill'**
  String get skillsCreateSkill;

  /// No description provided for @skillsEditSkill.
  ///
  /// In en, this message translates to:
  /// **'Edit skill'**
  String get skillsEditSkill;

  /// No description provided for @skillsEditorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Name the skill, describe your goal and pick a look.'**
  String get skillsEditorSubtitle;

  /// No description provided for @skillsNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Skill name'**
  String get skillsNameLabel;

  /// No description provided for @skillsNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Guitar'**
  String get skillsNameHint;

  /// No description provided for @skillsDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Your goal (optional)'**
  String get skillsDescriptionLabel;

  /// No description provided for @skillsDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Play five songs by the summer'**
  String get skillsDescriptionHint;

  /// No description provided for @skillsCreateSuccess.
  ///
  /// In en, this message translates to:
  /// **'Skill added.'**
  String get skillsCreateSuccess;

  /// No description provided for @skillsArchiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Archive skill?'**
  String get skillsArchiveTitle;

  /// No description provided for @skillsArchiveMessage.
  ///
  /// In en, this message translates to:
  /// **'“{name}” will be removed from your skills.'**
  String skillsArchiveMessage(String name);

  /// No description provided for @skillsIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Learn a new skill'**
  String get skillsIntroTitle;

  /// No description provided for @skillsIntroBody.
  ///
  /// In en, this message translates to:
  /// **'Pick anything you want to learn and build a course around it.'**
  String get skillsIntroBody;

  /// No description provided for @skillsIntroLessons.
  ///
  /// In en, this message translates to:
  /// **'Split it into lessons and tick them off one by one.'**
  String get skillsIntroLessons;

  /// No description provided for @skillsIntroSchedule.
  ///
  /// In en, this message translates to:
  /// **'Plan study sessions and get reminders.'**
  String get skillsIntroSchedule;

  /// No description provided for @skillsIntroAi.
  ///
  /// In en, this message translates to:
  /// **'Use AI Studio to summarise, explain and quiz yourself.'**
  String get skillsIntroAi;

  /// No description provided for @skillsIntroPoints.
  ///
  /// In en, this message translates to:
  /// **'Earn points for every lesson and session you finish.'**
  String get skillsIntroPoints;

  /// No description provided for @skillsIntroStart.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get skillsIntroStart;

  /// No description provided for @skillsLessonsHeader.
  ///
  /// In en, this message translates to:
  /// **'Lessons'**
  String get skillsLessonsHeader;

  /// No description provided for @skillsLessonsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Break the skill into small lessons and tick each one off.'**
  String get skillsLessonsSubtitle;

  /// No description provided for @skillsAddLesson.
  ///
  /// In en, this message translates to:
  /// **'Add lesson'**
  String get skillsAddLesson;

  /// No description provided for @skillsAddFirstLesson.
  ///
  /// In en, this message translates to:
  /// **'Add your first lesson'**
  String get skillsAddFirstLesson;

  /// No description provided for @skillsNoLessonsTitle.
  ///
  /// In en, this message translates to:
  /// **'No lessons yet'**
  String get skillsNoLessonsTitle;

  /// No description provided for @skillsNoLessonsDescription.
  ///
  /// In en, this message translates to:
  /// **'Add the first lesson you want to learn.'**
  String get skillsNoLessonsDescription;

  /// No description provided for @skillsLessonTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Lesson title'**
  String get skillsLessonTitleLabel;

  /// No description provided for @skillsLessonsDone.
  ///
  /// In en, this message translates to:
  /// **'Lessons done'**
  String get skillsLessonsDone;

  /// No description provided for @skillsAiToolsTitle.
  ///
  /// In en, this message translates to:
  /// **'Learn with AI'**
  String get skillsAiToolsTitle;

  /// No description provided for @skillsAiToolsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a tool to use with this skill.'**
  String get skillsAiToolsSubtitle;

  /// No description provided for @pointsEarnedToast.
  ///
  /// In en, this message translates to:
  /// **'{points, plural, =1{You earned 1 point} other{You earned {points} points}}'**
  String pointsEarnedToast(int points);

  /// No description provided for @homeChildrenBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Follow your children'**
  String get homeChildrenBannerTitle;

  /// No description provided for @homeChildrenBannerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Subjects, a weekly timetable and follow-up for each child.'**
  String get homeChildrenBannerSubtitle;

  /// No description provided for @childrenTitle.
  ///
  /// In en, this message translates to:
  /// **'My children'**
  String get childrenTitle;

  /// No description provided for @childrenHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Follow your children\'s studies'**
  String get childrenHeroTitle;

  /// No description provided for @childrenHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add each child with their subjects and weekly timetable, then see how well they keep it.'**
  String get childrenHeroSubtitle;

  /// No description provided for @childrenCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No children yet} =1{1 child} other{{count} children}}'**
  String childrenCount(int count);

  /// No description provided for @childrenAdd.
  ///
  /// In en, this message translates to:
  /// **'Add child'**
  String get childrenAdd;

  /// No description provided for @childrenEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No children yet'**
  String get childrenEmptyTitle;

  /// No description provided for @childrenEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Add your child to organize their subjects, lessons and study time.'**
  String get childrenEmptyDescription;

  /// No description provided for @childrenLoadErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this page'**
  String get childrenLoadErrorTitle;

  /// No description provided for @childrenEditorAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a child'**
  String get childrenEditorAddTitle;

  /// No description provided for @childrenEditorEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit child'**
  String get childrenEditorEditTitle;

  /// No description provided for @childrenNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get childrenNameLabel;

  /// No description provided for @childrenNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Sara'**
  String get childrenNameHint;

  /// No description provided for @childrenNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the child\'s name'**
  String get childrenNameRequired;

  /// No description provided for @childrenGradeLabel.
  ///
  /// In en, this message translates to:
  /// **'Grade (optional)'**
  String get childrenGradeLabel;

  /// No description provided for @childrenGradeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Grade 4'**
  String get childrenGradeHint;

  /// No description provided for @childrenColorLabel.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get childrenColorLabel;

  /// No description provided for @childrenCreated.
  ///
  /// In en, this message translates to:
  /// **'{name} was added'**
  String childrenCreated(String name);

  /// No description provided for @childrenUpdated.
  ///
  /// In en, this message translates to:
  /// **'Changes saved'**
  String get childrenUpdated;

  /// No description provided for @childrenRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String childrenRemoveTitle(String name);

  /// No description provided for @childrenRemoveMessage.
  ///
  /// In en, this message translates to:
  /// **'Their subjects are archived and their sessions and reminders stop.'**
  String get childrenRemoveMessage;

  /// No description provided for @childrenRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get childrenRemove;

  /// No description provided for @childrenRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} was removed'**
  String childrenRemoved(String name);

  /// No description provided for @childrenSubjectsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No subjects} =1{1 subject} other{{count} subjects}}'**
  String childrenSubjectsCount(int count);

  /// No description provided for @childTabSubjects.
  ///
  /// In en, this message translates to:
  /// **'Subjects'**
  String get childTabSubjects;

  /// No description provided for @childTabSchedule.
  ///
  /// In en, this message translates to:
  /// **'Timetable'**
  String get childTabSchedule;

  /// No description provided for @childTabProgress.
  ///
  /// In en, this message translates to:
  /// **'Follow-up'**
  String get childTabProgress;

  /// No description provided for @childSubjectsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No subjects yet'**
  String get childSubjectsEmptyTitle;

  /// No description provided for @childSubjectsEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Add {name}\'s school subjects to plan their study.'**
  String childSubjectsEmptyDescription(String name);

  /// No description provided for @childAddSubject.
  ///
  /// In en, this message translates to:
  /// **'Add subject'**
  String get childAddSubject;

  /// No description provided for @childSubjectNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Subject name'**
  String get childSubjectNameLabel;

  /// No description provided for @childSubjectNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Math'**
  String get childSubjectNameHint;

  /// No description provided for @childSubjectAdded.
  ///
  /// In en, this message translates to:
  /// **'Subject added'**
  String get childSubjectAdded;

  /// No description provided for @childScheduleEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'The timetable is empty'**
  String get childScheduleEmptyTitle;

  /// No description provided for @childScheduleEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Add study sessions and lessons for each day of the week.'**
  String get childScheduleEmptyDescription;

  /// No description provided for @childScheduleNeedsSubject.
  ///
  /// In en, this message translates to:
  /// **'Add a subject first, then build the timetable.'**
  String get childScheduleNeedsSubject;

  /// No description provided for @childAddEntry.
  ///
  /// In en, this message translates to:
  /// **'Add to timetable'**
  String get childAddEntry;

  /// No description provided for @childEntryStudy.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get childEntryStudy;

  /// No description provided for @childEntryLesson.
  ///
  /// In en, this message translates to:
  /// **'Lesson'**
  String get childEntryLesson;

  /// No description provided for @childEntryTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get childEntryTypeLabel;

  /// No description provided for @childEntryLocationLabel.
  ///
  /// In en, this message translates to:
  /// **'Place (optional)'**
  String get childEntryLocationLabel;

  /// No description provided for @childEntryLocationHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Center, online'**
  String get childEntryLocationHint;

  /// No description provided for @childEntryTeacherLabel.
  ///
  /// In en, this message translates to:
  /// **'Teacher (optional)'**
  String get childEntryTeacherLabel;

  /// No description provided for @childEntryTeacherHint.
  ///
  /// In en, this message translates to:
  /// **'Teacher\'s name'**
  String get childEntryTeacherHint;

  /// No description provided for @childEntryAdded.
  ///
  /// In en, this message translates to:
  /// **'Added to the timetable'**
  String get childEntryAdded;

  /// No description provided for @childEntryUpdated.
  ///
  /// In en, this message translates to:
  /// **'Timetable updated'**
  String get childEntryUpdated;

  /// No description provided for @childEntryDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete from the timetable?'**
  String get childEntryDeleteTitle;

  /// No description provided for @childEntryDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" will be removed from every week.'**
  String childEntryDeleteMessage(String title);

  /// No description provided for @childEntryDeleted.
  ///
  /// In en, this message translates to:
  /// **'Removed from the timetable'**
  String get childEntryDeleted;

  /// No description provided for @childFreeDay.
  ///
  /// In en, this message translates to:
  /// **'Free day'**
  String get childFreeDay;

  /// No description provided for @childProgressWeekTitle.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get childProgressWeekTitle;

  /// No description provided for @childProgressSummary.
  ///
  /// In en, this message translates to:
  /// **'{completed} of {expected} sessions done'**
  String childProgressSummary(int completed, int expected);

  /// No description provided for @childProgressNoData.
  ///
  /// In en, this message translates to:
  /// **'No sessions were due in the last 7 days.'**
  String get childProgressNoData;

  /// No description provided for @childProgressDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get childProgressDone;

  /// No description provided for @childProgressMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get childProgressMissed;

  /// No description provided for @childTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get childTodayTitle;

  /// No description provided for @childTodayEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned for today.'**
  String get childTodayEmpty;

  /// No description provided for @childMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Mark done'**
  String get childMarkDone;

  /// No description provided for @childMarkedDone.
  ///
  /// In en, this message translates to:
  /// **'Marked as done'**
  String get childMarkedDone;

  /// No description provided for @childMarkDoneNotYet.
  ///
  /// In en, this message translates to:
  /// **'You can mark it once it starts.'**
  String get childMarkDoneNotYet;

  /// No description provided for @aiAnswerDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'This answer was generated by AI and may contain mistakes. Check the steps and the final result before relying on it.'**
  String get aiAnswerDisclaimer;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
