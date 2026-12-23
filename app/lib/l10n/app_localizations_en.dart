// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get common_cancel => 'Cancel';

  @override
  String get common_save => 'Save';

  @override
  String get common_edit => 'Edit';

  @override
  String get common_done => 'Done';

  @override
  String get common_close => 'Close';

  @override
  String get common_delete => 'Delete';

  @override
  String get common_back => 'Back';

  @override
  String get common_retry => 'Try again';

  @override
  String get common_continue => 'Continue';

  @override
  String get common_next => 'Next';

  @override
  String get common_undo => 'Undo';

  @override
  String get common_skip => 'Skip';

  @override
  String get common_settings => 'Open settings';

  @override
  String get common_more => 'More';

  @override
  String get common_demo => 'Development preview';

  @override
  String get common_save_error =>
      'Couldn’t save. Your changes are still here. Try again.';

  @override
  String get common_unavailable => 'Unavailable in this build';

  @override
  String get common_not_now => 'Not now';

  @override
  String get common_saving => 'Saving…';

  @override
  String get common_none => 'None';

  @override
  String get common_on => 'On';

  @override
  String get common_off => 'Off';

  @override
  String common_increase(Object item) {
    return 'Increase $item';
  }

  @override
  String common_decrease(Object item) {
    return 'Decrease $item';
  }

  @override
  String common_count(Object total, Object value) {
    return '$value of $total';
  }

  @override
  String get common_note => 'Note';

  @override
  String get brand_name => 'GlowLog';

  @override
  String get brand_dev => 'Preview';

  @override
  String get brand_preview_notice =>
      'Development build with sample data. Changes last until you close the app. Use fictional details only.';

  @override
  String get launch_error => 'GlowLog can’t open your data right now';

  @override
  String get launch_recovery =>
      'Your data hasn’t been changed. Try again, or view diagnostics for more information.';

  @override
  String get launch_update => 'Updating your data…';

  @override
  String get launch_diagnostics => 'View diagnostics';

  @override
  String get launch_unavailable =>
      'The local data service isn’t connected. Your routines and photos are unavailable in this build.';

  @override
  String get launch_storage =>
      'Your phone is out of storage. Free up some space, then try again.';

  @override
  String get today_greet_morning => 'Good morning';

  @override
  String get today_greet_afternoon => 'Good afternoon';

  @override
  String get today_greet_evening => 'Good evening';

  @override
  String get today_start => 'Start routine';

  @override
  String get today_continue => 'Continue routine';

  @override
  String get today_start_early => 'Start early';

  @override
  String get today_first_title => 'Start your first routine';

  @override
  String get today_all_done => 'All routines complete';

  @override
  String today_next_at(Object routine, Object time) {
    return 'Next: $routine · $time';
  }

  @override
  String get today_none_title => 'No routines scheduled';

  @override
  String get today_none_cta => 'Do a routine anyway';

  @override
  String get today_not_done => 'Not done yet';

  @override
  String get today_do_now => 'Do it now';

  @override
  String get today_skip_today => 'Skip today';

  @override
  String get today_welcome_back => 'Welcome back';

  @override
  String get today_welcome_body =>
      'Start where you are. Your history is still here.';

  @override
  String get today_rating_prompt => 'How does your skin feel today?';

  @override
  String get today_irritated => 'My skin feels irritated';

  @override
  String get today_irritated_short => 'Irritated?';

  @override
  String today_photo_day(Object weekday) {
    return 'Photo day: $weekday';
  }

  @override
  String get today_take => 'Take photos';

  @override
  String get today_first_photo => 'Take your first photo';

  @override
  String today_streak(Object n) {
    return '$n-day streak';
  }

  @override
  String get today_streak_title => 'Your streak';

  @override
  String get today_freeze_ready => 'Freeze ready';

  @override
  String get today_freeze_used => 'Freeze used this week';

  @override
  String today_freeze_offer(Object n) {
    return 'Yesterday was missed. Use your streak freeze to keep your $n-day streak?';
  }

  @override
  String get today_freeze_use => 'Use freeze';

  @override
  String get today_freeze_decline => 'Let it go';

  @override
  String get today_freeze_description =>
      'Complete all eligible steps to add a day. Unscheduled days don’t break your streak. A weekly freeze protects a missed day without adding a completion.';

  @override
  String get today_reminders_off => 'Reminders are off';

  @override
  String get today_reminders_late => 'Reminders may arrive late';

  @override
  String get today_reminder_status => 'Reminder status';

  @override
  String get today_test_failed => 'Check your test reminder';

  @override
  String get today_in_progress => 'In progress';

  @override
  String get today_skipped => 'Skipped';

  @override
  String get today_missed => 'Missed';

  @override
  String get today_partial => 'Partial';

  @override
  String get today_review => 'Review steps';

  @override
  String today_review_detail(Object done, Object total) {
    return '$done of $total steps done';
  }

  @override
  String today_progress(Object done, Object left, Object total) {
    return '$done of $total steps done · $left left';
  }

  @override
  String today_routine(Object name) {
    return '$name routine';
  }

  @override
  String get today_now => 'Now';

  @override
  String get today_stale => 'That reminder is no longer current';

  @override
  String get today_paused => 'Strong steps paused';

  @override
  String today_pause_until(Object date) {
    return 'Strong steps paused until $date';
  }

  @override
  String get today_pause_detail => 'Gentle routine is on';

  @override
  String get today_pause_ask => 'Irritated two days in a row?';

  @override
  String get today_pause_offer => 'Review your options';

  @override
  String get today_pause_end => 'End pause';

  @override
  String get today_gentle => 'Gentle routine';

  @override
  String get today_none_steps => 'Steps paused';

  @override
  String get today_choose => 'Choose a routine';

  @override
  String get today_missing => 'Add a routine';

  @override
  String get today_resume => 'Continue';

  @override
  String today_next_step(Object step) {
    return 'Next · $step';
  }

  @override
  String get today_schedule => 'View schedule';

  @override
  String get today_active => 'In progress';

  @override
  String today_schedule_semantics(Object time) {
    return 'Today’s schedule, now $time';
  }

  @override
  String get today_view_routines => 'View routines';

  @override
  String today_time_join(Object name, Object time) {
    return '$name · $time';
  }

  @override
  String get today_history => 'Freeze history';

  @override
  String today_next_plan(Object day, Object name, Object time) {
    return 'Next · $name · $day · $time';
  }

  @override
  String today_new(num n, Object name) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n steps',
      one: '1 step',
    );
    return '$name · $_temp0';
  }

  @override
  String rate_label(Object n, Object word) {
    return '$n of 5, $word';
  }

  @override
  String rate_saved(Object n, Object word) {
    return 'Saved · $n $word';
  }

  @override
  String get rate_breakouts_cta => 'Count them';

  @override
  String get rate_notes_helper => 'Notes aren’t locked by the Vault.';

  @override
  String get rate_irritated_now => 'I feel irritated now';

  @override
  String rate_irritated_past(Object date) {
    return 'I felt irritated on $date';
  }

  @override
  String get rate_details => 'Check-in';

  @override
  String get rate_count => 'Breakouts';

  @override
  String get rate_delete => 'Delete check-in?';

  @override
  String get rate_delete_impact =>
      'Removes this day’s check-in from your reports.';

  @override
  String get rate_deleted => 'Check-in deleted';

  @override
  String get rate_discard => 'Discard changes?';

  @override
  String get rate_discard_body => 'Your edits to this check-in won’t be saved.';

  @override
  String get rate_discard_action => 'Discard';

  @override
  String get rate_success => 'Check-in saved';

  @override
  String get rate_unknown => 'Clear count';

  @override
  String get rate_edit_past => 'How did your skin feel?';

  @override
  String get rate_cancel_error => 'Couldn’t save your check-in. Try again.';

  @override
  String get rate_undo_error => 'Couldn’t undo. Your check-in was changed.';

  @override
  String get g_progress => 'Progress';

  @override
  String get g_details => 'Details';

  @override
  String get g_how => 'How we calculate';

  @override
  String get g_rating => 'Skin rating';

  @override
  String get g_breakouts => 'Breakouts';

  @override
  String get g_activity => 'Daily activity';

  @override
  String get g_locked => 'Vault locked';

  @override
  String get g_unlocked => 'Vault unlocked';

  @override
  String get g_debug => 'Design gallery';

  @override
  String get journal_retry =>
      'Your latest changes haven’t been saved. Keep GlowLog open, check your storage and try again.';

  @override
  String get journal_test =>
      'Internal test build. Use fictional entries and synthetic photos while safety and security reviews are pending.';

  @override
  String get launch_opening => 'Opening your journal…';

  @override
  String get today_heading => 'Next routine';

  @override
  String get today_day => 'Your day';

  @override
  String get today_upcoming => 'Upcoming';

  @override
  String get today_ready => 'Ready';

  @override
  String get today_evening => 'Evening';

  @override
  String get today_manage => 'Manage routines';

  @override
  String get today_scheduled => 'Scheduled';

  @override
  String today_count(Object count) {
    return 'Breakouts · $count';
  }

  @override
  String today_completed(Object done, Object total) {
    return '$done of $total steps complete';
  }

  @override
  String get first_theme_title => 'Choose a theme';

  @override
  String get first_theme_hint => 'You can change this later in Appearance.';

  @override
  String get first_theme_default => 'System default';

  @override
  String get onb_welcome_title => 'Small habits.\nHonest results.';

  @override
  String get onb_welcome_body =>
      'Your photos stay on this phone unless you choose to export them.';

  @override
  String get onb_privacy_link => 'How privacy works';

  @override
  String get onb_age_label => 'What’s your birth year?';

  @override
  String get onb_age_helper =>
      'Only used to confirm you’re 18+. We don’t keep it.';

  @override
  String get onb_age_hint => 'YYYY';

  @override
  String get onb_age_err_format => 'Enter a four-digit year.';

  @override
  String get onb_age_err_invalid => 'Enter a valid year.';

  @override
  String get onb_age_confirm_title => 'One quick check';

  @override
  String get onb_age_confirm_body => 'Are you 18 or older?';

  @override
  String get onb_age_confirm_yes => 'Yes, I’m 18 or older';

  @override
  String get onb_age_confirm_no => 'No';

  @override
  String get onb_under18_title => 'GlowLog is for adults right now';

  @override
  String get onb_under18_body =>
      'Thanks for checking. If you have questions about your skin, a pharmacist or doctor is a good place to start.';

  @override
  String get onb_under18_close => 'Close app';

  @override
  String get onb_wrong_year => 'Entered the wrong year?';

  @override
  String get onb_skin_title => 'Tell us a little about your skin';

  @override
  String get onb_skin_body =>
      'This only picks a starting routine. You can change anything.';

  @override
  String get onb_type => 'Skin type';

  @override
  String get onb_concerns => 'What would you like help with?';

  @override
  String get onb_skin_concern_hint => 'Pick up to two';

  @override
  String get onb_skip => 'Skip for now';

  @override
  String get onb_times_title => 'When should we remind you?';

  @override
  String get onb_times_body => 'Pick times you can actually keep.';

  @override
  String get onb_times_days => 'Every day. You can pick days later in Routine.';

  @override
  String get onb_rem_title => 'Let GlowLog remind you';

  @override
  String get onb_rem_allow => 'Allow reminders';

  @override
  String get onb_rem_denied =>
      'Reminders are off. You can still do your routines from Today, and turn reminders on in More → Reminder settings.';

  @override
  String get onb_rem_exact_body =>
      'Android needs your OK to schedule alarms at exact times.';

  @override
  String get onb_no_rem => 'Continue without reminders';

  @override
  String onb_rem_chosen(String times) {
    return 'You chose reminders at $times. Notifications look generic on your lock screen.';
  }

  @override
  String get onb_rem_morning => 'Time for your morning routine.';

  @override
  String get onb_rem_night => 'Time for your night routine.';

  @override
  String get onb_ready_title => 'Your routine is ready';

  @override
  String get onb_ready_vault_note =>
      'Photos and the private Vault are set up when you take your first photo. Nothing to do now.';

  @override
  String get onb_ready_go => 'Go to Today';

  @override
  String get onb_edit => 'Edit routines';

  @override
  String get onb_ask => 'Why share a birth year?';

  @override
  String onb_progress(int step) {
    return '$step of 5';
  }

  @override
  String get onb_pending => 'Preview only · Clinical review pending';

  @override
  String get onb_choose => 'Choose other';

  @override
  String get onb_preview => 'Preview steps';

  @override
  String get onb_starter => 'Your starter routine';

  @override
  String get template_oily => 'Oily';

  @override
  String get template_dry => 'Dry';

  @override
  String get template_combination => 'Combination';

  @override
  String get template_sensitive => 'Sensitive';

  @override
  String get template_normal => 'Normal';

  @override
  String get template_unsure => 'Not sure';

  @override
  String get template_breakouts => 'Breakouts';

  @override
  String get template_dryness => 'Dryness';

  @override
  String get template_oiliness => 'Oiliness';

  @override
  String get template_tone => 'Dark spots or uneven tone';

  @override
  String get template_redness => 'Redness';

  @override
  String get template_simple => 'Just a simple routine';

  @override
  String get template_basic => 'Beginner';

  @override
  String get template_acne => 'Oily / Acne-prone';

  @override
  String get template_gentle => 'Dry / Sensitive';

  @override
  String get template_cleanse => 'Cleanse';

  @override
  String get template_gentle_cleanse => 'Gentle cleanse';

  @override
  String get template_moisturize => 'Moisturize';

  @override
  String get template_light => 'Light moisturizer';

  @override
  String get template_rich => 'Rich moisturizer';

  @override
  String get template_sunscreen => 'Sunscreen';

  @override
  String get template_treatment => 'Treatment (your own, optional)';

  @override
  String get hb_add => 'Add routine';

  @override
  String get hb_cap => 'Private beta includes one custom routine.';

  @override
  String get hb_empty => 'No routines yet';

  @override
  String get hb_use_template => 'Use a template';

  @override
  String get hb_templates => 'Templates';

  @override
  String get hb_products => 'Product log';

  @override
  String get hb_duplicate => 'Duplicate routine';

  @override
  String get hb_custom => 'New routine';

  @override
  String hb_copy(String name) {
    return '$name copy';
  }

  @override
  String get hb_archive => 'Archive';

  @override
  String hb_archive_title(String name) {
    return 'Archive $name?';
  }

  @override
  String get hb_archive_body =>
      'This removes the routine and turns off its reminders. Past logs stay in your history.';

  @override
  String get hb_archived => 'Routine archived';

  @override
  String get hb_cannot_restore => 'A routine already fills this slot.';

  @override
  String hb_edit_label(String name) {
    return 'Edit $name';
  }

  @override
  String get hb_name => 'Name';

  @override
  String get hb_time => 'Time';

  @override
  String get hb_days => 'Days';

  @override
  String get hb_daily => 'Every day';

  @override
  String get hb_snooze => 'Snooze';

  @override
  String hb_minutes(int n) {
    return '$n min';
  }

  @override
  String get hb_steps => 'Steps';

  @override
  String hb_step_count(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n steps',
      one: '1 step',
    );
    return '$_temp0';
  }

  @override
  String get hb_add_step => 'Add step';

  @override
  String get hb_edit_step => 'Edit step';

  @override
  String get hb_rem_options => 'Reminder options';

  @override
  String get hb_rem_need_step => 'Add a step before turning reminders on.';

  @override
  String get hb_save_title => 'Save changes?';

  @override
  String get hb_save_body =>
      'Changes apply from now. Past days keep what you did then.';

  @override
  String get hb_in_progress =>
      'You’re partway through today’s routine. It will finish with the current steps.';

  @override
  String get hb_invalid_name => 'Enter a name up to 30 characters.';

  @override
  String get hb_invalid_day => 'Choose at least one day.';

  @override
  String get hb_invalid_title => 'Enter a step name up to 40 characters.';

  @override
  String get hb_step_cap =>
      'You’ve reached 20 steps. Consider combining steps to keep things simple.';

  @override
  String hb_new_time(String time) {
    return 'New time · $time';
  }

  @override
  String hb_new_name(String name) {
    return 'New name · $name';
  }

  @override
  String hb_new_days(String days) {
    return 'Days · $days';
  }

  @override
  String hb_new_steps(String steps) {
    return 'Updated steps · $steps';
  }

  @override
  String hb_moved(String name) {
    return 'Moved $name';
  }

  @override
  String hb_added(String name) {
    return 'Added $name';
  }

  @override
  String hb_removed(String name) {
    return 'Removed $name';
  }

  @override
  String hb_edited(String name) {
    return 'Edited $name';
  }

  @override
  String hb_reminder_change(String state) {
    return 'Reminder · $state';
  }

  @override
  String get hb_saved => 'Routine saved';

  @override
  String get hb_stale =>
      'This routine has changed. Reopen it to see the latest version.';

  @override
  String get hb_rem_pend =>
      'Routine time saved. Check reminder status to see how Android will deliver it.';

  @override
  String get hb_time_saved => 'Routine time saved';

  @override
  String get hb_product => 'Product';

  @override
  String get hb_timer => 'Timer';

  @override
  String hb_seconds(int n) {
    return '$n s';
  }

  @override
  String get hb_custom_timer => 'Custom';

  @override
  String get hb_min_unit => 'Minutes';

  @override
  String get hb_sec_unit => 'Seconds';

  @override
  String get hb_duration_note => 'Choose from 5 seconds to 10 minutes.';

  @override
  String get hb_type => 'Step type';

  @override
  String get hb_active => 'Active ingredient';

  @override
  String get hb_type_help =>
      'Mark sunscreen steps as Sunscreen so we can count your sunscreen days.';

  @override
  String get hb_active_help =>
      'Used to pause strong steps if your skin gets irritated. This isn’t medical advice.';

  @override
  String get hb_more => 'More options';

  @override
  String get hb_notes => 'Notes';

  @override
  String get hb_icon => 'Icon and color';

  @override
  String get hb_remove_step => 'Delete step';

  @override
  String hb_remove_impact(String name) {
    return 'This removes $name from your draft. Past days won’t change.';
  }

  @override
  String get hb_use_days => 'Choose specific days';

  @override
  String get hb_pick => 'Choose a template';

  @override
  String get hb_replace => 'Replace Morning and Night steps';

  @override
  String get hb_add_as => 'Add as a new routine';

  @override
  String get hb_apply => 'Apply template';

  @override
  String get hb_replace_hint => 'Review the steps before you replace anything.';

  @override
  String hb_replace_diff(String name, String steps) {
    return '$name · $steps';
  }

  @override
  String get hb_manage => 'Manage routine';

  @override
  String get hb_choose_steps => 'Choose steps for your new routine';

  @override
  String get hb_no_steps => 'Add a step or use a template to get started.';

  @override
  String get hb_unnamed => 'Untitled step';

  @override
  String get hb_override => 'Use a different schedule';

  @override
  String get hb_every => 'Every scheduled day';

  @override
  String hb_reorder(String name) {
    return 'Reorder $name';
  }

  @override
  String hb_rem_enabled(String name) {
    return 'Turn on reminder for $name';
  }

  @override
  String hb_rem_disabled(String name) {
    return 'Turn off reminder for $name';
  }

  @override
  String get hb_status => 'Reminder settings';

  @override
  String get hb_remind_me => 'Remind me';

  @override
  String hb_start(String name) {
    return 'Start $name';
  }

  @override
  String get hb_changed => 'This draft has changed. Please reopen the step.';

  @override
  String get hb_remove_title => 'Delete step?';

  @override
  String get template_type_cleanser => 'Cleanser';

  @override
  String get template_type_moisturizer => 'Moisturizer';

  @override
  String get template_type_treatment => 'Treatment';

  @override
  String get template_type_mask => 'Mask';

  @override
  String get template_type_other => 'Other';

  @override
  String get template_tag_retinoid => 'Retinoid';

  @override
  String get template_tag_aha => 'AHA';

  @override
  String get template_tag_bha => 'BHA';

  @override
  String get template_tag_peroxide => 'Benzoyl peroxide';

  @override
  String get template_tag_vitamin => 'Vitamin C';

  @override
  String get template_tag_other => 'Other active';

  @override
  String get ses_leave_title => 'Leave routine?';

  @override
  String get ses_leave_body => 'Your progress is saved.';

  @override
  String get ses_leave => 'Leave';

  @override
  String get ses_stay => 'Keep going';

  @override
  String get ses_skip_title => 'Skip this step?';

  @override
  String get ses_skip_routine => 'Skip this routine?';

  @override
  String get ses_skip_confirm => 'Skip step';

  @override
  String get ses_skip_ran_out => 'I ran out of product';

  @override
  String get ses_skip_no_time => 'I don’t have time';

  @override
  String get ses_skip_irritated => 'My skin is irritated';

  @override
  String get ses_skip_other => 'Something else';

  @override
  String get ses_skip_irritated_note => 'Won’t lower your consistency score.';

  @override
  String get ses_timer_alerts_off =>
      'Timer alerts are off. Keep this screen open.';

  @override
  String ses_fin_title(String name) {
    return '$name done';
  }

  @override
  String get ses_fin_irritated =>
      'Skipping when your skin is irritated is a good call. We didn’t count it against you.';

  @override
  String get ses_fin_first => 'First routine done. That’s the hardest one.';

  @override
  String get ses_fin_night => 'Night done. See you in the morning.';

  @override
  String get ses_freeze => 'Freeze used. Your streak is safe.';

  @override
  String get ses_sunscreen => 'Sunscreen done';

  @override
  String get ses_options => 'See options';

  @override
  String get ses_undo => 'Undo last step';

  @override
  String get ses_error => 'Couldn’t save that step. Try again.';

  @override
  String get ses_step_done => 'Step done';

  @override
  String get ses_step_skipped => 'Step skipped';

  @override
  String get ses_routine_skipped => 'Routine skipped';

  @override
  String get ses_saved => 'Step restored';

  @override
  String get ses_paused => 'Excused';

  @override
  String get ses_add_time => '+30 s';

  @override
  String get ses_timer_limit => 'A timer can run for up to 60 minutes.';

  @override
  String get ses_timer_busy => 'Another step timer is running.';

  @override
  String get ses_timer_switch =>
      'Pause the other timer and start this one? You can resume the paused timer from its routine.';

  @override
  String get ses_timer_confirm => 'Pause and start';

  @override
  String get ses_undo_expired => 'That step can no longer be undone.';

  @override
  String get ses_start_timer => 'Start timer';

  @override
  String get ses_mark => 'Mark done';

  @override
  String get ses_return => 'Back to Today';

  @override
  String get rm_time => 'Alarm timing';

  @override
  String get rm_approx => 'Use approximate times';

  @override
  String get rm_timing => 'Change timing';

  @override
  String get rm_alarm => 'Open alarm settings';

  @override
  String get rm_request => 'Allow notifications?';

  @override
  String get rm_choose =>
      'You can change this later in Android notification settings.';

  @override
  String get rm_simulation =>
      'Open GlowLog once a week to renew your next seven days of reminders. After a restart, unlock your phone and reopen GlowLog. Android may delay or block alerts.';

  @override
  String get rm_allow => 'Allow';

  @override
  String get rm_deny => 'Don’t allow';

  @override
  String get rm_exact => 'Exact';

  @override
  String get rm_inexact => 'Approximate';

  @override
  String get rm_allowed => 'Allowed';

  @override
  String get rm_blocked => 'Denied';

  @override
  String get rm_post => 'Weekly report reminder';

  @override
  String get rm_combined => 'Combined with Photo Day in one notification.';

  @override
  String get rm_follow => 'Follow-up after a missed routine';

  @override
  String get rm_follow_hint =>
      'One reminder after 30 minutes. Dropped first if the limit is reached.';

  @override
  String get rm_budget => 'Nudge budget';

  @override
  String rm_budget_hint(int total, int used) {
    return 'Today · $used of $total used. Routine alarms never count.';
  }

  @override
  String get rm_quiet => 'Quiet hours';

  @override
  String get rm_quiet_hint =>
      'Applies only to nudges. Your scheduled alarms stay on.';

  @override
  String get rm_week => 'Week starts on';

  @override
  String get rm_week_hint => 'Changes the date ranges in Reports.';

  @override
  String get rm_photo => 'Photo Day';

  @override
  String get rm_photo_day => 'Weekday';

  @override
  String get rm_start => 'Starts at';

  @override
  String get rm_end => 'Ends at';

  @override
  String get rm_nudge => 'Daily nudges';

  @override
  String get rm_channel => 'Reminder channel';

  @override
  String get rm_saver => 'Battery saver for GlowLog';

  @override
  String get rm_dnd => 'Do Not Disturb';

  @override
  String get rm_silence => 'May silence reminders';

  @override
  String get rm_last => 'Last checked';

  @override
  String rm_today(String time) {
    return 'Today · $time';
  }

  @override
  String get rm_notice =>
      'Android can still delay or block reminders. Check notifications, battery saver and Do Not Disturb. Force-stopping GlowLog also stops reminders until you reopen it.';

  @override
  String get rm_send => 'Send a test reminder';

  @override
  String rm_test_pending(int n) {
    return 'Testing in $n s…';
  }

  @override
  String get rm_test_attempt => 'Tried on time';

  @override
  String get rm_test_fail => 'Couldn’t send a test reminder.';

  @override
  String get rm_test_note =>
      'The test measures a post attempt. Only you can confirm whether you saw or heard a reminder.';

  @override
  String get rm_help => 'Troubleshooting for your phone';

  @override
  String get rm_notifications => 'Notifications';

  @override
  String get rm_problems =>
      'Check app notifications and the Routine reminders channel. Reopen GlowLog after a force-stop.';

  @override
  String get rm_mi =>
      'Check Autostart, then Battery saver under GlowLog’s app settings.';

  @override
  String get rm_oppo =>
      'Check Auto launch and allow background activity in app battery settings.';

  @override
  String get rm_vivo =>
      'Look for Autostart and High background power consumption under app management.';

  @override
  String get rm_samsung =>
      'Check Background usage limits. Make sure GlowLog isn’t in Sleeping apps.';

  @override
  String get rm_huawei =>
      'Check App launch under Battery. Review automatic management for GlowLog.';

  @override
  String get rm_other => 'Other';

  @override
  String get rm_unavailable => 'Couldn’t read Android settings.';

  @override
  String get rm_changing => 'Use exact times';

  @override
  String get rm_budget_zero => 'Nudges are off because the limit is zero.';

  @override
  String get rm_disabled => 'No routines yet. Add one in Routine.';

  @override
  String get rm_invalid_quiet => 'Choose different start and end times.';

  @override
  String get rm_test_retry => 'Try a test reminder again';

  @override
  String get rm_channel_help =>
      'A blocked channel stops routine reminders even when notifications are allowed.';

  @override
  String get rm_late => 'Tried late';

  @override
  String get rm_open_system => 'Open notification settings';

  @override
  String get rm_open_error => 'Device settings aren’t available here.';

  @override
  String get rm_ch1 => 'Routine reminders';

  @override
  String get rm_ch2 => 'Timers';

  @override
  String get rm_ch3 => 'Follow-ups and nudges';

  @override
  String get rm_ch4 => 'Photo Day and reports';

  @override
  String get rm_budget_detail =>
      'This limit applies to follow-ups, Photo Day, reports and patch tests.';

  @override
  String get rm_checking => 'Checking Android settings…';

  @override
  String get rm_check_again => 'Check test result';

  @override
  String get rm_unconfirmed => 'Android has not confirmed a post attempt yet.';

  @override
  String get rm_repair =>
      'Some reminders need attention. Reopen GlowLog to try again.';

  @override
  String get rm_force =>
      'Battery saver and Do Not Disturb can limit reminders. After a force-stop, reopen GlowLog.';

  @override
  String get rm_approx_warning =>
      'Reminders may arrive late or be suppressed by system settings. Turn on exact alarms in Settings.';

  @override
  String get rm_restricted => 'Restricted';

  @override
  String get rm_attempt_counts => 'Recent routine reminders';

  @override
  String rm_attempt_summary(
    int onTime,
    int late,
    int missed,
    int blocked,
    int unknown,
  ) {
    return '$onTime on time · $late late · $missed missed · $blocked blocked · $unknown unknown';
  }

  @override
  String get calendar_title => 'Calendar';

  @override
  String get calendar_hint =>
      'Review routines, check-ins and product changes by date.';

  @override
  String get calendar_extra => 'Extra routine · excluded from consistency';

  @override
  String get calendar_frozen => 'Freeze used on this day';

  @override
  String get calendar_protected =>
      'A freeze preserves your streak. Steps completed stay the same.';

  @override
  String get calendar_jump => 'Choose a date';

  @override
  String get calendar_checkin => 'Add a check-in';

  @override
  String get calendar_key =>
      'A tick means all eligible steps were done. A line means some were unfinished. A snowflake marks a freeze.';

  @override
  String get calendar_manual => 'Extra routine';

  @override
  String get calendar_edited => 'Edit check-in';

  @override
  String get calendar_recorded => 'Check-in recorded';

  @override
  String get freeze_expired =>
      'This freeze is no longer available. Check your streak again.';

  @override
  String get saf_gentle_start => 'Start gentle routine';

  @override
  String get saf_gentle_note =>
      'This extra routine won’t change your scheduled steps or consistency.';

  @override
  String get saf_patch_saved =>
      'Reminder requested for tomorrow. Your phone settings can affect delivery.';

  @override
  String get saf_patch_quiet =>
      'That time is in your quiet hours. Choose a different time.';

  @override
  String get saf_patch_limit =>
      'You’ve used tomorrow’s reminder budget. Your product change is still logged.';

  @override
  String get prod_same => 'Enter a different name for the new product.';

  @override
  String get prod_undo_failed =>
      'Couldn’t undo that product change. Check your product log.';

  @override
  String rep_counts_both(int previous, int current) {
    return 'Breakout counts logged on $previous of 7 days last week and $current of 7 this week.';
  }

  @override
  String get vlt_intro_title => 'Take photos you can compare';

  @override
  String get vlt_intro_align =>
      'Use the same angle each week. Next time, a faint outline helps you line up.';

  @override
  String get vlt_intro_alt =>
      'Matching frames show how to repeat the same position.';

  @override
  String get vlt_intro_2 => 'Routines and ratings open without the lock.';

  @override
  String get vlt_preview =>
      'Preview only. Use a made-up lock. All images are illustrations and changes stay in memory.';

  @override
  String get vlt_prep => 'Have paper ready for 8 groups of 4 characters.';

  @override
  String get vlt_setup_trade =>
      'If you lose access and the code, we can’t recover your photos. The code isn’t a backup.';

  @override
  String get vlt_setup_start => 'Set up for photos';

  @override
  String vlt_setup_progress(int n) {
    return 'Step $n of 3';
  }

  @override
  String get vlt_setup_lock => 'Choose a lock';

  @override
  String get vlt_setup_write => 'Write the code';

  @override
  String get vlt_setup_confirm => 'Confirm the code';

  @override
  String get vlt_setup_import => 'Import instead';

  @override
  String get vlt_limits => 'What the Vault can and can’t do';

  @override
  String get vlt_setup_exit => 'Stop setup?';

  @override
  String get vlt_stop_body =>
      'Your unfinished lock and recovery code will be discarded.';

  @override
  String get vlt_stop_action => 'Stop setup';

  @override
  String get vlt_keep => 'Keep going';

  @override
  String get vlt_no_access =>
      'We can’t open these photos without a working unlock method or recovery code. You can still use routines and ratings.';

  @override
  String get vlt_locked => 'Locked';

  @override
  String get vlt_pin => 'PIN';

  @override
  String get vlt_pass => 'passphrase';

  @override
  String vlt_enter(String method) {
    return 'Enter your $method';
  }

  @override
  String get vlt_repeat => 'Repeat your PIN';

  @override
  String get vlt_enter_new => 'Choose a new PIN';

  @override
  String get vlt_digits =>
      'Use 6–12 digits. Choose a code just for this preview.';

  @override
  String get vlt_pin_weak => 'Pick a PIN that’s harder to guess.';

  @override
  String get vlt_mismatch =>
      'Those PINs don’t match. Try the second one again.';

  @override
  String get vlt_use_pass => 'Use a passphrase';

  @override
  String get vlt_use_pin => 'Use a PIN';

  @override
  String get vlt_pass_low =>
      'Use at least 10 characters and several unrelated words.';

  @override
  String get vlt_pass_ok => 'A longer phrase is harder to guess.';

  @override
  String vlt_wrong(String method) {
    return 'That $method doesn’t match.';
  }

  @override
  String get vlt_attempts =>
      'Five failed attempts start a wait before trying again.';

  @override
  String vlt_forgot(String method) {
    return 'Forgot your $method?';
  }

  @override
  String get vlt_try_rec => 'Use recovery code';

  @override
  String get vlt_to_today => 'Back to Today';

  @override
  String get vlt_rec_title => 'Your recovery code';

  @override
  String vlt_rec_body(String method) {
    return 'This can unlock your Vault if you forget your $method on this phone. It can’t bring back photos if you uninstall the app or wipe data.';
  }

  @override
  String get vlt_rec_paper =>
      'Write it on paper and keep it somewhere safe, away from this phone.';

  @override
  String get vlt_paper_done => 'I’ve written it down';

  @override
  String vlt_rec_confirm(int a, int b) {
    return 'To check it, enter groups $a and $b.';
  }

  @override
  String get vlt_code_help => 'Which code do I enter?';

  @override
  String vlt_lock_help(Object method) {
    return 'Use the $method you chose for this Vault. Your phone lock and recovery code are separate.';
  }

  @override
  String vlt_choose_help(Object method) {
    return 'Choose a $method just for your Vault. Enter it twice to confirm it. GlowLog provides a separate recovery code.';
  }

  @override
  String vlt_confirm_help(Object a, Object b) {
    return 'Use the recovery code you just wrote down. Copy the four characters from group $a into the first field and group $b into the second. Leave out the group numbers. Your Vault PIN or passphrase is separate.';
  }

  @override
  String get vlt_recovery_help =>
      'Use the latest recovery code you saved for this Vault. Enter all eight groups in order, with four characters in each. The code uses digits 0–9 and letters A–F.';

  @override
  String get vlt_rec_wrong => 'That doesn’t match. Check your paper copy.';

  @override
  String get vlt_rec_enter => 'Enter all eight groups in order.';

  @override
  String get vlt_rec_error => 'That code doesn’t match.';

  @override
  String get vlt_rec_replace =>
      'After recovery, choose a new PIN to get back to your photos.';

  @override
  String get vlt_storage_err =>
      'The Vault storage can’t be opened right now. Your photos haven’t been changed.';

  @override
  String get vlt_unavailable =>
      'The Vault needs a protected window and local storage service. Routines and ratings are still available.';

  @override
  String get vlt_demo_lock =>
      'Sample Vault · Use the PIN from the design gallery.';

  @override
  String get vlt_change => 'Change PIN or passphrase';

  @override
  String get vlt_new_code => 'Make a new recovery code';

  @override
  String get vlt_success => 'Your Vault lock is updated.';

  @override
  String get vlt_code_success =>
      'Your new recovery code is ready. The previous one no longer works.';

  @override
  String get vlt_settings => 'Vault settings';

  @override
  String get vlt_recovery => 'Recovery and backup';

  @override
  String get vlt_protect => 'Screenshot protection';

  @override
  String get vlt_on => 'On for the Vault';

  @override
  String get vlt_idle => 'Auto-lock when idle';

  @override
  String get vlt_idle_desc =>
      'Leaving GlowLog always locks the Vault immediately.';

  @override
  String get vlt_lock_now => 'Lock now';

  @override
  String get vlt_idle_short => '30 s';

  @override
  String get vlt_idle_long => '1 min';

  @override
  String get vlt_code => 'Recovery code';

  @override
  String vlt_created(String date) {
    return 'Set up · created $date';
  }

  @override
  String get vlt_not_set => 'Not set up';

  @override
  String get vlt_backup => 'Backup';

  @override
  String get vlt_backup_body =>
      'Backups arrive in a later update. Until then, uninstalling the app or wiping data permanently removes your photos.';

  @override
  String get vlt_old_code =>
      'Your previous recovery code keeps working until you confirm the new one.';

  @override
  String get vlt_verify => 'Confirm it’s you';

  @override
  String get vlt_wipe_unavailable =>
      'Owner verification is unavailable. Typing WIPE alone can’t authorize deletion. Your data hasn’t changed.';

  @override
  String get vlt_wipe_all =>
      'Deletes all sample photos, routines, ratings, reports, settings and Vault credentials. GlowLog returns to first launch. This can’t be undone.';

  @override
  String vlt_wipe_photos(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'all $n sample photos',
      one: '1 sample photo',
      zero: 'all sample photos',
    );
    return 'Deletes $_temp0, including thumbnails, notes and photo-based reports. Your routines, ratings, history and Vault lock stay. This can’t be undone.';
  }

  @override
  String get vlt_wipe_word => 'WIPE';

  @override
  String get vlt_wipe_failed =>
      'Couldn’t finish deletion. Nothing was removed.';

  @override
  String get vlt_empty => 'No photos yet';

  @override
  String get vlt_empty_angle => 'No photos from this angle';

  @override
  String get vlt_all => 'All';

  @override
  String get vlt_photo_week => 'Week';

  @override
  String get vlt_photo_month => 'Month';

  @override
  String get vlt_week_now => 'This week';

  @override
  String get vlt_week_last => 'Last week';

  @override
  String get vlt_select => 'Select';

  @override
  String vlt_select_n(int n) {
    return '$n selected';
  }

  @override
  String get vlt_import => 'Import';

  @override
  String get vlt_check => 'Check quality';

  @override
  String get vlt_continue => 'Continue set';

  @override
  String get vlt_unreadable =>
      'This photo couldn’t be opened. It may be damaged.';

  @override
  String get vlt_import_intro =>
      'Select up to 20 sample images. No camera or gallery access is used.';

  @override
  String get vlt_import_result => 'Import results';

  @override
  String get vlt_import_warning =>
      'Your originals are still in your Gallery. Delete them yourself once you’ve checked the import. Copies may also remain in cloud backups, Trash or other apps.';

  @override
  String get vlt_import_problem => 'Couldn’t read this image.';

  @override
  String get vlt_import_choose => 'Choose samples';

  @override
  String get vlt_import_busy => 'Checking sample images…';

  @override
  String get vlt_import_count => 'Number of sample images';

  @override
  String get vlt_import_future => 'Choose today or an earlier day.';

  @override
  String get vlt_export => 'Export';

  @override
  String get vlt_export_fixture => 'Sample destination';

  @override
  String get vlt_export_body =>
      'This preview can rehearse a save. No file will be written or shared.';

  @override
  String get vlt_export_test => 'Preview a save';

  @override
  String get vlt_export_preview => 'Preview finished. No file was written.';

  @override
  String get vlt_delete_photo => 'Delete this photo?';

  @override
  String vlt_delete_number(int n) {
    return 'Delete $n photos?';
  }

  @override
  String get vlt_delete_body =>
      'Removes the selected photos, thumbnails and notes from this phone. This can’t be undone. Copies you exported or backed up elsewhere aren’t deleted.';

  @override
  String get del_photo_body =>
      'Removes the photo, its thumbnail and its note from this phone. This can’t be undone. Copies you exported or backed up elsewhere aren’t deleted.';

  @override
  String get vlt_discard => 'Discard this note?';

  @override
  String get vlt_discard_text => 'Your edits to the note will be lost.';

  @override
  String get vlt_detail_prev => 'Previous photo';

  @override
  String get vlt_detail_next => 'Next photo';

  @override
  String vlt_photo_desc(String angle, String date, String quality) {
    return '$angle · $date · $quality';
  }

  @override
  String vlt_angled(String angle, String date) {
    return '$angle · $date';
  }

  @override
  String vlt_selected_angle(String angle) {
    return '$angle selected';
  }

  @override
  String get vlt_select_diff => 'Choose another angle';

  @override
  String get vlt_pair_gone =>
      'This pair is no longer available. Select two other photos.';

  @override
  String get vlt_no_week => 'No matching photos across these two weeks.';

  @override
  String cmp_fraction(String percent) {
    return '$percent percent earlier';
  }

  @override
  String get cmp_flagged =>
      'At least one photo isn’t ideal for comparison. Different light can make skin look different.';

  @override
  String get cmp_area => 'Do both close-ups show the same area?';

  @override
  String cmp_earlier(String date) {
    return 'Earlier · $date';
  }

  @override
  String cmp_later(String date) {
    return 'Later · $date';
  }

  @override
  String get cmp_original => 'View original';

  @override
  String get cmp_zoom_in => 'Zoom in';

  @override
  String get cmp_zoom_out => 'Zoom out';

  @override
  String get cmp_reset => 'Reset view';

  @override
  String get cmp_pan_up => 'Pan up';

  @override
  String get cmp_pan_down => 'Pan down';

  @override
  String get cmp_pan_left => 'Pan left';

  @override
  String get cmp_pan_right => 'Pan right';

  @override
  String get cmp_last => 'Compare with last week';

  @override
  String get cam_sample => 'Sample camera';

  @override
  String get cam_demo_choice => 'Preview conditions';

  @override
  String get cam_try =>
      'Align in the same spot, at the same time of day. Keep your hair back and remove glasses.';

  @override
  String get cam_preview_only =>
      'The preview uses a sample illustration. No camera access is requested.';

  @override
  String get cam_perm_denied =>
      'Camera access is off. Turn it on in Settings to take photos.';

  @override
  String get cam_busy =>
      'Another app is using the camera. Close it and try again.';

  @override
  String get cam_no_face => 'No face found';

  @override
  String get cam_many => 'More than one face in view';

  @override
  String get cam_model =>
      'Face guidance is unavailable. Use the oval to line up.';

  @override
  String get cam_hint_dark => 'Too dark. Face a window.';

  @override
  String get cam_hint_ok => 'Looks good. Hold still.';

  @override
  String get cam_hint_left => 'Turn so your left cheek faces the camera.';

  @override
  String get cam_hint_right => 'Turn so your right cheek faces the camera.';

  @override
  String get cam_storage_low => 'Not enough storage to save photos safely.';

  @override
  String get cam_checks => 'All good';

  @override
  String get cam_adjust => '1 to adjust';

  @override
  String get cam_distance => 'Distance';

  @override
  String get cam_center => 'Centered';

  @override
  String get cam_head => 'Head angle';

  @override
  String get cam_eyes => 'Eyes open';

  @override
  String get cam_light => 'Light';

  @override
  String get cam_steady => 'Steady';

  @override
  String get cam_focus => 'In focus';

  @override
  String get cam_quality_needs =>
      'The light or framing could make comparison harder.';

  @override
  String get cam_quality_ok =>
      'The sample has even light and consistent framing.';

  @override
  String get cam_new => 'Current shot';

  @override
  String get cam_retake => 'Retake';

  @override
  String get cam_keep => 'Keep';

  @override
  String get cam_done => 'Photo set saved';

  @override
  String get cam_review => 'Review';

  @override
  String cam_saved(int count, int flagged, int total) {
    return '$count of $total saved · $flagged flagged';
  }

  @override
  String cam_step(String angle, int index, int total) {
    return '$angle · $index/$total';
  }

  @override
  String get cam_save_fail => 'Couldn’t save the photo. Try again.';

  @override
  String get cam_manual => 'Manual capture';

  @override
  String cam_ghost(String percent) {
    return 'Ghost $percent';
  }

  @override
  String get cam_rear => 'Use rear camera';

  @override
  String get cam_front => 'Use front camera';

  @override
  String get cam_low_storage =>
      'Your phone is low on storage. New photos may not save.';

  @override
  String get cam_prev => 'Last time';

  @override
  String get cam_now => 'This time';

  @override
  String get cam_override => 'Keep this photo with a quality warning?';

  @override
  String get cam_permission => 'Use sample camera';

  @override
  String get cam_unchecked => 'Check framing before you capture.';

  @override
  String get pref_skin => 'Skin profile and safety';

  @override
  String get pref_vault => 'Vault settings';

  @override
  String get pref_recovery => 'Recovery and backup';

  @override
  String get pref_privacy => 'What the Vault can and can’t do';

  @override
  String get pref_vault_empty => 'Not set up';

  @override
  String get pref_reminders => 'Reminders';

  @override
  String get pref_reminder_settings => 'Reminder settings';

  @override
  String get pref_needs_help => 'Needs a look';

  @override
  String get pref_display => 'Display and language';

  @override
  String get pref_appearance => 'Appearance and accessibility';

  @override
  String get pref_language => 'Language';

  @override
  String get pref_english => 'English';

  @override
  String get pref_language_os => 'Open app language settings';

  @override
  String get pref_language_beta =>
      'English is the only language in the private beta.';

  @override
  String get pref_language_unavailable =>
      'This phone doesn’t offer per-app language settings. GlowLog will use English.';

  @override
  String get pref_data_group => 'App and data';

  @override
  String get pref_data => 'Data and deletion';

  @override
  String get pref_diagnostics => 'Diagnostics';

  @override
  String get pref_about => 'About';

  @override
  String get pref_gallery => 'Preview tools';

  @override
  String get pref_skin_notice =>
      'Changing your profile won’t change your routines.';

  @override
  String get pref_pregnant => 'Pregnant, breastfeeding or trying to conceive';

  @override
  String get pref_pregnant_detail =>
      'Shows “Ask your doctor” on retinoid steps. Stored only on this phone.';

  @override
  String get pref_skin_help => 'About the Safety Net';

  @override
  String get pref_skin_body =>
      'If your skin feels irritated, open the safety checklist from Today or during any routine. A pause always needs your confirmation.';

  @override
  String get pref_theme => 'Theme';

  @override
  String get pref_system => 'System';

  @override
  String get pref_motion => 'Reduce motion';

  @override
  String get pref_motion_follow => 'Follow system';

  @override
  String get pref_motion_reduce => 'Reduce';

  @override
  String get pref_motion_full => 'Full';

  @override
  String get pref_motion_os =>
      'Your phone has reduced motion on. Full motion is unavailable.';

  @override
  String get pref_haptics => 'Haptics';

  @override
  String get pref_size => 'Text size';

  @override
  String get pref_size_body =>
      'Uses your phone’s text size and bold text settings.';

  @override
  String get pref_size_unavailable =>
      'Open your phone’s display settings to change the text size.';

  @override
  String get pref_timers => 'Auto-start step timers';

  @override
  String get pref_setting_error => 'Couldn’t save the setting. Try again.';

  @override
  String get pref_intro_privacy =>
      'Photos stay in the private Vault. Daily routines and ratings are separate. You choose what to export.';

  @override
  String get pref_protect => 'What it protects against';

  @override
  String get pref_protect_body =>
      'The Vault is designed to keep photos out of your gallery, cloud photo libraries, backups and recent-app previews. It helps protect photos if someone opens GlowLog or finds your locked phone.';

  @override
  String get pref_limits => 'What it can’t protect against';

  @override
  String get pref_limits_body =>
      'A rooted or infected phone, someone who has both your phone and your PIN, or a camera pointed at your screen.';

  @override
  String get pref_tradeoffs => 'Trade-offs';

  @override
  String get pref_tradeoffs_body =>
      'Routines, ratings and check-in notes open without your Vault PIN. Anyone holding your unlocked phone could see them. Exported files may leave the device through other apps. If you lose your PIN and recovery code, we can’t recover your photos.';

  @override
  String get pref_preview_privacy =>
      'This preview uses sample photos. It does not provide protected storage.';

  @override
  String get pref_wipe_photos =>
      'Keeps routines, ratings, history and the Vault lock.';

  @override
  String get pref_wipe_all =>
      'Removes routines, photos, ratings, settings and the Vault keys.';

  @override
  String get pref_wipe_need =>
      'Fresh authorization is required. External copies and backups remain. Physical erasure from flash storage cannot be guaranteed.';

  @override
  String get pref_wipe_result => 'Preview photos removed.';

  @override
  String get pref_version => 'Version 1.0.5 · Build 5';

  @override
  String get pref_licenses => 'Open-source licenses';

  @override
  String get pref_clinical => 'Content review status';

  @override
  String get pref_clinical_pending =>
      'Safety and skin-care content hasn’t been reviewed by a clinician yet.';

  @override
  String get pref_local => 'Privacy';

  @override
  String get pref_local_body =>
      'Your journal works offline on this device. GlowLog uses the internet for GitHub update checks and downloads. No accounts, ads or analytics.';

  @override
  String get pref_feedback => 'Send feedback';

  @override
  String get pref_feedback_missing =>
      'The feedback email address hasn’t been set for this build.';

  @override
  String get pref_diag_intro =>
      'This is exactly what would be shared. Nothing is sent automatically.';

  @override
  String get pref_diag_basics => 'App and phone basics';

  @override
  String get pref_diag_permissions => 'Permission states';

  @override
  String get pref_diag_alarms => 'Alarm counts by timing mode';

  @override
  String get pref_diag_totals => 'Routine, check-in and photo totals';

  @override
  String get pref_diag_errors => 'Error codes';

  @override
  String get pref_diag_preview => 'Preview';

  @override
  String get pref_diag_device => 'GlowLog Preview 1.0.5 (5) · Android internal test';

  @override
  String pref_diag_permission_line(String mode) {
    return 'Reminder mode · $mode';
  }

  @override
  String get pref_diag_disabled => 'Off';

  @override
  String get pref_diag_denied => 'Denied';

  @override
  String get pref_diag_approximate => 'Approximate';

  @override
  String get pref_diag_exact => 'Exact';

  @override
  String get pref_diag_alarm_line => 'Alarm attempt counts unavailable';

  @override
  String pref_diag_totals_line(int routines, int checks) {
    return 'Routines · $routines\nCheck-ins · $checks\nPhoto total unavailable';
  }

  @override
  String get pref_diag_none => 'No recorded error codes';

  @override
  String get pref_diag_no_selection => 'Choose a category to preview it.';

  @override
  String get pref_diag_no_personal =>
      'No photos, notes, product names, step titles, rating values, PINs or keys are included.';

  @override
  String get pref_diag_copy => 'Copy preview';

  @override
  String get pref_diag_copied => 'Preview copied';

  @override
  String get pref_diag_export =>
      'File export isn’t connected. Copy the preview to save it yourself.';

  @override
  String get pref_diag_method => 'How timing is measured';

  @override
  String get pref_diag_method_body =>
      'We measure when Android tries to post the reminder. This doesn’t tell us if you saw or heard it.\n\nOn time means within 60 seconds. Late means over 60 seconds and up to 10 minutes. Missed means no successful post attempt within 10 minutes.\n\nDisabled, canceled, force-stopped, blocked and unknown outcomes are counted separately.';

  @override
  String get saf_title => 'Sorry your skin feels this way.';

  @override
  String get saf_question => 'First, any of these right now?';

  @override
  String get saf_severe => 'Symptoms that are severe or getting worse fast';

  @override
  String get saf_emergency => 'Get emergency help now.';

  @override
  String get saf_call_local => 'Call your local emergency number.';

  @override
  String get saf_urgent => 'Get urgent medical care today.';

  @override
  String get saf_stop_product =>
      'If it’s safe, stop using the product you think caused this. Don’t stop prescribed medicine without asking a doctor or pharmacist.';

  @override
  String get saf_pause_title => 'Give your skin a break';

  @override
  String get saf_pause_cta => 'Pause strong steps and switch';

  @override
  String get saf_pause_action => 'Pause strong steps';

  @override
  String get saf_pause_manual => 'My doctor or pharmacist advised this';

  @override
  String saf_days(int days) {
    return '$days days';
  }

  @override
  String get saf_open => 'Until I end it';

  @override
  String get saf_pause_untagged =>
      'We can only pause steps you’ve tagged as active. If you think a product is causing this, stop using it if it’s safe to, and ask a pharmacist or doctor.';

  @override
  String saf_pause_period(String date) {
    return 'Pause strong steps for 7 days until $date';
  }

  @override
  String saf_pause_affected(String routine, String step, String tag) {
    return '$routine · $step ($tag)';
  }

  @override
  String get saf_gentle => 'Switch to a gentle routine';

  @override
  String get saf_gentle_cleanser => 'Gentle cleanser';

  @override
  String get saf_gentle_moisturizer => 'Moisturizer';

  @override
  String get saf_gentle_sunscreen => 'Sunscreen';

  @override
  String get saf_ask => 'If it doesn’t settle, ask a pharmacist or doctor.';

  @override
  String get saf_end_title => 'Bring strong steps back now?';

  @override
  String get saf_end_body =>
      'Consider adding them back one at a time. If you’re unsure, ask a pharmacist or doctor.';

  @override
  String get saf_end_choice => 'Bring back';

  @override
  String get saf_end_cancel => 'Keep paused';

  @override
  String get saf_end_success => 'Strong steps are back.';

  @override
  String get saf_last_day => 'Your pause ends today.';

  @override
  String get saf_last_action => 'Bring steps back';

  @override
  String get saf_pause_error => 'Couldn’t update your pause. Try again.';

  @override
  String get saf_skip_day => 'Not now';

  @override
  String get saf_patch_title => 'Patch test first?';

  @override
  String get saf_patch_step1 =>
      '1. Put a small amount on a small area, like the inner forearm.';

  @override
  String get saf_patch_step2 =>
      '2. Leave it for 24 hours, or as the product instructions say.';

  @override
  String get saf_patch_step3 =>
      '3. If you see redness, itching, swelling or pain, rinse it off and don’t use the product.';

  @override
  String get saf_patch_caveat =>
      'A patch test can catch some reactions, but it can’t promise a product is safe for you.';

  @override
  String get saf_patch_tip => 'Introduce one new product at a time.';

  @override
  String get saf_patch_rx =>
      'Prescribed by a clinician? Follow their instructions.';

  @override
  String get saf_patch_remind => 'Remind me tomorrow to check';

  @override
  String get saf_patch_skip => 'Skip patch test';

  @override
  String get saf_patch_budget =>
      'Your daily nudge budget is zero. You can change it in reminder settings.';

  @override
  String get saf_patch_off =>
      'Reminders are off. You can change this in reminder settings.';

  @override
  String get saf_patch_preview =>
      'We couldn’t save that reminder. Your product change is still logged.';

  @override
  String get prod_log => 'Product log';

  @override
  String get prod_none => 'Nothing logged yet';

  @override
  String get prod_empty_body =>
      'Note when you start, stop or swap a product, and it will show up on your photo timeline.';

  @override
  String get prod_add => 'Log a product change';

  @override
  String get prod_started => 'Started';

  @override
  String get prod_stopped => 'Stopped';

  @override
  String get prod_replaced => 'Replaced';

  @override
  String get prod_name => 'Product';

  @override
  String get prod_replacement => 'New product';

  @override
  String get prod_old => 'Previous product';

  @override
  String get prod_date => 'Date';

  @override
  String get prod_required => 'Enter a product name.';

  @override
  String prod_tip(String name, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days ago',
      one: 'yesterday',
      zero: 'today',
    );
    return 'You started $name $_temp0. Changing one thing at a time makes results easier to read.';
  }

  @override
  String prod_tip_past(String name, String date) {
    return 'You started $name on $date. Changing one thing at a time makes results easier to read.';
  }

  @override
  String get prod_saved => 'Product change logged';

  @override
  String prod_event_start(String name) {
    return 'Started · $name';
  }

  @override
  String prod_event_stop(String name) {
    return 'Stopped · $name';
  }

  @override
  String prod_event_replace(String name, String replacement) {
    return 'Replaced $name with $replacement';
  }

  @override
  String get prod_validate_date => 'Choose today or an earlier date.';

  @override
  String get prod_optional_note => 'Note (optional)';

  @override
  String rep_range(String from, String through) {
    return '$from – $through';
  }

  @override
  String rep_previous(String period) {
    return 'Previous week, $period';
  }

  @override
  String rep_next(String period) {
    return 'Next week, $period';
  }

  @override
  String get rep_unavailable => 'That week is unavailable.';

  @override
  String get rep_today => 'Go to Today';

  @override
  String get rep_empty => 'Nothing logged this week';

  @override
  String get rep_empty_body =>
      'Ratings and routine steps will appear here as you log them.';

  @override
  String get rep_building => 'Your first report builds as you log.';

  @override
  String rep_first_end(String date) {
    return 'Your week ends on $date.';
  }

  @override
  String get rep_no_work => 'N/A · Strong steps were paused';

  @override
  String rep_consistency_label(String percent, int done, int eligible) {
    return '$percent, $done of $eligible steps done';
  }

  @override
  String get rep_trend => 'Skin trend';

  @override
  String rep_averages(String before, String after) {
    return 'Average rating went from $before to $after';
  }

  @override
  String rep_rating_count(int previous, int current) {
    String _temp0 = intl.Intl.pluralLogic(
      previous,
      locale: localeName,
      other: '$previous ratings last week',
      one: '1 rating last week',
    );
    return '$_temp0 · $current this week';
  }

  @override
  String get rep_trend_down =>
      'Ratings change for many reasons. If your skin feels irritated, see options.';

  @override
  String rep_trend_need(int previous, int current) {
    return 'A trend needs 5 ratings in each of two weeks. You have $previous and $current.';
  }

  @override
  String get rep_mixed =>
      'Your ratings and breakout counts tell different stories.';

  @override
  String get rep_all_excused => 'All planned steps were paused this week.';

  @override
  String get rep_some_excused =>
      'Your paused steps were left out of consistency.';

  @override
  String rep_logged(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: 'one day',
    );
    return 'You logged a rating on $_temp0 this week.';
  }

  @override
  String rep_so_far(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ratings',
      one: 'one rating',
    );
    return 'You’ve logged $_temp0 this week.';
  }

  @override
  String rep_finished(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n steps',
      one: 'one step',
    );
    return 'You finished $_temp0 this week.';
  }

  @override
  String get rep_progress_hint => 'Photos, daily activity and breakouts';

  @override
  String get rep_details_hint => 'Skipped steps, statistics and calculations';

  @override
  String get rep_skipped => 'Skipped steps';

  @override
  String get rep_no_skips => 'No skipped steps this week.';

  @override
  String get rep_excused => 'Excused steps';

  @override
  String get rep_not_counted => 'Left out of consistency';

  @override
  String rep_reason_count(String reason, int count) {
    return '$reason · $count';
  }

  @override
  String get rep_reason_pause => 'Strong steps paused';

  @override
  String get rep_reason_skip => 'Skipped';

  @override
  String get rep_reason_other => 'Something else';

  @override
  String get rep_reason_time => 'I don’t have time';

  @override
  String get rep_reason_out => 'I ran out of product';

  @override
  String get rep_stats => 'Also this week';

  @override
  String get rep_streak => 'Streak';

  @override
  String get rep_best => 'Best streak';

  @override
  String get rep_freezes => 'Freezes used';

  @override
  String get rep_sunscreen => 'Sunscreen days';

  @override
  String get rep_photo_days => 'Photo days';

  @override
  String get rep_withheld => 'Private';

  @override
  String get rep_rules => 'Calculated with rules v1';

  @override
  String get rep_calculation =>
      'Consistency is completed steps divided by eligible planned steps. We count missed and skipped steps. Excused steps and unscheduled routines stay out of the calculation.';

  @override
  String get rep_method_trend =>
      'We compare the average of your own ratings in two adjacent weeks with at least 5 ratings each. A change of 0.5 or more in either direction sets the trend. We round only for display.';

  @override
  String get rep_method_counts =>
      'We compare average breakout counts only when you’ve counted on at least 5 days in both weeks. Missing counts stay unknown. If your ratings and breakout counts point in opposite directions, we show mixed signals.';

  @override
  String get rep_revisions => 'Revisions';

  @override
  String rep_revision(String date) {
    return 'Updated after a check-in changed on $date. Previous calculation used rules v1.';
  }

  @override
  String rep_history_updated(int changes, String summary) {
    String _temp0 = intl.Intl.pluralLogic(
      changes,
      locale: localeName,
      other: '$changes edits',
      one: '1 edit',
    );
    return '$summary · $_temp0';
  }

  @override
  String rep_history_entry(String percent, String trend) {
    return '$percent · $trend · Rules v1';
  }

  @override
  String get rep_history_na => 'N/A';

  @override
  String get rep_day_hint =>
      'Choose a day to edit its check-in. An open circle means no rating.';

  @override
  String get rep_date => 'Date';

  @override
  String get rep_rated => 'Rating recorded';

  @override
  String get rep_future => 'Future date';

  @override
  String get rep_unscheduled => 'Unscheduled';

  @override
  String rep_day_semantics(String date, String status, String rating) {
    return '$date, $status, $rating';
  }

  @override
  String rep_ratings_summary(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ratings this week.',
      one: 'One rating this week.',
      zero: 'No ratings this week.',
    );
    return '$_temp0 A gap means no rating.';
  }

  @override
  String get rep_rating_units => 'Rating from 1 to 5';

  @override
  String rep_count_coverage(int n) {
    return 'Counted on $n of 7 days';
  }

  @override
  String get rep_count_summary =>
      'A hatched bar means unknown. A baseline mark means zero.';

  @override
  String rep_count_comparison(String before, String after) {
    return 'Average count per recorded day, $before last week and $after this week.';
  }

  @override
  String rep_count_baseline(String delta) {
    return 'Last week’s average was zero. This week’s average changed by $delta per counted day.';
  }

  @override
  String get rep_activity_title => 'Steps completed';

  @override
  String get rep_activity_summary =>
      'Morning and night steps by day. Days without a plan are marked separately.';

  @override
  String rep_activity_legend(String morning, String night) {
    return '$morning · $night';
  }

  @override
  String get rep_activity_unplanned => 'No plan';

  @override
  String get rep_activity_none => 'No steps scheduled';

  @override
  String rep_activity_days(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get rep_no_history => 'No earlier reports yet.';

  @override
  String get pref_light => 'Light';

  @override
  String get pref_dark => 'Dark';

  @override
  String get rep_completion => 'Routine completion';

  @override
  String get rep_activity => 'Routine activity';

  @override
  String get rep_checkins => 'Skin check-ins';

  @override
  String get rep_show_data => 'View data';

  @override
  String get rep_evening => 'Evening';

  @override
  String get rep_both => 'Both';

  @override
  String get rep_all_steps => 'Completed steps';

  @override
  String get rep_details => 'Report details and method';

  @override
  String get rep_none => 'No ratings recorded this week.';

  @override
  String get rep_no_counts => 'No counts recorded this week.';

  @override
  String get rep_legend =>
      'Hatching means no plan. A baseline mark means zero.';

  @override
  String get rep_day_details => 'Day details';

  @override
  String get rep_no_series => 'No morning or evening steps this week.';

  @override
  String rep_eligible(int done, int eligible) {
    return '$done of $eligible eligible steps';
  }

  @override
  String get upd_title => 'App updates';

  @override
  String get upd_auto => 'Check automatically';

  @override
  String get upd_privacy =>
      'GlowLog checks GitHub for new versions when you use Today. GitHub receives a network request, including your IP address. Your journal, photos and codes stay on this device. You can turn checks off in More → About.';

  @override
  String get upd_note =>
      'Checks use GitHub. Downloads start only when you choose Update. Your journal and photos stay on this phone.';

  @override
  String get upd_check => 'Check for updates';

  @override
  String get upd_checking => 'Checking for updates…';

  @override
  String get upd_current => 'You’re up to date.';

  @override
  String get upd_network =>
      'Couldn’t reach GitHub. Check your connection and try again later. You can keep using GlowLog offline.';

  @override
  String get upd_invalid =>
      'GlowLog couldn’t verify this update. Your current app and data are unchanged.';

  @override
  String get upd_available => 'Update available';

  @override
  String get upd_preview => 'Test update available';

  @override
  String upd_version(String version, String size) {
    return 'GlowLog $version · $size MB';
  }

  @override
  String upd_label(String name, int code) {
    return 'Version $name · Build $code';
  }

  @override
  String get upd_impact =>
      'Download from GitHub and confirm the update in Android. Your saved journal, routines and Vault stay in place.';

  @override
  String get upd_later => 'Later';

  @override
  String get upd_action => 'Update';

  @override
  String get upd_settings => 'Open settings';

  @override
  String get upd_allow =>
      'Android needs permission to install this update. If you trust this build, allow installs from GlowLog in Settings, return here and tap Update. Android will ask you to confirm.';

  @override
  String get upd_working => 'Downloading and checking the update…';

  @override
  String get upd_cancelled =>
      'Update cancelled. You can try again when you’re ready.';

  @override
  String get upd_failed =>
      'Android couldn’t finish the update. Keep your current app installed and try again later.';

  @override
  String get upd_busy => 'Another update is already in progress.';

  @override
  String get upd_full =>
      'There isn’t enough free space to update. Free up space and try again.';

  @override
  String get upd_unsaved =>
      'Wait until your changes are saved before updating.';

  @override
  String get upd_done => 'Update installed.';

  @override
  String get upd_cancel => 'Cancel update';

  @override
  String get upd_close => 'Close';
}
