import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:orbit_investment_tracker/core/constants/app_strings.dart';
import 'package:orbit_investment_tracker/core/di/injection_container.dart';
import 'package:orbit_investment_tracker/features/calculator/presentation/bloc/calculator_cubit.dart';
import 'package:orbit_investment_tracker/features/calculator/presentation/pages/returns_calculator_page.dart';
import 'package:orbit_investment_tracker/features/home/presentation/bloc/home_bloc.dart';
import 'package:orbit_investment_tracker/features/home/presentation/bloc/home_event.dart';
import 'package:orbit_investment_tracker/features/home/presentation/pages/home_dashboard_page.dart';
import 'package:orbit_investment_tracker/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:orbit_investment_tracker/features/portfolio/presentation/pages/portfolio_page.dart';
import 'package:orbit_investment_tracker/features/shell/presentation/bloc/navigation_cubit.dart';


class MainShellPage extends StatelessWidget {
  const MainShellPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<NavigationCubit>()),
        BlocProvider(create: (_) => sl<HomeBloc>()..add(const HomeStarted())),
        BlocProvider(
          create: (_) => sl<PortfolioBloc>()..add(const PortfolioStarted()),
        ),
        BlocProvider(create: (_) => sl<CalculatorCubit>()),
      ],
      child: const _MainShellView(),
    );
  }
}

class _MainShellView extends StatefulWidget {
  const _MainShellView();

  @override
  State<_MainShellView> createState() => _MainShellViewState();
}

class _MainShellViewState extends State<_MainShellView> {
  final List<GlobalKey<NavigatorState>> _navigatorKeys = [
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
  ];

  Future<void> _handleBackNavigation(BuildContext context) async {
    final navCubit = context.read<NavigationCubit>();
    final currentIndex = navCubit.state.tabIndex;
    final currentNav = _navigatorKeys[currentIndex].currentState;

    if (currentNav != null && currentNav.canPop()) {
      currentNav.pop();
      return;
    }

    if (currentIndex != 0) {
      navCubit.selectTab(0);
      return;
    }

    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Exit Orbit Mutual Fund?'),
        content: const Text('Do you want to close the application?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Stay'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Exit'),
          ),
        ],
      ),
    );

    if (shouldExit == true) {
      await SystemNavigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NavigationCubit, NavigationState>(
      listenWhen: (prev, curr) =>
          prev.popToRootCounter != curr.popToRootCounter,
      listener: (context, state) {
        final target = state.popTargetTab;
        if (target != null) {
          _navigatorKeys[target].currentState?.popUntil(
            (route) => route.isFirst,
          );
        }
      },
      builder: (context, navState) {
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) {
              _handleBackNavigation(context);
            }
          },
          child: Scaffold(
            body: IndexedStack(
              index: navState.tabIndex,
              children: [
                _TabNavigator(
                  navigatorKey: _navigatorKeys[0],
                  rootPage: const HomeDashboardPage(),
                ),
                _TabNavigator(
                  navigatorKey: _navigatorKeys[1],
                  rootPage: const PortfolioPage(),
                ),
                _TabNavigator(
                  navigatorKey: _navigatorKeys[2],
                  rootPage: const ReturnsCalculatorPage(),
                ),
              ],
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: navState.tabIndex,
              onDestinationSelected: (index) =>
                  context.read<NavigationCubit>().selectTab(index),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: AppStrings.navHome,
                ),
                NavigationDestination(
                  icon: Icon(Icons.pie_chart_outline_rounded),
                  selectedIcon: Icon(Icons.pie_chart_rounded),
                  label: AppStrings.navPortfolio,
                ),
                NavigationDestination(
                  icon: Icon(Icons.calculate_outlined),
                  selectedIcon: Icon(Icons.calculate_rounded),
                  label: AppStrings.navCalculator,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TabNavigator extends StatelessWidget {
  const _TabNavigator({required this.navigatorKey, required this.rootPage});

  final GlobalKey<NavigatorState> navigatorKey;
  final Widget rootPage;

  @override
  Widget build(BuildContext context) {
    return Navigator(
      key: navigatorKey,
      onGenerateRoute: (_) => MaterialPageRoute<void>(builder: (_) => rootPage),
    );
  }
}
