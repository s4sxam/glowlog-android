import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'component_strings_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of ComponentStrings
/// returned by `ComponentStrings.of(context)`.
///
/// Applications need to include `ComponentStrings.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/component_strings.dart';
///
/// return MaterialApp(
///   localizationsDelegates: ComponentStrings.localizationsDelegates,
///   supportedLocales: ComponentStrings.supportedLocales,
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
/// be consistent with the languages listed in the ComponentStrings.supportedLocales
/// property.
abstract class ComponentStrings {
  ComponentStrings(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static ComponentStrings of(BuildContext context) {
    return Localizations.of<ComponentStrings>(context, ComponentStrings)!;
  }

  static const LocalizationsDelegate<ComponentStrings> delegate =
      _ComponentStringsDelegate();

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

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @ghost.
  ///
  /// In en, this message translates to:
  /// **'Ghost'**
  String get ghost;

  /// No description provided for @ghostFirst.
  ///
  /// In en, this message translates to:
  /// **'First photo for this angle. Next time you’ll see a ghost of this one.'**
  String get ghostFirst;

  /// GlowLog component text
  ///
  /// In en, this message translates to:
  /// **'{n}%'**
  String opacityPercent(int n);

  /// No description provided for @changeAngles.
  ///
  /// In en, this message translates to:
  /// **'Change angles'**
  String get changeAngles;

  /// No description provided for @importPhotos.
  ///
  /// In en, this message translates to:
  /// **'Import photos'**
  String get importPhotos;

  /// No description provided for @options.
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get options;

  /// No description provided for @shutter.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get shutter;

  /// No description provided for @overrideLabel.
  ///
  /// In en, this message translates to:
  /// **'Capture anyway'**
  String get overrideLabel;

  /// No description provided for @capturing.
  ///
  /// In en, this message translates to:
  /// **'Capturing…'**
  String get capturing;

  /// No description provided for @lastTime.
  ///
  /// In en, this message translates to:
  /// **'Last time'**
  String get lastTime;

  /// No description provided for @capture.
  ///
  /// In en, this message translates to:
  /// **'Take photos'**
  String get capture;

  /// No description provided for @compare.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get compare;

  /// No description provided for @needPair.
  ///
  /// In en, this message translates to:
  /// **'Take two photos from the same angle to compare.'**
  String get needPair;

  /// No description provided for @earlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get earlier;

  /// No description provided for @later.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get later;

  /// No description provided for @split.
  ///
  /// In en, this message translates to:
  /// **'Split'**
  String get split;

  /// No description provided for @moreEarlier.
  ///
  /// In en, this message translates to:
  /// **'Show 10% more of the earlier photo'**
  String get moreEarlier;

  /// No description provided for @lessEarlier.
  ///
  /// In en, this message translates to:
  /// **'Show 10% less of the earlier photo'**
  String get lessEarlier;

  /// No description provided for @slider.
  ///
  /// In en, this message translates to:
  /// **'Slider'**
  String get slider;

  /// No description provided for @sideBySide.
  ///
  /// In en, this message translates to:
  /// **'Side by side'**
  String get sideBySide;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @adjust.
  ///
  /// In en, this message translates to:
  /// **'Adjust'**
  String get adjust;

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @lighting.
  ///
  /// In en, this message translates to:
  /// **'Lighting'**
  String get lighting;

  /// No description provided for @pose.
  ///
  /// In en, this message translates to:
  /// **'Pose'**
  String get pose;

  /// No description provided for @sharpness.
  ///
  /// In en, this message translates to:
  /// **'Sharpness'**
  String get sharpness;

  /// No description provided for @needsWork.
  ///
  /// In en, this message translates to:
  /// **'Needs work'**
  String get needsWork;

  /// No description provided for @asTable.
  ///
  /// In en, this message translates to:
  /// **'View as table'**
  String get asTable;

  /// No description provided for @asChart.
  ///
  /// In en, this message translates to:
  /// **'View as chart'**
  String get asChart;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'No observations'**
  String get noData;

  /// No description provided for @missing.
  ///
  /// In en, this message translates to:
  /// **'No rating'**
  String get missing;

  /// No description provided for @breakoutsLabel.
  ///
  /// In en, this message translates to:
  /// **'Breakouts'**
  String get breakoutsLabel;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @veryRough.
  ///
  /// In en, this message translates to:
  /// **'Very rough'**
  String get veryRough;

  /// No description provided for @rough.
  ///
  /// In en, this message translates to:
  /// **'Rough'**
  String get rough;

  /// No description provided for @okay.
  ///
  /// In en, this message translates to:
  /// **'Okay'**
  String get okay;

  /// No description provided for @good.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get good;

  /// No description provided for @veryGood.
  ///
  /// In en, this message translates to:
  /// **'Very good'**
  String get veryGood;

  /// GlowLog component text
  ///
  /// In en, this message translates to:
  /// **'Saved · {n} {word}'**
  String savedRating(int n, String word);

  /// No description provided for @sage.
  ///
  /// In en, this message translates to:
  /// **'Sage'**
  String get sage;

  /// No description provided for @dawn.
  ///
  /// In en, this message translates to:
  /// **'Dawn'**
  String get dawn;

  /// No description provided for @dusk.
  ///
  /// In en, this message translates to:
  /// **'Dusk'**
  String get dusk;

  /// No description provided for @neutral.
  ///
  /// In en, this message translates to:
  /// **'Neutral'**
  String get neutral;

  /// No description provided for @stepIcons.
  ///
  /// In en, this message translates to:
  /// **'Step icon'**
  String get stepIcons;

  /// No description provided for @stepTones.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get stepTones;

  /// No description provided for @opacity.
  ///
  /// In en, this message translates to:
  /// **'Ghost opacity'**
  String get opacity;

  /// No description provided for @glyph0.
  ///
  /// In en, this message translates to:
  /// **'Drop'**
  String get glyph0;

  /// No description provided for @glyph1.
  ///
  /// In en, this message translates to:
  /// **'Droplets'**
  String get glyph1;

  /// No description provided for @glyph2.
  ///
  /// In en, this message translates to:
  /// **'Jar'**
  String get glyph2;

  /// No description provided for @glyph3.
  ///
  /// In en, this message translates to:
  /// **'Tube'**
  String get glyph3;

  /// No description provided for @glyph4.
  ///
  /// In en, this message translates to:
  /// **'Dropper'**
  String get glyph4;

  /// No description provided for @glyph5.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get glyph5;

  /// No description provided for @glyph6.
  ///
  /// In en, this message translates to:
  /// **'Moon'**
  String get glyph6;

  /// No description provided for @glyph7.
  ///
  /// In en, this message translates to:
  /// **'Leaf'**
  String get glyph7;

  /// No description provided for @glyph8.
  ///
  /// In en, this message translates to:
  /// **'Flask'**
  String get glyph8;

  /// No description provided for @glyph9.
  ///
  /// In en, this message translates to:
  /// **'Spray bottle'**
  String get glyph9;

  /// No description provided for @glyph10.
  ///
  /// In en, this message translates to:
  /// **'Sponge'**
  String get glyph10;

  /// No description provided for @glyph11.
  ///
  /// In en, this message translates to:
  /// **'Towel'**
  String get glyph11;

  /// No description provided for @glyph12.
  ///
  /// In en, this message translates to:
  /// **'Timer'**
  String get glyph12;

  /// No description provided for @glyph13.
  ///
  /// In en, this message translates to:
  /// **'Clock'**
  String get glyph13;

  /// No description provided for @glyph14.
  ///
  /// In en, this message translates to:
  /// **'Shield'**
  String get glyph14;

  /// No description provided for @glyph15.
  ///
  /// In en, this message translates to:
  /// **'Heart'**
  String get glyph15;

  /// No description provided for @glyph16.
  ///
  /// In en, this message translates to:
  /// **'Wave'**
  String get glyph16;

  /// No description provided for @glyph17.
  ///
  /// In en, this message translates to:
  /// **'Cloud'**
  String get glyph17;

  /// No description provided for @glyph18.
  ///
  /// In en, this message translates to:
  /// **'Snowflake'**
  String get glyph18;

  /// No description provided for @glyph19.
  ///
  /// In en, this message translates to:
  /// **'Hand'**
  String get glyph19;

  /// No description provided for @glyph20.
  ///
  /// In en, this message translates to:
  /// **'Cotton pad'**
  String get glyph20;

  /// No description provided for @glyph21.
  ///
  /// In en, this message translates to:
  /// **'Brush'**
  String get glyph21;

  /// No description provided for @glyph22.
  ///
  /// In en, this message translates to:
  /// **'Circle'**
  String get glyph22;

  /// No description provided for @glyph23.
  ///
  /// In en, this message translates to:
  /// **'Dot grid'**
  String get glyph23;

  /// GlowLog component text
  ///
  /// In en, this message translates to:
  /// **'{n} digits entered'**
  String pinLength(int n);

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @backspace.
  ///
  /// In en, this message translates to:
  /// **'Backspace'**
  String get backspace;

  /// No description provided for @biometric.
  ///
  /// In en, this message translates to:
  /// **'Unlock with biometrics'**
  String get biometric;

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'Verifying…'**
  String get verify;

  /// No description provided for @passphrase.
  ///
  /// In en, this message translates to:
  /// **'Passphrase'**
  String get passphrase;

  /// No description provided for @repeatPhrase.
  ///
  /// In en, this message translates to:
  /// **'Repeat passphrase'**
  String get repeatPhrase;

  /// No description provided for @reveal.
  ///
  /// In en, this message translates to:
  /// **'Show passphrase'**
  String get reveal;

  /// No description provided for @hide.
  ///
  /// In en, this message translates to:
  /// **'Hide passphrase'**
  String get hide;

  /// No description provided for @mismatch.
  ///
  /// In en, this message translates to:
  /// **'Passphrases don’t match.'**
  String get mismatch;

  /// GlowLog component text
  ///
  /// In en, this message translates to:
  /// **'Try again in {n} s'**
  String retrySeconds(int n);

  /// No description provided for @tryAlternative.
  ///
  /// In en, this message translates to:
  /// **'Try another unlock method'**
  String get tryAlternative;

  /// No description provided for @retryNow.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retryNow;

  /// GlowLog component text
  ///
  /// In en, this message translates to:
  /// **'Group {n}'**
  String groupNumber(int n);

  /// No description provided for @showCode.
  ///
  /// In en, this message translates to:
  /// **'Show code'**
  String get showCode;

  /// No description provided for @hideCode.
  ///
  /// In en, this message translates to:
  /// **'Hide code'**
  String get hideCode;

  /// No description provided for @showAgain.
  ///
  /// In en, this message translates to:
  /// **'Show code again'**
  String get showAgain;

  /// No description provided for @invalidCode.
  ///
  /// In en, this message translates to:
  /// **'Enter four hexadecimal characters per group.'**
  String get invalidCode;

  /// GlowLog component text
  ///
  /// In en, this message translates to:
  /// **'At least {n} characters'**
  String minimumLength(int n);

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @stay.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get stay;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @changes.
  ///
  /// In en, this message translates to:
  /// **'Save your changes?'**
  String get changes;

  /// No description provided for @wipePhotos.
  ///
  /// In en, this message translates to:
  /// **'Wipe photos only'**
  String get wipePhotos;

  /// No description provided for @wipeAll.
  ///
  /// In en, this message translates to:
  /// **'Wipe all data'**
  String get wipeAll;

  /// No description provided for @wipeWarning.
  ///
  /// In en, this message translates to:
  /// **'Copies outside this phone and backups remain. Physical erasure from flash storage cannot be guaranteed.'**
  String get wipeWarning;

  /// GlowLog component text
  ///
  /// In en, this message translates to:
  /// **'Type {word} to confirm'**
  String typeWord(String word);

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @denied.
  ///
  /// In en, this message translates to:
  /// **'Access is off. Check your settings.'**
  String get denied;

  /// No description provided for @lockedError.
  ///
  /// In en, this message translates to:
  /// **'Unlock to continue.'**
  String get lockedError;

  /// No description provided for @invalid.
  ///
  /// In en, this message translates to:
  /// **'Check your entries.'**
  String get invalid;

  /// No description provided for @unavailable.
  ///
  /// In en, this message translates to:
  /// **'This feature is unavailable right now. Try again.'**
  String get unavailable;

  /// No description provided for @corrupt.
  ///
  /// In en, this message translates to:
  /// **'This item could not be read. It has been left unchanged.'**
  String get corrupt;

  /// No description provided for @storageFull.
  ///
  /// In en, this message translates to:
  /// **'Free up space on this device, then try again.'**
  String get storageFull;

  /// No description provided for @unsupported.
  ///
  /// In en, this message translates to:
  /// **'This device does not support this feature.'**
  String get unsupported;

  /// GlowLog component text
  ///
  /// In en, this message translates to:
  /// **'{count} of {total}'**
  String progressCount(int count, int total);

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Any of these right now?'**
  String get safetyChecklist;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Trouble breathing'**
  String get safetyBreathing;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Swelling of the throat or tongue'**
  String get safetySwelling;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Feeling faint'**
  String get safetyFaint;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Severe or rapidly worsening symptoms'**
  String get safetySevere;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Swelling, pain or vision change around the eyes'**
  String get safetyEye;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'A rash spreading over the body'**
  String get safetyRash;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Fever'**
  String get safetyFever;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'None of these'**
  String get safetyNone;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Get emergency help now. Call your local emergency number.'**
  String get safetyEmergency;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Get urgent medical care today. If it’s safe, stop using the product you think caused this. Don’t stop prescribed medicine without asking a doctor or pharmacist.'**
  String get safetyUrgent;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Open dialer'**
  String get safetyDialer;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Use another phone or ask someone nearby to call.'**
  String get safetyPhone;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'GlowLog is a habit and progress tracker, not medical advice or diagnosis. For severe acne, rashes, or sudden changes, see a dermatologist.'**
  String get safetyDisclaimer;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'End pause'**
  String get safetyEnd;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Extend 7 days'**
  String get safetyExtend;

  /// No description provided for @method.
  ///
  /// In en, this message translates to:
  /// **'How we calculate'**
  String get method;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Based on your own data. Skin changes for many reasons, so this is a hint, not proof.'**
  String get safetyEvidence;

  /// No description provided for @front.
  ///
  /// In en, this message translates to:
  /// **'Front'**
  String get front;

  /// No description provided for @left.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get left;

  /// No description provided for @right.
  ///
  /// In en, this message translates to:
  /// **'Right'**
  String get right;

  /// No description provided for @closeUp.
  ///
  /// In en, this message translates to:
  /// **'Close-up'**
  String get closeUp;

  /// No description provided for @photoSet.
  ///
  /// In en, this message translates to:
  /// **'Today’s photo set'**
  String get photoSet;

  /// No description provided for @frontOnly.
  ///
  /// In en, this message translates to:
  /// **'Front only'**
  String get frontOnly;

  /// No description provided for @permissionReason.
  ///
  /// In en, this message translates to:
  /// **'GlowLog needs the camera to take photos inside your private Vault.'**
  String get permissionReason;

  /// No description provided for @qualityGood.
  ///
  /// In en, this message translates to:
  /// **'Good for comparison'**
  String get qualityGood;

  /// No description provided for @qualityPoor.
  ///
  /// In en, this message translates to:
  /// **'Not ideal for comparison'**
  String get qualityPoor;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Imported · Not compared yet'**
  String get pending;

  /// No description provided for @unablePhoto.
  ///
  /// In en, this message translates to:
  /// **'Can’t open this photo'**
  String get unablePhoto;

  /// No description provided for @loadingPhoto.
  ///
  /// In en, this message translates to:
  /// **'Opening photo…'**
  String get loadingPhoto;

  /// No description provided for @selection.
  ///
  /// In en, this message translates to:
  /// **'Select photo'**
  String get selection;

  /// No description provided for @different.
  ///
  /// In en, this message translates to:
  /// **'Choose another photo'**
  String get different;

  /// No description provided for @photoDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get photoDetails;

  /// No description provided for @editNote.
  ///
  /// In en, this message translates to:
  /// **'Edit note'**
  String get editNote;

  /// No description provided for @sameArea.
  ///
  /// In en, this message translates to:
  /// **'Confirm the same area'**
  String get sameArea;

  /// No description provided for @differentLight.
  ///
  /// In en, this message translates to:
  /// **'Different light can make skin look different.'**
  String get differentLight;

  /// No description provided for @copyWarning.
  ///
  /// In en, this message translates to:
  /// **'This copy won’t be encrypted by GlowLog. Other apps and cloud services may keep it.'**
  String get copyWarning;

  /// No description provided for @copyFailed.
  ///
  /// In en, this message translates to:
  /// **'The write was interrupted. An incomplete copy may remain at the destination.'**
  String get copyFailed;

  /// No description provided for @destination.
  ///
  /// In en, this message translates to:
  /// **'Save to…'**
  String get destination;

  /// No description provided for @photoDate.
  ///
  /// In en, this message translates to:
  /// **'Photo date'**
  String get photoDate;

  /// No description provided for @sourceCopy.
  ///
  /// In en, this message translates to:
  /// **'Your original stays outside the Vault.'**
  String get sourceCopy;

  /// GlowLog component text
  ///
  /// In en, this message translates to:
  /// **'Photo {n} of {total}'**
  String importItem(int n, int total);

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @photoNote.
  ///
  /// In en, this message translates to:
  /// **'Vault note'**
  String get photoNote;

  /// No description provided for @unsaved.
  ///
  /// In en, this message translates to:
  /// **'Unsaved. Locking the Vault discards this draft.'**
  String get unsaved;

  /// No description provided for @newProduct.
  ///
  /// In en, this message translates to:
  /// **'New product'**
  String get newProduct;

  /// No description provided for @roughPatch.
  ///
  /// In en, this message translates to:
  /// **'Rough patch'**
  String get roughPatch;

  /// No description provided for @afterSun.
  ///
  /// In en, this message translates to:
  /// **'After sun'**
  String get afterSun;

  /// No description provided for @poorSleep.
  ///
  /// In en, this message translates to:
  /// **'Poor sleep'**
  String get poorSleep;

  /// No description provided for @previous.
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get previous;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get next;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week so far'**
  String get thisWeek;

  /// No description provided for @weeklyPhotos.
  ///
  /// In en, this message translates to:
  /// **'Weekly photos'**
  String get weeklyPhotos;

  /// No description provided for @unlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock to view'**
  String get unlock;

  /// No description provided for @setUp.
  ///
  /// In en, this message translates to:
  /// **'Set up the Vault'**
  String get setUp;

  /// No description provided for @lock.
  ///
  /// In en, this message translates to:
  /// **'Lock'**
  String get lock;

  /// No description provided for @onDevice.
  ///
  /// In en, this message translates to:
  /// **'On this device'**
  String get onDevice;

  /// No description provided for @consistency.
  ///
  /// In en, this message translates to:
  /// **'Consistency'**
  String get consistency;

  /// No description provided for @noPlan.
  ///
  /// In en, this message translates to:
  /// **'N/A · Nothing was planned'**
  String get noPlan;

  /// No description provided for @noEligible.
  ///
  /// In en, this message translates to:
  /// **'N/A · All steps excused'**
  String get noEligible;

  /// GlowLog component text
  ///
  /// In en, this message translates to:
  /// **'{count} of {total} steps done'**
  String fractionSteps(int count, int total);

  /// GlowLog component text
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{1 excused step excluded} other{{n} excused steps excluded}}'**
  String excused(int n);

  /// No description provided for @higher.
  ///
  /// In en, this message translates to:
  /// **'Higher than last week'**
  String get higher;

  /// No description provided for @lower.
  ///
  /// In en, this message translates to:
  /// **'Lower than last week'**
  String get lower;

  /// No description provided for @same.
  ///
  /// In en, this message translates to:
  /// **'About the same as last week'**
  String get same;

  /// No description provided for @mixed.
  ///
  /// In en, this message translates to:
  /// **'Mixed signals'**
  String get mixed;

  /// No description provided for @insufficient.
  ///
  /// In en, this message translates to:
  /// **'Not enough data yet'**
  String get insufficient;

  /// No description provided for @firstPeriod.
  ///
  /// In en, this message translates to:
  /// **'No previous week to compare yet.'**
  String get firstPeriod;

  /// GlowLog component text
  ///
  /// In en, this message translates to:
  /// **'{n}%'**
  String percentValue(int n);

  /// No description provided for @moveUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get moveUp;

  /// No description provided for @moveDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get moveDown;

  /// No description provided for @duplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get duplicate;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// GlowLog component text
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String stepPosition(int step, int total);

  /// No description provided for @reminder.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get reminder;

  /// GlowLog component text
  ///
  /// In en, this message translates to:
  /// **'Reminder for {name}'**
  String reminderName(String name);

  /// GlowLog component text
  ///
  /// In en, this message translates to:
  /// **'Options for {name}'**
  String menu(String name);

  /// No description provided for @changeTime.
  ///
  /// In en, this message translates to:
  /// **'Change time'**
  String get changeTime;

  /// No description provided for @paused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get paused;

  /// NEEDS_CLINICAL_REVIEW
  ///
  /// In en, this message translates to:
  /// **'Ask your doctor'**
  String get safetyDoctor;

  /// GlowLog component text
  ///
  /// In en, this message translates to:
  /// **'Now · {time}'**
  String now(String time);

  /// No description provided for @daylight.
  ///
  /// In en, this message translates to:
  /// **'daylight'**
  String get daylight;

  /// No description provided for @nighttime.
  ///
  /// In en, this message translates to:
  /// **'nighttime'**
  String get nighttime;

  /// No description provided for @schedule.
  ///
  /// In en, this message translates to:
  /// **'Today’s schedule'**
  String get schedule;

  /// No description provided for @viewSchedule.
  ///
  /// In en, this message translates to:
  /// **'View schedule'**
  String get viewSchedule;

  /// GlowLog component text
  ///
  /// In en, this message translates to:
  /// **'{n} routines'**
  String cluster(int n);

  /// No description provided for @viewRoutines.
  ///
  /// In en, this message translates to:
  /// **'View routines'**
  String get viewRoutines;

  /// GlowLog component text
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{1-day streak} other{{n}-day streak}}'**
  String streakDays(int n);

  /// No description provided for @freezeReady.
  ///
  /// In en, this message translates to:
  /// **'Freeze ready'**
  String get freezeReady;

  /// No description provided for @freezeUsed.
  ///
  /// In en, this message translates to:
  /// **'Freeze used this week'**
  String get freezeUsed;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @addTime.
  ///
  /// In en, this message translates to:
  /// **'Add 30 seconds'**
  String get addTime;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @restart.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get restart;

  /// No description provided for @skipTimer.
  ///
  /// In en, this message translates to:
  /// **'Skip timer'**
  String get skipTimer;

  /// No description provided for @interrupted.
  ///
  /// In en, this message translates to:
  /// **'Timer was interrupted. Restart it?'**
  String get interrupted;

  /// No description provided for @timerFinished.
  ///
  /// In en, this message translates to:
  /// **'Timer finished'**
  String get timerFinished;

  /// No description provided for @timerReady.
  ///
  /// In en, this message translates to:
  /// **'Timer ready'**
  String get timerReady;

  /// No description provided for @timerRunning.
  ///
  /// In en, this message translates to:
  /// **'Timer running'**
  String get timerRunning;

  /// No description provided for @stepsPaused.
  ///
  /// In en, this message translates to:
  /// **'Steps paused'**
  String get stepsPaused;

  /// No description provided for @brand.
  ///
  /// In en, this message translates to:
  /// **'GlowLog'**
  String get brand;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// GlowLog component text
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String stageProgress(int step, int total);

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @routine.
  ///
  /// In en, this message translates to:
  /// **'Routine'**
  String get routine;

  /// No description provided for @vault.
  ///
  /// In en, this message translates to:
  /// **'Vault'**
  String get vault;

  /// No description provided for @reports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reports;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @locked.
  ///
  /// In en, this message translates to:
  /// **'Vault, locked'**
  String get locked;

  /// No description provided for @unlocked.
  ///
  /// In en, this message translates to:
  /// **'Vault, unlocked'**
  String get unlocked;

  /// No description provided for @morning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get morning;

  /// No description provided for @night.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get night;
}

class _ComponentStringsDelegate
    extends LocalizationsDelegate<ComponentStrings> {
  const _ComponentStringsDelegate();

  @override
  Future<ComponentStrings> load(Locale locale) {
    return SynchronousFuture<ComponentStrings>(lookupComponentStrings(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_ComponentStringsDelegate old) => false;
}

ComponentStrings lookupComponentStrings(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return ComponentStringsEn();
  }

  throw FlutterError(
    'ComponentStrings.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
