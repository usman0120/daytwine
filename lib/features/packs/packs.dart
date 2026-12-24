import 'dart:convert';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/domain/pack.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// The type of a family is long and says nothing new.
// ignore: specify_nonobvious_property_types
final _packsProvider = FutureProvider.family<Map<String, Pack>, String>(
  (ref, language) async => readPacks(
    jsonDecode(await rootBundle.loadString('assets/packs/packs_$language.json'))
        as Map<String, Object?>,
  ),
);

/// The packs in the language of the screen, or null while they are read.
Map<String, Pack>? watchPacks(BuildContext context, WidgetRef ref) => ref
    .watch(_packsProvider(AppText.of(context).localeName == 'ur' ? 'ur' : 'en'))
    .value;

/// Which pack routines the person already does.
final usedPackKeysProvider = StreamProvider<Set<String>>(
  (ref) => ref.watch(routineStoreProvider).watchPackKeys(),
);

/// The seven packs in order, with a name and a few words.
List<({String id, String name, String detail})> packList(AppText text) => [
  (id: 'care', name: text.everydayCare, detail: text.brushBathWaterMeals),
  (id: 'move', name: text.moveAndRest, detail: text.walkExerciseStretchSleep),
  (id: 'study', name: text.study, detail: text.focusTimeRevisionReading),
  (id: 'muslim', name: text.muslimPrayer, detail: text.fivePrayersQuranFasting),
  (
    id: 'reflect',
    name: text.prayerAndReflection,
    detail: text.yourOwnFaithOrQuietTime,
  ),
  (id: 'child', name: text.forAChild, detail: text.pictureStepsOnYourPhone),
  (id: 'parent', name: text.forAParent, detail: text.walkWaterMedicineACall),
];
