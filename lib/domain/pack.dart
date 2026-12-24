import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/repeat_rule.dart';
import 'package:daytwine/domain/routine_draft.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:daytwine/domain/slot_time.dart';
import 'package:meta/meta.dart';

/// A ready-made set of routines (R1).
@immutable
class Pack {
  const Pack({required this.id, required this.colour, required this.routines});

  factory Pack._fromJson(String id, Map<String, Object?> json) => Pack(
    id: id,
    colour: json['colour']! as String,
    routines: [
      for (final routine in json['routines']! as List)
        PackRoutine._(
          id,
          json['colour']! as String,
          routine as Map<String, Object?>,
        ),
    ],
  );

  final String id;

  /// A name from the routine colours in `design/tokens.json`.
  final String colour;
  final List<PackRoutine> routines;
}

/// Reads one of the files in `assets/packs`.
Map<String, Pack> readPacks(Map<String, Object?> json) => {
  for (final MapEntry(key: id, :value) in json.entries)
    id: Pack._fromJson(id, value! as Map<String, Object?>),
};

/// One routine of a pack, with everything already chosen.
@immutable
class PackRoutine {
  const PackRoutine._(this._pack, this._packColour, this._json);

  final String _pack;
  final String _packColour;
  final Map<String, Object?> _json;

  /// Such as `care/water`. It is saved with the routine and never changes.
  String get key => '$_pack/${_json['id']}';
  String get title => _json['title']! as String;

  /// Such as "8 glasses a day".
  String get detail => _json['detail']! as String;

  /// As in `RoutineDays.faith`.
  String? get faith => _json['faith'] as String?;
  String get colour => _json['colour'] as String? ?? _packColour;

  List<SlotTime> get slots => [
    for (final slot in _json['slots'] as List? ?? const ['any'])
      SlotTime.decode(slot as String),
  ];

  /// The routine from [today] on. It has no reminder (R13).
  RoutineDraft draft(Day today) => RoutineDraft(
    start: today,
    name: title,
    kind: TrackingKind.values.byName(_json['kind'] as String? ?? 'tick'),
    target: (_json['target'] as num? ?? 1).toDouble(),
    unit: _json['unit'] as String?,
    repeat: RepeatRule.decode(_json['repeat'] as String? ?? 'daily'),
    slots: slots,
    steps: [
      for (final step in _json['steps'] as List? ?? const <Object?>[])
        if (step case {'id': final String id, 'title': final String title})
          (id: id, title: title),
    ],
    colour: colour,
    until: switch (_json['days']) {
      final int days => today.addDays(days - 1),
      _ => null,
    },
  );
}
