import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/app_colors.dart';
import 'auth/providers/auth_provider.dart';
import 'auth/screens/login_screen.dart';
import 'ui/dashboard/screens/dashboard_screen.dart';

void main() {
  runApp(const ProviderScope(child: BoostScoreApp()));
}

class BoostScoreApp extends StatelessWidget {
  const BoostScoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BoostScore',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const AuthGate(),
    );
  }
}

class AuthGate extends ConsumerStatefulWidget {
  const AuthGate({super.key});

  @override
  ConsumerState<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends ConsumerState<AuthGate> {
  bool _initialCheckDone = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      await ref.read(authProvider.notifier).checkAuthStatus();
      if (mounted) {
        setState(() => _initialCheckDone = true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialCheckDone) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: const Center(
          child: CircularProgressIndicator(color: AppColors.primaryGold),
        ),
      );
    }

    final authState = ref.watch(authProvider);

    if (authState.status == AuthStatus.authenticated) {
      return const DashboardScreen();
    }

    return const LoginScreen();
  }
}
