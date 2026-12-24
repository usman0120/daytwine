import 'package:daytwine/domain/excuse.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('keeps a ready reason and a few words', () {
    final reason = Reason(kind: ReasonKind.busy, words: ' Guests ');
    expect(reason.words, 'Guests');
    expect(Reason.fromJson(reason.toJson()), reason);
  });

  test('both parts are optional', () {
    expect(Reason(words: '  ').isEmpty, isTrue);
    expect(Reason(words: 'x').isEmpty, isFalse);
    expect(Reason(kind: ReasonKind.other).isEmpty, isFalse);
  });

  test('a reason from a newer version does not break this one', () {
    expect(Reason.fromJson(const {'kind': 'snow', 'words': 'a'}).words, 'a');
  });

  test('has a size limit', () {
    expect(() => Reason(words: 'a' * 141), throwsArgumentError);
  });
}
