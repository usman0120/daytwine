import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meta/meta.dart';

/// The version in `pubspec.yaml`. A test keeps the two the same.
const appVersion = '0.1.0';

/// Where people can reach the maker. Empty until the owner fills it in: those
/// rows stay pale, and the release check fails.
@immutable
class AppFacts {
  const AppFacts({this.supportEmail = '', this.website = '', this.store = ''});

  final String supportEmail;
  final String website;

  /// The page on Google Play, once there is one.
  final String store;
}

final appFactsProvider = Provider<AppFacts>((ref) => const AppFacts());
