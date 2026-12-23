import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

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
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @common_cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get common_cancel;

  /// No description provided for @common_save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get common_save;

  /// No description provided for @common_edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get common_edit;

  /// No description provided for @common_done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get common_done;

  /// No description provided for @common_close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get common_close;

  /// No description provided for @common_delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get common_delete;

  /// No description provided for @common_back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get common_back;

  /// No description provided for @common_retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get common_retry;

  /// No description provided for @common_continue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get common_continue;

  /// No description provided for @common_next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get common_next;

  /// No description provided for @common_undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get common_undo;

  /// No description provided for @common_skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get common_skip;

  /// No description provided for @common_settings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get common_settings;

  /// No description provided for @common_more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get common_more;

  /// No description provided for @common_demo.
  ///
  /// In en, this message translates to:
  /// **'Development preview'**
  String get common_demo;

  /// No description provided for @common_save_error.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save. Your changes are still here. Try again.'**
  String get common_save_error;

  /// No description provided for @common_unavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable in this build'**
  String get common_unavailable;

  /// No description provided for @common_not_now.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get common_not_now;

  /// No description provided for @common_saving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get common_saving;

  /// No description provided for @common_none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get common_none;

  /// No description provided for @common_on.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get common_on;

  /// No description provided for @common_off.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get common_off;

  /// No description provided for @common_increase.
  ///
  /// In en, this message translates to:
  /// **'Increase {item}'**
  String common_increase(Object item);

  /// No description provided for @common_decrease.
  ///
  /// In en, this message translates to:
  /// **'Decrease {item}'**
  String common_decrease(Object item);

  /// No description provided for @common_count.
  ///
  /// In en, this message translates to:
  /// **'{value} of {total}'**
  String common_count(Object total, Object value);

  /// No description provided for @common_note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get common_note;

  /// No description provided for @brand_name.
  ///
  /// In en, this message translates to:
  /// **'GlowLog'**
  String get brand_name;

  /// No description provided for @brand_dev.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get brand_dev;

  /// No description provided for @brand_preview_notice.
  ///
  /// In en, this message translates to:
  /// **'Development build with sample data. Changes last until you close the app. Use fictional details only.'**
  String get brand_preview_notice;

  /// No description provided for @launch_error.
  ///
  /// In en, this message translates to:
  /// **'GlowLog can’t open your data right now'**
  String get launch_error;

  /// No description provided for @launch_recovery.
  ///
  /// In en, this message translates to:
  /// **'Your data hasn’t been changed. Try again, or view diagnostics for more information.'**
  String get launch_recovery;

  /// No description provided for @launch_update.
  ///
  /// In en, this message translates to:
  /// **'Updating your data…'**
  String get launch_update;

  /// No description provided for @launch_diagnostics.
  ///
  /// In en, this message translates to:
  /// **'View diagnostics'**
  String get launch_diagnostics;

  /// No description provided for @launch_unavailable.
  ///
  /// In en, this message translates to:
  /// **'The local data service isn’t connected. Your routines and photos are unavailable in this build.'**
  String get launch_unavailable;

  /// No description provided for @launch_storage.
  ///
  /// In en, this message translates to:
  /// **'Your phone is out of storage. Free up some space, then try again.'**
  String get launch_storage;

  /// No description provided for @today_greet_morning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get today_greet_morning;

  /// No description provided for @today_greet_afternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get today_greet_afternoon;

  /// No description provided for @today_greet_evening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get today_greet_evening;

  /// No description provided for @today_start.
  ///
  /// In en, this message translates to:
  /// **'Start routine'**
  String get today_start;

  /// No description provided for @today_continue.
  ///
  /// In en, this message translates to:
  /// **'Continue routine'**
  String get today_continue;

  /// No description provided for @today_start_early.
  ///
  /// In en, this message translates to:
  /// **'Start early'**
  String get today_start_early;

  /// No description provided for @today_first_title.
  ///
  /// In en, this message translates to:
  /// **'Start your first routine'**
  String get today_first_title;

  /// No description provided for @today_all_done.
  ///
  /// In en, this message translates to:
  /// **'All routines complete'**
  String get today_all_done;

  /// No description provided for @today_next_at.
  ///
  /// In en, this message translates to:
  /// **'Next: {routine} · {time}'**
  String today_next_at(Object routine, Object time);

  /// No description provided for @today_none_title.
  ///
  /// In en, this message translates to:
  /// **'No routines scheduled'**
  String get today_none_title;

  /// No description provided for @today_none_cta.
  ///
  /// In en, this message translates to:
  /// **'Do a routine anyway'**
  String get today_none_cta;

  /// No description provided for @today_not_done.
  ///
  /// In en, this message translates to:
  /// **'Not done yet'**
  String get today_not_done;

  /// No description provided for @today_do_now.
  ///
  /// In en, this message translates to:
  /// **'Do it now'**
  String get today_do_now;

  /// No description provided for @today_skip_today.
  ///
  /// In en, this message translates to:
  /// **'Skip today'**
  String get today_skip_today;

  /// No description provided for @today_welcome_back.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get today_welcome_back;

  /// No description provided for @today_welcome_body.
  ///
  /// In en, this message translates to:
  /// **'Start where you are. Your history is still here.'**
  String get today_welcome_body;

  /// No description provided for @today_rating_prompt.
  ///
  /// In en, this message translates to:
  /// **'How does your skin feel today?'**
  String get today_rating_prompt;

  /// NEEDS_CLINICAL_REVIEW today_irritated
  ///
  /// In en, this message translates to:
  /// **'My skin feels irritated'**
  String get today_irritated;

  /// NEEDS_CLINICAL_REVIEW today_irritated_short
  ///
  /// In en, this message translates to:
  /// **'Irritated?'**
  String get today_irritated_short;

  /// No description provided for @today_photo_day.
  ///
  /// In en, this message translates to:
  /// **'Photo day: {weekday}'**
  String today_photo_day(Object weekday);

  /// No description provided for @today_take.
  ///
  /// In en, this message translates to:
  /// **'Take photos'**
  String get today_take;

  /// No description provided for @today_first_photo.
  ///
  /// In en, this message translates to:
  /// **'Take your first photo'**
  String get today_first_photo;

  /// No description provided for @today_streak.
  ///
  /// In en, this message translates to:
  /// **'{n}-day streak'**
  String today_streak(Object n);

  /// No description provided for @today_streak_title.
  ///
  /// In en, this message translates to:
  /// **'Your streak'**
  String get today_streak_title;

  /// No description provided for @today_freeze_ready.
  ///
  /// In en, this message translates to:
  /// **'Freeze ready'**
  String get today_freeze_ready;

  /// No description provided for @today_freeze_used.
  ///
  /// In en, this message translates to:
  /// **'Freeze used this week'**
  String get today_freeze_used;

  /// No description provided for @today_freeze_offer.
  ///
  /// In en, this message translates to:
  /// **'Yesterday was missed. Use your streak freeze to keep your {n}-day streak?'**
  String today_freeze_offer(Object n);

  /// No description provided for @today_freeze_use.
  ///
  /// In en, this message translates to:
  /// **'Use freeze'**
  String get today_freeze_use;

  /// No description provided for @today_freeze_decline.
  ///
  /// In en, this message translates to:
  /// **'Let it go'**
  String get today_freeze_decline;

  /// No description provided for @today_freeze_description.
  ///
  /// In en, this message translates to:
  /// **'Complete all eligible steps to add a day. Unscheduled days don’t break your streak. A weekly freeze protects a missed day without adding a completion.'**
  String get today_freeze_description;

  /// No description provided for @today_reminders_off.
  ///
  /// In en, this message translates to:
  /// **'Reminders are off'**
  String get today_reminders_off;

  /// No description provided for @today_reminders_late.
  ///
  /// In en, this message translates to:
  /// **'Reminders may arrive late'**
  String get today_reminders_late;

  /// No description provided for @today_reminder_status.
  ///
  /// In en, this message translates to:
  /// **'Reminder status'**
  String get today_reminder_status;

  /// No description provided for @today_test_failed.
  ///
  /// In en, this message translates to:
  /// **'Check your test reminder'**
  String get today_test_failed;

  /// No description provided for @today_in_progress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get today_in_progress;

  /// No description provided for @today_skipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get today_skipped;

  /// No description provided for @today_missed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get today_missed;

  /// No description provided for @today_partial.
  ///
  /// In en, this message translates to:
  /// **'Partial'**
  String get today_partial;

  /// No description provided for @today_review.
  ///
  /// In en, this message translates to:
  /// **'Review steps'**
  String get today_review;

  /// No description provided for @today_review_detail.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} steps done'**
  String today_review_detail(Object done, Object total);

  /// No description provided for @today_progress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} steps done · {left} left'**
  String today_progress(Object done, Object left, Object total);

  /// No description provided for @today_routine.
  ///
  /// In en, this message translates to:
  /// **'{name} routine'**
  String today_routine(Object name);

  /// No description provided for @today_now.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get today_now;

  /// No description provided for @today_stale.
  ///
  /// In en, this message translates to:
  /// **'That reminder is no longer current'**
  String get today_stale;

  /// NEEDS_CLINICAL_REVIEW today_paused
  ///
  /// In en, this message translates to:
  /// **'Strong steps paused'**
  String get today_paused;

  /// NEEDS_CLINICAL_REVIEW today_pause_until
  ///
  /// In en, this message translates to:
  /// **'Strong steps paused until {date}'**
  String today_pause_until(Object date);

  /// NEEDS_CLINICAL_REVIEW today_pause_detail
  ///
  /// In en, this message translates to:
  /// **'Gentle routine is on'**
  String get today_pause_detail;

  /// NEEDS_CLINICAL_REVIEW today_pause_ask
  ///
  /// In en, this message translates to:
  /// **'Irritated two days in a row?'**
  String get today_pause_ask;

  /// NEEDS_CLINICAL_REVIEW | today_pause_offer
  ///
  /// In en, this message translates to:
  /// **'Review your options'**
  String get today_pause_offer;

  /// NEEDS_CLINICAL_REVIEW | today_pause_end
  ///
  /// In en, this message translates to:
  /// **'End pause'**
  String get today_pause_end;

  /// NEEDS_CLINICAL_REVIEW today_gentle
  ///
  /// In en, this message translates to:
  /// **'Gentle routine'**
  String get today_gentle;

  /// NEEDS_CLINICAL_REVIEW | today_none_steps
  ///
  /// In en, this message translates to:
  /// **'Steps paused'**
  String get today_none_steps;

  /// No description provided for @today_choose.
  ///
  /// In en, this message translates to:
  /// **'Choose a routine'**
  String get today_choose;

  /// No description provided for @today_missing.
  ///
  /// In en, this message translates to:
  /// **'Add a routine'**
  String get today_missing;

  /// No description provided for @today_resume.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get today_resume;

  /// No description provided for @today_next_step.
  ///
  /// In en, this message translates to:
  /// **'Next · {step}'**
  String today_next_step(Object step);

  /// No description provided for @today_schedule.
  ///
  /// In en, this message translates to:
  /// **'View schedule'**
  String get today_schedule;

  /// No description provided for @today_active.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get today_active;

  /// No description provided for @today_schedule_semantics.
  ///
  /// In en, this message translates to:
  /// **'Today’s schedule, now {time}'**
  String today_schedule_semantics(Object time);

  /// No description provided for @today_view_routines.
  ///
  /// In en, this message translates to:
  /// **'View routines'**
  String get today_view_routines;

  /// No description provided for @today_time_join.
  ///
  /// In en, this message translates to:
  /// **'{name} · {time}'**
  String today_time_join(Object name, Object time);

  /// No description provided for @today_history.
  ///
  /// In en, this message translates to:
  /// **'Freeze history'**
  String get today_history;

  /// No description provided for @today_next_plan.
  ///
  /// In en, this message translates to:
  /// **'Next · {name} · {day} · {time}'**
  String today_next_plan(Object day, Object name, Object time);

  /// No description provided for @today_new.
  ///
  /// In en, this message translates to:
  /// **'{name} · {n, plural, =1{1 step} other{{n} steps}}'**
  String today_new(num n, Object name);

  /// No description provided for @rate_label.
  ///
  /// In en, this message translates to:
  /// **'{n} of 5, {word}'**
  String rate_label(Object n, Object word);

  /// No description provided for @rate_saved.
  ///
  /// In en, this message translates to:
  /// **'Saved · {n} {word}'**
  String rate_saved(Object n, Object word);

  /// No description provided for @rate_breakouts_cta.
  ///
  /// In en, this message translates to:
  /// **'Count them'**
  String get rate_breakouts_cta;

  /// No description provided for @rate_notes_helper.
  ///
  /// In en, this message translates to:
  /// **'Notes aren’t locked by the Vault.'**
  String get rate_notes_helper;

  /// NEEDS_CLINICAL_REVIEW rate_irritated_now
  ///
  /// In en, this message translates to:
  /// **'I feel irritated now'**
  String get rate_irritated_now;

  /// NEEDS_CLINICAL_REVIEW rate_irritated_past
  ///
  /// In en, this message translates to:
  /// **'I felt irritated on {date}'**
  String rate_irritated_past(Object date);

  /// No description provided for @rate_details.
  ///
  /// In en, this message translates to:
  /// **'Check-in'**
  String get rate_details;

  /// No description provided for @rate_count.
  ///
  /// In en, this message translates to:
  /// **'Breakouts'**
  String get rate_count;

  /// No description provided for @rate_delete.
  ///
  /// In en, this message translates to:
  /// **'Delete check-in?'**
  String get rate_delete;

  /// No description provided for @rate_delete_impact.
  ///
  /// In en, this message translates to:
  /// **'Removes this day’s check-in from your reports.'**
  String get rate_delete_impact;

  /// No description provided for @rate_deleted.
  ///
  /// In en, this message translates to:
  /// **'Check-in deleted'**
  String get rate_deleted;

  /// No description provided for @rate_discard.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get rate_discard;

  /// No description provided for @rate_discard_body.
  ///
  /// In en, this message translates to:
  /// **'Your edits to this check-in won’t be saved.'**
  String get rate_discard_body;

  /// No description provided for @rate_discard_action.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get rate_discard_action;

  /// No description provided for @rate_success.
  ///
  /// In en, this message translates to:
  /// **'Check-in saved'**
  String get rate_success;

  /// No description provided for @rate_unknown.
  ///
  /// In en, this message translates to:
  /// **'Clear count'**
  String get rate_unknown;

  /// No description provided for @rate_edit_past.
  ///
  /// In en, this message translates to:
  /// **'How did your skin feel?'**
  String get rate_edit_past;

  /// No description provided for @rate_cancel_error.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save your check-in. Try again.'**
  String get rate_cancel_error;

  /// No description provided for @rate_undo_error.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t undo. Your check-in was changed.'**
  String get rate_undo_error;

  /// No description provided for @g_progress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get g_progress;

  /// No description provided for @g_details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get g_details;

  /// No description provided for @g_how.
  ///
  /// In en, this message translates to:
  /// **'How we calculate'**
  String get g_how;

  /// No description provided for @g_rating.
  ///
  /// In en, this message translates to:
  /// **'Skin rating'**
  String get g_rating;

  /// No description provided for @g_breakouts.
  ///
  /// In en, this message translates to:
  /// **'Breakouts'**
  String get g_breakouts;

  /// No description provided for @g_activity.
  ///
  /// In en, this message translates to:
  /// **'Daily activity'**
  String get g_activity;

  /// No description provided for @g_locked.
  ///
  /// In en, this message translates to:
  /// **'Vault locked'**
  String get g_locked;

  /// No description provided for @g_unlocked.
  ///
  /// In en, this message translates to:
  /// **'Vault unlocked'**
  String get g_unlocked;

  /// No description provided for @g_debug.
  ///
  /// In en, this message translates to:
  /// **'Design gallery'**
  String get g_debug;

  /// No description provided for @journal_retry.
  ///
  /// In en, this message translates to:
  /// **'Your latest changes haven’t been saved. Keep GlowLog open, check your storage and try again.'**
  String get journal_retry;

  /// No description provided for @journal_test.
  ///
  /// In en, this message translates to:
  /// **'Internal test build. Use fictional entries and synthetic photos while safety and security reviews are pending.'**
  String get journal_test;

  /// No description provided for @launch_opening.
  ///
  /// In en, this message translates to:
  /// **'Opening your journal…'**
  String get launch_opening;

  /// No description provided for @today_heading.
  ///
  /// In en, this message translates to:
  /// **'Next routine'**
  String get today_heading;

  /// No description provided for @today_day.
  ///
  /// In en, this message translates to:
  /// **'Your day'**
  String get today_day;

  /// No description provided for @today_upcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get today_upcoming;

  /// No description provided for @today_ready.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get today_ready;

  /// No description provided for @today_evening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get today_evening;

  /// No description provided for @today_manage.
  ///
  /// In en, this message translates to:
  /// **'Manage routines'**
  String get today_manage;

  /// No description provided for @today_scheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get today_scheduled;

  /// No description provided for @today_count.
  ///
  /// In en, this message translates to:
  /// **'Breakouts · {count}'**
  String today_count(Object count);

  /// No description provided for @today_completed.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} steps complete'**
  String today_completed(Object done, Object total);

  /// No description provided for @first_theme_title.
  ///
  /// In en, this message translates to:
  /// **'Choose a theme'**
  String get first_theme_title;

  /// No description provided for @first_theme_hint.
  ///
  /// In en, this message translates to:
  /// **'You can change this later in Appearance.'**
  String get first_theme_hint;

  /// No description provided for @first_theme_default.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get first_theme_default;

  /// No description provided for @onb_welcome_title.
  ///
  /// In en, this message translates to:
  /// **'Small habits.\nHonest results.'**
  String get onb_welcome_title;

  /// No description provided for @onb_welcome_body.
  ///
  /// In en, this message translates to:
  /// **'Your photos stay on this phone unless you choose to export them.'**
  String get onb_welcome_body;

  /// No description provided for @onb_privacy_link.
  ///
  /// In en, this message translates to:
  /// **'How privacy works'**
  String get onb_privacy_link;

  /// No description provided for @onb_age_label.
  ///
  /// In en, this message translates to:
  /// **'What’s your birth year?'**
  String get onb_age_label;

  /// No description provided for @onb_age_helper.
  ///
  /// In en, this message translates to:
  /// **'Only used to confirm you’re 18+. We don’t keep it.'**
  String get onb_age_helper;

  /// No description provided for @onb_age_hint.
  ///
  /// In en, this message translates to:
  /// **'YYYY'**
  String get onb_age_hint;

  /// No description provided for @onb_age_err_format.
  ///
  /// In en, this message translates to:
  /// **'Enter a four-digit year.'**
  String get onb_age_err_format;

  /// No description provided for @onb_age_err_invalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid year.'**
  String get onb_age_err_invalid;

  /// No description provided for @onb_age_confirm_title.
  ///
  /// In en, this message translates to:
  /// **'One quick check'**
  String get onb_age_confirm_title;

  /// No description provided for @onb_age_confirm_body.
  ///
  /// In en, this message translates to:
  /// **'Are you 18 or older?'**
  String get onb_age_confirm_body;

  /// No description provided for @onb_age_confirm_yes.
  ///
  /// In en, this message translates to:
  /// **'Yes, I’m 18 or older'**
  String get onb_age_confirm_yes;

  /// No description provided for @onb_age_confirm_no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get onb_age_confirm_no;

  /// No description provided for @onb_under18_title.
  ///
  /// In en, this message translates to:
  /// **'GlowLog is for adults right now'**
  String get onb_under18_title;

  /// NEEDS_CLINICAL_REVIEW onb_under18_body
  ///
  /// In en, this message translates to:
  /// **'Thanks for checking. If you have questions about your skin, a pharmacist or doctor is a good place to start.'**
  String get onb_under18_body;

  /// No description provided for @onb_under18_close.
  ///
  /// In en, this message translates to:
  /// **'Close app'**
  String get onb_under18_close;

  /// No description provided for @onb_wrong_year.
  ///
  /// In en, this message translates to:
  /// **'Entered the wrong year?'**
  String get onb_wrong_year;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Tell us a little about your skin'**
  String get onb_skin_title;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'This only picks a starting routine. You can change anything.'**
  String get onb_skin_body;

  /// No description provided for @onb_type.
  ///
  /// In en, this message translates to:
  /// **'Skin type'**
  String get onb_type;

  /// No description provided for @onb_concerns.
  ///
  /// In en, this message translates to:
  /// **'What would you like help with?'**
  String get onb_concerns;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Pick up to two'**
  String get onb_skin_concern_hint;

  /// No description provided for @onb_skip.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get onb_skip;

  /// No description provided for @onb_times_title.
  ///
  /// In en, this message translates to:
  /// **'When should we remind you?'**
  String get onb_times_title;

  /// No description provided for @onb_times_body.
  ///
  /// In en, this message translates to:
  /// **'Pick times you can actually keep.'**
  String get onb_times_body;

  /// No description provided for @onb_times_days.
  ///
  /// In en, this message translates to:
  /// **'Every day. You can pick days later in Routine.'**
  String get onb_times_days;

  /// No description provided for @onb_rem_title.
  ///
  /// In en, this message translates to:
  /// **'Let GlowLog remind you'**
  String get onb_rem_title;

  /// No description provided for @onb_rem_allow.
  ///
  /// In en, this message translates to:
  /// **'Allow reminders'**
  String get onb_rem_allow;

  /// No description provided for @onb_rem_denied.
  ///
  /// In en, this message translates to:
  /// **'Reminders are off. You can still do your routines from Today, and turn reminders on in More → Reminder settings.'**
  String get onb_rem_denied;

  /// No description provided for @onb_rem_exact_body.
  ///
  /// In en, this message translates to:
  /// **'Android needs your OK to schedule alarms at exact times.'**
  String get onb_rem_exact_body;

  /// No description provided for @onb_no_rem.
  ///
  /// In en, this message translates to:
  /// **'Continue without reminders'**
  String get onb_no_rem;

  /// No description provided for @onb_rem_chosen.
  ///
  /// In en, this message translates to:
  /// **'You chose reminders at {times}. Notifications look generic on your lock screen.'**
  String onb_rem_chosen(String times);

  /// No description provided for @onb_rem_morning.
  ///
  /// In en, this message translates to:
  /// **'Time for your morning routine.'**
  String get onb_rem_morning;

  /// No description provided for @onb_rem_night.
  ///
  /// In en, this message translates to:
  /// **'Time for your night routine.'**
  String get onb_rem_night;

  /// No description provided for @onb_ready_title.
  ///
  /// In en, this message translates to:
  /// **'Your routine is ready'**
  String get onb_ready_title;

  /// No description provided for @onb_ready_vault_note.
  ///
  /// In en, this message translates to:
  /// **'Photos and the private Vault are set up when you take your first photo. Nothing to do now.'**
  String get onb_ready_vault_note;

  /// No description provided for @onb_ready_go.
  ///
  /// In en, this message translates to:
  /// **'Go to Today'**
  String get onb_ready_go;

  /// No description provided for @onb_edit.
  ///
  /// In en, this message translates to:
  /// **'Edit routines'**
  String get onb_edit;

  /// No description provided for @onb_ask.
  ///
  /// In en, this message translates to:
  /// **'Why share a birth year?'**
  String get onb_ask;

  /// No description provided for @onb_progress.
  ///
  /// In en, this message translates to:
  /// **'{step} of 5'**
  String onb_progress(int step);

  /// No description provided for @onb_pending.
  ///
  /// In en, this message translates to:
  /// **'Preview only · Clinical review pending'**
  String get onb_pending;

  /// No description provided for @onb_choose.
  ///
  /// In en, this message translates to:
  /// **'Choose other'**
  String get onb_choose;

  /// No description provided for @onb_preview.
  ///
  /// In en, this message translates to:
  /// **'Preview steps'**
  String get onb_preview;

  /// No description provided for @onb_starter.
  ///
  /// In en, this message translates to:
  /// **'Your starter routine'**
  String get onb_starter;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Oily'**
  String get template_oily;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Dry'**
  String get template_dry;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Combination'**
  String get template_combination;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Sensitive'**
  String get template_sensitive;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get template_normal;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Not sure'**
  String get template_unsure;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Breakouts'**
  String get template_breakouts;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Dryness'**
  String get template_dryness;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Oiliness'**
  String get template_oiliness;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Dark spots or uneven tone'**
  String get template_tone;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Redness'**
  String get template_redness;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Just a simple routine'**
  String get template_simple;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get template_basic;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Oily / Acne-prone'**
  String get template_acne;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Dry / Sensitive'**
  String get template_gentle;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Cleanse'**
  String get template_cleanse;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Gentle cleanse'**
  String get template_gentle_cleanse;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Moisturize'**
  String get template_moisturize;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Light moisturizer'**
  String get template_light;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Rich moisturizer'**
  String get template_rich;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Sunscreen'**
  String get template_sunscreen;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Treatment (your own, optional)'**
  String get template_treatment;

  /// No description provided for @hb_add.
  ///
  /// In en, this message translates to:
  /// **'Add routine'**
  String get hb_add;

  /// No description provided for @hb_cap.
  ///
  /// In en, this message translates to:
  /// **'Private beta includes one custom routine.'**
  String get hb_cap;

  /// No description provided for @hb_empty.
  ///
  /// In en, this message translates to:
  /// **'No routines yet'**
  String get hb_empty;

  /// No description provided for @hb_use_template.
  ///
  /// In en, this message translates to:
  /// **'Use a template'**
  String get hb_use_template;

  /// No description provided for @hb_templates.
  ///
  /// In en, this message translates to:
  /// **'Templates'**
  String get hb_templates;

  /// No description provided for @hb_products.
  ///
  /// In en, this message translates to:
  /// **'Product log'**
  String get hb_products;

  /// No description provided for @hb_duplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate routine'**
  String get hb_duplicate;

  /// No description provided for @hb_custom.
  ///
  /// In en, this message translates to:
  /// **'New routine'**
  String get hb_custom;

  /// No description provided for @hb_copy.
  ///
  /// In en, this message translates to:
  /// **'{name} copy'**
  String hb_copy(String name);

  /// No description provided for @hb_archive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get hb_archive;

  /// No description provided for @hb_archive_title.
  ///
  /// In en, this message translates to:
  /// **'Archive {name}?'**
  String hb_archive_title(String name);

  /// No description provided for @hb_archive_body.
  ///
  /// In en, this message translates to:
  /// **'This removes the routine and turns off its reminders. Past logs stay in your history.'**
  String get hb_archive_body;

  /// No description provided for @hb_archived.
  ///
  /// In en, this message translates to:
  /// **'Routine archived'**
  String get hb_archived;

  /// No description provided for @hb_cannot_restore.
  ///
  /// In en, this message translates to:
  /// **'A routine already fills this slot.'**
  String get hb_cannot_restore;

  /// No description provided for @hb_edit_label.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String hb_edit_label(String name);

  /// No description provided for @hb_name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get hb_name;

  /// No description provided for @hb_time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get hb_time;

  /// No description provided for @hb_days.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get hb_days;

  /// No description provided for @hb_daily.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get hb_daily;

  /// No description provided for @hb_snooze.
  ///
  /// In en, this message translates to:
  /// **'Snooze'**
  String get hb_snooze;

  /// No description provided for @hb_minutes.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String hb_minutes(int n);

  /// No description provided for @hb_steps.
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get hb_steps;

  /// No description provided for @hb_step_count.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 step} other{{n} steps}}'**
  String hb_step_count(int n);

  /// No description provided for @hb_add_step.
  ///
  /// In en, this message translates to:
  /// **'Add step'**
  String get hb_add_step;

  /// No description provided for @hb_edit_step.
  ///
  /// In en, this message translates to:
  /// **'Edit step'**
  String get hb_edit_step;

  /// No description provided for @hb_rem_options.
  ///
  /// In en, this message translates to:
  /// **'Reminder options'**
  String get hb_rem_options;

  /// No description provided for @hb_rem_need_step.
  ///
  /// In en, this message translates to:
  /// **'Add a step before turning reminders on.'**
  String get hb_rem_need_step;

  /// No description provided for @hb_save_title.
  ///
  /// In en, this message translates to:
  /// **'Save changes?'**
  String get hb_save_title;

  /// No description provided for @hb_save_body.
  ///
  /// In en, this message translates to:
  /// **'Changes apply from now. Past days keep what you did then.'**
  String get hb_save_body;

  /// No description provided for @hb_in_progress.
  ///
  /// In en, this message translates to:
  /// **'You’re partway through today’s routine. It will finish with the current steps.'**
  String get hb_in_progress;

  /// No description provided for @hb_invalid_name.
  ///
  /// In en, this message translates to:
  /// **'Enter a name up to 30 characters.'**
  String get hb_invalid_name;

  /// No description provided for @hb_invalid_day.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one day.'**
  String get hb_invalid_day;

  /// No description provided for @hb_invalid_title.
  ///
  /// In en, this message translates to:
  /// **'Enter a step name up to 40 characters.'**
  String get hb_invalid_title;

  /// No description provided for @hb_step_cap.
  ///
  /// In en, this message translates to:
  /// **'You’ve reached 20 steps. Consider combining steps to keep things simple.'**
  String get hb_step_cap;

  /// No description provided for @hb_new_time.
  ///
  /// In en, this message translates to:
  /// **'New time · {time}'**
  String hb_new_time(String time);

  /// No description provided for @hb_new_name.
  ///
  /// In en, this message translates to:
  /// **'New name · {name}'**
  String hb_new_name(String name);

  /// No description provided for @hb_new_days.
  ///
  /// In en, this message translates to:
  /// **'Days · {days}'**
  String hb_new_days(String days);

  /// No description provided for @hb_new_steps.
  ///
  /// In en, this message translates to:
  /// **'Updated steps · {steps}'**
  String hb_new_steps(String steps);

  /// No description provided for @hb_moved.
  ///
  /// In en, this message translates to:
  /// **'Moved {name}'**
  String hb_moved(String name);

  /// No description provided for @hb_added.
  ///
  /// In en, this message translates to:
  /// **'Added {name}'**
  String hb_added(String name);

  /// No description provided for @hb_removed.
  ///
  /// In en, this message translates to:
  /// **'Removed {name}'**
  String hb_removed(String name);

  /// No description provided for @hb_edited.
  ///
  /// In en, this message translates to:
  /// **'Edited {name}'**
  String hb_edited(String name);

  /// No description provided for @hb_reminder_change.
  ///
  /// In en, this message translates to:
  /// **'Reminder · {state}'**
  String hb_reminder_change(String state);

  /// No description provided for @hb_saved.
  ///
  /// In en, this message translates to:
  /// **'Routine saved'**
  String get hb_saved;

  /// No description provided for @hb_stale.
  ///
  /// In en, this message translates to:
  /// **'This routine has changed. Reopen it to see the latest version.'**
  String get hb_stale;

  /// No description provided for @hb_rem_pend.
  ///
  /// In en, this message translates to:
  /// **'Routine time saved. Check reminder status to see how Android will deliver it.'**
  String get hb_rem_pend;

  /// No description provided for @hb_time_saved.
  ///
  /// In en, this message translates to:
  /// **'Routine time saved'**
  String get hb_time_saved;

  /// No description provided for @hb_product.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get hb_product;

  /// No description provided for @hb_timer.
  ///
  /// In en, this message translates to:
  /// **'Timer'**
  String get hb_timer;

  /// No description provided for @hb_seconds.
  ///
  /// In en, this message translates to:
  /// **'{n} s'**
  String hb_seconds(int n);

  /// No description provided for @hb_custom_timer.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get hb_custom_timer;

  /// No description provided for @hb_min_unit.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get hb_min_unit;

  /// No description provided for @hb_sec_unit.
  ///
  /// In en, this message translates to:
  /// **'Seconds'**
  String get hb_sec_unit;

  /// No description provided for @hb_duration_note.
  ///
  /// In en, this message translates to:
  /// **'Choose from 5 seconds to 10 minutes.'**
  String get hb_duration_note;

  /// No description provided for @hb_type.
  ///
  /// In en, this message translates to:
  /// **'Step type'**
  String get hb_type;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Active ingredient'**
  String get hb_active;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Mark sunscreen steps as Sunscreen so we can count your sunscreen days.'**
  String get hb_type_help;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Used to pause strong steps if your skin gets irritated. This isn’t medical advice.'**
  String get hb_active_help;

  /// No description provided for @hb_more.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get hb_more;

  /// No description provided for @hb_notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get hb_notes;

  /// No description provided for @hb_icon.
  ///
  /// In en, this message translates to:
  /// **'Icon and color'**
  String get hb_icon;

  /// No description provided for @hb_remove_step.
  ///
  /// In en, this message translates to:
  /// **'Delete step'**
  String get hb_remove_step;

  /// No description provided for @hb_remove_impact.
  ///
  /// In en, this message translates to:
  /// **'This removes {name} from your draft. Past days won’t change.'**
  String hb_remove_impact(String name);

  /// No description provided for @hb_use_days.
  ///
  /// In en, this message translates to:
  /// **'Choose specific days'**
  String get hb_use_days;

  /// No description provided for @hb_pick.
  ///
  /// In en, this message translates to:
  /// **'Choose a template'**
  String get hb_pick;

  /// No description provided for @hb_replace.
  ///
  /// In en, this message translates to:
  /// **'Replace Morning and Night steps'**
  String get hb_replace;

  /// No description provided for @hb_add_as.
  ///
  /// In en, this message translates to:
  /// **'Add as a new routine'**
  String get hb_add_as;

  /// No description provided for @hb_apply.
  ///
  /// In en, this message translates to:
  /// **'Apply template'**
  String get hb_apply;

  /// No description provided for @hb_replace_hint.
  ///
  /// In en, this message translates to:
  /// **'Review the steps before you replace anything.'**
  String get hb_replace_hint;

  /// No description provided for @hb_replace_diff.
  ///
  /// In en, this message translates to:
  /// **'{name} · {steps}'**
  String hb_replace_diff(String name, String steps);

  /// No description provided for @hb_manage.
  ///
  /// In en, this message translates to:
  /// **'Manage routine'**
  String get hb_manage;

  /// No description provided for @hb_choose_steps.
  ///
  /// In en, this message translates to:
  /// **'Choose steps for your new routine'**
  String get hb_choose_steps;

  /// No description provided for @hb_no_steps.
  ///
  /// In en, this message translates to:
  /// **'Add a step or use a template to get started.'**
  String get hb_no_steps;

  /// No description provided for @hb_unnamed.
  ///
  /// In en, this message translates to:
  /// **'Untitled step'**
  String get hb_unnamed;

  /// No description provided for @hb_override.
  ///
  /// In en, this message translates to:
  /// **'Use a different schedule'**
  String get hb_override;

  /// No description provided for @hb_every.
  ///
  /// In en, this message translates to:
  /// **'Every scheduled day'**
  String get hb_every;

  /// No description provided for @hb_reorder.
  ///
  /// In en, this message translates to:
  /// **'Reorder {name}'**
  String hb_reorder(String name);

  /// No description provided for @hb_rem_enabled.
  ///
  /// In en, this message translates to:
  /// **'Turn on reminder for {name}'**
  String hb_rem_enabled(String name);

  /// No description provided for @hb_rem_disabled.
  ///
  /// In en, this message translates to:
  /// **'Turn off reminder for {name}'**
  String hb_rem_disabled(String name);

  /// No description provided for @hb_status.
  ///
  /// In en, this message translates to:
  /// **'Reminder settings'**
  String get hb_status;

  /// No description provided for @hb_remind_me.
  ///
  /// In en, this message translates to:
  /// **'Remind me'**
  String get hb_remind_me;

  /// No description provided for @hb_start.
  ///
  /// In en, this message translates to:
  /// **'Start {name}'**
  String hb_start(String name);

  /// No description provided for @hb_changed.
  ///
  /// In en, this message translates to:
  /// **'This draft has changed. Please reopen the step.'**
  String get hb_changed;

  /// No description provided for @hb_remove_title.
  ///
  /// In en, this message translates to:
  /// **'Delete step?'**
  String get hb_remove_title;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Cleanser'**
  String get template_type_cleanser;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Moisturizer'**
  String get template_type_moisturizer;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Treatment'**
  String get template_type_treatment;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Mask'**
  String get template_type_mask;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get template_type_other;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Retinoid'**
  String get template_tag_retinoid;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'AHA'**
  String get template_tag_aha;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'BHA'**
  String get template_tag_bha;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Benzoyl peroxide'**
  String get template_tag_peroxide;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Vitamin C'**
  String get template_tag_vitamin;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Other active'**
  String get template_tag_other;

  /// No description provided for @ses_leave_title.
  ///
  /// In en, this message translates to:
  /// **'Leave routine?'**
  String get ses_leave_title;

  /// No description provided for @ses_leave_body.
  ///
  /// In en, this message translates to:
  /// **'Your progress is saved.'**
  String get ses_leave_body;

  /// No description provided for @ses_leave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get ses_leave;

  /// No description provided for @ses_stay.
  ///
  /// In en, this message translates to:
  /// **'Keep going'**
  String get ses_stay;

  /// No description provided for @ses_skip_title.
  ///
  /// In en, this message translates to:
  /// **'Skip this step?'**
  String get ses_skip_title;

  /// No description provided for @ses_skip_routine.
  ///
  /// In en, this message translates to:
  /// **'Skip this routine?'**
  String get ses_skip_routine;

  /// No description provided for @ses_skip_confirm.
  ///
  /// In en, this message translates to:
  /// **'Skip step'**
  String get ses_skip_confirm;

  /// No description provided for @ses_skip_ran_out.
  ///
  /// In en, this message translates to:
  /// **'I ran out of product'**
  String get ses_skip_ran_out;

  /// No description provided for @ses_skip_no_time.
  ///
  /// In en, this message translates to:
  /// **'I don’t have time'**
  String get ses_skip_no_time;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'My skin is irritated'**
  String get ses_skip_irritated;

  /// No description provided for @ses_skip_other.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get ses_skip_other;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Won’t lower your consistency score.'**
  String get ses_skip_irritated_note;

  /// No description provided for @ses_timer_alerts_off.
  ///
  /// In en, this message translates to:
  /// **'Timer alerts are off. Keep this screen open.'**
  String get ses_timer_alerts_off;

  /// No description provided for @ses_fin_title.
  ///
  /// In en, this message translates to:
  /// **'{name} done'**
  String ses_fin_title(String name);

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Skipping when your skin is irritated is a good call. We didn’t count it against you.'**
  String get ses_fin_irritated;

  /// No description provided for @ses_fin_first.
  ///
  /// In en, this message translates to:
  /// **'First routine done. That’s the hardest one.'**
  String get ses_fin_first;

  /// No description provided for @ses_fin_night.
  ///
  /// In en, this message translates to:
  /// **'Night done. See you in the morning.'**
  String get ses_fin_night;

  /// No description provided for @ses_freeze.
  ///
  /// In en, this message translates to:
  /// **'Freeze used. Your streak is safe.'**
  String get ses_freeze;

  /// No description provided for @ses_sunscreen.
  ///
  /// In en, this message translates to:
  /// **'Sunscreen done'**
  String get ses_sunscreen;

  /// No description provided for @ses_options.
  ///
  /// In en, this message translates to:
  /// **'See options'**
  String get ses_options;

  /// No description provided for @ses_undo.
  ///
  /// In en, this message translates to:
  /// **'Undo last step'**
  String get ses_undo;

  /// No description provided for @ses_error.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save that step. Try again.'**
  String get ses_error;

  /// No description provided for @ses_step_done.
  ///
  /// In en, this message translates to:
  /// **'Step done'**
  String get ses_step_done;

  /// No description provided for @ses_step_skipped.
  ///
  /// In en, this message translates to:
  /// **'Step skipped'**
  String get ses_step_skipped;

  /// No description provided for @ses_routine_skipped.
  ///
  /// In en, this message translates to:
  /// **'Routine skipped'**
  String get ses_routine_skipped;

  /// No description provided for @ses_saved.
  ///
  /// In en, this message translates to:
  /// **'Step restored'**
  String get ses_saved;

  /// No description provided for @ses_paused.
  ///
  /// In en, this message translates to:
  /// **'Excused'**
  String get ses_paused;

  /// No description provided for @ses_add_time.
  ///
  /// In en, this message translates to:
  /// **'+30 s'**
  String get ses_add_time;

  /// No description provided for @ses_timer_limit.
  ///
  /// In en, this message translates to:
  /// **'A timer can run for up to 60 minutes.'**
  String get ses_timer_limit;

  /// No description provided for @ses_timer_busy.
  ///
  /// In en, this message translates to:
  /// **'Another step timer is running.'**
  String get ses_timer_busy;

  /// No description provided for @ses_timer_switch.
  ///
  /// In en, this message translates to:
  /// **'Pause the other timer and start this one? You can resume the paused timer from its routine.'**
  String get ses_timer_switch;

  /// No description provided for @ses_timer_confirm.
  ///
  /// In en, this message translates to:
  /// **'Pause and start'**
  String get ses_timer_confirm;

  /// No description provided for @ses_undo_expired.
  ///
  /// In en, this message translates to:
  /// **'That step can no longer be undone.'**
  String get ses_undo_expired;

  /// No description provided for @ses_start_timer.
  ///
  /// In en, this message translates to:
  /// **'Start timer'**
  String get ses_start_timer;

  /// No description provided for @ses_mark.
  ///
  /// In en, this message translates to:
  /// **'Mark done'**
  String get ses_mark;

  /// No description provided for @ses_return.
  ///
  /// In en, this message translates to:
  /// **'Back to Today'**
  String get ses_return;

  /// No description provided for @rm_time.
  ///
  /// In en, this message translates to:
  /// **'Alarm timing'**
  String get rm_time;

  /// No description provided for @rm_approx.
  ///
  /// In en, this message translates to:
  /// **'Use approximate times'**
  String get rm_approx;

  /// No description provided for @rm_timing.
  ///
  /// In en, this message translates to:
  /// **'Change timing'**
  String get rm_timing;

  /// No description provided for @rm_alarm.
  ///
  /// In en, this message translates to:
  /// **'Open alarm settings'**
  String get rm_alarm;

  /// No description provided for @rm_request.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications?'**
  String get rm_request;

  /// No description provided for @rm_choose.
  ///
  /// In en, this message translates to:
  /// **'You can change this later in Android notification settings.'**
  String get rm_choose;

  /// No description provided for @rm_simulation.
  ///
  /// In en, this message translates to:
  /// **'Open GlowLog once a week to renew your next seven days of reminders. After a restart, unlock your phone and reopen GlowLog. Android may delay or block alerts.'**
  String get rm_simulation;

  /// No description provided for @rm_allow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get rm_allow;

  /// No description provided for @rm_deny.
  ///
  /// In en, this message translates to:
  /// **'Don’t allow'**
  String get rm_deny;

  /// No description provided for @rm_exact.
  ///
  /// In en, this message translates to:
  /// **'Exact'**
  String get rm_exact;

  /// No description provided for @rm_inexact.
  ///
  /// In en, this message translates to:
  /// **'Approximate'**
  String get rm_inexact;

  /// No description provided for @rm_allowed.
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get rm_allowed;

  /// No description provided for @rm_blocked.
  ///
  /// In en, this message translates to:
  /// **'Denied'**
  String get rm_blocked;

  /// No description provided for @rm_post.
  ///
  /// In en, this message translates to:
  /// **'Weekly report reminder'**
  String get rm_post;

  /// No description provided for @rm_combined.
  ///
  /// In en, this message translates to:
  /// **'Combined with Photo Day in one notification.'**
  String get rm_combined;

  /// No description provided for @rm_follow.
  ///
  /// In en, this message translates to:
  /// **'Follow-up after a missed routine'**
  String get rm_follow;

  /// No description provided for @rm_follow_hint.
  ///
  /// In en, this message translates to:
  /// **'One reminder after 30 minutes. Dropped first if the limit is reached.'**
  String get rm_follow_hint;

  /// No description provided for @rm_budget.
  ///
  /// In en, this message translates to:
  /// **'Nudge budget'**
  String get rm_budget;

  /// No description provided for @rm_budget_hint.
  ///
  /// In en, this message translates to:
  /// **'Today · {used} of {total} used. Routine alarms never count.'**
  String rm_budget_hint(int total, int used);

  /// No description provided for @rm_quiet.
  ///
  /// In en, this message translates to:
  /// **'Quiet hours'**
  String get rm_quiet;

  /// No description provided for @rm_quiet_hint.
  ///
  /// In en, this message translates to:
  /// **'Applies only to nudges. Your scheduled alarms stay on.'**
  String get rm_quiet_hint;

  /// No description provided for @rm_week.
  ///
  /// In en, this message translates to:
  /// **'Week starts on'**
  String get rm_week;

  /// No description provided for @rm_week_hint.
  ///
  /// In en, this message translates to:
  /// **'Changes the date ranges in Reports.'**
  String get rm_week_hint;

  /// No description provided for @rm_photo.
  ///
  /// In en, this message translates to:
  /// **'Photo Day'**
  String get rm_photo;

  /// No description provided for @rm_photo_day.
  ///
  /// In en, this message translates to:
  /// **'Weekday'**
  String get rm_photo_day;

  /// No description provided for @rm_start.
  ///
  /// In en, this message translates to:
  /// **'Starts at'**
  String get rm_start;

  /// No description provided for @rm_end.
  ///
  /// In en, this message translates to:
  /// **'Ends at'**
  String get rm_end;

  /// No description provided for @rm_nudge.
  ///
  /// In en, this message translates to:
  /// **'Daily nudges'**
  String get rm_nudge;

  /// No description provided for @rm_channel.
  ///
  /// In en, this message translates to:
  /// **'Reminder channel'**
  String get rm_channel;

  /// No description provided for @rm_saver.
  ///
  /// In en, this message translates to:
  /// **'Battery saver for GlowLog'**
  String get rm_saver;

  /// No description provided for @rm_dnd.
  ///
  /// In en, this message translates to:
  /// **'Do Not Disturb'**
  String get rm_dnd;

  /// No description provided for @rm_silence.
  ///
  /// In en, this message translates to:
  /// **'May silence reminders'**
  String get rm_silence;

  /// No description provided for @rm_last.
  ///
  /// In en, this message translates to:
  /// **'Last checked'**
  String get rm_last;

  /// No description provided for @rm_today.
  ///
  /// In en, this message translates to:
  /// **'Today · {time}'**
  String rm_today(String time);

  /// No description provided for @rm_notice.
  ///
  /// In en, this message translates to:
  /// **'Android can still delay or block reminders. Check notifications, battery saver and Do Not Disturb. Force-stopping GlowLog also stops reminders until you reopen it.'**
  String get rm_notice;

  /// No description provided for @rm_send.
  ///
  /// In en, this message translates to:
  /// **'Send a test reminder'**
  String get rm_send;

  /// No description provided for @rm_test_pending.
  ///
  /// In en, this message translates to:
  /// **'Testing in {n} s…'**
  String rm_test_pending(int n);

  /// No description provided for @rm_test_attempt.
  ///
  /// In en, this message translates to:
  /// **'Tried on time'**
  String get rm_test_attempt;

  /// No description provided for @rm_test_fail.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t send a test reminder.'**
  String get rm_test_fail;

  /// No description provided for @rm_test_note.
  ///
  /// In en, this message translates to:
  /// **'The test measures a post attempt. Only you can confirm whether you saw or heard a reminder.'**
  String get rm_test_note;

  /// No description provided for @rm_help.
  ///
  /// In en, this message translates to:
  /// **'Troubleshooting for your phone'**
  String get rm_help;

  /// No description provided for @rm_notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get rm_notifications;

  /// No description provided for @rm_problems.
  ///
  /// In en, this message translates to:
  /// **'Check app notifications and the Routine reminders channel. Reopen GlowLog after a force-stop.'**
  String get rm_problems;

  /// No description provided for @rm_mi.
  ///
  /// In en, this message translates to:
  /// **'Check Autostart, then Battery saver under GlowLog’s app settings.'**
  String get rm_mi;

  /// No description provided for @rm_oppo.
  ///
  /// In en, this message translates to:
  /// **'Check Auto launch and allow background activity in app battery settings.'**
  String get rm_oppo;

  /// No description provided for @rm_vivo.
  ///
  /// In en, this message translates to:
  /// **'Look for Autostart and High background power consumption under app management.'**
  String get rm_vivo;

  /// No description provided for @rm_samsung.
  ///
  /// In en, this message translates to:
  /// **'Check Background usage limits. Make sure GlowLog isn’t in Sleeping apps.'**
  String get rm_samsung;

  /// No description provided for @rm_huawei.
  ///
  /// In en, this message translates to:
  /// **'Check App launch under Battery. Review automatic management for GlowLog.'**
  String get rm_huawei;

  /// No description provided for @rm_other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get rm_other;

  /// No description provided for @rm_unavailable.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t read Android settings.'**
  String get rm_unavailable;

  /// No description provided for @rm_changing.
  ///
  /// In en, this message translates to:
  /// **'Use exact times'**
  String get rm_changing;

  /// No description provided for @rm_budget_zero.
  ///
  /// In en, this message translates to:
  /// **'Nudges are off because the limit is zero.'**
  String get rm_budget_zero;

  /// No description provided for @rm_disabled.
  ///
  /// In en, this message translates to:
  /// **'No routines yet. Add one in Routine.'**
  String get rm_disabled;

  /// No description provided for @rm_invalid_quiet.
  ///
  /// In en, this message translates to:
  /// **'Choose different start and end times.'**
  String get rm_invalid_quiet;

  /// No description provided for @rm_test_retry.
  ///
  /// In en, this message translates to:
  /// **'Try a test reminder again'**
  String get rm_test_retry;

  /// No description provided for @rm_channel_help.
  ///
  /// In en, this message translates to:
  /// **'A blocked channel stops routine reminders even when notifications are allowed.'**
  String get rm_channel_help;

  /// No description provided for @rm_late.
  ///
  /// In en, this message translates to:
  /// **'Tried late'**
  String get rm_late;

  /// No description provided for @rm_open_system.
  ///
  /// In en, this message translates to:
  /// **'Open notification settings'**
  String get rm_open_system;

  /// No description provided for @rm_open_error.
  ///
  /// In en, this message translates to:
  /// **'Device settings aren’t available here.'**
  String get rm_open_error;

  /// No description provided for @rm_ch1.
  ///
  /// In en, this message translates to:
  /// **'Routine reminders'**
  String get rm_ch1;

  /// No description provided for @rm_ch2.
  ///
  /// In en, this message translates to:
  /// **'Timers'**
  String get rm_ch2;

  /// No description provided for @rm_ch3.
  ///
  /// In en, this message translates to:
  /// **'Follow-ups and nudges'**
  String get rm_ch3;

  /// No description provided for @rm_ch4.
  ///
  /// In en, this message translates to:
  /// **'Photo Day and reports'**
  String get rm_ch4;

  /// NEEDS_CLINICAL_REVIEW rm_budget_detail
  ///
  /// In en, this message translates to:
  /// **'This limit applies to follow-ups, Photo Day, reports and patch tests.'**
  String get rm_budget_detail;

  /// No description provided for @rm_checking.
  ///
  /// In en, this message translates to:
  /// **'Checking Android settings…'**
  String get rm_checking;

  /// No description provided for @rm_check_again.
  ///
  /// In en, this message translates to:
  /// **'Check test result'**
  String get rm_check_again;

  /// No description provided for @rm_unconfirmed.
  ///
  /// In en, this message translates to:
  /// **'Android has not confirmed a post attempt yet.'**
  String get rm_unconfirmed;

  /// No description provided for @rm_repair.
  ///
  /// In en, this message translates to:
  /// **'Some reminders need attention. Reopen GlowLog to try again.'**
  String get rm_repair;

  /// No description provided for @rm_force.
  ///
  /// In en, this message translates to:
  /// **'Battery saver and Do Not Disturb can limit reminders. After a force-stop, reopen GlowLog.'**
  String get rm_force;

  /// No description provided for @rm_approx_warning.
  ///
  /// In en, this message translates to:
  /// **'Reminders may arrive late or be suppressed by system settings. Turn on exact alarms in Settings.'**
  String get rm_approx_warning;

  /// No description provided for @rm_restricted.
  ///
  /// In en, this message translates to:
  /// **'Restricted'**
  String get rm_restricted;

  /// No description provided for @rm_attempt_counts.
  ///
  /// In en, this message translates to:
  /// **'Recent routine reminders'**
  String get rm_attempt_counts;

  /// No description provided for @rm_attempt_summary.
  ///
  /// In en, this message translates to:
  /// **'{onTime} on time · {late} late · {missed} missed · {blocked} blocked · {unknown} unknown'**
  String rm_attempt_summary(
    int onTime,
    int late,
    int missed,
    int blocked,
    int unknown,
  );

  /// No description provided for @calendar_title.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendar_title;

  /// No description provided for @calendar_hint.
  ///
  /// In en, this message translates to:
  /// **'Review routines, check-ins and product changes by date.'**
  String get calendar_hint;

  /// No description provided for @calendar_extra.
  ///
  /// In en, this message translates to:
  /// **'Extra routine · excluded from consistency'**
  String get calendar_extra;

  /// No description provided for @calendar_frozen.
  ///
  /// In en, this message translates to:
  /// **'Freeze used on this day'**
  String get calendar_frozen;

  /// No description provided for @calendar_protected.
  ///
  /// In en, this message translates to:
  /// **'A freeze preserves your streak. Steps completed stay the same.'**
  String get calendar_protected;

  /// No description provided for @calendar_jump.
  ///
  /// In en, this message translates to:
  /// **'Choose a date'**
  String get calendar_jump;

  /// No description provided for @calendar_checkin.
  ///
  /// In en, this message translates to:
  /// **'Add a check-in'**
  String get calendar_checkin;

  /// No description provided for @calendar_key.
  ///
  /// In en, this message translates to:
  /// **'A tick means all eligible steps were done. A line means some were unfinished. A snowflake marks a freeze.'**
  String get calendar_key;

  /// No description provided for @calendar_manual.
  ///
  /// In en, this message translates to:
  /// **'Extra routine'**
  String get calendar_manual;

  /// No description provided for @calendar_edited.
  ///
  /// In en, this message translates to:
  /// **'Edit check-in'**
  String get calendar_edited;

  /// No description provided for @calendar_recorded.
  ///
  /// In en, this message translates to:
  /// **'Check-in recorded'**
  String get calendar_recorded;

  /// No description provided for @freeze_expired.
  ///
  /// In en, this message translates to:
  /// **'This freeze is no longer available. Check your streak again.'**
  String get freeze_expired;

  /// NEEDS_CLINICAL_REVIEW | Explicit manual session during an active pause
  ///
  /// In en, this message translates to:
  /// **'Start gentle routine'**
  String get saf_gentle_start;

  /// NEEDS_CLINICAL_REVIEW | Explain manual run status at launch
  ///
  /// In en, this message translates to:
  /// **'This extra routine won’t change your scheduled steps or consistency.'**
  String get saf_gentle_note;

  /// NEEDS_CLINICAL_REVIEW | Patch reminder request saved locally
  ///
  /// In en, this message translates to:
  /// **'Reminder requested for tomorrow. Your phone settings can affect delivery.'**
  String get saf_patch_saved;

  /// NEEDS_CLINICAL_REVIEW | Invalid patch reminder time
  ///
  /// In en, this message translates to:
  /// **'That time is in your quiet hours. Choose a different time.'**
  String get saf_patch_quiet;

  /// NEEDS_CLINICAL_REVIEW | No space in tomorrow’s supplementary budget
  ///
  /// In en, this message translates to:
  /// **'You’ve used tomorrow’s reminder budget. Your product change is still logged.'**
  String get saf_patch_limit;

  /// NEEDS_CLINICAL_REVIEW | prod_same
  ///
  /// In en, this message translates to:
  /// **'Enter a different name for the new product.'**
  String get prod_same;

  /// NEEDS_CLINICAL_REVIEW | prod_undo_failed
  ///
  /// In en, this message translates to:
  /// **'Couldn’t undo that product change. Check your product log.'**
  String get prod_undo_failed;

  /// NEEDS_CLINICAL_REVIEW | Breakout coverage for neighboring weekly windows. A recorded zero is included.
  ///
  /// In en, this message translates to:
  /// **'Breakout counts logged on {previous} of 7 days last week and {current} of 7 this week.'**
  String rep_counts_both(int previous, int current);

  /// No description provided for @vlt_intro_title.
  ///
  /// In en, this message translates to:
  /// **'Take photos you can compare'**
  String get vlt_intro_title;

  /// No description provided for @vlt_intro_align.
  ///
  /// In en, this message translates to:
  /// **'Use the same angle each week. Next time, a faint outline helps you line up.'**
  String get vlt_intro_align;

  /// No description provided for @vlt_intro_alt.
  ///
  /// In en, this message translates to:
  /// **'Matching frames show how to repeat the same position.'**
  String get vlt_intro_alt;

  /// No description provided for @vlt_intro_2.
  ///
  /// In en, this message translates to:
  /// **'Routines and ratings open without the lock.'**
  String get vlt_intro_2;

  /// No description provided for @vlt_preview.
  ///
  /// In en, this message translates to:
  /// **'Preview only. Use a made-up lock. All images are illustrations and changes stay in memory.'**
  String get vlt_preview;

  /// No description provided for @vlt_prep.
  ///
  /// In en, this message translates to:
  /// **'Have paper ready for 8 groups of 4 characters.'**
  String get vlt_prep;

  /// No description provided for @vlt_setup_trade.
  ///
  /// In en, this message translates to:
  /// **'If you lose access and the code, we can’t recover your photos. The code isn’t a backup.'**
  String get vlt_setup_trade;

  /// No description provided for @vlt_setup_start.
  ///
  /// In en, this message translates to:
  /// **'Set up for photos'**
  String get vlt_setup_start;

  /// vlt setup progress
  ///
  /// In en, this message translates to:
  /// **'Step {n} of 3'**
  String vlt_setup_progress(int n);

  /// No description provided for @vlt_setup_lock.
  ///
  /// In en, this message translates to:
  /// **'Choose a lock'**
  String get vlt_setup_lock;

  /// No description provided for @vlt_setup_write.
  ///
  /// In en, this message translates to:
  /// **'Write the code'**
  String get vlt_setup_write;

  /// No description provided for @vlt_setup_confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm the code'**
  String get vlt_setup_confirm;

  /// No description provided for @vlt_setup_import.
  ///
  /// In en, this message translates to:
  /// **'Import instead'**
  String get vlt_setup_import;

  /// No description provided for @vlt_limits.
  ///
  /// In en, this message translates to:
  /// **'What the Vault can and can’t do'**
  String get vlt_limits;

  /// No description provided for @vlt_setup_exit.
  ///
  /// In en, this message translates to:
  /// **'Stop setup?'**
  String get vlt_setup_exit;

  /// No description provided for @vlt_stop_body.
  ///
  /// In en, this message translates to:
  /// **'Your unfinished lock and recovery code will be discarded.'**
  String get vlt_stop_body;

  /// No description provided for @vlt_stop_action.
  ///
  /// In en, this message translates to:
  /// **'Stop setup'**
  String get vlt_stop_action;

  /// No description provided for @vlt_keep.
  ///
  /// In en, this message translates to:
  /// **'Keep going'**
  String get vlt_keep;

  /// No description provided for @vlt_no_access.
  ///
  /// In en, this message translates to:
  /// **'We can’t open these photos without a working unlock method or recovery code. You can still use routines and ratings.'**
  String get vlt_no_access;

  /// No description provided for @vlt_locked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get vlt_locked;

  /// No description provided for @vlt_pin.
  ///
  /// In en, this message translates to:
  /// **'PIN'**
  String get vlt_pin;

  /// No description provided for @vlt_pass.
  ///
  /// In en, this message translates to:
  /// **'passphrase'**
  String get vlt_pass;

  /// vlt enter
  ///
  /// In en, this message translates to:
  /// **'Enter your {method}'**
  String vlt_enter(String method);

  /// No description provided for @vlt_repeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat your PIN'**
  String get vlt_repeat;

  /// No description provided for @vlt_enter_new.
  ///
  /// In en, this message translates to:
  /// **'Choose a new PIN'**
  String get vlt_enter_new;

  /// No description provided for @vlt_digits.
  ///
  /// In en, this message translates to:
  /// **'Use 6–12 digits. Choose a code just for this preview.'**
  String get vlt_digits;

  /// No description provided for @vlt_pin_weak.
  ///
  /// In en, this message translates to:
  /// **'Pick a PIN that’s harder to guess.'**
  String get vlt_pin_weak;

  /// No description provided for @vlt_mismatch.
  ///
  /// In en, this message translates to:
  /// **'Those PINs don’t match. Try the second one again.'**
  String get vlt_mismatch;

  /// No description provided for @vlt_use_pass.
  ///
  /// In en, this message translates to:
  /// **'Use a passphrase'**
  String get vlt_use_pass;

  /// No description provided for @vlt_use_pin.
  ///
  /// In en, this message translates to:
  /// **'Use a PIN'**
  String get vlt_use_pin;

  /// No description provided for @vlt_pass_low.
  ///
  /// In en, this message translates to:
  /// **'Use at least 10 characters and several unrelated words.'**
  String get vlt_pass_low;

  /// No description provided for @vlt_pass_ok.
  ///
  /// In en, this message translates to:
  /// **'A longer phrase is harder to guess.'**
  String get vlt_pass_ok;

  /// vlt wrong
  ///
  /// In en, this message translates to:
  /// **'That {method} doesn’t match.'**
  String vlt_wrong(String method);

  /// No description provided for @vlt_attempts.
  ///
  /// In en, this message translates to:
  /// **'Five failed attempts start a wait before trying again.'**
  String get vlt_attempts;

  /// vlt forgot
  ///
  /// In en, this message translates to:
  /// **'Forgot your {method}?'**
  String vlt_forgot(String method);

  /// No description provided for @vlt_try_rec.
  ///
  /// In en, this message translates to:
  /// **'Use recovery code'**
  String get vlt_try_rec;

  /// No description provided for @vlt_to_today.
  ///
  /// In en, this message translates to:
  /// **'Back to Today'**
  String get vlt_to_today;

  /// No description provided for @vlt_rec_title.
  ///
  /// In en, this message translates to:
  /// **'Your recovery code'**
  String get vlt_rec_title;

  /// vlt rec body
  ///
  /// In en, this message translates to:
  /// **'This can unlock your Vault if you forget your {method} on this phone. It can’t bring back photos if you uninstall the app or wipe data.'**
  String vlt_rec_body(String method);

  /// No description provided for @vlt_rec_paper.
  ///
  /// In en, this message translates to:
  /// **'Write it on paper and keep it somewhere safe, away from this phone.'**
  String get vlt_rec_paper;

  /// No description provided for @vlt_paper_done.
  ///
  /// In en, this message translates to:
  /// **'I’ve written it down'**
  String get vlt_paper_done;

  /// vlt rec confirm
  ///
  /// In en, this message translates to:
  /// **'To check it, enter groups {a} and {b}.'**
  String vlt_rec_confirm(int a, int b);

  /// No description provided for @vlt_code_help.
  ///
  /// In en, this message translates to:
  /// **'Which code do I enter?'**
  String get vlt_code_help;

  /// No description provided for @vlt_lock_help.
  ///
  /// In en, this message translates to:
  /// **'Use the {method} you chose for this Vault. Your phone lock and recovery code are separate.'**
  String vlt_lock_help(Object method);

  /// No description provided for @vlt_choose_help.
  ///
  /// In en, this message translates to:
  /// **'Choose a {method} just for your Vault. Enter it twice to confirm it. GlowLog provides a separate recovery code.'**
  String vlt_choose_help(Object method);

  /// No description provided for @vlt_confirm_help.
  ///
  /// In en, this message translates to:
  /// **'Use the recovery code you just wrote down. Copy the four characters from group {a} into the first field and group {b} into the second. Leave out the group numbers. Your Vault PIN or passphrase is separate.'**
  String vlt_confirm_help(Object a, Object b);

  /// No description provided for @vlt_recovery_help.
  ///
  /// In en, this message translates to:
  /// **'Use the latest recovery code you saved for this Vault. Enter all eight groups in order, with four characters in each. The code uses digits 0–9 and letters A–F.'**
  String get vlt_recovery_help;

  /// No description provided for @vlt_rec_wrong.
  ///
  /// In en, this message translates to:
  /// **'That doesn’t match. Check your paper copy.'**
  String get vlt_rec_wrong;

  /// No description provided for @vlt_rec_enter.
  ///
  /// In en, this message translates to:
  /// **'Enter all eight groups in order.'**
  String get vlt_rec_enter;

  /// No description provided for @vlt_rec_error.
  ///
  /// In en, this message translates to:
  /// **'That code doesn’t match.'**
  String get vlt_rec_error;

  /// No description provided for @vlt_rec_replace.
  ///
  /// In en, this message translates to:
  /// **'After recovery, choose a new PIN to get back to your photos.'**
  String get vlt_rec_replace;

  /// No description provided for @vlt_storage_err.
  ///
  /// In en, this message translates to:
  /// **'The Vault storage can’t be opened right now. Your photos haven’t been changed.'**
  String get vlt_storage_err;

  /// No description provided for @vlt_unavailable.
  ///
  /// In en, this message translates to:
  /// **'The Vault needs a protected window and local storage service. Routines and ratings are still available.'**
  String get vlt_unavailable;

  /// No description provided for @vlt_demo_lock.
  ///
  /// In en, this message translates to:
  /// **'Sample Vault · Use the PIN from the design gallery.'**
  String get vlt_demo_lock;

  /// No description provided for @vlt_change.
  ///
  /// In en, this message translates to:
  /// **'Change PIN or passphrase'**
  String get vlt_change;

  /// No description provided for @vlt_new_code.
  ///
  /// In en, this message translates to:
  /// **'Make a new recovery code'**
  String get vlt_new_code;

  /// No description provided for @vlt_success.
  ///
  /// In en, this message translates to:
  /// **'Your Vault lock is updated.'**
  String get vlt_success;

  /// No description provided for @vlt_code_success.
  ///
  /// In en, this message translates to:
  /// **'Your new recovery code is ready. The previous one no longer works.'**
  String get vlt_code_success;

  /// No description provided for @vlt_settings.
  ///
  /// In en, this message translates to:
  /// **'Vault settings'**
  String get vlt_settings;

  /// No description provided for @vlt_recovery.
  ///
  /// In en, this message translates to:
  /// **'Recovery and backup'**
  String get vlt_recovery;

  /// No description provided for @vlt_protect.
  ///
  /// In en, this message translates to:
  /// **'Screenshot protection'**
  String get vlt_protect;

  /// No description provided for @vlt_on.
  ///
  /// In en, this message translates to:
  /// **'On for the Vault'**
  String get vlt_on;

  /// No description provided for @vlt_idle.
  ///
  /// In en, this message translates to:
  /// **'Auto-lock when idle'**
  String get vlt_idle;

  /// No description provided for @vlt_idle_desc.
  ///
  /// In en, this message translates to:
  /// **'Leaving GlowLog always locks the Vault immediately.'**
  String get vlt_idle_desc;

  /// No description provided for @vlt_lock_now.
  ///
  /// In en, this message translates to:
  /// **'Lock now'**
  String get vlt_lock_now;

  /// No description provided for @vlt_idle_short.
  ///
  /// In en, this message translates to:
  /// **'30 s'**
  String get vlt_idle_short;

  /// No description provided for @vlt_idle_long.
  ///
  /// In en, this message translates to:
  /// **'1 min'**
  String get vlt_idle_long;

  /// No description provided for @vlt_code.
  ///
  /// In en, this message translates to:
  /// **'Recovery code'**
  String get vlt_code;

  /// vlt created
  ///
  /// In en, this message translates to:
  /// **'Set up · created {date}'**
  String vlt_created(String date);

  /// No description provided for @vlt_not_set.
  ///
  /// In en, this message translates to:
  /// **'Not set up'**
  String get vlt_not_set;

  /// No description provided for @vlt_backup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get vlt_backup;

  /// No description provided for @vlt_backup_body.
  ///
  /// In en, this message translates to:
  /// **'Backups arrive in a later update. Until then, uninstalling the app or wiping data permanently removes your photos.'**
  String get vlt_backup_body;

  /// No description provided for @vlt_old_code.
  ///
  /// In en, this message translates to:
  /// **'Your previous recovery code keeps working until you confirm the new one.'**
  String get vlt_old_code;

  /// No description provided for @vlt_verify.
  ///
  /// In en, this message translates to:
  /// **'Confirm it’s you'**
  String get vlt_verify;

  /// No description provided for @vlt_wipe_unavailable.
  ///
  /// In en, this message translates to:
  /// **'Owner verification is unavailable. Typing WIPE alone can’t authorize deletion. Your data hasn’t changed.'**
  String get vlt_wipe_unavailable;

  /// No description provided for @vlt_wipe_all.
  ///
  /// In en, this message translates to:
  /// **'Deletes all sample photos, routines, ratings, reports, settings and Vault credentials. GlowLog returns to first launch. This can’t be undone.'**
  String get vlt_wipe_all;

  /// vlt wipe photos
  ///
  /// In en, this message translates to:
  /// **'Deletes {n, plural, =0{all sample photos} =1{1 sample photo} other{all {n} sample photos}}, including thumbnails, notes and photo-based reports. Your routines, ratings, history and Vault lock stay. This can’t be undone.'**
  String vlt_wipe_photos(int n);

  /// No description provided for @vlt_wipe_word.
  ///
  /// In en, this message translates to:
  /// **'WIPE'**
  String get vlt_wipe_word;

  /// No description provided for @vlt_wipe_failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t finish deletion. Nothing was removed.'**
  String get vlt_wipe_failed;

  /// No description provided for @vlt_empty.
  ///
  /// In en, this message translates to:
  /// **'No photos yet'**
  String get vlt_empty;

  /// No description provided for @vlt_empty_angle.
  ///
  /// In en, this message translates to:
  /// **'No photos from this angle'**
  String get vlt_empty_angle;

  /// No description provided for @vlt_all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get vlt_all;

  /// No description provided for @vlt_photo_week.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get vlt_photo_week;

  /// No description provided for @vlt_photo_month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get vlt_photo_month;

  /// No description provided for @vlt_week_now.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get vlt_week_now;

  /// No description provided for @vlt_week_last.
  ///
  /// In en, this message translates to:
  /// **'Last week'**
  String get vlt_week_last;

  /// No description provided for @vlt_select.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get vlt_select;

  /// vlt select n
  ///
  /// In en, this message translates to:
  /// **'{n} selected'**
  String vlt_select_n(int n);

  /// No description provided for @vlt_import.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get vlt_import;

  /// No description provided for @vlt_check.
  ///
  /// In en, this message translates to:
  /// **'Check quality'**
  String get vlt_check;

  /// No description provided for @vlt_continue.
  ///
  /// In en, this message translates to:
  /// **'Continue set'**
  String get vlt_continue;

  /// No description provided for @vlt_unreadable.
  ///
  /// In en, this message translates to:
  /// **'This photo couldn’t be opened. It may be damaged.'**
  String get vlt_unreadable;

  /// No description provided for @vlt_import_intro.
  ///
  /// In en, this message translates to:
  /// **'Select up to 20 sample images. No camera or gallery access is used.'**
  String get vlt_import_intro;

  /// No description provided for @vlt_import_result.
  ///
  /// In en, this message translates to:
  /// **'Import results'**
  String get vlt_import_result;

  /// No description provided for @vlt_import_warning.
  ///
  /// In en, this message translates to:
  /// **'Your originals are still in your Gallery. Delete them yourself once you’ve checked the import. Copies may also remain in cloud backups, Trash or other apps.'**
  String get vlt_import_warning;

  /// No description provided for @vlt_import_problem.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t read this image.'**
  String get vlt_import_problem;

  /// No description provided for @vlt_import_choose.
  ///
  /// In en, this message translates to:
  /// **'Choose samples'**
  String get vlt_import_choose;

  /// No description provided for @vlt_import_busy.
  ///
  /// In en, this message translates to:
  /// **'Checking sample images…'**
  String get vlt_import_busy;

  /// No description provided for @vlt_import_count.
  ///
  /// In en, this message translates to:
  /// **'Number of sample images'**
  String get vlt_import_count;

  /// No description provided for @vlt_import_future.
  ///
  /// In en, this message translates to:
  /// **'Choose today or an earlier day.'**
  String get vlt_import_future;

  /// No description provided for @vlt_export.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get vlt_export;

  /// No description provided for @vlt_export_fixture.
  ///
  /// In en, this message translates to:
  /// **'Sample destination'**
  String get vlt_export_fixture;

  /// No description provided for @vlt_export_body.
  ///
  /// In en, this message translates to:
  /// **'This preview can rehearse a save. No file will be written or shared.'**
  String get vlt_export_body;

  /// No description provided for @vlt_export_test.
  ///
  /// In en, this message translates to:
  /// **'Preview a save'**
  String get vlt_export_test;

  /// No description provided for @vlt_export_preview.
  ///
  /// In en, this message translates to:
  /// **'Preview finished. No file was written.'**
  String get vlt_export_preview;

  /// No description provided for @vlt_delete_photo.
  ///
  /// In en, this message translates to:
  /// **'Delete this photo?'**
  String get vlt_delete_photo;

  /// vlt delete number
  ///
  /// In en, this message translates to:
  /// **'Delete {n} photos?'**
  String vlt_delete_number(int n);

  /// No description provided for @vlt_delete_body.
  ///
  /// In en, this message translates to:
  /// **'Removes the selected photos, thumbnails and notes from this phone. This can’t be undone. Copies you exported or backed up elsewhere aren’t deleted.'**
  String get vlt_delete_body;

  /// No description provided for @del_photo_body.
  ///
  /// In en, this message translates to:
  /// **'Removes the photo, its thumbnail and its note from this phone. This can’t be undone. Copies you exported or backed up elsewhere aren’t deleted.'**
  String get del_photo_body;

  /// No description provided for @vlt_discard.
  ///
  /// In en, this message translates to:
  /// **'Discard this note?'**
  String get vlt_discard;

  /// No description provided for @vlt_discard_text.
  ///
  /// In en, this message translates to:
  /// **'Your edits to the note will be lost.'**
  String get vlt_discard_text;

  /// No description provided for @vlt_detail_prev.
  ///
  /// In en, this message translates to:
  /// **'Previous photo'**
  String get vlt_detail_prev;

  /// No description provided for @vlt_detail_next.
  ///
  /// In en, this message translates to:
  /// **'Next photo'**
  String get vlt_detail_next;

  /// vlt photo desc
  ///
  /// In en, this message translates to:
  /// **'{angle} · {date} · {quality}'**
  String vlt_photo_desc(String angle, String date, String quality);

  /// vlt angled
  ///
  /// In en, this message translates to:
  /// **'{angle} · {date}'**
  String vlt_angled(String angle, String date);

  /// vlt selected angle
  ///
  /// In en, this message translates to:
  /// **'{angle} selected'**
  String vlt_selected_angle(String angle);

  /// No description provided for @vlt_select_diff.
  ///
  /// In en, this message translates to:
  /// **'Choose another angle'**
  String get vlt_select_diff;

  /// No description provided for @vlt_pair_gone.
  ///
  /// In en, this message translates to:
  /// **'This pair is no longer available. Select two other photos.'**
  String get vlt_pair_gone;

  /// No description provided for @vlt_no_week.
  ///
  /// In en, this message translates to:
  /// **'No matching photos across these two weeks.'**
  String get vlt_no_week;

  /// cmp fraction
  ///
  /// In en, this message translates to:
  /// **'{percent} percent earlier'**
  String cmp_fraction(String percent);

  /// No description provided for @cmp_flagged.
  ///
  /// In en, this message translates to:
  /// **'At least one photo isn’t ideal for comparison. Different light can make skin look different.'**
  String get cmp_flagged;

  /// No description provided for @cmp_area.
  ///
  /// In en, this message translates to:
  /// **'Do both close-ups show the same area?'**
  String get cmp_area;

  /// cmp earlier
  ///
  /// In en, this message translates to:
  /// **'Earlier · {date}'**
  String cmp_earlier(String date);

  /// cmp later
  ///
  /// In en, this message translates to:
  /// **'Later · {date}'**
  String cmp_later(String date);

  /// No description provided for @cmp_original.
  ///
  /// In en, this message translates to:
  /// **'View original'**
  String get cmp_original;

  /// No description provided for @cmp_zoom_in.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get cmp_zoom_in;

  /// No description provided for @cmp_zoom_out.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get cmp_zoom_out;

  /// No description provided for @cmp_reset.
  ///
  /// In en, this message translates to:
  /// **'Reset view'**
  String get cmp_reset;

  /// No description provided for @cmp_pan_up.
  ///
  /// In en, this message translates to:
  /// **'Pan up'**
  String get cmp_pan_up;

  /// No description provided for @cmp_pan_down.
  ///
  /// In en, this message translates to:
  /// **'Pan down'**
  String get cmp_pan_down;

  /// No description provided for @cmp_pan_left.
  ///
  /// In en, this message translates to:
  /// **'Pan left'**
  String get cmp_pan_left;

  /// No description provided for @cmp_pan_right.
  ///
  /// In en, this message translates to:
  /// **'Pan right'**
  String get cmp_pan_right;

  /// No description provided for @cmp_last.
  ///
  /// In en, this message translates to:
  /// **'Compare with last week'**
  String get cmp_last;

  /// No description provided for @cam_sample.
  ///
  /// In en, this message translates to:
  /// **'Sample camera'**
  String get cam_sample;

  /// No description provided for @cam_demo_choice.
  ///
  /// In en, this message translates to:
  /// **'Preview conditions'**
  String get cam_demo_choice;

  /// No description provided for @cam_try.
  ///
  /// In en, this message translates to:
  /// **'Align in the same spot, at the same time of day. Keep your hair back and remove glasses.'**
  String get cam_try;

  /// No description provided for @cam_preview_only.
  ///
  /// In en, this message translates to:
  /// **'The preview uses a sample illustration. No camera access is requested.'**
  String get cam_preview_only;

  /// No description provided for @cam_perm_denied.
  ///
  /// In en, this message translates to:
  /// **'Camera access is off. Turn it on in Settings to take photos.'**
  String get cam_perm_denied;

  /// No description provided for @cam_busy.
  ///
  /// In en, this message translates to:
  /// **'Another app is using the camera. Close it and try again.'**
  String get cam_busy;

  /// No description provided for @cam_no_face.
  ///
  /// In en, this message translates to:
  /// **'No face found'**
  String get cam_no_face;

  /// No description provided for @cam_many.
  ///
  /// In en, this message translates to:
  /// **'More than one face in view'**
  String get cam_many;

  /// No description provided for @cam_model.
  ///
  /// In en, this message translates to:
  /// **'Face guidance is unavailable. Use the oval to line up.'**
  String get cam_model;

  /// No description provided for @cam_hint_dark.
  ///
  /// In en, this message translates to:
  /// **'Too dark. Face a window.'**
  String get cam_hint_dark;

  /// No description provided for @cam_hint_ok.
  ///
  /// In en, this message translates to:
  /// **'Looks good. Hold still.'**
  String get cam_hint_ok;

  /// No description provided for @cam_hint_left.
  ///
  /// In en, this message translates to:
  /// **'Turn so your left cheek faces the camera.'**
  String get cam_hint_left;

  /// No description provided for @cam_hint_right.
  ///
  /// In en, this message translates to:
  /// **'Turn so your right cheek faces the camera.'**
  String get cam_hint_right;

  /// No description provided for @cam_storage_low.
  ///
  /// In en, this message translates to:
  /// **'Not enough storage to save photos safely.'**
  String get cam_storage_low;

  /// No description provided for @cam_checks.
  ///
  /// In en, this message translates to:
  /// **'All good'**
  String get cam_checks;

  /// No description provided for @cam_adjust.
  ///
  /// In en, this message translates to:
  /// **'1 to adjust'**
  String get cam_adjust;

  /// No description provided for @cam_distance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get cam_distance;

  /// No description provided for @cam_center.
  ///
  /// In en, this message translates to:
  /// **'Centered'**
  String get cam_center;

  /// No description provided for @cam_head.
  ///
  /// In en, this message translates to:
  /// **'Head angle'**
  String get cam_head;

  /// No description provided for @cam_eyes.
  ///
  /// In en, this message translates to:
  /// **'Eyes open'**
  String get cam_eyes;

  /// No description provided for @cam_light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get cam_light;

  /// No description provided for @cam_steady.
  ///
  /// In en, this message translates to:
  /// **'Steady'**
  String get cam_steady;

  /// No description provided for @cam_focus.
  ///
  /// In en, this message translates to:
  /// **'In focus'**
  String get cam_focus;

  /// No description provided for @cam_quality_needs.
  ///
  /// In en, this message translates to:
  /// **'The light or framing could make comparison harder.'**
  String get cam_quality_needs;

  /// No description provided for @cam_quality_ok.
  ///
  /// In en, this message translates to:
  /// **'The sample has even light and consistent framing.'**
  String get cam_quality_ok;

  /// No description provided for @cam_new.
  ///
  /// In en, this message translates to:
  /// **'Current shot'**
  String get cam_new;

  /// No description provided for @cam_retake.
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get cam_retake;

  /// No description provided for @cam_keep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get cam_keep;

  /// No description provided for @cam_done.
  ///
  /// In en, this message translates to:
  /// **'Photo set saved'**
  String get cam_done;

  /// No description provided for @cam_review.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get cam_review;

  /// cam saved
  ///
  /// In en, this message translates to:
  /// **'{count} of {total} saved · {flagged} flagged'**
  String cam_saved(int count, int flagged, int total);

  /// cam step
  ///
  /// In en, this message translates to:
  /// **'{angle} · {index}/{total}'**
  String cam_step(String angle, int index, int total);

  /// No description provided for @cam_save_fail.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save the photo. Try again.'**
  String get cam_save_fail;

  /// No description provided for @cam_manual.
  ///
  /// In en, this message translates to:
  /// **'Manual capture'**
  String get cam_manual;

  /// cam ghost
  ///
  /// In en, this message translates to:
  /// **'Ghost {percent}'**
  String cam_ghost(String percent);

  /// No description provided for @cam_rear.
  ///
  /// In en, this message translates to:
  /// **'Use rear camera'**
  String get cam_rear;

  /// No description provided for @cam_front.
  ///
  /// In en, this message translates to:
  /// **'Use front camera'**
  String get cam_front;

  /// No description provided for @cam_low_storage.
  ///
  /// In en, this message translates to:
  /// **'Your phone is low on storage. New photos may not save.'**
  String get cam_low_storage;

  /// No description provided for @cam_prev.
  ///
  /// In en, this message translates to:
  /// **'Last time'**
  String get cam_prev;

  /// No description provided for @cam_now.
  ///
  /// In en, this message translates to:
  /// **'This time'**
  String get cam_now;

  /// No description provided for @cam_override.
  ///
  /// In en, this message translates to:
  /// **'Keep this photo with a quality warning?'**
  String get cam_override;

  /// No description provided for @cam_permission.
  ///
  /// In en, this message translates to:
  /// **'Use sample camera'**
  String get cam_permission;

  /// No description provided for @cam_unchecked.
  ///
  /// In en, this message translates to:
  /// **'Check framing before you capture.'**
  String get cam_unchecked;

  /// NEEDS_CLINICAL_REVIEW | pref skin
  ///
  /// In en, this message translates to:
  /// **'Skin profile and safety'**
  String get pref_skin;

  /// pref vault
  ///
  /// In en, this message translates to:
  /// **'Vault settings'**
  String get pref_vault;

  /// pref recovery
  ///
  /// In en, this message translates to:
  /// **'Recovery and backup'**
  String get pref_recovery;

  /// pref privacy
  ///
  /// In en, this message translates to:
  /// **'What the Vault can and can’t do'**
  String get pref_privacy;

  /// pref vault empty
  ///
  /// In en, this message translates to:
  /// **'Not set up'**
  String get pref_vault_empty;

  /// pref reminders
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get pref_reminders;

  /// pref reminder settings
  ///
  /// In en, this message translates to:
  /// **'Reminder settings'**
  String get pref_reminder_settings;

  /// pref needs help
  ///
  /// In en, this message translates to:
  /// **'Needs a look'**
  String get pref_needs_help;

  /// pref display
  ///
  /// In en, this message translates to:
  /// **'Display and language'**
  String get pref_display;

  /// pref appearance
  ///
  /// In en, this message translates to:
  /// **'Appearance and accessibility'**
  String get pref_appearance;

  /// pref language
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get pref_language;

  /// pref english
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get pref_english;

  /// pref language os
  ///
  /// In en, this message translates to:
  /// **'Open app language settings'**
  String get pref_language_os;

  /// pref language beta
  ///
  /// In en, this message translates to:
  /// **'English is the only language in the private beta.'**
  String get pref_language_beta;

  /// pref language unavailable
  ///
  /// In en, this message translates to:
  /// **'This phone doesn’t offer per-app language settings. GlowLog will use English.'**
  String get pref_language_unavailable;

  /// pref data group
  ///
  /// In en, this message translates to:
  /// **'App and data'**
  String get pref_data_group;

  /// pref data
  ///
  /// In en, this message translates to:
  /// **'Data and deletion'**
  String get pref_data;

  /// pref diagnostics
  ///
  /// In en, this message translates to:
  /// **'Diagnostics'**
  String get pref_diagnostics;

  /// pref about
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get pref_about;

  /// pref gallery
  ///
  /// In en, this message translates to:
  /// **'Preview tools'**
  String get pref_gallery;

  /// pref skin notice
  ///
  /// In en, this message translates to:
  /// **'Changing your profile won’t change your routines.'**
  String get pref_skin_notice;

  /// NEEDS_CLINICAL_REVIEW | pref pregnant
  ///
  /// In en, this message translates to:
  /// **'Pregnant, breastfeeding or trying to conceive'**
  String get pref_pregnant;

  /// NEEDS_CLINICAL_REVIEW | pref pregnant detail
  ///
  /// In en, this message translates to:
  /// **'Shows “Ask your doctor” on retinoid steps. Stored only on this phone.'**
  String get pref_pregnant_detail;

  /// NEEDS_CLINICAL_REVIEW | pref skin help
  ///
  /// In en, this message translates to:
  /// **'About the Safety Net'**
  String get pref_skin_help;

  /// NEEDS_CLINICAL_REVIEW pref skin body
  ///
  /// In en, this message translates to:
  /// **'If your skin feels irritated, open the safety checklist from Today or during any routine. A pause always needs your confirmation.'**
  String get pref_skin_body;

  /// pref theme
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get pref_theme;

  /// pref system
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get pref_system;

  /// pref motion
  ///
  /// In en, this message translates to:
  /// **'Reduce motion'**
  String get pref_motion;

  /// pref motion follow
  ///
  /// In en, this message translates to:
  /// **'Follow system'**
  String get pref_motion_follow;

  /// pref motion reduce
  ///
  /// In en, this message translates to:
  /// **'Reduce'**
  String get pref_motion_reduce;

  /// pref motion full
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get pref_motion_full;

  /// pref motion os
  ///
  /// In en, this message translates to:
  /// **'Your phone has reduced motion on. Full motion is unavailable.'**
  String get pref_motion_os;

  /// pref haptics
  ///
  /// In en, this message translates to:
  /// **'Haptics'**
  String get pref_haptics;

  /// pref size
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get pref_size;

  /// pref size body
  ///
  /// In en, this message translates to:
  /// **'Uses your phone’s text size and bold text settings.'**
  String get pref_size_body;

  /// pref size unavailable
  ///
  /// In en, this message translates to:
  /// **'Open your phone’s display settings to change the text size.'**
  String get pref_size_unavailable;

  /// pref timers
  ///
  /// In en, this message translates to:
  /// **'Auto-start step timers'**
  String get pref_timers;

  /// pref setting error
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save the setting. Try again.'**
  String get pref_setting_error;

  /// pref intro privacy
  ///
  /// In en, this message translates to:
  /// **'Photos stay in the private Vault. Daily routines and ratings are separate. You choose what to export.'**
  String get pref_intro_privacy;

  /// pref protect
  ///
  /// In en, this message translates to:
  /// **'What it protects against'**
  String get pref_protect;

  /// pref protect body
  ///
  /// In en, this message translates to:
  /// **'The Vault is designed to keep photos out of your gallery, cloud photo libraries, backups and recent-app previews. It helps protect photos if someone opens GlowLog or finds your locked phone.'**
  String get pref_protect_body;

  /// pref limits
  ///
  /// In en, this message translates to:
  /// **'What it can’t protect against'**
  String get pref_limits;

  /// pref limits body
  ///
  /// In en, this message translates to:
  /// **'A rooted or infected phone, someone who has both your phone and your PIN, or a camera pointed at your screen.'**
  String get pref_limits_body;

  /// pref tradeoffs
  ///
  /// In en, this message translates to:
  /// **'Trade-offs'**
  String get pref_tradeoffs;

  /// pref tradeoffs body
  ///
  /// In en, this message translates to:
  /// **'Routines, ratings and check-in notes open without your Vault PIN. Anyone holding your unlocked phone could see them. Exported files may leave the device through other apps. If you lose your PIN and recovery code, we can’t recover your photos.'**
  String get pref_tradeoffs_body;

  /// pref preview privacy
  ///
  /// In en, this message translates to:
  /// **'This preview uses sample photos. It does not provide protected storage.'**
  String get pref_preview_privacy;

  /// pref wipe photos
  ///
  /// In en, this message translates to:
  /// **'Keeps routines, ratings, history and the Vault lock.'**
  String get pref_wipe_photos;

  /// pref wipe all
  ///
  /// In en, this message translates to:
  /// **'Removes routines, photos, ratings, settings and the Vault keys.'**
  String get pref_wipe_all;

  /// pref wipe need
  ///
  /// In en, this message translates to:
  /// **'Fresh authorization is required. External copies and backups remain. Physical erasure from flash storage cannot be guaranteed.'**
  String get pref_wipe_need;

  /// pref wipe result
  ///
  /// In en, this message translates to:
  /// **'Preview photos removed.'**
  String get pref_wipe_result;

  /// pref version
  ///
  /// In en, this message translates to:
  /// **'Version 1.0.5 · Build 5'**
  String get pref_version;

  /// pref licenses
  ///
  /// In en, this message translates to:
  /// **'Open-source licenses'**
  String get pref_licenses;

  /// NEEDS_CLINICAL_REVIEW | pref clinical
  ///
  /// In en, this message translates to:
  /// **'Content review status'**
  String get pref_clinical;

  /// NEEDS_CLINICAL_REVIEW | pref clinical pending
  ///
  /// In en, this message translates to:
  /// **'Safety and skin-care content hasn’t been reviewed by a clinician yet.'**
  String get pref_clinical_pending;

  /// pref local
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get pref_local;

  /// pref local body
  ///
  /// In en, this message translates to:
  /// **'Your journal works offline on this device. GlowLog uses the internet for GitHub update checks and downloads. No accounts, ads or analytics.'**
  String get pref_local_body;

  /// pref feedback
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get pref_feedback;

  /// pref feedback missing
  ///
  /// In en, this message translates to:
  /// **'The feedback email address hasn’t been set for this build.'**
  String get pref_feedback_missing;

  /// pref diag intro
  ///
  /// In en, this message translates to:
  /// **'This is exactly what would be shared. Nothing is sent automatically.'**
  String get pref_diag_intro;

  /// pref diag basics
  ///
  /// In en, this message translates to:
  /// **'App and phone basics'**
  String get pref_diag_basics;

  /// pref diag permissions
  ///
  /// In en, this message translates to:
  /// **'Permission states'**
  String get pref_diag_permissions;

  /// pref diag alarms
  ///
  /// In en, this message translates to:
  /// **'Alarm counts by timing mode'**
  String get pref_diag_alarms;

  /// pref diag totals
  ///
  /// In en, this message translates to:
  /// **'Routine, check-in and photo totals'**
  String get pref_diag_totals;

  /// pref diag errors
  ///
  /// In en, this message translates to:
  /// **'Error codes'**
  String get pref_diag_errors;

  /// pref diag preview
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get pref_diag_preview;

  /// pref diag device
  ///
  /// In en, this message translates to:
  /// **'GlowLog Preview 1.0.5 (5) · Android internal test'**
  String get pref_diag_device;

  /// pref diag permission line
  ///
  /// In en, this message translates to:
  /// **'Reminder mode · {mode}'**
  String pref_diag_permission_line(String mode);

  /// pref diag disabled
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get pref_diag_disabled;

  /// pref diag denied
  ///
  /// In en, this message translates to:
  /// **'Denied'**
  String get pref_diag_denied;

  /// pref diag approximate
  ///
  /// In en, this message translates to:
  /// **'Approximate'**
  String get pref_diag_approximate;

  /// pref diag exact
  ///
  /// In en, this message translates to:
  /// **'Exact'**
  String get pref_diag_exact;

  /// pref diag alarm line
  ///
  /// In en, this message translates to:
  /// **'Alarm attempt counts unavailable'**
  String get pref_diag_alarm_line;

  /// pref diag totals line
  ///
  /// In en, this message translates to:
  /// **'Routines · {routines}\nCheck-ins · {checks}\nPhoto total unavailable'**
  String pref_diag_totals_line(int routines, int checks);

  /// pref diag none
  ///
  /// In en, this message translates to:
  /// **'No recorded error codes'**
  String get pref_diag_none;

  /// pref diag no selection
  ///
  /// In en, this message translates to:
  /// **'Choose a category to preview it.'**
  String get pref_diag_no_selection;

  /// pref diag no personal
  ///
  /// In en, this message translates to:
  /// **'No photos, notes, product names, step titles, rating values, PINs or keys are included.'**
  String get pref_diag_no_personal;

  /// pref diag copy
  ///
  /// In en, this message translates to:
  /// **'Copy preview'**
  String get pref_diag_copy;

  /// pref diag copied
  ///
  /// In en, this message translates to:
  /// **'Preview copied'**
  String get pref_diag_copied;

  /// pref diag export
  ///
  /// In en, this message translates to:
  /// **'File export isn’t connected. Copy the preview to save it yourself.'**
  String get pref_diag_export;

  /// pref diag method
  ///
  /// In en, this message translates to:
  /// **'How timing is measured'**
  String get pref_diag_method;

  /// pref diag method body
  ///
  /// In en, this message translates to:
  /// **'We measure when Android tries to post the reminder. This doesn’t tell us if you saw or heard it.\n\nOn time means within 60 seconds. Late means over 60 seconds and up to 10 minutes. Missed means no successful post attempt within 10 minutes.\n\nDisabled, canceled, force-stopped, blocked and unknown outcomes are counted separately.'**
  String get pref_diag_method_body;

  /// NEEDS_CLINICAL_REVIEW | saf title
  ///
  /// In en, this message translates to:
  /// **'Sorry your skin feels this way.'**
  String get saf_title;

  /// NEEDS_CLINICAL_REVIEW | saf question
  ///
  /// In en, this message translates to:
  /// **'First, any of these right now?'**
  String get saf_question;

  /// NEEDS_CLINICAL_REVIEW | saf severe
  ///
  /// In en, this message translates to:
  /// **'Symptoms that are severe or getting worse fast'**
  String get saf_severe;

  /// NEEDS_CLINICAL_REVIEW | saf emergency
  ///
  /// In en, this message translates to:
  /// **'Get emergency help now.'**
  String get saf_emergency;

  /// NEEDS_CLINICAL_REVIEW | saf call local
  ///
  /// In en, this message translates to:
  /// **'Call your local emergency number.'**
  String get saf_call_local;

  /// NEEDS_CLINICAL_REVIEW | saf urgent
  ///
  /// In en, this message translates to:
  /// **'Get urgent medical care today.'**
  String get saf_urgent;

  /// NEEDS_CLINICAL_REVIEW | saf stop product
  ///
  /// In en, this message translates to:
  /// **'If it’s safe, stop using the product you think caused this. Don’t stop prescribed medicine without asking a doctor or pharmacist.'**
  String get saf_stop_product;

  /// NEEDS_CLINICAL_REVIEW | saf pause title
  ///
  /// In en, this message translates to:
  /// **'Give your skin a break'**
  String get saf_pause_title;

  /// NEEDS_CLINICAL_REVIEW | saf pause cta
  ///
  /// In en, this message translates to:
  /// **'Pause strong steps and switch'**
  String get saf_pause_cta;

  /// NEEDS_CLINICAL_REVIEW | saf pause action
  ///
  /// In en, this message translates to:
  /// **'Pause strong steps'**
  String get saf_pause_action;

  /// NEEDS_CLINICAL_REVIEW | saf pause manual
  ///
  /// In en, this message translates to:
  /// **'My doctor or pharmacist advised this'**
  String get saf_pause_manual;

  /// NEEDS_CLINICAL_REVIEW | saf days
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String saf_days(int days);

  /// NEEDS_CLINICAL_REVIEW | saf open
  ///
  /// In en, this message translates to:
  /// **'Until I end it'**
  String get saf_open;

  /// NEEDS_CLINICAL_REVIEW | saf pause untagged
  ///
  /// In en, this message translates to:
  /// **'We can only pause steps you’ve tagged as active. If you think a product is causing this, stop using it if it’s safe to, and ask a pharmacist or doctor.'**
  String get saf_pause_untagged;

  /// NEEDS_CLINICAL_REVIEW | saf pause period
  ///
  /// In en, this message translates to:
  /// **'Pause strong steps for 7 days until {date}'**
  String saf_pause_period(String date);

  /// NEEDS_CLINICAL_REVIEW | saf pause affected
  ///
  /// In en, this message translates to:
  /// **'{routine} · {step} ({tag})'**
  String saf_pause_affected(String routine, String step, String tag);

  /// NEEDS_CLINICAL_REVIEW | saf gentle
  ///
  /// In en, this message translates to:
  /// **'Switch to a gentle routine'**
  String get saf_gentle;

  /// NEEDS_CLINICAL_REVIEW | saf gentle cleanser
  ///
  /// In en, this message translates to:
  /// **'Gentle cleanser'**
  String get saf_gentle_cleanser;

  /// NEEDS_CLINICAL_REVIEW | saf gentle moisturizer
  ///
  /// In en, this message translates to:
  /// **'Moisturizer'**
  String get saf_gentle_moisturizer;

  /// NEEDS_CLINICAL_REVIEW | saf gentle sunscreen
  ///
  /// In en, this message translates to:
  /// **'Sunscreen'**
  String get saf_gentle_sunscreen;

  /// NEEDS_CLINICAL_REVIEW | saf ask
  ///
  /// In en, this message translates to:
  /// **'If it doesn’t settle, ask a pharmacist or doctor.'**
  String get saf_ask;

  /// NEEDS_CLINICAL_REVIEW | saf end title
  ///
  /// In en, this message translates to:
  /// **'Bring strong steps back now?'**
  String get saf_end_title;

  /// NEEDS_CLINICAL_REVIEW | saf end body
  ///
  /// In en, this message translates to:
  /// **'Consider adding them back one at a time. If you’re unsure, ask a pharmacist or doctor.'**
  String get saf_end_body;

  /// NEEDS_CLINICAL_REVIEW | saf end choice
  ///
  /// In en, this message translates to:
  /// **'Bring back'**
  String get saf_end_choice;

  /// NEEDS_CLINICAL_REVIEW | saf end cancel
  ///
  /// In en, this message translates to:
  /// **'Keep paused'**
  String get saf_end_cancel;

  /// NEEDS_CLINICAL_REVIEW | saf end success
  ///
  /// In en, this message translates to:
  /// **'Strong steps are back.'**
  String get saf_end_success;

  /// NEEDS_CLINICAL_REVIEW | saf last day
  ///
  /// In en, this message translates to:
  /// **'Your pause ends today.'**
  String get saf_last_day;

  /// NEEDS_CLINICAL_REVIEW | saf last action
  ///
  /// In en, this message translates to:
  /// **'Bring steps back'**
  String get saf_last_action;

  /// NEEDS_CLINICAL_REVIEW | saf pause error
  ///
  /// In en, this message translates to:
  /// **'Couldn’t update your pause. Try again.'**
  String get saf_pause_error;

  /// NEEDS_CLINICAL_REVIEW | saf skip day
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get saf_skip_day;

  /// NEEDS_CLINICAL_REVIEW | saf patch title
  ///
  /// In en, this message translates to:
  /// **'Patch test first?'**
  String get saf_patch_title;

  /// NEEDS_CLINICAL_REVIEW | saf patch step1
  ///
  /// In en, this message translates to:
  /// **'1. Put a small amount on a small area, like the inner forearm.'**
  String get saf_patch_step1;

  /// NEEDS_CLINICAL_REVIEW | saf patch step2
  ///
  /// In en, this message translates to:
  /// **'2. Leave it for 24 hours, or as the product instructions say.'**
  String get saf_patch_step2;

  /// NEEDS_CLINICAL_REVIEW | saf patch step3
  ///
  /// In en, this message translates to:
  /// **'3. If you see redness, itching, swelling or pain, rinse it off and don’t use the product.'**
  String get saf_patch_step3;

  /// NEEDS_CLINICAL_REVIEW | saf patch caveat
  ///
  /// In en, this message translates to:
  /// **'A patch test can catch some reactions, but it can’t promise a product is safe for you.'**
  String get saf_patch_caveat;

  /// NEEDS_CLINICAL_REVIEW | saf patch tip
  ///
  /// In en, this message translates to:
  /// **'Introduce one new product at a time.'**
  String get saf_patch_tip;

  /// NEEDS_CLINICAL_REVIEW | saf patch rx
  ///
  /// In en, this message translates to:
  /// **'Prescribed by a clinician? Follow their instructions.'**
  String get saf_patch_rx;

  /// NEEDS_CLINICAL_REVIEW | saf patch remind
  ///
  /// In en, this message translates to:
  /// **'Remind me tomorrow to check'**
  String get saf_patch_remind;

  /// NEEDS_CLINICAL_REVIEW | saf patch skip
  ///
  /// In en, this message translates to:
  /// **'Skip patch test'**
  String get saf_patch_skip;

  /// NEEDS_CLINICAL_REVIEW | saf patch budget
  ///
  /// In en, this message translates to:
  /// **'Your daily nudge budget is zero. You can change it in reminder settings.'**
  String get saf_patch_budget;

  /// NEEDS_CLINICAL_REVIEW | saf patch off
  ///
  /// In en, this message translates to:
  /// **'Reminders are off. You can change this in reminder settings.'**
  String get saf_patch_off;

  /// NEEDS_CLINICAL_REVIEW | saf patch preview
  ///
  /// In en, this message translates to:
  /// **'We couldn’t save that reminder. Your product change is still logged.'**
  String get saf_patch_preview;

  /// NEEDS_CLINICAL_REVIEW | prod log
  ///
  /// In en, this message translates to:
  /// **'Product log'**
  String get prod_log;

  /// NEEDS_CLINICAL_REVIEW | prod none
  ///
  /// In en, this message translates to:
  /// **'Nothing logged yet'**
  String get prod_none;

  /// NEEDS_CLINICAL_REVIEW | prod empty body
  ///
  /// In en, this message translates to:
  /// **'Note when you start, stop or swap a product, and it will show up on your photo timeline.'**
  String get prod_empty_body;

  /// NEEDS_CLINICAL_REVIEW | prod add
  ///
  /// In en, this message translates to:
  /// **'Log a product change'**
  String get prod_add;

  /// NEEDS_CLINICAL_REVIEW | prod started
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get prod_started;

  /// NEEDS_CLINICAL_REVIEW | prod stopped
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get prod_stopped;

  /// NEEDS_CLINICAL_REVIEW | prod replaced
  ///
  /// In en, this message translates to:
  /// **'Replaced'**
  String get prod_replaced;

  /// NEEDS_CLINICAL_REVIEW | prod name
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get prod_name;

  /// NEEDS_CLINICAL_REVIEW | prod replacement
  ///
  /// In en, this message translates to:
  /// **'New product'**
  String get prod_replacement;

  /// NEEDS_CLINICAL_REVIEW | prod old
  ///
  /// In en, this message translates to:
  /// **'Previous product'**
  String get prod_old;

  /// NEEDS_CLINICAL_REVIEW | prod date
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get prod_date;

  /// NEEDS_CLINICAL_REVIEW | prod required
  ///
  /// In en, this message translates to:
  /// **'Enter a product name.'**
  String get prod_required;

  /// NEEDS_CLINICAL_REVIEW | prod tip
  ///
  /// In en, this message translates to:
  /// **'You started {name} {days, plural, =0{today} one{yesterday} other{{days} days ago}}. Changing one thing at a time makes results easier to read.'**
  String prod_tip(String name, int days);

  /// NEEDS_CLINICAL_REVIEW | prod tip past
  ///
  /// In en, this message translates to:
  /// **'You started {name} on {date}. Changing one thing at a time makes results easier to read.'**
  String prod_tip_past(String name, String date);

  /// NEEDS_CLINICAL_REVIEW | prod saved
  ///
  /// In en, this message translates to:
  /// **'Product change logged'**
  String get prod_saved;

  /// NEEDS_CLINICAL_REVIEW | prod event start
  ///
  /// In en, this message translates to:
  /// **'Started · {name}'**
  String prod_event_start(String name);

  /// NEEDS_CLINICAL_REVIEW | prod event stop
  ///
  /// In en, this message translates to:
  /// **'Stopped · {name}'**
  String prod_event_stop(String name);

  /// NEEDS_CLINICAL_REVIEW | prod event replace
  ///
  /// In en, this message translates to:
  /// **'Replaced {name} with {replacement}'**
  String prod_event_replace(String name, String replacement);

  /// NEEDS_CLINICAL_REVIEW | prod validate date
  ///
  /// In en, this message translates to:
  /// **'Choose today or an earlier date.'**
  String get prod_validate_date;

  /// NEEDS_CLINICAL_REVIEW | prod optional note
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get prod_optional_note;

  /// NEEDS_CLINICAL_REVIEW | rep range
  ///
  /// In en, this message translates to:
  /// **'{from} – {through}'**
  String rep_range(String from, String through);

  /// NEEDS_CLINICAL_REVIEW | rep previous
  ///
  /// In en, this message translates to:
  /// **'Previous week, {period}'**
  String rep_previous(String period);

  /// NEEDS_CLINICAL_REVIEW | rep next
  ///
  /// In en, this message translates to:
  /// **'Next week, {period}'**
  String rep_next(String period);

  /// NEEDS_CLINICAL_REVIEW | rep unavailable
  ///
  /// In en, this message translates to:
  /// **'That week is unavailable.'**
  String get rep_unavailable;

  /// NEEDS_CLINICAL_REVIEW | rep today
  ///
  /// In en, this message translates to:
  /// **'Go to Today'**
  String get rep_today;

  /// NEEDS_CLINICAL_REVIEW | rep empty
  ///
  /// In en, this message translates to:
  /// **'Nothing logged this week'**
  String get rep_empty;

  /// NEEDS_CLINICAL_REVIEW | rep empty body
  ///
  /// In en, this message translates to:
  /// **'Ratings and routine steps will appear here as you log them.'**
  String get rep_empty_body;

  /// NEEDS_CLINICAL_REVIEW | rep building
  ///
  /// In en, this message translates to:
  /// **'Your first report builds as you log.'**
  String get rep_building;

  /// NEEDS_CLINICAL_REVIEW | rep first end
  ///
  /// In en, this message translates to:
  /// **'Your week ends on {date}.'**
  String rep_first_end(String date);

  /// NEEDS_CLINICAL_REVIEW | rep no work
  ///
  /// In en, this message translates to:
  /// **'N/A · Strong steps were paused'**
  String get rep_no_work;

  /// NEEDS_CLINICAL_REVIEW | rep consistency label
  ///
  /// In en, this message translates to:
  /// **'{percent}, {done} of {eligible} steps done'**
  String rep_consistency_label(String percent, int done, int eligible);

  /// NEEDS_CLINICAL_REVIEW | rep trend
  ///
  /// In en, this message translates to:
  /// **'Skin trend'**
  String get rep_trend;

  /// NEEDS_CLINICAL_REVIEW | rep averages
  ///
  /// In en, this message translates to:
  /// **'Average rating went from {before} to {after}'**
  String rep_averages(String before, String after);

  /// NEEDS_CLINICAL_REVIEW | rep rating count
  ///
  /// In en, this message translates to:
  /// **'{previous, plural, one{1 rating last week} other{{previous} ratings last week}} · {current} this week'**
  String rep_rating_count(int previous, int current);

  /// NEEDS_CLINICAL_REVIEW | rep trend down
  ///
  /// In en, this message translates to:
  /// **'Ratings change for many reasons. If your skin feels irritated, see options.'**
  String get rep_trend_down;

  /// NEEDS_CLINICAL_REVIEW | rep trend need
  ///
  /// In en, this message translates to:
  /// **'A trend needs 5 ratings in each of two weeks. You have {previous} and {current}.'**
  String rep_trend_need(int previous, int current);

  /// NEEDS_CLINICAL_REVIEW | rep mixed
  ///
  /// In en, this message translates to:
  /// **'Your ratings and breakout counts tell different stories.'**
  String get rep_mixed;

  /// NEEDS_CLINICAL_REVIEW | rep all excused
  ///
  /// In en, this message translates to:
  /// **'All planned steps were paused this week.'**
  String get rep_all_excused;

  /// NEEDS_CLINICAL_REVIEW | rep some excused
  ///
  /// In en, this message translates to:
  /// **'Your paused steps were left out of consistency.'**
  String get rep_some_excused;

  /// NEEDS_CLINICAL_REVIEW | rep logged
  ///
  /// In en, this message translates to:
  /// **'You logged a rating on {n, plural, one{one day} other{{n} days}} this week.'**
  String rep_logged(int n);

  /// NEEDS_CLINICAL_REVIEW | rep so far
  ///
  /// In en, this message translates to:
  /// **'You’ve logged {n, plural, one{one rating} other{{n} ratings}} this week.'**
  String rep_so_far(int n);

  /// NEEDS_CLINICAL_REVIEW | rep finished
  ///
  /// In en, this message translates to:
  /// **'You finished {n, plural, one{one step} other{{n} steps}} this week.'**
  String rep_finished(int n);

  /// NEEDS_CLINICAL_REVIEW | rep progress hint
  ///
  /// In en, this message translates to:
  /// **'Photos, daily activity and breakouts'**
  String get rep_progress_hint;

  /// NEEDS_CLINICAL_REVIEW | rep details hint
  ///
  /// In en, this message translates to:
  /// **'Skipped steps, statistics and calculations'**
  String get rep_details_hint;

  /// NEEDS_CLINICAL_REVIEW | rep skipped
  ///
  /// In en, this message translates to:
  /// **'Skipped steps'**
  String get rep_skipped;

  /// NEEDS_CLINICAL_REVIEW | rep no skips
  ///
  /// In en, this message translates to:
  /// **'No skipped steps this week.'**
  String get rep_no_skips;

  /// NEEDS_CLINICAL_REVIEW | rep excused
  ///
  /// In en, this message translates to:
  /// **'Excused steps'**
  String get rep_excused;

  /// NEEDS_CLINICAL_REVIEW | rep not counted
  ///
  /// In en, this message translates to:
  /// **'Left out of consistency'**
  String get rep_not_counted;

  /// NEEDS_CLINICAL_REVIEW | rep reason count
  ///
  /// In en, this message translates to:
  /// **'{reason} · {count}'**
  String rep_reason_count(String reason, int count);

  /// NEEDS_CLINICAL_REVIEW | rep reason pause
  ///
  /// In en, this message translates to:
  /// **'Strong steps paused'**
  String get rep_reason_pause;

  /// NEEDS_CLINICAL_REVIEW | rep reason skip
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get rep_reason_skip;

  /// NEEDS_CLINICAL_REVIEW | rep reason other
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get rep_reason_other;

  /// NEEDS_CLINICAL_REVIEW | rep reason time
  ///
  /// In en, this message translates to:
  /// **'I don’t have time'**
  String get rep_reason_time;

  /// NEEDS_CLINICAL_REVIEW | rep reason out
  ///
  /// In en, this message translates to:
  /// **'I ran out of product'**
  String get rep_reason_out;

  /// NEEDS_CLINICAL_REVIEW | rep stats
  ///
  /// In en, this message translates to:
  /// **'Also this week'**
  String get rep_stats;

  /// NEEDS_CLINICAL_REVIEW | rep streak
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get rep_streak;

  /// NEEDS_CLINICAL_REVIEW | rep best
  ///
  /// In en, this message translates to:
  /// **'Best streak'**
  String get rep_best;

  /// NEEDS_CLINICAL_REVIEW | rep freezes
  ///
  /// In en, this message translates to:
  /// **'Freezes used'**
  String get rep_freezes;

  /// NEEDS_CLINICAL_REVIEW | rep sunscreen
  ///
  /// In en, this message translates to:
  /// **'Sunscreen days'**
  String get rep_sunscreen;

  /// NEEDS_CLINICAL_REVIEW | rep photo days
  ///
  /// In en, this message translates to:
  /// **'Photo days'**
  String get rep_photo_days;

  /// NEEDS_CLINICAL_REVIEW | rep withheld
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get rep_withheld;

  /// NEEDS_CLINICAL_REVIEW | rep rules
  ///
  /// In en, this message translates to:
  /// **'Calculated with rules v1'**
  String get rep_rules;

  /// NEEDS_CLINICAL_REVIEW | rep calculation
  ///
  /// In en, this message translates to:
  /// **'Consistency is completed steps divided by eligible planned steps. We count missed and skipped steps. Excused steps and unscheduled routines stay out of the calculation.'**
  String get rep_calculation;

  /// NEEDS_CLINICAL_REVIEW | rep method trend
  ///
  /// In en, this message translates to:
  /// **'We compare the average of your own ratings in two adjacent weeks with at least 5 ratings each. A change of 0.5 or more in either direction sets the trend. We round only for display.'**
  String get rep_method_trend;

  /// NEEDS_CLINICAL_REVIEW | rep method counts
  ///
  /// In en, this message translates to:
  /// **'We compare average breakout counts only when you’ve counted on at least 5 days in both weeks. Missing counts stay unknown. If your ratings and breakout counts point in opposite directions, we show mixed signals.'**
  String get rep_method_counts;

  /// NEEDS_CLINICAL_REVIEW | rep revisions
  ///
  /// In en, this message translates to:
  /// **'Revisions'**
  String get rep_revisions;

  /// NEEDS_CLINICAL_REVIEW | rep revision
  ///
  /// In en, this message translates to:
  /// **'Updated after a check-in changed on {date}. Previous calculation used rules v1.'**
  String rep_revision(String date);

  /// NEEDS_CLINICAL_REVIEW | rep_history_updated
  ///
  /// In en, this message translates to:
  /// **'{summary} · {changes, plural, =1{1 edit} other{{changes} edits}}'**
  String rep_history_updated(int changes, String summary);

  /// NEEDS_CLINICAL_REVIEW | rep history entry
  ///
  /// In en, this message translates to:
  /// **'{percent} · {trend} · Rules v1'**
  String rep_history_entry(String percent, String trend);

  /// NEEDS_CLINICAL_REVIEW | rep history na
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get rep_history_na;

  /// NEEDS_CLINICAL_REVIEW | rep day hint
  ///
  /// In en, this message translates to:
  /// **'Choose a day to edit its check-in. An open circle means no rating.'**
  String get rep_day_hint;

  /// NEEDS_CLINICAL_REVIEW | rep date
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get rep_date;

  /// NEEDS_CLINICAL_REVIEW | rep rated
  ///
  /// In en, this message translates to:
  /// **'Rating recorded'**
  String get rep_rated;

  /// NEEDS_CLINICAL_REVIEW | rep future
  ///
  /// In en, this message translates to:
  /// **'Future date'**
  String get rep_future;

  /// NEEDS_CLINICAL_REVIEW | rep unscheduled
  ///
  /// In en, this message translates to:
  /// **'Unscheduled'**
  String get rep_unscheduled;

  /// NEEDS_CLINICAL_REVIEW | rep day semantics
  ///
  /// In en, this message translates to:
  /// **'{date}, {status}, {rating}'**
  String rep_day_semantics(String date, String status, String rating);

  /// NEEDS_CLINICAL_REVIEW | rep ratings summary
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{No ratings this week.} one{One rating this week.} other{{n} ratings this week.}} A gap means no rating.'**
  String rep_ratings_summary(int n);

  /// NEEDS_CLINICAL_REVIEW | rep rating units
  ///
  /// In en, this message translates to:
  /// **'Rating from 1 to 5'**
  String get rep_rating_units;

  /// NEEDS_CLINICAL_REVIEW | rep count coverage
  ///
  /// In en, this message translates to:
  /// **'Counted on {n} of 7 days'**
  String rep_count_coverage(int n);

  /// NEEDS_CLINICAL_REVIEW | rep count summary
  ///
  /// In en, this message translates to:
  /// **'A hatched bar means unknown. A baseline mark means zero.'**
  String get rep_count_summary;

  /// NEEDS_CLINICAL_REVIEW | rep count comparison
  ///
  /// In en, this message translates to:
  /// **'Average count per recorded day, {before} last week and {after} this week.'**
  String rep_count_comparison(String before, String after);

  /// NEEDS_CLINICAL_REVIEW | rep count baseline
  ///
  /// In en, this message translates to:
  /// **'Last week’s average was zero. This week’s average changed by {delta} per counted day.'**
  String rep_count_baseline(String delta);

  /// NEEDS_CLINICAL_REVIEW | rep activity title
  ///
  /// In en, this message translates to:
  /// **'Steps completed'**
  String get rep_activity_title;

  /// NEEDS_CLINICAL_REVIEW | rep activity summary
  ///
  /// In en, this message translates to:
  /// **'Morning and night steps by day. Days without a plan are marked separately.'**
  String get rep_activity_summary;

  /// NEEDS_CLINICAL_REVIEW | rep activity legend
  ///
  /// In en, this message translates to:
  /// **'{morning} · {night}'**
  String rep_activity_legend(String morning, String night);

  /// NEEDS_CLINICAL_REVIEW | rep activity unplanned
  ///
  /// In en, this message translates to:
  /// **'No plan'**
  String get rep_activity_unplanned;

  /// NEEDS_CLINICAL_REVIEW | rep activity none
  ///
  /// In en, this message translates to:
  /// **'No steps scheduled'**
  String get rep_activity_none;

  /// NEEDS_CLINICAL_REVIEW | rep activity days
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{1 day} other{{n} days}}'**
  String rep_activity_days(int n);

  /// NEEDS_CLINICAL_REVIEW | rep no history
  ///
  /// In en, this message translates to:
  /// **'No earlier reports yet.'**
  String get rep_no_history;

  /// No description provided for @pref_light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get pref_light;

  /// No description provided for @pref_dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get pref_dark;

  /// NEEDS_CLINICAL_REVIEW rep_completion
  ///
  /// In en, this message translates to:
  /// **'Routine completion'**
  String get rep_completion;

  /// NEEDS_CLINICAL_REVIEW rep_activity
  ///
  /// In en, this message translates to:
  /// **'Routine activity'**
  String get rep_activity;

  /// NEEDS_CLINICAL_REVIEW rep_checkins
  ///
  /// In en, this message translates to:
  /// **'Skin check-ins'**
  String get rep_checkins;

  /// NEEDS_CLINICAL_REVIEW rep_show_data
  ///
  /// In en, this message translates to:
  /// **'View data'**
  String get rep_show_data;

  /// NEEDS_CLINICAL_REVIEW rep_evening
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get rep_evening;

  /// NEEDS_CLINICAL_REVIEW rep_both
  ///
  /// In en, this message translates to:
  /// **'Both'**
  String get rep_both;

  /// NEEDS_CLINICAL_REVIEW rep_all_steps
  ///
  /// In en, this message translates to:
  /// **'Completed steps'**
  String get rep_all_steps;

  /// NEEDS_CLINICAL_REVIEW rep_details
  ///
  /// In en, this message translates to:
  /// **'Report details and method'**
  String get rep_details;

  /// NEEDS_CLINICAL_REVIEW rep_none
  ///
  /// In en, this message translates to:
  /// **'No ratings recorded this week.'**
  String get rep_none;

  /// NEEDS_CLINICAL_REVIEW rep_no_counts
  ///
  /// In en, this message translates to:
  /// **'No counts recorded this week.'**
  String get rep_no_counts;

  /// NEEDS_CLINICAL_REVIEW rep_legend
  ///
  /// In en, this message translates to:
  /// **'Hatching means no plan. A baseline mark means zero.'**
  String get rep_legend;

  /// NEEDS_CLINICAL_REVIEW rep_day_details
  ///
  /// In en, this message translates to:
  /// **'Day details'**
  String get rep_day_details;

  /// NEEDS_CLINICAL_REVIEW rep_no_series
  ///
  /// In en, this message translates to:
  /// **'No morning or evening steps this week.'**
  String get rep_no_series;

  /// NEEDS_CLINICAL_REVIEW rep_eligible
  ///
  /// In en, this message translates to:
  /// **'{done} of {eligible} eligible steps'**
  String rep_eligible(int done, int eligible);

  /// No description provided for @upd_title.
  ///
  /// In en, this message translates to:
  /// **'App updates'**
  String get upd_title;

  /// No description provided for @upd_auto.
  ///
  /// In en, this message translates to:
  /// **'Check automatically'**
  String get upd_auto;

  /// No description provided for @upd_privacy.
  ///
  /// In en, this message translates to:
  /// **'GlowLog checks GitHub for new versions when you use Today. GitHub receives a network request, including your IP address. Your journal, photos and codes stay on this device. You can turn checks off in More → About.'**
  String get upd_privacy;

  /// No description provided for @upd_note.
  ///
  /// In en, this message translates to:
  /// **'Checks use GitHub. Downloads start only when you choose Update. Your journal and photos stay on this phone.'**
  String get upd_note;

  /// No description provided for @upd_check.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get upd_check;

  /// No description provided for @upd_checking.
  ///
  /// In en, this message translates to:
  /// **'Checking for updates…'**
  String get upd_checking;

  /// No description provided for @upd_current.
  ///
  /// In en, this message translates to:
  /// **'You’re up to date.'**
  String get upd_current;

  /// No description provided for @upd_network.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t reach GitHub. Check your connection and try again later. You can keep using GlowLog offline.'**
  String get upd_network;

  /// No description provided for @upd_invalid.
  ///
  /// In en, this message translates to:
  /// **'GlowLog couldn’t verify this update. Your current app and data are unchanged.'**
  String get upd_invalid;

  /// No description provided for @upd_available.
  ///
  /// In en, this message translates to:
  /// **'Update available'**
  String get upd_available;

  /// No description provided for @upd_preview.
  ///
  /// In en, this message translates to:
  /// **'Test update available'**
  String get upd_preview;

  /// No description provided for @upd_version.
  ///
  /// In en, this message translates to:
  /// **'GlowLog {version} · {size} MB'**
  String upd_version(String version, String size);

  /// No description provided for @upd_label.
  ///
  /// In en, this message translates to:
  /// **'Version {name} · Build {code}'**
  String upd_label(String name, int code);

  /// No description provided for @upd_impact.
  ///
  /// In en, this message translates to:
  /// **'Download from GitHub and confirm the update in Android. Your saved journal, routines and Vault stay in place.'**
  String get upd_impact;

  /// No description provided for @upd_later.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get upd_later;

  /// No description provided for @upd_action.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get upd_action;

  /// No description provided for @upd_settings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get upd_settings;

  /// No description provided for @upd_allow.
  ///
  /// In en, this message translates to:
  /// **'Android needs permission to install this update. If you trust this build, allow installs from GlowLog in Settings, return here and tap Update. Android will ask you to confirm.'**
  String get upd_allow;

  /// No description provided for @upd_working.
  ///
  /// In en, this message translates to:
  /// **'Downloading and checking the update…'**
  String get upd_working;

  /// No description provided for @upd_cancelled.
  ///
  /// In en, this message translates to:
  /// **'Update cancelled. You can try again when you’re ready.'**
  String get upd_cancelled;

  /// No description provided for @upd_failed.
  ///
  /// In en, this message translates to:
  /// **'Android couldn’t finish the update. Keep your current app installed and try again later.'**
  String get upd_failed;

  /// No description provided for @upd_busy.
  ///
  /// In en, this message translates to:
  /// **'Another update is already in progress.'**
  String get upd_busy;

  /// No description provided for @upd_full.
  ///
  /// In en, this message translates to:
  /// **'There isn’t enough free space to update. Free up space and try again.'**
  String get upd_full;

  /// No description provided for @upd_unsaved.
  ///
  /// In en, this message translates to:
  /// **'Wait until your changes are saved before updating.'**
  String get upd_unsaved;

  /// No description provided for @upd_done.
  ///
  /// In en, this message translates to:
  /// **'Update installed.'**
  String get upd_done;

  /// No description provided for @upd_cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel update'**
  String get upd_cancel;

  /// No description provided for @upd_close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get upd_close;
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
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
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
