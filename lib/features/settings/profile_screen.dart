import 'dart:async';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/notice.dart';
import 'package:daytwine/data/remote/account_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The person's name, and leaving (`profile`, X3).
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _name = TextEditingController();
  bool _wasTouched = false;
  bool _isLeaving = false;

  @override
  void initState() {
    super.initState();
    ref.listenManual(accountProvider, (_, next) {
      // The name may also arrive from another phone.
      if (next.value case final account? when !_wasTouched) {
        _name.text = account.name;
      }
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _leave() async {
    final text = AppText.of(context);
    final router = GoRouter.of(context);
    setState(() => _isLeaving = true);
    await ref.read(accountWorkProvider).leave();
    if (!mounted) return;
    showNotice(context, text.signedOutYouCanKeepUsingThe);
    router.go('/settings');
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final account = ref.watch(accountProvider).value;
    final city = ref.watch(prayerSettingsProvider).city;
    final zone = ref.watch(zoneNameProvider).value;
    return AppPage(
      title: text.profile,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          AppField(
            label: text.name,
            controller: _name,
            maxLength: Account.nameLength,
            onChanged: (name) {
              _wasTouched = true;
              unawaited(ref.read(accountWorkProvider).rename(name.trim()));
            },
          ),
          Text(
            text.thisIsTheNamePeopleYouShare,
            style: context.sizes.body.copyWith(color: context.palette.quiet),
          ),
          RowGroup([
            RowEntry(
              icon: AppIcon.person,
              title: text.email,
              detail: account?.way == SignInWay.google
                  ? text.signedInWithGoogle
                  : account?.email,
              isInfo: true,
            ),
            RowEntry(
              icon: AppIcon.globe,
              title: text.homeCity,
              detail: city == null
                  ? text.chooseACity
                  : text.localeName == 'ur'
                  ? city.urduName
                  : city.name,
              onTap: () => context.push('/settings/prays'),
            ),
            RowEntry(
              icon: AppIcon.clock,
              title: text.timeZone,
              detail: zone == null
                  ? text.followsThisPhone
                  : text.zoneFollowsPhone(zone),
              onTap: () => context.push('/settings/langs'),
            ),
          ]),
          RowGroup([
            RowEntry(
              icon: AppIcon.signOut,
              title: text.signOut,
              detail: text.yourDataStaysOnThisPhone,
              onTap: _isLeaving ? null : () => unawaited(_leave()),
            ),
            RowEntry(
              icon: AppIcon.archive,
              title: text.deleteAccount,
              detail: text.removesYourAccountAndSyncedData,
              danger: true,
              onTap: _isLeaving ? null : () => context.push('/settings/del1'),
            ),
          ]),
        ],
      ),
    );
  }
}
