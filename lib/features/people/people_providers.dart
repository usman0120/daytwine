import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/core/named_zone.dart';
import 'package:daytwine/data/milestone_store.dart';
import 'package:daytwine/data/own_space.dart';
import 'package:daytwine/data/people_store.dart';
import 'package:daytwine/data/routine_days.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/local_time.dart';
import 'package:daytwine/domain/sky.dart';
import 'package:daytwine/domain/together.dart';
import 'package:daytwine/features/prayer/cities.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One plan, or null when it has ended.
// The type of a family is long and says nothing new.
// ignore: specify_nonobvious_property_types
final planProvider = Provider.autoDispose.family<Plan?, String>(
  (ref, id) =>
      ref.watch(plansProvider).value?.where((p) => p.id == id).firstOrNull,
);

/// Where the routines are that nobody else sees.
final FutureProvider<String> ownSpaceProvider =
    FutureProvider.autoDispose<String>((ref) {
      final db = ref.watch(databaseProvider);
      return db.transaction(() => ownSpace(db));
    });

/// The day and the time where someone else is.
typedef TheirClock = ({Day today, int minute, ZoneRules zone});

// The type of a family is long and says nothing new.
// ignore: specify_nonobvious_property_types
final theirClockProvider = Provider.autoDispose.family<TheirClock, String>((
  ref,
  id,
) {
  final zoneName = ref.watch(planProvider(id))?.zone;
  final zone = zoneName == null
      ? ref.watch(phoneZoneProvider)
      : NamedZone(zoneName);
  final now = ref.watch(nowProvider);
  final today = dayAt(now, zone);
  return (today: today, minute: minutesInto(today, now, zone), zone: zone);
});

typedef PlanRange = ({String space, Day from, Day to, Day today});

/// The routines of one plan. A day that has not arrived yet is unknown, not
/// missed (S8).
// The type of a family is long and says nothing new.
// ignore: specify_nonobvious_property_types
final planRoutinesProvider = StreamProvider.autoDispose
    .family<List<RoutineDays>, PlanRange>((ref, range) {
      final plan = ref.watch(planProvider(range.space));
      final arrived = plan?.syncedAt;
      return watchRoutineDays(
        ref.watch(databaseProvider),
        space: range.space,
        from: range.from,
        to: range.to,
        today: range.today,
        // A child's own phone is this one.
        knownBefore: plan != null && plan.isChild && plan.zone == null
            ? null
            : arrived == null
            ? range.from
            : dayAt(arrived, ref.watch(theirClockProvider(range.space)).zone),
      );
    });

/// What this person and the one of the plan both do, the most days first.
// The type of a family is long and says nothing new.
// ignore: specify_nonobvious_property_types
final togetherProvider = StreamProvider.autoDispose
    .family<List<Together>, String>((ref, id) {
      final plans = ref.watch(plansProvider).value ?? const [];
      final pair = plans.where((p) => p.id == id).firstOrNull?.pairId;
      final mine = plans
          .where((p) => p.role == PlanRole.doer && p.pairId == pair)
          .firstOrNull;
      if (pair == null || mine == null) return Stream.value(const []);
      final myToday = ref.watch(todayProvider);
      final theirToday = ref.watch(
        theirClockProvider(id).select((c) => c.today),
      );
      final db = ref.watch(databaseProvider);
      return watchRoutineDays(
        db,
        space: id,
        from: theirToday,
        to: theirToday,
        today: theirToday,
      ).asyncMap(
        (_) => readTogether(
          db,
          mine: mine.id,
          theirs: id,
          myToday: myToday,
          theirToday: theirToday,
        ),
      );
    });

/// The city a time zone is named after, in Urdu when the list has it.
// The type of a family is long and says nothing new.
// ignore: specify_nonobvious_property_types
final _urduPlaceProvider = FutureProvider.autoDispose.family<String?, String>((
  ref,
  zone,
) async {
  final cities = await ref.watch(cityListProvider.future);
  return cities.ofZone(zone)?.urduName;
});

/// Such as "Karachi" for `Asia/Karachi`. Only the zone is known of other
/// people, never where they are.
String placeOfZone(WidgetRef ref, AppText text, String zone) {
  final name = zone.split('/').last.replaceAll('_', ' ');
  return text.localeName == 'ur'
      ? ref.watch(_urduPlaceProvider(zone)).value ?? name
      : name;
}

/// Where the person is: their own city, or the one of the phone's zone.
String myPlace(WidgetRef ref, AppText text) {
  final city = ref.watch(prayerSettingsProvider).city;
  if (city != null) return city.nameIn(text.localeName);
  final zone = ref.watch(zoneNameProvider).value;
  return zone == null ? '' : placeOfZone(ref, text, zone);
}

/// Another person's sky follows a fixed day, because nobody knows their city.
Sky skyAt(int minute) => Sky.at(minute);

extension PlansOfMine on Iterable<Plan> {
  /// The people this person helps, and those who were asked.
  Iterable<Plan> get helped => where((p) => p.role != PlanRole.doer);

  /// The plans in which others see this person.
  Iterable<Plan> get ofMine => where((p) => p.role == PlanRole.doer);

  /// The plans that a daily update can go to.
  Iterable<Plan> get readers => ofMine.where((p) => p.helpers.isNotEmpty);
}

/// Everyone who sees a plan, such as "Ammi, Sara".
String helpersOf(AppText text, Plan plan) =>
    plan.helpers.map((h) => h.name).join(text.listComma);

/// The name of someone in any plan.
String nameOf(Iterable<Plan> plans, String? space, String? uid) {
  for (final plan in plans) {
    if (plan.id != space) continue;
    if (plan.doerUid == uid && plan.role != PlanRole.doer) return plan.name;
    for (final member in plan.members) {
      if (member.uid == uid) return member.name;
    }
  }
  return '';
}
