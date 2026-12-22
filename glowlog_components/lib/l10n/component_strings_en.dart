// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'component_strings.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class ComponentStringsEn extends ComponentStrings {
  ComponentStringsEn([String locale = 'en']) : super(locale);

  @override
  String get details => 'Details';

  @override
  String get ghost => 'Ghost';

  @override
  String get ghostFirst =>
      'First photo for this angle. Next time you’ll see a ghost of this one.';

  @override
  String opacityPercent(int n) {
    return '$n%';
  }

  @override
  String get changeAngles => 'Change angles';

  @override
  String get importPhotos => 'Import photos';

  @override
  String get options => 'Options';

  @override
  String get shutter => 'Take photo';

  @override
  String get overrideLabel => 'Capture anyway';

  @override
  String get capturing => 'Capturing…';

  @override
  String get lastTime => 'Last time';

  @override
  String get capture => 'Take photos';

  @override
  String get compare => 'Compare';

  @override
  String get needPair => 'Take two photos from the same angle to compare.';

  @override
  String get earlier => 'Earlier';

  @override
  String get later => 'Later';

  @override
  String get split => 'Split';

  @override
  String get moreEarlier => 'Show 10% more of the earlier photo';

  @override
  String get lessEarlier => 'Show 10% less of the earlier photo';

  @override
  String get slider => 'Slider';

  @override
  String get sideBySide => 'Side by side';

  @override
  String get ok => 'OK';

  @override
  String get adjust => 'Adjust';

  @override
  String get unknown => 'Unknown';

  @override
  String get lighting => 'Lighting';

  @override
  String get pose => 'Pose';

  @override
  String get sharpness => 'Sharpness';

  @override
  String get needsWork => 'Needs work';

  @override
  String get asTable => 'View as table';

  @override
  String get asChart => 'View as chart';

  @override
  String get noData => 'No observations';

  @override
  String get missing => 'No rating';

  @override
  String get breakoutsLabel => 'Breakouts';

  @override
  String get edit => 'Edit';

  @override
  String get notNow => 'Not now';

  @override
  String get veryRough => 'Very rough';

  @override
  String get rough => 'Rough';

  @override
  String get okay => 'Okay';

  @override
  String get good => 'Good';

  @override
  String get veryGood => 'Very good';

  @override
  String savedRating(int n, String word) {
    return 'Saved · $n $word';
  }

  @override
  String get sage => 'Sage';

  @override
  String get dawn => 'Dawn';

  @override
  String get dusk => 'Dusk';

  @override
  String get neutral => 'Neutral';

  @override
  String get stepIcons => 'Step icon';

  @override
  String get stepTones => 'Color';

  @override
  String get opacity => 'Ghost opacity';

  @override
  String get glyph0 => 'Drop';

  @override
  String get glyph1 => 'Droplets';

  @override
  String get glyph2 => 'Jar';

  @override
  String get glyph3 => 'Tube';

  @override
  String get glyph4 => 'Dropper';

  @override
  String get glyph5 => 'Sun';

  @override
  String get glyph6 => 'Moon';

  @override
  String get glyph7 => 'Leaf';

  @override
  String get glyph8 => 'Flask';

  @override
  String get glyph9 => 'Spray bottle';

  @override
  String get glyph10 => 'Sponge';

  @override
  String get glyph11 => 'Towel';

  @override
  String get glyph12 => 'Timer';

  @override
  String get glyph13 => 'Clock';

  @override
  String get glyph14 => 'Shield';

  @override
  String get glyph15 => 'Heart';

  @override
  String get glyph16 => 'Wave';

  @override
  String get glyph17 => 'Cloud';

  @override
  String get glyph18 => 'Snowflake';

  @override
  String get glyph19 => 'Hand';

  @override
  String get glyph20 => 'Cotton pad';

  @override
  String get glyph21 => 'Brush';

  @override
  String get glyph22 => 'Circle';

  @override
  String get glyph23 => 'Dot grid';

  @override
  String pinLength(int n) {
    return '$n digits entered';
  }

  @override
  String get continueButton => 'Continue';

  @override
  String get backspace => 'Backspace';

  @override
  String get biometric => 'Unlock with biometrics';

  @override
  String get verify => 'Verifying…';

  @override
  String get passphrase => 'Passphrase';

  @override
  String get repeatPhrase => 'Repeat passphrase';

  @override
  String get reveal => 'Show passphrase';

  @override
  String get hide => 'Hide passphrase';

  @override
  String get mismatch => 'Passphrases don’t match.';

  @override
  String retrySeconds(int n) {
    return 'Try again in $n s';
  }

  @override
  String get tryAlternative => 'Try another unlock method';

  @override
  String get retryNow => 'Try again';

  @override
  String groupNumber(int n) {
    return 'Group $n';
  }

  @override
  String get showCode => 'Show code';

  @override
  String get hideCode => 'Hide code';

  @override
  String get showAgain => 'Show code again';

  @override
  String get invalidCode => 'Enter four hexadecimal characters per group.';

  @override
  String minimumLength(int n) {
    return 'At least $n characters';
  }

  @override
  String get save => 'Save';

  @override
  String get discard => 'Discard';

  @override
  String get cancel => 'Cancel';

  @override
  String get stay => 'Keep editing';

  @override
  String get close => 'Close';

  @override
  String get changes => 'Save your changes?';

  @override
  String get wipePhotos => 'Wipe photos only';

  @override
  String get wipeAll => 'Wipe all data';

  @override
  String get wipeWarning =>
      'Copies outside this phone and backups remain. Physical erasure from flash storage cannot be guaranteed.';

  @override
  String typeWord(String word) {
    return 'Type $word to confirm';
  }

  @override
  String get retry => 'Try again';

  @override
  String get denied => 'Access is off. Check your settings.';

  @override
  String get lockedError => 'Unlock to continue.';

  @override
  String get invalid => 'Check your entries.';

  @override
  String get unavailable => 'This feature is unavailable right now. Try again.';

  @override
  String get corrupt =>
      'This item could not be read. It has been left unchanged.';

  @override
  String get storageFull => 'Free up space on this device, then try again.';

  @override
  String get unsupported => 'This device does not support this feature.';

  @override
  String progressCount(int count, int total) {
    return '$count of $total';
  }

  @override
  String get safetyChecklist => 'Any of these right now?';

  @override
  String get safetyBreathing => 'Trouble breathing';

  @override
  String get safetySwelling => 'Swelling of the throat or tongue';

  @override
  String get safetyFaint => 'Feeling faint';

  @override
  String get safetySevere => 'Severe or rapidly worsening symptoms';

  @override
  String get safetyEye => 'Swelling, pain or vision change around the eyes';

  @override
  String get safetyRash => 'A rash spreading over the body';

  @override
  String get safetyFever => 'Fever';

  @override
  String get safetyNone => 'None of these';

  @override
  String get safetyEmergency =>
      'Get emergency help now. Call your local emergency number.';

  @override
  String get safetyUrgent =>
      'Get urgent medical care today. If it’s safe, stop using the product you think caused this. Don’t stop prescribed medicine without asking a doctor or pharmacist.';

  @override
  String get safetyDialer => 'Open dialer';

  @override
  String get safetyPhone => 'Use another phone or ask someone nearby to call.';

  @override
  String get safetyDisclaimer =>
      'GlowLog is a habit and progress tracker, not medical advice or diagnosis. For severe acne, rashes, or sudden changes, see a dermatologist.';

  @override
  String get safetyEnd => 'End pause';

  @override
  String get safetyExtend => 'Extend 7 days';

  @override
  String get method => 'How we calculate';

  @override
  String get safetyEvidence =>
      'Based on your own data. Skin changes for many reasons, so this is a hint, not proof.';

  @override
  String get front => 'Front';

  @override
  String get left => 'Left';

  @override
  String get right => 'Right';

  @override
  String get closeUp => 'Close-up';

  @override
  String get photoSet => 'Today’s photo set';

  @override
  String get frontOnly => 'Front only';

  @override
  String get permissionReason =>
      'GlowLog needs the camera to take photos inside your private Vault.';

  @override
  String get qualityGood => 'Good for comparison';

  @override
  String get qualityPoor => 'Not ideal for comparison';

  @override
  String get pending => 'Imported · Not compared yet';

  @override
  String get unablePhoto => 'Can’t open this photo';

  @override
  String get loadingPhoto => 'Opening photo…';

  @override
  String get selection => 'Select photo';

  @override
  String get different => 'Choose another photo';

  @override
  String get photoDetails => 'Details';

  @override
  String get editNote => 'Edit note';

  @override
  String get sameArea => 'Confirm the same area';

  @override
  String get differentLight => 'Different light can make skin look different.';

  @override
  String get copyWarning =>
      'This copy won’t be encrypted by GlowLog. Other apps and cloud services may keep it.';

  @override
  String get copyFailed =>
      'The write was interrupted. An incomplete copy may remain at the destination.';

  @override
  String get destination => 'Save to…';

  @override
  String get photoDate => 'Photo date';

  @override
  String get sourceCopy => 'Your original stays outside the Vault.';

  @override
  String importItem(int n, int total) {
    return 'Photo $n of $total';
  }

  @override
  String get confirm => 'Confirm';

  @override
  String get photoNote => 'Vault note';

  @override
  String get unsaved => 'Unsaved. Locking the Vault discards this draft.';

  @override
  String get newProduct => 'New product';

  @override
  String get roughPatch => 'Rough patch';

  @override
  String get afterSun => 'After sun';

  @override
  String get poorSleep => 'Poor sleep';

  @override
  String get previous => 'Previous week';

  @override
  String get next => 'Next week';

  @override
  String get history => 'History';

  @override
  String get thisWeek => 'This week so far';

  @override
  String get weeklyPhotos => 'Weekly photos';

  @override
  String get unlock => 'Unlock to view';

  @override
  String get setUp => 'Set up the Vault';

  @override
  String get lock => 'Lock';

  @override
  String get onDevice => 'On this device';

  @override
  String get consistency => 'Consistency';

  @override
  String get noPlan => 'N/A · Nothing was planned';

  @override
  String get noEligible => 'N/A · All steps excused';

  @override
  String fractionSteps(int count, int total) {
    return '$count of $total steps done';
  }

  @override
  String excused(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n excused steps excluded',
      one: '1 excused step excluded',
    );
    return '$_temp0';
  }

  @override
  String get higher => 'Higher than last week';

  @override
  String get lower => 'Lower than last week';

  @override
  String get same => 'About the same as last week';

  @override
  String get mixed => 'Mixed signals';

  @override
  String get insufficient => 'Not enough data yet';

  @override
  String get firstPeriod => 'No previous week to compare yet.';

  @override
  String percentValue(int n) {
    return '$n%';
  }

  @override
  String get moveUp => 'Move up';

  @override
  String get moveDown => 'Move down';

  @override
  String get duplicate => 'Duplicate';

  @override
  String get delete => 'Delete';

  @override
  String stepPosition(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get reminder => 'Reminder';

  @override
  String reminderName(String name) {
    return 'Reminder for $name';
  }

  @override
  String menu(String name) {
    return 'Options for $name';
  }

  @override
  String get changeTime => 'Change time';

  @override
  String get paused => 'Paused';

  @override
  String get safetyDoctor => 'Ask your doctor';

  @override
  String now(String time) {
    return 'Now · $time';
  }

  @override
  String get daylight => 'daylight';

  @override
  String get nighttime => 'nighttime';

  @override
  String get schedule => 'Today’s schedule';

  @override
  String get viewSchedule => 'View schedule';

  @override
  String cluster(int n) {
    return '$n routines';
  }

  @override
  String get viewRoutines => 'View routines';

  @override
  String streakDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n-day streak',
      one: '1-day streak',
    );
    return '$_temp0';
  }

  @override
  String get freezeReady => 'Freeze ready';

  @override
  String get freezeUsed => 'Freeze used this week';

  @override
  String get start => 'Start';

  @override
  String get pause => 'Pause';

  @override
  String get resume => 'Resume';

  @override
  String get addTime => 'Add 30 seconds';

  @override
  String get reset => 'Reset';

  @override
  String get restart => 'Restart';

  @override
  String get skipTimer => 'Skip timer';

  @override
  String get interrupted => 'Timer was interrupted. Restart it?';

  @override
  String get timerFinished => 'Timer finished';

  @override
  String get timerReady => 'Timer ready';

  @override
  String get timerRunning => 'Timer running';

  @override
  String get stepsPaused => 'Steps paused';

  @override
  String get brand => 'GlowLog';

  @override
  String get back => 'Back';

  @override
  String stageProgress(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get today => 'Today';

  @override
  String get routine => 'Routine';

  @override
  String get vault => 'Vault';

  @override
  String get reports => 'Reports';

  @override
  String get more => 'More';

  @override
  String get locked => 'Vault, locked';

  @override
  String get unlocked => 'Vault, unlocked';

  @override
  String get morning => 'Morning';

  @override
  String get night => 'Night';
}
