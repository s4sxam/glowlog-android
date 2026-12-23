import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glowlog/data/updates.dart';
import 'package:glowlog/main.dart';
import 'package:material_ui/material_ui.dart';

const _host = MethodChannel('dev.quietlight.glowlog/host');
final _popup = find.byKey(const ValueKey('update-dialog'));

Map<String, dynamic> _release(String version, {bool draft = false, bool preview = true}) {
  final name = 'GlowLog-$version-Android-Test.apk';
  return {
    'draft': draft,
    'prerelease': preview,
    'tag_name': 'v$version',
    'assets': [
      <String, dynamic>{
        'name': name,
        'size': 56690475,
        'state': 'uploaded',
        'digest': 'sha256:' + 'a' * 64,
        'browser_download_url':
            'https://github.com/s4sxam/glowlog-android/releases/download/v$version/$name',
      },
    ],
  };
}

Log _log() {
  final g = sampleLog()..installedVersion = (name: '1.0.2', code: 3);
  for (final o in g.occurrences) {
    o.started = false;
  }
  return g;
}

Future<void> _mount(
  WidgetTester t,
  Log g,
  ReleaseFeed feed, {
  String path = '/today',
  bool large = false,
}) async {
  final size = large ? const Size(320, 568) : const Size(390, 844);
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = size;
  addTearDown(t.view.resetPhysicalSize);
  addTearDown(t.view.resetDevicePixelRatio);
  addTearDown(g.dispose);
  await t.pumpWidget(
    ProviderScope(
      child: GlowApp(
        fixture: g,
        releaseFeed: feed,
        initial: path,
        media: MediaQueryData(
          size: size,
          disableAnimations: true,
          textScaler: TextScaler.linear(large ? 2 : 1),
        ),
      ),
    ),
  );
  await t.pumpAndSettle();
}

Future<void> _tap(WidgetTester t, String label) async {
  final target = find.text(label).last;
  await t.ensureVisible(target);
  await t.pumpAndSettle();
  await t.tap(target);
  await t.pumpAndSettle();
}

void main() {
  testWidgets('Welcome does not request release metadata before onboarding', (t) async {
    var requests = 0;
    await _mount(
      t,
      Log()..installedVersion = (name: '1.0.2', code: 3),
      ReleaseFeed(
        fetch: () async {
          requests++;
          return [_release('1.0.3')];
        },
      ),
      path: '/onboarding/welcome',
    );
    expect(requests, 0);
    expect(_popup, findsNothing);
  });

  testWidgets('Cancel stops a pending download and ignores a late installer reply', (t) async {
    final messenger = t.binding.defaultBinaryMessenger;
    final download = Completer<String>();
    var stops = 0;
    messenger.setMockMethodCallHandler(_host, (call) async {
      switch (call.method) {
        case 'canInstallUpdate':
          return true;
        case 'installUpdate':
          return download.future;
        case 'cancelUpdate':
          stops++;
          return true;
      }
      return false;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(_host, null));
    await _mount(t, _log(), ReleaseFeed(fetch: () async => [_release('1.0.3')]));
    await _tap(t, 'Update');
    await _tap(t, 'Cancel update');
    expect(stops, 1);
    download.complete('cancelled');
    await t.pumpAndSettle();
    expect(_popup, findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('A later upload can prompt even when an earlier version was deferred', (t) async {
    final log = _log();
    log.deferredUpdate = '1.0.3';
    log.updateDeferredAt = log.now;
    await _mount(t, log, ReleaseFeed(fetch: () async => [_release('1.0.4')]));
    expect(_popup, findsOneWidget);
    await _tap(t, 'Later');
    expect(log.deferredUpdate, '1.0.4');
  });

  test('Use numeric release versions, including published test releases, never drafts', () {
    final update = newestAndroidRelease('1.0.9', [
      _release('1.0.8'),
      _release('1.0.11'),
      _release('2.0.0', draft: true),
      _release('1.0.10'),
      _release('1.0.12')..['assets'] = [],
      _release('preview-1'),
      _release('1.0.9'),
    ])!;
    expect(update.version, '1.0.11');
    expect(update.preview, isTrue);
    expect(update.sha256, 'a' * 64);
    expect(newestAndroidRelease('1.0.11', [_release('1.0.11'), _release('1.0.9')]), isNull);
    expect(
      newestAndroidRelease('1.0.2', [_release('1.1.0', preview: false)])!.preview,
      isFalse,
    );
  });

  test('Incomplete, off-repository or ambiguous APKs never reach the installer', () {
    for (final change in <Map<String, dynamic>>[
      {
        'browser_download_url':
            'https://github.com/other/repo/releases/download/v2.0.0/new.apk',
      },
      {'browser_download_url': 'http://example.org/update.apk'},
      {'name': '../file.apk', 'digest': null},
      {'size': 0},
      {'size': 209715201},
      {'state': 'starter'},
      {'digest': 'sha256:abc'},
    ]) {
      final item = _release('2.0.0');
      (item['assets'][0] as Map).addAll(change);
      if (change.containsKey('name')) {
        expect(newestAndroidRelease('1.0.2', [item]), isNull);
      } else {
        expect(() => newestAndroidRelease('1.0.2', [item]), throwsFormatException);
      }
    }
    final multiple = _release('1.0.3');
    multiple['assets'].add(multiple['assets'][0]);
    expect(() => newestAndroidRelease('1.0.2', [multiple]), throwsFormatException);
  });

  test('Checks coalesce, throttle background lookups and allow an explicit retry', () async {
    var count = 0;
    final feed = ReleaseFeed(
      fetch: () async {
        count++;
        return [_release('1.0.3')];
      },
    );
    final now = DateTime(2026, 12, 23);
    final first = feed.check('1.0.2', now);
    expect(feed.check('1.0.2', now), same(first));
    await first;
    await feed.check('1.0.2', now.add(const Duration(hours: 1)));
    expect(count, 1);
    await feed.check('1.0.2', now.add(const Duration(hours: 5)));
    await feed.check('1.0.2', now.add(const Duration(hours: 5)), manual: true);
    expect(count, 3);
  });

  testWidgets('An update prompt waits for consent, Later survives resume and minute ticks', (
    t,
  ) async {
    final g = _log();
    var checks = 0;
    await _mount(
      t,
      g,
      ReleaseFeed(
        fetch: () async {
          checks++;
          return [_release('1.0.3')];
        },
      ),
      large: true,
    );
    expect(_popup, findsOneWidget);
    expect(find.textContaining('1.0.3'), findsOneWidget);
    await _tap(t, 'Later');
    expect(g.deferredUpdate, '1.0.3');
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    g.tick(minuteOnly: true);
    await t.pumpAndSettle();
    expect(_popup, findsNothing);
    expect(checks, 1);
    expect(t.takeException(), isNull);
  });

  testWidgets('No automatic checks before setup, when disabled or during a routine', (t) async {
    var checks = 0;
    final g = _log()..autoUpdates = false;
    await _mount(
      t,
      g,
      ReleaseFeed(
        fetch: () async {
          checks++;
          return [];
        },
      ),
    );
    g.autoUpdates = true;
    g.occurrences.first.started = true;
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pumpAndSettle();
    expect(checks, 0);
  });

  testWidgets('Manual retry works offline and respects disabled automatic checks', (t) async {
    final g = _log()..autoUpdates = false;
    var attempts = 0;
    await _mount(
      t,
      g,
      ReleaseFeed(
        fetch: () async {
          if (attempts++ == 0) throw const SocketException('offline');
          return [_release('1.0.2')];
        },
      ),
      path: '/more/about',
    );
    await _tap(t, 'Check for updates');
    expect(find.textContaining('Couldn’t reach GitHub'), findsOneWidget);
    await _tap(t, 'Check for updates');
    expect(find.text('You’re up to date.'), findsOneWidget);
    expect(g.autoUpdates, isFalse);
  });

  testWidgets('Wait for permission and check signed metadata on retry', (t) async {
    bool allowed = false;
    final calls = <String>[];
    final messenger = t.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(_host, (call) async {
      calls.add(call.method);
      switch (call.method) {
        case 'canInstallUpdate':
          return allowed;
        case 'updateSettings':
          allowed = true;
          return true;
        case 'installUpdate':
          expect(call.arguments['version'], '1.0.3');
          expect(call.arguments['sha256'], 'a' * 64);
          return 'invalid';
      }
      return false;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(_host, null));
    await _mount(t, _log(), ReleaseFeed(fetch: () async => [_release('1.0.3')]));
    expect(calls, isNot(contains('installUpdate')));
    await _tap(t, 'Update');
    expect(find.text('Open settings'), findsOneWidget);
    expect(calls, isNot(contains('installUpdate')));
    await _tap(t, 'Open settings');
    await _tap(t, 'Update');
    expect(find.textContaining('couldn’t verify'), findsOneWidget);
    await _tap(t, 'Close');
    expect(_popup, findsNothing);
  });

  testWidgets('Leaving the foreground during a lookup suppresses dialogs', (t) async {
    final completer = Completer<Object?>();
    await _mount(t, _log(), ReleaseFeed(fetch: () => completer.future));
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    completer.complete([_release('1.0.3')]);
    await t.pumpAndSettle();
    expect(_popup, findsNothing);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pumpAndSettle();
    expect(_popup, findsOneWidget);
    await _tap(t, 'Later');
  });
}
