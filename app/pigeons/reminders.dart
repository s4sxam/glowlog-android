import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(PigeonOptions(
  dartOut: 'lib/reminder_api.g.dart',
  kotlinOut:
      'android/app/src/main/kotlin/dev/quietlight/glowlog/ReminderApi.g.kt',
  kotlinOptions: KotlinOptions(package: 'dev.quietlight.glowlog.delivery'),
  dartPackageName: 'glowlog',
))
enum ReminderOperation {
  status, project, request, openExact, openNotifications, openChannel,
  openBattery, sendTest, acknowledge, clear, prepare, abort
}

enum ReminderKind { routine, combined, photoDay, weekly, patch, timer }
enum ReminderAction { start, skip, reports, vault, today, health }
enum ReminderTest { none, pending, onTime, late, failed, uncertain }

class ReminderJob {
  ReminderJob({
    required this.key, required this.kind, required this.day,
    required this.generation, required this.minute, required this.snooze,
    required this.elapsedDeadline, required this.boot,
  });
  String key;
  ReminderKind kind;
  int day;
  int generation;
  int minute;
  int snooze;
  int elapsedDeadline;
  int boot;
}

class ReminderPlan {
  ReminderPlan({
    required this.today, required this.budget, required this.follow,
    required this.quiet, required this.quietStart, required this.quietEnd,
    required this.jobs,
  });
  int today;
  int budget;
  bool follow;
  bool quiet;
  int quietStart;
  int quietEnd;
  List<ReminderJob> jobs;
}

class ReminderCommand {
  ReminderCommand({
    required this.version, required this.operation, this.plan,
    this.receipt, required this.routes,
  });
  int version;
  ReminderOperation operation;
  ReminderPlan? plan;
  String? receipt;
  List<String> routes;
}

class ReminderEntry {
  ReminderEntry({
    required this.receipt, required this.action, required this.day,
    required this.generation, required this.route,
  });
  String receipt;
  ReminderAction action;
  int day;
  int generation;
  int route;
}

class ReminderStatus {
  ReminderStatus({
    required this.version, required this.notifications, required this.channel,
    required this.timers, required this.exact, required this.restricted,
    required this.saver, required this.spent, required this.boot,
    required this.elapsed, required this.test, required this.testSeconds,
    required this.entry, required this.repair, required this.pending,
    required this.onTime, required this.late, required this.missed,
    required this.blocked, required this.unknown,
  });
  int version;
  bool notifications;
  bool channel;
  bool timers;
  bool exact;
  bool restricted;
  bool saver;
  int spent;
  int boot;
  int elapsed;
  ReminderTest test;
  int testSeconds;
  ReminderEntry? entry;
  bool repair;
  bool pending;
  int onTime;
  int late;
  int missed;
  int blocked;
  int unknown;
}

@HostApi()
abstract class ReminderHost {
  @async
  ReminderStatus execute(ReminderCommand command);
}

@FlutterApi()
abstract class ReminderEvents {
  void changed();
}
