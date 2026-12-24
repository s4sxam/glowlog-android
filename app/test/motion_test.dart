import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glowlog/main.dart';
import 'package:glowlog_components/design_system.dart';
import 'package:material_ui/material_ui.dart';

CareStep _step(String type, String title) =>
    CareStep(id: title, title: title, type: type);

void main() {
  test('catalog has 19 finished clips, toner_pour draft excluded', () {
    expect(motionCatalog.length, 19);
    expect(motionCatalog.map((c) => c.name), isNot(contains('toner_pour')));
  });

  test('every catalog clip and poster is bundled', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    for (final clip in motionCatalog) {
      final video = await rootBundle.load(clip.asset);
      expect(video.lengthInBytes, greaterThan(10000), reason: clip.asset);
      final poster = await rootBundle.load(clip.poster);
      expect(poster.lengthInBytes, greaterThan(1000), reason: clip.poster);
    }
  });

  test('step mapping covers finished batches', () {
    List<String> names(CareStep s) =>
        motionClipsForStep(s).map((c) => c.name).toList();
    expect(names(_step('Cleanser', 'Cleanse')), [
      'hands_wash',
      'wet_face',
      'cleanser_palm',
      'massage_forehead',
      'massage_nose',
      'massage_cheeks',
      'massage_jaw',
      'rinse_foam',
      'pat_dry',
    ]);
    expect(names(_step('Other', 'Remove makeup')), [
      'hands_dry',
      'remover_pad',
      'pad_eye',
      'pad_wipe',
      'pad_all',
    ]);
    expect(names(_step('Other', 'Shave')), [
      'shave_cream',
      'shave_strokes',
      'razor_rinse',
    ]);
    expect(names(_step('Other', 'Toner')), ['toner_press']);
    expect(names(_step('Other', 'Water rinse')), [
      'hands_wash',
      'wet_face',
      'water_smooth',
      'pat_dry',
    ]);
    // False positives: mask/product names must not trigger cleanser clips.
    expect(names(_step('Mask', 'Wash-off mask')), isEmpty);
    expect(names(_step('Other', 'Wash and dry hands')), ['hands_dry']);
    // No finished clip yet: no video, no error.
    expect(names(_step('Moisturizer', 'Moisturizer')), isEmpty);
    expect(names(_step('Sunscreen', 'Sunscreen')), isEmpty);
  });

  testWidgets('fake player shows poster and caption, settles', (t) async {
    motionUseFakePlayer = true;
    addTearDown(() => motionUseFakePlayer = false);
    await t.pumpWidget(
      MaterialApp(
        theme: GlowTheme.light,
        home: MotionScope(
          motion: const GlowMotion(reduce: false, ceremoniesEnabled: false),
          child: Scaffold(
            body: HowToMotion(step: _step('Cleanser', 'Cleanse')),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.byType(Image), findsOneWidget);
    expect(find.text('Cleanse'), findsOneWidget);
  });

  testWidgets('uncovered step shows nothing', (t) async {
    motionUseFakePlayer = true;
    addTearDown(() => motionUseFakePlayer = false);
    await t.pumpWidget(
      MaterialApp(
        theme: GlowTheme.light,
        home: MotionScope(
          motion: const GlowMotion(reduce: false, ceremoniesEnabled: false),
          child: Scaffold(
            body: HowToMotion(step: _step('Moisturizer', 'Moisturizer')),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.byType(Image), findsNothing);
  });
}
