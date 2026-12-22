import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(PigeonOptions(
  dartOut: 'lib/data/core_api.g.dart',
  kotlinOut: 'android/app/src/main/kotlin/dev/quietlight/glowlog/CoreApi.g.kt',
  kotlinOptions: KotlinOptions(package: 'dev.quietlight.glowlog'),
  dartPackageName: 'glowlog',
))
class CoreLease {
  CoreLease({required this.version, required this.path, required this.secret, required this.zone});
  int version;
  String path;
  Uint8List secret;
  String zone;
}

@HostApi()
abstract class CoreHost {
  @async
  CoreLease open(int version);
  String zone();
}
