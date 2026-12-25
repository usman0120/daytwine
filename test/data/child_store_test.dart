import 'package:daytwine/data/child_store.dart';
import 'package:daytwine/data/routine_days.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/day_judge.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/sample_child.dart';
import '../support/sample_day.dart';
import 'helpers.dart';

void main() {
  test("a child's mark counts only once a parent confirmed it (S13)", () async {
    final db = openTestDatabase();
    final space = await addSampleChild(db);
    final today = Day(2027, 1, 26);
    final store = ChildStore(
      db,
      clock: SampleClock(),
      zoneName: () async => 'Asia/Riyadh',
    );
    Future<DayStatus> morning() async =>
        (await readRoutineDays(
              db,
              from: today,
              to: today,
              today: today,
              space: space,
            ))
            .firstWhere((r) => r.colour == 'gold')
            .judge
            .resultOn(today)
            .slots
            .first
            .status;
    Future<List<ChildMark>> marks() async =>
        await store.watchMarks(space, from: today).first;

    expect(await morning(), isNot(DayStatus.done));
    await store.confirm(await marks());
    expect(await morning(), DayStatus.done);
    await store.unconfirm((await marks()).firstWhere((m) => m.isConfirmed));
    expect(await morning(), isNot(DayStatus.done));
  });
}
