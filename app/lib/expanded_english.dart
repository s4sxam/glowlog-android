import 'l10n/app_localizations_en.dart';

class ExpandedEnglish extends AppLocalizationsEn {
  static String expand(String value) =>
      '[' + value + '·' * (value.runes.length * .4).ceil() + ']';
  @override
  String get common_cancel => expand(super.common_cancel);
  @override
  String get common_save => expand(super.common_save);
  @override
  String get common_edit => expand(super.common_edit);
  @override
  String get common_done => expand(super.common_done);
  @override
  String get common_close => expand(super.common_close);
  @override
  String get common_delete => expand(super.common_delete);
  @override
  String get common_back => expand(super.common_back);
  @override
  String get common_retry => expand(super.common_retry);
  @override
  String get common_continue => expand(super.common_continue);
  @override
  String get common_next => expand(super.common_next);
  @override
  String get common_undo => expand(super.common_undo);
  @override
  String get common_skip => expand(super.common_skip);
  @override
  String get common_settings => expand(super.common_settings);
  @override
  String get common_more => expand(super.common_more);
  @override
  String get common_demo => expand(super.common_demo);
  @override
  String get common_save_error => expand(super.common_save_error);
  @override
  String get common_unavailable => expand(super.common_unavailable);
  @override
  String get common_not_now => expand(super.common_not_now);
  @override
  String get common_saving => expand(super.common_saving);
  @override
  String get common_none => expand(super.common_none);
  @override
  String get common_on => expand(super.common_on);
  @override
  String get common_off => expand(super.common_off);
  @override
  String get common_note => expand(super.common_note);
  @override
  String get brand_dev => expand(super.brand_dev);
  @override
  String get brand_preview_notice => expand(super.brand_preview_notice);
  @override
  String get today_greet_morning => expand(super.today_greet_morning);
  @override
  String get today_greet_afternoon => expand(super.today_greet_afternoon);
  @override
  String get today_greet_evening => expand(super.today_greet_evening);
  @override
  String get today_start => expand(super.today_start);
  @override
  String get today_continue => expand(super.today_continue);
  @override
  String get today_start_early => expand(super.today_start_early);
  @override
  String get today_first_title => expand(super.today_first_title);
  @override
  String get today_all_done => expand(super.today_all_done);
  @override
  String get today_none_title => expand(super.today_none_title);
  @override
  String get today_none_cta => expand(super.today_none_cta);
  @override
  String get today_not_done => expand(super.today_not_done);
  @override
  String get today_do_now => expand(super.today_do_now);
  @override
  String get today_skip_today => expand(super.today_skip_today);
  @override
  String get today_welcome_back => expand(super.today_welcome_back);
  @override
  String get today_welcome_body => expand(super.today_welcome_body);
  @override
  String get today_rating_prompt => expand(super.today_rating_prompt);
  @override
  String get today_irritated => expand(super.today_irritated);
  @override
  String get today_irritated_short => expand(super.today_irritated_short);
  @override
  String get today_take => expand(super.today_take);
  @override
  String get today_first_photo => expand(super.today_first_photo);
  @override
  String get today_streak_title => expand(super.today_streak_title);
  @override
  String get today_freeze_ready => expand(super.today_freeze_ready);
  @override
  String get today_freeze_used => expand(super.today_freeze_used);
  @override
  String get today_freeze_use => expand(super.today_freeze_use);
  @override
  String get today_freeze_decline => expand(super.today_freeze_decline);
  @override
  String get today_freeze_description => expand(super.today_freeze_description);
  @override
  String get today_reminders_off => expand(super.today_reminders_off);
  @override
  String get today_reminders_late => expand(super.today_reminders_late);
  @override
  String get today_reminder_status => expand(super.today_reminder_status);
  @override
  String get today_test_failed => expand(super.today_test_failed);
  @override
  String get today_in_progress => expand(super.today_in_progress);
  @override
  String get today_skipped => expand(super.today_skipped);
  @override
  String get today_missed => expand(super.today_missed);
  @override
  String get today_partial => expand(super.today_partial);
  @override
  String get today_review => expand(super.today_review);
  @override
  String get today_now => expand(super.today_now);
  @override
  String get today_stale => expand(super.today_stale);
  @override
  String get today_paused => expand(super.today_paused);
  @override
  String get today_pause_detail => expand(super.today_pause_detail);
  @override
  String get today_pause_ask => expand(super.today_pause_ask);
  @override
  String get today_pause_offer => expand(super.today_pause_offer);
  @override
  String get today_pause_end => expand(super.today_pause_end);
  @override
  String get today_gentle => expand(super.today_gentle);
  @override
  String get today_none_steps => expand(super.today_none_steps);
  @override
  String get today_choose => expand(super.today_choose);
  @override
  String get today_missing => expand(super.today_missing);
  @override
  String get today_resume => expand(super.today_resume);
  @override
  String get today_schedule => expand(super.today_schedule);
  @override
  String get today_active => expand(super.today_active);
  @override
  String get today_view_routines => expand(super.today_view_routines);
  @override
  String get today_history => expand(super.today_history);
  @override
  String get rate_breakouts_cta => expand(super.rate_breakouts_cta);
  @override
  String get rate_notes_helper => expand(super.rate_notes_helper);
  @override
  String get rate_irritated_now => expand(super.rate_irritated_now);
  @override
  String get rate_details => expand(super.rate_details);
  @override
  String get rate_count => expand(super.rate_count);
  @override
  String get rate_delete => expand(super.rate_delete);
  @override
  String get rate_delete_impact => expand(super.rate_delete_impact);
  @override
  String get rate_deleted => expand(super.rate_deleted);
  @override
  String get rate_discard => expand(super.rate_discard);
  @override
  String get rate_discard_body => expand(super.rate_discard_body);
  @override
  String get rate_discard_action => expand(super.rate_discard_action);
  @override
  String get rate_success => expand(super.rate_success);
  @override
  String get rate_unknown => expand(super.rate_unknown);
  @override
  String get rate_edit_past => expand(super.rate_edit_past);
  @override
  String get rate_cancel_error => expand(super.rate_cancel_error);
  @override
  String get rate_undo_error => expand(super.rate_undo_error);
  @override
  String get onb_welcome_title => expand(super.onb_welcome_title);
  @override
  String get onb_welcome_body => expand(super.onb_welcome_body);
  @override
  String get onb_privacy_link => expand(super.onb_privacy_link);
  @override
  String get onb_age_label => expand(super.onb_age_label);
  @override
  String get onb_age_helper => expand(super.onb_age_helper);
  @override
  String get onb_age_hint => expand(super.onb_age_hint);
  @override
  String get onb_age_err_format => expand(super.onb_age_err_format);
  @override
  String get onb_age_err_invalid => expand(super.onb_age_err_invalid);
  @override
  String get onb_age_confirm_title => expand(super.onb_age_confirm_title);
  @override
  String get onb_age_confirm_body => expand(super.onb_age_confirm_body);
  @override
  String get onb_age_confirm_yes => expand(super.onb_age_confirm_yes);
  @override
  String get onb_age_confirm_no => expand(super.onb_age_confirm_no);
  @override
  String get onb_under18_title => expand(super.onb_under18_title);
  @override
  String get onb_under18_body => expand(super.onb_under18_body);
  @override
  String get onb_under18_close => expand(super.onb_under18_close);
  @override
  String get onb_wrong_year => expand(super.onb_wrong_year);
  @override
  String get onb_skin_title => expand(super.onb_skin_title);
  @override
  String get onb_skin_body => expand(super.onb_skin_body);
  @override
  String get onb_type => expand(super.onb_type);
  @override
  String get onb_concerns => expand(super.onb_concerns);
  @override
  String get onb_skin_concern_hint => expand(super.onb_skin_concern_hint);
  @override
  String get onb_skip => expand(super.onb_skip);
  @override
  String get onb_times_title => expand(super.onb_times_title);
  @override
  String get onb_times_body => expand(super.onb_times_body);
  @override
  String get onb_times_days => expand(super.onb_times_days);
  @override
  String get onb_rem_title => expand(super.onb_rem_title);
  @override
  String get onb_rem_allow => expand(super.onb_rem_allow);
  @override
  String get onb_rem_denied => expand(super.onb_rem_denied);
  @override
  String get onb_rem_exact_body => expand(super.onb_rem_exact_body);
  @override
  String get onb_no_rem => expand(super.onb_no_rem);
  @override
  String get onb_rem_morning => expand(super.onb_rem_morning);
  @override
  String get onb_rem_night => expand(super.onb_rem_night);
  @override
  String get onb_ready_title => expand(super.onb_ready_title);
  @override
  String get onb_ready_vault_note => expand(super.onb_ready_vault_note);
  @override
  String get onb_ready_go => expand(super.onb_ready_go);
  @override
  String get onb_edit => expand(super.onb_edit);
  @override
  String get onb_ask => expand(super.onb_ask);
  @override
  String get onb_pending => expand(super.onb_pending);
  @override
  String get onb_choose => expand(super.onb_choose);
  @override
  String get onb_preview => expand(super.onb_preview);
  @override
  String get onb_starter => expand(super.onb_starter);
  @override
  String get hb_add => expand(super.hb_add);
  @override
  String get hb_cap => expand(super.hb_cap);
  @override
  String get hb_empty => expand(super.hb_empty);
  @override
  String get hb_use_template => expand(super.hb_use_template);
  @override
  String get hb_templates => expand(super.hb_templates);
  @override
  String get hb_products => expand(super.hb_products);
  @override
  String get hb_duplicate => expand(super.hb_duplicate);
  @override
  String get hb_custom => expand(super.hb_custom);
  @override
  String get hb_archive => expand(super.hb_archive);
  @override
  String get hb_archive_body => expand(super.hb_archive_body);
  @override
  String get hb_archived => expand(super.hb_archived);
  @override
  String get hb_cannot_restore => expand(super.hb_cannot_restore);
  @override
  String get hb_name => expand(super.hb_name);
  @override
  String get hb_time => expand(super.hb_time);
  @override
  String get hb_days => expand(super.hb_days);
  @override
  String get hb_daily => expand(super.hb_daily);
  @override
  String get hb_snooze => expand(super.hb_snooze);
  @override
  String get hb_steps => expand(super.hb_steps);
  @override
  String get hb_add_step => expand(super.hb_add_step);
  @override
  String get hb_edit_step => expand(super.hb_edit_step);
  @override
  String get hb_rem_options => expand(super.hb_rem_options);
  @override
  String get hb_rem_need_step => expand(super.hb_rem_need_step);
  @override
  String get hb_save_title => expand(super.hb_save_title);
  @override
  String get hb_save_body => expand(super.hb_save_body);
  @override
  String get hb_in_progress => expand(super.hb_in_progress);
  @override
  String get hb_invalid_name => expand(super.hb_invalid_name);
  @override
  String get hb_invalid_day => expand(super.hb_invalid_day);
  @override
  String get hb_invalid_title => expand(super.hb_invalid_title);
  @override
  String get hb_step_cap => expand(super.hb_step_cap);
  @override
  String get hb_saved => expand(super.hb_saved);
  @override
  String get hb_stale => expand(super.hb_stale);
  @override
  String get hb_rem_pend => expand(super.hb_rem_pend);
  @override
  String get hb_time_saved => expand(super.hb_time_saved);
  @override
  String get hb_product => expand(super.hb_product);
  @override
  String get hb_timer => expand(super.hb_timer);
  @override
  String get hb_custom_timer => expand(super.hb_custom_timer);
  @override
  String get hb_min_unit => expand(super.hb_min_unit);
  @override
  String get hb_sec_unit => expand(super.hb_sec_unit);
  @override
  String get hb_duration_note => expand(super.hb_duration_note);
  @override
  String get hb_type => expand(super.hb_type);
  @override
  String get hb_active => expand(super.hb_active);
  @override
  String get hb_type_help => expand(super.hb_type_help);
  @override
  String get hb_active_help => expand(super.hb_active_help);
  @override
  String get hb_more => expand(super.hb_more);
  @override
  String get hb_notes => expand(super.hb_notes);
  @override
  String get hb_icon => expand(super.hb_icon);
  @override
  String get hb_remove_step => expand(super.hb_remove_step);
  @override
  String get hb_use_days => expand(super.hb_use_days);
  @override
  String get hb_pick => expand(super.hb_pick);
  @override
  String get hb_replace => expand(super.hb_replace);
  @override
  String get hb_add_as => expand(super.hb_add_as);
  @override
  String get hb_apply => expand(super.hb_apply);
  @override
  String get hb_replace_hint => expand(super.hb_replace_hint);
  @override
  String get hb_manage => expand(super.hb_manage);
  @override
  String get hb_choose_steps => expand(super.hb_choose_steps);
  @override
  String get hb_no_steps => expand(super.hb_no_steps);
  @override
  String get hb_unnamed => expand(super.hb_unnamed);
  @override
  String get hb_override => expand(super.hb_override);
  @override
  String get hb_every => expand(super.hb_every);
  @override
  String get hb_status => expand(super.hb_status);
  @override
  String get hb_remind_me => expand(super.hb_remind_me);
  @override
  String get hb_changed => expand(super.hb_changed);
  @override
  String get hb_remove_title => expand(super.hb_remove_title);
  @override
  String get rm_time => expand(super.rm_time);
  @override
  String get rm_approx => expand(super.rm_approx);
  @override
  String get rm_timing => expand(super.rm_timing);
  @override
  String get rm_alarm => expand(super.rm_alarm);
  @override
  String get rm_request => expand(super.rm_request);
  @override
  String get rm_choose => expand(super.rm_choose);
  @override
  String get rm_simulation => expand(super.rm_simulation);
  @override
  String get rm_allow => expand(super.rm_allow);
  @override
  String get rm_deny => expand(super.rm_deny);
  @override
  String get rm_exact => expand(super.rm_exact);
  @override
  String get rm_inexact => expand(super.rm_inexact);
  @override
  String get rm_allowed => expand(super.rm_allowed);
  @override
  String get rm_blocked => expand(super.rm_blocked);
  @override
  String get rm_post => expand(super.rm_post);
  @override
  String get rm_combined => expand(super.rm_combined);
  @override
  String get rm_follow => expand(super.rm_follow);
  @override
  String get rm_follow_hint => expand(super.rm_follow_hint);
  @override
  String get rm_budget => expand(super.rm_budget);
  @override
  String get rm_quiet => expand(super.rm_quiet);
  @override
  String get rm_quiet_hint => expand(super.rm_quiet_hint);
  @override
  String get rm_week => expand(super.rm_week);
  @override
  String get rm_week_hint => expand(super.rm_week_hint);
  @override
  String get rm_photo => expand(super.rm_photo);
  @override
  String get rm_photo_day => expand(super.rm_photo_day);
  @override
  String get rm_start => expand(super.rm_start);
  @override
  String get rm_end => expand(super.rm_end);
  @override
  String get rm_nudge => expand(super.rm_nudge);
  @override
  String get rm_channel => expand(super.rm_channel);
  @override
  String get rm_saver => expand(super.rm_saver);
  @override
  String get rm_dnd => expand(super.rm_dnd);
  @override
  String get rm_silence => expand(super.rm_silence);
  @override
  String get rm_last => expand(super.rm_last);
  @override
  String get rm_notice => expand(super.rm_notice);
  @override
  String get rm_send => expand(super.rm_send);
  @override
  String get rm_test_attempt => expand(super.rm_test_attempt);
  @override
  String get rm_test_fail => expand(super.rm_test_fail);
  @override
  String get rm_test_note => expand(super.rm_test_note);
  @override
  String get rm_help => expand(super.rm_help);
  @override
  String get rm_notifications => expand(super.rm_notifications);
  @override
  String get rm_problems => expand(super.rm_problems);
  @override
  String get rm_mi => expand(super.rm_mi);
  @override
  String get rm_oppo => expand(super.rm_oppo);
  @override
  String get rm_vivo => expand(super.rm_vivo);
  @override
  String get rm_samsung => expand(super.rm_samsung);
  @override
  String get rm_huawei => expand(super.rm_huawei);
  @override
  String get rm_other => expand(super.rm_other);
  @override
  String get rm_unavailable => expand(super.rm_unavailable);
  @override
  String get rm_changing => expand(super.rm_changing);
  @override
  String get rm_budget_zero => expand(super.rm_budget_zero);
  @override
  String get rm_disabled => expand(super.rm_disabled);
  @override
  String get rm_invalid_quiet => expand(super.rm_invalid_quiet);
  @override
  String get rm_test_retry => expand(super.rm_test_retry);
  @override
  String get rm_channel_help => expand(super.rm_channel_help);
  @override
  String get rm_late => expand(super.rm_late);
  @override
  String get rm_open_system => expand(super.rm_open_system);
  @override
  String get rm_open_error => expand(super.rm_open_error);
  @override
  String get rm_ch1 => expand(super.rm_ch1);
  @override
  String get rm_ch2 => expand(super.rm_ch2);
  @override
  String get rm_ch3 => expand(super.rm_ch3);
  @override
  String get rm_ch4 => expand(super.rm_ch4);
  @override
  String get rm_budget_detail => expand(super.rm_budget_detail);
  @override
  String get vlt_intro_title => expand(super.vlt_intro_title);
  @override
  String get vlt_intro_align => expand(super.vlt_intro_align);
  @override
  String get vlt_intro_alt => expand(super.vlt_intro_alt);
  @override
  String get vlt_intro_2 => expand(super.vlt_intro_2);
  @override
  String get vlt_preview => expand(super.vlt_preview);
  @override
  String get vlt_prep => expand(super.vlt_prep);
  @override
  String get vlt_setup_trade => expand(super.vlt_setup_trade);
  @override
  String get vlt_setup_start => expand(super.vlt_setup_start);
  @override
  String get vlt_setup_lock => expand(super.vlt_setup_lock);
  @override
  String get vlt_setup_write => expand(super.vlt_setup_write);
  @override
  String get vlt_setup_confirm => expand(super.vlt_setup_confirm);
  @override
  String get vlt_setup_import => expand(super.vlt_setup_import);
  @override
  String get vlt_limits => expand(super.vlt_limits);
  @override
  String get vlt_setup_exit => expand(super.vlt_setup_exit);
  @override
  String get vlt_stop_body => expand(super.vlt_stop_body);
  @override
  String get vlt_stop_action => expand(super.vlt_stop_action);
  @override
  String get vlt_keep => expand(super.vlt_keep);
  @override
  String get vlt_no_access => expand(super.vlt_no_access);
  @override
  String get vlt_locked => expand(super.vlt_locked);
  @override
  String get vlt_pin => expand(super.vlt_pin);
  @override
  String get vlt_pass => expand(super.vlt_pass);
  @override
  String get vlt_repeat => expand(super.vlt_repeat);
  @override
  String get vlt_enter_new => expand(super.vlt_enter_new);
  @override
  String get vlt_digits => expand(super.vlt_digits);
  @override
  String get vlt_pin_weak => expand(super.vlt_pin_weak);
  @override
  String get vlt_mismatch => expand(super.vlt_mismatch);
  @override
  String get vlt_use_pass => expand(super.vlt_use_pass);
  @override
  String get vlt_use_pin => expand(super.vlt_use_pin);
  @override
  String get vlt_pass_low => expand(super.vlt_pass_low);
  @override
  String get vlt_pass_ok => expand(super.vlt_pass_ok);
  @override
  String get vlt_attempts => expand(super.vlt_attempts);
  @override
  String get vlt_try_rec => expand(super.vlt_try_rec);
  @override
  String get vlt_to_today => expand(super.vlt_to_today);
  @override
  String get vlt_rec_title => expand(super.vlt_rec_title);
  @override
  String get vlt_rec_paper => expand(super.vlt_rec_paper);
  @override
  String get vlt_paper_done => expand(super.vlt_paper_done);
  @override
  String get vlt_rec_wrong => expand(super.vlt_rec_wrong);
  @override
  String get vlt_rec_enter => expand(super.vlt_rec_enter);
  @override
  String get vlt_rec_error => expand(super.vlt_rec_error);
  @override
  String get vlt_rec_replace => expand(super.vlt_rec_replace);
  @override
  String get vlt_storage_err => expand(super.vlt_storage_err);
  @override
  String get vlt_unavailable => expand(super.vlt_unavailable);
  @override
  String get vlt_demo_lock => expand(super.vlt_demo_lock);
  @override
  String get vlt_change => expand(super.vlt_change);
  @override
  String get vlt_new_code => expand(super.vlt_new_code);
  @override
  String get vlt_success => expand(super.vlt_success);
  @override
  String get vlt_code_success => expand(super.vlt_code_success);
  @override
  String get vlt_settings => expand(super.vlt_settings);
  @override
  String get vlt_recovery => expand(super.vlt_recovery);
  @override
  String get vlt_protect => expand(super.vlt_protect);
  @override
  String get vlt_on => expand(super.vlt_on);
  @override
  String get vlt_idle => expand(super.vlt_idle);
  @override
  String get vlt_idle_desc => expand(super.vlt_idle_desc);
  @override
  String get vlt_lock_now => expand(super.vlt_lock_now);
  @override
  String get vlt_idle_short => expand(super.vlt_idle_short);
  @override
  String get vlt_idle_long => expand(super.vlt_idle_long);
  @override
  String get vlt_code => expand(super.vlt_code);
  @override
  String get vlt_not_set => expand(super.vlt_not_set);
  @override
  String get vlt_backup => expand(super.vlt_backup);
  @override
  String get vlt_backup_body => expand(super.vlt_backup_body);
  @override
  String get vlt_old_code => expand(super.vlt_old_code);
  @override
  String get vlt_verify => expand(super.vlt_verify);
  @override
  String get vlt_wipe_unavailable => expand(super.vlt_wipe_unavailable);
  @override
  String get vlt_wipe_all => expand(super.vlt_wipe_all);
  @override
  String get vlt_wipe_word => expand(super.vlt_wipe_word);
  @override
  String get vlt_wipe_failed => expand(super.vlt_wipe_failed);
  @override
  String get vlt_empty => expand(super.vlt_empty);
  @override
  String get vlt_empty_angle => expand(super.vlt_empty_angle);
  @override
  String get vlt_all => expand(super.vlt_all);
  @override
  String get vlt_photo_week => expand(super.vlt_photo_week);
  @override
  String get vlt_photo_month => expand(super.vlt_photo_month);
  @override
  String get vlt_week_now => expand(super.vlt_week_now);
  @override
  String get vlt_week_last => expand(super.vlt_week_last);
  @override
  String get vlt_select => expand(super.vlt_select);
  @override
  String get vlt_import => expand(super.vlt_import);
  @override
  String get vlt_check => expand(super.vlt_check);
  @override
  String get vlt_continue => expand(super.vlt_continue);
  @override
  String get vlt_unreadable => expand(super.vlt_unreadable);
  @override
  String get vlt_import_intro => expand(super.vlt_import_intro);
  @override
  String get vlt_import_result => expand(super.vlt_import_result);
  @override
  String get vlt_import_warning => expand(super.vlt_import_warning);
  @override
  String get vlt_import_problem => expand(super.vlt_import_problem);
  @override
  String get vlt_import_choose => expand(super.vlt_import_choose);
  @override
  String get vlt_import_busy => expand(super.vlt_import_busy);
  @override
  String get vlt_import_count => expand(super.vlt_import_count);
  @override
  String get vlt_import_future => expand(super.vlt_import_future);
  @override
  String get vlt_export => expand(super.vlt_export);
  @override
  String get vlt_export_fixture => expand(super.vlt_export_fixture);
  @override
  String get vlt_export_body => expand(super.vlt_export_body);
  @override
  String get vlt_export_test => expand(super.vlt_export_test);
  @override
  String get vlt_export_preview => expand(super.vlt_export_preview);
  @override
  String get vlt_delete_photo => expand(super.vlt_delete_photo);
  @override
  String get vlt_delete_body => expand(super.vlt_delete_body);
  @override
  String get vlt_discard => expand(super.vlt_discard);
  @override
  String get vlt_discard_text => expand(super.vlt_discard_text);
  @override
  String get vlt_detail_prev => expand(super.vlt_detail_prev);
  @override
  String get vlt_detail_next => expand(super.vlt_detail_next);
  @override
  String get vlt_select_diff => expand(super.vlt_select_diff);
  @override
  String get vlt_pair_gone => expand(super.vlt_pair_gone);
  @override
  String get vlt_no_week => expand(super.vlt_no_week);
  @override
  String get pref_skin => expand(super.pref_skin);
  @override
  String get pref_vault => expand(super.pref_vault);
  @override
  String get pref_recovery => expand(super.pref_recovery);
  @override
  String get pref_privacy => expand(super.pref_privacy);
  @override
  String get pref_vault_empty => expand(super.pref_vault_empty);
  @override
  String get pref_reminders => expand(super.pref_reminders);
  @override
  String get pref_reminder_settings => expand(super.pref_reminder_settings);
  @override
  String get pref_needs_help => expand(super.pref_needs_help);
  @override
  String get pref_display => expand(super.pref_display);
  @override
  String get pref_appearance => expand(super.pref_appearance);
  @override
  String get pref_language => expand(super.pref_language);
  @override
  String get pref_english => expand(super.pref_english);
  @override
  String get pref_language_os => expand(super.pref_language_os);
  @override
  String get pref_language_beta => expand(super.pref_language_beta);
  @override
  String get pref_language_unavailable => expand(super.pref_language_unavailable);
  @override
  String get pref_data_group => expand(super.pref_data_group);
  @override
  String get pref_data => expand(super.pref_data);
  @override
  String get pref_diagnostics => expand(super.pref_diagnostics);
  @override
  String get pref_about => expand(super.pref_about);
  @override
  String get pref_gallery => expand(super.pref_gallery);
  @override
  String get pref_skin_notice => expand(super.pref_skin_notice);
  @override
  String get pref_pregnant => expand(super.pref_pregnant);
  @override
  String get pref_pregnant_detail => expand(super.pref_pregnant_detail);
  @override
  String get pref_skin_help => expand(super.pref_skin_help);
  @override
  String get pref_skin_body => expand(super.pref_skin_body);
  @override
  String get pref_theme => expand(super.pref_theme);
  @override
  String get pref_system => expand(super.pref_system);
  @override
  String get pref_light => expand(super.pref_light);
  @override
  String get pref_dark => expand(super.pref_dark);
  @override
  String get launch_opening => expand(super.launch_opening);
  @override
  String get pref_motion => expand(super.pref_motion);
  @override
  String get pref_motion_follow => expand(super.pref_motion_follow);
  @override
  String get pref_motion_reduce => expand(super.pref_motion_reduce);
  @override
  String get pref_motion_full => expand(super.pref_motion_full);
  @override
  String get pref_motion_os => expand(super.pref_motion_os);
  @override
  String get pref_haptics => expand(super.pref_haptics);
  @override
  String get pref_size => expand(super.pref_size);
  @override
  String get pref_size_body => expand(super.pref_size_body);
  @override
  String get pref_size_unavailable => expand(super.pref_size_unavailable);
  @override
  String get pref_timers => expand(super.pref_timers);
  @override
  String get pref_setting_error => expand(super.pref_setting_error);
  @override
  String get pref_intro_privacy => expand(super.pref_intro_privacy);
  @override
  String get pref_protect => expand(super.pref_protect);
  @override
  String get pref_protect_body => expand(super.pref_protect_body);
  @override
  String get pref_limits => expand(super.pref_limits);
  @override
  String get pref_limits_body => expand(super.pref_limits_body);
  @override
  String get pref_tradeoffs => expand(super.pref_tradeoffs);
  @override
  String get pref_tradeoffs_body => expand(super.pref_tradeoffs_body);
  @override
  String get pref_preview_privacy => expand(super.pref_preview_privacy);
  @override
  String get pref_wipe_photos => expand(super.pref_wipe_photos);
  @override
  String get pref_wipe_all => expand(super.pref_wipe_all);
  @override
  String get pref_wipe_need => expand(super.pref_wipe_need);
  @override
  String get pref_wipe_result => expand(super.pref_wipe_result);
  @override
  String get pref_version => expand(super.pref_version);
  @override
  String get pref_licenses => expand(super.pref_licenses);
  @override
  String get pref_clinical => expand(super.pref_clinical);
  @override
  String get pref_clinical_pending => expand(super.pref_clinical_pending);
  @override
  String get pref_local => expand(super.pref_local);
  @override
  String get pref_local_body => expand(super.pref_local_body);
  @override
  String get pref_feedback => expand(super.pref_feedback);
  @override
  String get pref_feedback_missing => expand(super.pref_feedback_missing);
  @override
  String get pref_diag_intro => expand(super.pref_diag_intro);
  @override
  String get pref_diag_basics => expand(super.pref_diag_basics);
  @override
  String get pref_diag_permissions => expand(super.pref_diag_permissions);
  @override
  String get pref_diag_alarms => expand(super.pref_diag_alarms);
  @override
  String get pref_diag_totals => expand(super.pref_diag_totals);
  @override
  String get pref_diag_errors => expand(super.pref_diag_errors);
  @override
  String get pref_diag_preview => expand(super.pref_diag_preview);
  @override
  String get pref_diag_device => expand(super.pref_diag_device);
  @override
  String get pref_diag_disabled => expand(super.pref_diag_disabled);
  @override
  String get pref_diag_denied => expand(super.pref_diag_denied);
  @override
  String get pref_diag_approximate => expand(super.pref_diag_approximate);
  @override
  String get pref_diag_exact => expand(super.pref_diag_exact);
  @override
  String get pref_diag_alarm_line => expand(super.pref_diag_alarm_line);
  @override
  String get pref_diag_none => expand(super.pref_diag_none);
  @override
  String get pref_diag_no_selection => expand(super.pref_diag_no_selection);
  @override
  String get pref_diag_no_personal => expand(super.pref_diag_no_personal);
  @override
  String get pref_diag_copy => expand(super.pref_diag_copy);
  @override
  String get pref_diag_copied => expand(super.pref_diag_copied);
  @override
  String get pref_diag_export => expand(super.pref_diag_export);
  @override
  String get pref_diag_method => expand(super.pref_diag_method);
  @override
  String get pref_diag_method_body => expand(super.pref_diag_method_body);
  @override
  String get saf_title => expand(super.saf_title);
  @override
  String get saf_question => expand(super.saf_question);
  @override
  String get saf_severe => expand(super.saf_severe);
  @override
  String get saf_emergency => expand(super.saf_emergency);
  @override
  String get saf_call_local => expand(super.saf_call_local);
  @override
  String get saf_urgent => expand(super.saf_urgent);
  @override
  String get saf_stop_product => expand(super.saf_stop_product);
  @override
  String get saf_pause_title => expand(super.saf_pause_title);
  @override
  String get saf_pause_cta => expand(super.saf_pause_cta);
  @override
  String get saf_pause_action => expand(super.saf_pause_action);
  @override
  String get saf_pause_manual => expand(super.saf_pause_manual);
  @override
  String get saf_open => expand(super.saf_open);
  @override
  String get saf_pause_untagged => expand(super.saf_pause_untagged);
  @override
  String get saf_gentle => expand(super.saf_gentle);
  @override
  String get saf_gentle_cleanser => expand(super.saf_gentle_cleanser);
  @override
  String get saf_gentle_moisturizer => expand(super.saf_gentle_moisturizer);
  @override
  String get saf_gentle_sunscreen => expand(super.saf_gentle_sunscreen);
  @override
  String get saf_ask => expand(super.saf_ask);
  @override
  String get saf_end_title => expand(super.saf_end_title);
  @override
  String get saf_end_body => expand(super.saf_end_body);
  @override
  String get saf_end_choice => expand(super.saf_end_choice);
  @override
  String get saf_end_cancel => expand(super.saf_end_cancel);
  @override
  String get saf_end_success => expand(super.saf_end_success);
  @override
  String get saf_last_day => expand(super.saf_last_day);
  @override
  String get saf_last_action => expand(super.saf_last_action);
  @override
  String get saf_pause_error => expand(super.saf_pause_error);
  @override
  String get saf_skip_day => expand(super.saf_skip_day);
  @override
  String get saf_patch_title => expand(super.saf_patch_title);
  @override
  String get saf_patch_step1 => expand(super.saf_patch_step1);
  @override
  String get saf_patch_step2 => expand(super.saf_patch_step2);
  @override
  String get saf_patch_step3 => expand(super.saf_patch_step3);
  @override
  String get saf_patch_caveat => expand(super.saf_patch_caveat);
  @override
  String get saf_patch_tip => expand(super.saf_patch_tip);
  @override
  String get saf_patch_rx => expand(super.saf_patch_rx);
  @override
  String get saf_patch_remind => expand(super.saf_patch_remind);
  @override
  String get saf_patch_skip => expand(super.saf_patch_skip);
  @override
  String get saf_patch_budget => expand(super.saf_patch_budget);
  @override
  String get saf_patch_off => expand(super.saf_patch_off);
  @override
  String get saf_patch_preview => expand(super.saf_patch_preview);
  @override
  String get rep_completion => expand(super.rep_completion);
  @override
  String get rep_activity => expand(super.rep_activity);
  @override
  String get rep_checkins => expand(super.rep_checkins);
  @override
  String get rep_show_data => expand(super.rep_show_data);
  @override
  String get rep_evening => expand(super.rep_evening);
  @override
  String get rep_both => expand(super.rep_both);
  @override
  String get rep_all_steps => expand(super.rep_all_steps);
  @override
  String get rep_details => expand(super.rep_details);
  @override
  String get rep_none => expand(super.rep_none);
  @override
  String get rep_no_counts => expand(super.rep_no_counts);
  @override
  String get rep_legend => expand(super.rep_legend);
  @override
  String get rep_day_details => expand(super.rep_day_details);
  @override
  String get rep_no_series => expand(super.rep_no_series);
  @override
  String get rep_unavailable => expand(super.rep_unavailable);
  @override
  String get rep_today => expand(super.rep_today);
  @override
  String get rep_empty => expand(super.rep_empty);
  @override
  String get rep_empty_body => expand(super.rep_empty_body);
  @override
  String get rep_building => expand(super.rep_building);
  @override
  String get rep_no_work => expand(super.rep_no_work);
  @override
  String get rep_trend => expand(super.rep_trend);
  @override
  String get rep_trend_down => expand(super.rep_trend_down);
  @override
  String get rep_mixed => expand(super.rep_mixed);
  @override
  String get rep_all_excused => expand(super.rep_all_excused);
  @override
  String get rep_some_excused => expand(super.rep_some_excused);
  @override
  String get rep_progress_hint => expand(super.rep_progress_hint);
  @override
  String get rep_details_hint => expand(super.rep_details_hint);
  @override
  String get rep_skipped => expand(super.rep_skipped);
  @override
  String get rep_no_skips => expand(super.rep_no_skips);
  @override
  String get rep_excused => expand(super.rep_excused);
  @override
  String get rep_not_counted => expand(super.rep_not_counted);
  @override
  String get rep_reason_pause => expand(super.rep_reason_pause);
  @override
  String get rep_reason_skip => expand(super.rep_reason_skip);
  @override
  String get rep_reason_other => expand(super.rep_reason_other);
  @override
  String get rep_reason_time => expand(super.rep_reason_time);
  @override
  String get rep_reason_out => expand(super.rep_reason_out);
  @override
  String get rep_stats => expand(super.rep_stats);
  @override
  String get rep_streak => expand(super.rep_streak);
  @override
  String get rep_best => expand(super.rep_best);
  @override
  String get rep_freezes => expand(super.rep_freezes);
  @override
  String get rep_sunscreen => expand(super.rep_sunscreen);
  @override
  String get rep_photo_days => expand(super.rep_photo_days);
  @override
  String get rep_withheld => expand(super.rep_withheld);
  @override
  String get rep_rules => expand(super.rep_rules);
  @override
  String get rep_calculation => expand(super.rep_calculation);
  @override
  String get rep_method_trend => expand(super.rep_method_trend);
  @override
  String get rep_method_counts => expand(super.rep_method_counts);
  @override
  String get rep_revisions => expand(super.rep_revisions);
  @override
  String get rep_history_na => expand(super.rep_history_na);
  @override
  String get rep_day_hint => expand(super.rep_day_hint);
  @override
  String get rep_date => expand(super.rep_date);
  @override
  String get rep_rated => expand(super.rep_rated);
  @override
  String get rep_future => expand(super.rep_future);
  @override
  String get rep_unscheduled => expand(super.rep_unscheduled);
  @override
  String get rep_rating_units => expand(super.rep_rating_units);
  @override
  String get rep_count_summary => expand(super.rep_count_summary);
  @override
  String get rep_activity_title => expand(super.rep_activity_title);
  @override
  String get rep_activity_summary => expand(super.rep_activity_summary);
  @override
  String get rep_activity_unplanned => expand(super.rep_activity_unplanned);
  @override
  String get rep_activity_none => expand(super.rep_activity_none);
  @override
  String get rep_no_history => expand(super.rep_no_history);
}
