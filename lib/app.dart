import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:orbit_investment_tracker/core/constants/app_strings.dart';
import 'package:orbit_investment_tracker/core/di/injection_container.dart';
import 'package:orbit_investment_tracker/core/theme/app_theme.dart';
import 'package:orbit_investment_tracker/core/theme/theme_cubit.dart';
import 'package:orbit_investment_tracker/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:orbit_investment_tracker/features/auth/presentation/bloc/auth_event.dart';
import 'package:orbit_investment_tracker/features/auth/presentation/bloc/auth_state.dart';
import 'package:orbit_investment_tracker/features/auth/presentation/pages/login_page.dart';
import 'package:orbit_investment_tracker/features/shell/presentation/pages/main_shell_page.dart';

class OrbitApp extends StatelessWidget {
  const OrbitApp({super.key, this.authBlocOverride});

  final AuthBloc? authBlocOverride;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<ThemeCubit>()),
        BlocProvider(
          create: (_) =>
              authBlocOverride ?? (sl<AuthBloc>()..add(const AuthCheckRequested())),
        ),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp(
            title: AppStrings.appTitle,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeMode,
            home: const _AuthGate(),
          );
        },
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is AuthInitial || state is AuthChecking) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (state is AuthAuthenticated) {
          return const MainShellPage();
        }
        return const LoginPage();
      },
    );
  }
}
