import 'dart:math';

/// The codes of invites, such as `K7M4-QX92-TB` (S1). Letters and digits that
/// look alike are left out.
abstract final class InviteCode {
  static const _letters = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  static const length = 10;

  /// Ten letters of 32: nobody can guess one within its seven days.
  static String make([Random? random]) {
    final from = random ?? Random.secure();
    return String.fromCharCodes([
      for (var i = 0; i < length; i++)
        _letters.codeUnitAt(from.nextInt(_letters.length)),
    ]);
  }

  /// `K7M4-QX92-TB`, easier to read out loud.
  static String pretty(String code) => [
    for (var i = 0; i < code.length; i += 4)
      code.substring(i, min(i + 4, code.length)),
  ].join('-');

  /// Reads what a person typed, or a whole link. Null when it cannot be one.
  static String? tryParse(String typed) {
    final last = typed.trim().split('/').last.split('?').first;
    final code = last.toUpperCase().replaceAll(RegExp(r'[\s\-–—]'), '');
    return code.length == length &&
            code.split('').every((letter) => _letters.contains(letter))
        ? code
        : null;
  }

  static const _site = 'https://daytwine-app.web.app';

  /// It opens the app, or a page that explains the invite.
  static Uri link(String code) => Uri.parse('$_site/i/$code');
}
