import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glowlog/main.dart';
import 'package:glowlog_components/design_system.dart';
import 'package:material_ui/material_ui.dart';

Future<Log> _mount(
  WidgetTester t, {
  String path = '/vault',
  bool protected = true,
  bool configured = true,
}) async {
  vaultReset();
  final g = sampleLog()..secureWindow = protected;
  if (configured) vaultDemo(g);
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = const Size(360, 800);
  await t.pumpWidget(
    ProviderScope(
      child: GlowApp(initial: path, fixture: g),
    ),
  );
  await t.pumpAndSettle();
  return g;
}

Future<void> _leave(WidgetTester t) async {
  vaultReset();
  await t.pumpWidget(const SizedBox.shrink());
  await t.pump(const Duration(seconds: 1));
}

// Drive the development adapter with the deterministic fixture only.
Future<void> _submit(WidgetTester t, {bool wrong = false}) async {
  final pad = t.widget<PinPad>(find.byType(PinPad));
  pad.onSubmit(SecretDraft(wrong ? '000000' : '482716'));
  await t.pump(const Duration(milliseconds: 400));
  await t.pumpAndSettle();
}

Future<void> _tap(WidgetTester t, String label) async {
  final target = find.text(label).first;
  await t.ensureVisible(target);
  await t.pumpAndSettle();
  await t.tap(target);
  await t.pumpAndSettle();
}

void main() {
  testWidgets('Native entry sends only a destination and never exposes credentials', (t) async {
    const channel = MethodChannel('dev.quietlight.glowlog/host');
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final requests = <MethodCall>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'vaultOpen') requests.add(call);
      return true;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await _mount(t, configured: false);
    expect(find.byType(PinPad), findsNothing);
    expect(requests, isEmpty);
    await _tap(t, 'Set up for photos');
    expect(requests.single.arguments, {'action': 'home'});
    expect(find.byType(RecoveryCodeGrid), findsNothing);
    expect(vaultUnlocked, isFalse);
    await _leave(t);
  });

  testWidgets('Vault help distinguishes daily unlock from full recovery', (t) async {
    await _mount(t);
    const label = 'Which code do I enter?';
    await _tap(t, label);
    expect(find.textContaining('Use the PIN you chose for this Vault'), findsOneWidget);
    expect(find.textContaining('482716'), findsNothing);
    await _tap(t, 'Forgot your PIN?');
    await _tap(t, 'Use recovery code');
    expect(t.widget<RecoveryEntry>(find.byType(RecoveryEntry)).indices, hasLength(8));
    await _tap(t, label);
    expect(find.textContaining('Enter all eight groups in order, with four'), findsOneWidget);
    expect(find.textContaining('34DE'), findsNothing);
    expect(vaultUnlocked, isFalse);
    await _leave(t);
  });

  testWidgets('Confirm code help uses only group numbers and keeps partial input', (t) async {
    vaultEnterPreview();
    addTearDown(vaultExitPreview);
    await _mount(t, configured: false);
    await _tap(t, 'Set up for photos');
    const label = 'Which code do I enter?';
    await _tap(t, label);
    expect(find.textContaining('Choose a PIN just for your Vault'), findsOneWidget);
    await _submit(t);
    await _submit(t);
    await _tap(t, 'Show code');
    await _tap(t, 'I’ve written it down');
    await _tap(t, 'Continue');
    final groups = t.widget<RecoveryEntry>(find.byType(RecoveryEntry)).indices;
    expect(groups, hasLength(2));
    final first = find.byType(TextField).first;
    await t.ensureVisible(first);
    await t.enterText(first, '7A');
    await _tap(t, label);
    expect(find.textContaining('group ${groups.first} into the first field'), findsOneWidget);
    expect(find.textContaining('group ${groups.last} into the second'), findsOneWidget);
    expect(find.byType(RecoveryCodeGrid), findsNothing);
    await _tap(t, label);
    expect(find.textContaining('Use the recovery code you just wrote down'), findsNothing);
    expect(t.widget<TextField>(first).controller!.text, '7A');
    expect(t.widget<TextField>(first).obscureText, isTrue);
    expect(vaultConfigured, isFalse);
    await _leave(t);
  });

  testWidgets('AC-V6 | unacknowledged secure window blocks even credentials', (t) async {
    await _mount(t, protected: false);
    expect(find.byType(PinPad), findsNothing);
    expect(find.byType(CaptureCompareBand), findsNothing);
    expect(vaultUnlocked, isFalse);
    await _leave(t);
  });

  testWidgets('AC-V2 | fifth wrong attempt delays access and never wipes', (t) async {
    await _mount(t);
    for (int i = 0; i < 5; i++) {
      await _submit(t, wrong: true);
    }
    expect(find.byType(LockoutCountdown), findsOneWidget);
    expect(find.byType(PinPad), findsNothing);
    expect(vaultUnlocked, isFalse);
    expect(vaultConfigured, isTrue);
    await _leave(t);
  });

  testWidgets('Q6 | Compare is available after auth only, locking removes its controls', (
    t,
  ) async {
    await _mount(t);
    expect(find.byType(CaptureCompareBand), findsNothing);
    await _submit(t);
    expect(vaultUnlocked, isTrue);
    expect(find.byType(CaptureCompareBand), findsOneWidget);
    await _tap(t, 'Compare');
    final slider = find.byType(CompareDivider);
    expect(slider, findsOneWidget);
    final divider = t.widget<CompareDivider>(slider);
    expect(divider.earlierFraction, .5);
    divider.onChanged(.493);
    await t.pump();
    expect(t.widget<CompareDivider>(slider).earlierFraction, .493);
    vaultLock();
    await t.pumpAndSettle();
    expect(find.byType(CompareControls), findsNothing);
    expect(find.byType(PinPad), findsOneWidget);
    expect(vaultUnlocked, isFalse);
    await _leave(t);
  });

  testWidgets('AC-P2 | manual camera stays idle until the shutter is used', (t) async {
    await _mount(t);
    await _submit(t);
    await _tap(t, 'Take photos');
    await _tap(t, 'Start');
    await t.pump(const Duration(seconds: 3));
    expect(find.byType(Shutter), findsOneWidget);
    expect(find.byType(QualityBreakdown), findsNothing);
    t.widget<Shutter>(find.byType(Shutter)).onCapture!();
    await t.pumpAndSettle();
    expect(find.byType(QualityBreakdown), findsOneWidget);
    vaultLock();
    await t.pumpAndSettle();
    expect(find.byType(QualityBreakdown), findsNothing);
    expect(vaultUnlocked, isFalse);
    await _leave(t);
  });

  testWidgets('Q5 | setup stage deep link cannot reveal a code', (t) async {
    await _mount(t, path: '/vault/setup/write', configured: false);
    expect(find.byType(RecoveryCodeGrid), findsNothing);
    expect(vaultConfigured, isFalse);
    expect(vaultUnlocked, isFalse);
    await _leave(t);
  });
}
