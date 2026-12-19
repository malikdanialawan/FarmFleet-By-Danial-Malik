import 'package:farmfleet/core/l10n/locale_provider.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class SplashPlaceholderScreen extends StatelessWidget {
  const SplashPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: Align(
        alignment: AlignmentDirectional.center,
        child: Text(l10n.splashTitle),
      ),
    );
  }
}

class LanguagePickPlaceholderScreen extends ConsumerWidget {
  const LanguagePickPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.languagePickTitle)),
      body: Align(
        alignment: AlignmentDirectional.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SizedBox(
              height: 52,
              child: FilledButton(
                onPressed: () {
                  ref
                      .read(localeProvider.notifier)
                      .setLocale(const Locale('en'));
                },
                child: Text(l10n.english),
              ),
            ),
            SizedBox(
              height: 52,
              child: OutlinedButton(
                onPressed: () {
                  ref
                      .read(localeProvider.notifier)
                      .setLocale(const Locale('ur'));
                },
                child: Text(l10n.urdu),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class WelcomePlaceholderScreen extends StatelessWidget {
  const WelcomePlaceholderScreen({
    required this.languageRoute,
    required this.loginRoute,
    super.key,
  });

  final String languageRoute;
  final String loginRoute;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appName)),
      body: Align(
        alignment: AlignmentDirectional.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(l10n.welcome),
            SizedBox(
              height: 52,
              child: FilledButton(
                onPressed: () => context.push(loginRoute),
                child: Text(l10n.login),
              ),
            ),
            SizedBox(
              height: 52,
              child: TextButton(
                onPressed: () => context.push(languageRoute),
                child: Text(l10n.language),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LoginPlaceholderScreen extends StatelessWidget {
  const LoginPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.login)),
      body: Align(
        alignment: AlignmentDirectional.center,
        child: Text(l10n.login),
      ),
    );
  }
}

class RenterHomePlaceholderScreen extends StatelessWidget {
  const RenterHomePlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.renterHomeTitle)),
      body: Align(
        alignment: AlignmentDirectional.center,
        child: Text(l10n.renterHomeTitle),
      ),
    );
  }
}

class OwnerHomePlaceholderScreen extends StatelessWidget {
  const OwnerHomePlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.ownerHomeTitle)),
      body: Align(
        alignment: AlignmentDirectional.center,
        child: Text(l10n.ownerHomeTitle),
      ),
    );
  }
}

class AdminHomePlaceholderScreen extends StatelessWidget {
  const AdminHomePlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.adminHomeTitle)),
      body: Align(
        alignment: AlignmentDirectional.center,
        child: Text(l10n.adminHomeTitle),
      ),
    );
  }
}
