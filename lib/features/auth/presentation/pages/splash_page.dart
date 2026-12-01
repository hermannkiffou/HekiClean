import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/widgets.dart';

import '../providers/auth_providers.dart';

class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> {
  @override
  void initState() {
    super.initState();
    final auth = ref.read(authControllerProvider.notifier);
    Future<void>.delayed(const Duration(milliseconds: 1600), () async {
      if (!mounted) return;
      final user = await auth.restoreSession();
      if (!mounted) return;
      context.go(user == null ? AppRoutes.onboarding : AppRoutes.home);
    });
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOut,
          builder: (context, value, child) => Opacity(
            opacity: value,
            child: Transform.translate(
              offset: Offset(0, 16 * (1 - value)),
              child: child,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              HekiLogo(size: 136, light: isDark),
              const SizedBox(height: 24),
              Text('Heki Clean', style: text.displayMedium),
              const SizedBox(height: 6),
              Text('Le pressing qui vient à vous.', style: text.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}
