import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/login_screen.dart';
import 'features/shell/main_shell.dart';
import 'providers/app_state.dart';
import 'shared/widgets/loading_screen.dart';

class DreasAdornmentsApp extends StatelessWidget {
  const DreasAdornmentsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppState()..initialize(),
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const _AppRoot(),
      ),
    );
  }
}

class _AppRoot extends StatelessWidget {
  const _AppRoot();

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        if (state.isLoading && !state.isReady) {
          return const LoadingScreen();
        }

        if (state.error != null) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Something went wrong:\n${state.error}'),
              ),
            ),
          );
        }

        if (!state.isLoggedIn) {
          return const LoginScreen();
        }

        return const MainShell();
      },
    );
  }
}
