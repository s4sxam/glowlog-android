import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// This build follows the repository's public Android test releases, including
/// pre-releases. Drafts and other repositories are never update sources.
const _repository = 's4sxam/glowlog-android';
final _tag = RegExp(r'^v(0|[1-9]\d{0,8})\.(0|[1-9]\d{0,8})\.(0|[1-9]\d{0,8})$');
final _assetName = RegExp(r'^[A-Za-z0-9][A-Za-z0-9._-]{0,159}\.apk$');
final _digest = RegExp(r'^sha256:[0-9a-f]{64}$');

class AndroidRelease {
  const AndroidRelease({
    required this.version,
    required this.url,
    required this.sha256,
    required this.size,
    required this.preview,
  });
  final String version, url, sha256;
  final int size;
  final bool preview;
  Map<String, Object> get arguments => {
    'url': url,
    'version': version,
    'sha256': sha256,
    'size': size,
  };
}

int _compareVersions(String a, String b) {
  final left = a.split('.'), right = b.split('.');
  for (int index = 0; index < 3; index++) {
    final order = int.parse(left[index]).compareTo(int.parse(right[index]));
    if (order != 0) return order;
  }
  return 0;
}

AndroidRelease? newestAndroidRelease(String installed, Object? releases) {
  if (!_tag.hasMatch('v$installed') || releases is! List) {
    throw const FormatException('Invalid release metadata');
  }
  AndroidRelease? best;
  var incomplete = false;
  for (final release in releases) {
    if (release is! Map || release['draft'] != false) continue;
    final tag = release['tag_name'];
    if (tag is! String || !_tag.hasMatch(tag)) continue;
    final version = tag.substring(1);
    if (_compareVersions(version, best?.version ?? installed) <= 0) continue;
    final assets = release['assets'];
    if (assets is! List) continue;
    // A single universal APK is required. Never guess between split builds.
    final apks = assets
        .whereType<Map>()
        .where((a) => a['name'] is String && _assetName.hasMatch(a['name']))
        .toList();
    if (apks.isEmpty) continue;
    final asset = apks.first;
    final name = asset['name'];
    final size = asset['size'];
    final digest = asset['digest'];
    final url = 'https://github.com/$_repository/releases/download/$tag/$name';
    if (apks.length != 1 ||
        asset['state'] != 'uploaded' ||
        asset['browser_download_url'] != url ||
        size is! int ||
        size <= 0 ||
        size > 200 * 1024 * 1024 ||
        digest is! String ||
        !_digest.hasMatch(digest)) {
      incomplete = true;
      continue;
    }
    best = AndroidRelease(
      version: version,
      url: url,
      sha256: digest.substring(7),
      size: size,
      preview: release['prerelease'] == true,
    );
  }
  if (best == null && incomplete) throw const FormatException('Incomplete APK');
  return best;
}

/// Only this fixed public URL receives a request. No journal, account,
/// device identifier or installed version is sent.
Future<Object?> _githubReleases() async {
  final client = HttpClient()
    ..userAgent = 'GlowLog-Android'
    ..connectionTimeout = const Duration(seconds: 6);
  Future<Object?> read() async {
    final request = await client.getUrl(
      Uri.https('api.github.com', '/repos/$_repository/releases', {'per_page': '20'}),
    );
    request.followRedirects = false;
    request.headers.set('Accept', 'application/vnd.github+json');
    final response = await request.close();
    if (response.statusCode != HttpStatus.ok) throw const HttpException('Check unavailable');
    final bytes = <int>[];
    await for (final chunk in response) {
      if (bytes.length + chunk.length > 2 * 1024 * 1024) {
        throw const FormatException('Oversized release metadata');
      }
      bytes.addAll(chunk);
    }
    return jsonDecode(utf8.decode(bytes));
  }

  try {
    return await read().timeout(const Duration(seconds: 12));
  } finally {
    client.close(force: true);
  }
}

class ReleaseFeed {
  ReleaseFeed({Future<Object?> Function()? fetch}) : _fetch = fetch ?? _githubReleases;
  final Future<Object?> Function() _fetch;
  Future<AndroidRelease?>? _checking;
  DateTime? _checked;
  Duration _interval = Duration.zero;
  AndroidRelease? _cached;

  Future<AndroidRelease?> check(String installed, DateTime now, {bool manual = false}) {
    final current = _checking;
    if (current != null) return current;
    final last = _checked;
    if (!manual && last != null && !now.isBefore(last) && now.difference(last) < _interval) {
      return Future.value(_cached);
    }
    _checked = now;
    _interval = const Duration(minutes: 15);
    _cached = null;
    return _checking = Future.sync(_fetch)
        .then((json) {
          _cached = newestAndroidRelease(installed, json);
          _interval = const Duration(hours: 4);
          return _cached;
        })
        .whenComplete(() => _checking = null);
  }
}
