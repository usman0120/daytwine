import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meta/meta.dart';

/// The version in `pubspec.yaml`. A test keeps the two the same.
const appVersion = '0.1.0';

/// Who runs the app, and how to reach them. Empty until the owner fills it in:
/// those rows stay pale, and the release check fails. `tool/build_site.py`
/// reads the words from here too.
@immutable
class AppFacts {
  const AppFacts({
    this.supportEmail = '',
    this.website = '',
    this.store = '',
    // Not a secret: every copy of the app carries it.
    this.googleClientId = '500792675926-eb4j40bll5sdns0h7va0ga5h5nr6dtqq.apps.googleusercontent.com',
    this.operator = '',
    this.address = '',
    this.country = '',
    this.legalDate = '',
    this.reportsKept = '',
  });

  final String supportEmail;
  final String website;

  /// The page on Google Play, once there is one.
  final String store;

  /// The web client of the Firebase project. Google sign-in shows once it is
  /// here and switched on in the console.
  final String googleClientId;

  /// The legal name of the person or company behind the app.
  final String operator;
  final String address;

  /// Whose law the terms follow.
  final String country;

  /// When the legal pages were approved, such as `1 March 2027`.
  final String legalDate;

  /// How long reports about people are kept, such as `12 months`.
  final String reportsKept;

  /// Puts the facts into a legal text. What is unknown stays in brackets.
  String fill(String legal) =>
      {
        '[YOUR SUPPORT EMAIL]': supportEmail,
        '[YOUR NAME OR COMPANY]': operator,
        '[LEGAL NAME]': operator,
        '[ADDRESS]': address,
        '[YOUR COUNTRY]': country,
        '[DATE]': legalDate,
        '[PERIOD]': reportsKept,
      }.entries.fold(
        legal,
        (text, fact) =>
            fact.value.isEmpty ? text : text.replaceAll(fact.key, fact.value),
      );
}

final appFactsProvider = Provider<AppFacts>((ref) => const AppFacts());
