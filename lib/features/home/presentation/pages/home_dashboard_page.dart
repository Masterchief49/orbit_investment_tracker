import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:orbit_investment_tracker/core/constants/api_constants.dart';
import 'package:orbit_investment_tracker/core/constants/app_strings.dart';
import 'package:orbit_investment_tracker/core/di/injection_container.dart';
import 'package:orbit_investment_tracker/core/network/mock_api_interceptor.dart';
import 'package:orbit_investment_tracker/core/theme/theme_cubit.dart';
import 'package:orbit_investment_tracker/core/widgets/state_views.dart';
import 'package:orbit_investment_tracker/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:orbit_investment_tracker/features/auth/presentation/bloc/auth_event.dart';
import 'package:orbit_investment_tracker/features/auth/presentation/bloc/auth_state.dart';
import 'package:orbit_investment_tracker/features/calculator/domain/entities/calculator_result.dart';
import 'package:orbit_investment_tracker/features/calculator/presentation/bloc/calculator_cubit.dart';
import 'package:orbit_investment_tracker/features/home/presentation/bloc/home_bloc.dart';
import 'package:orbit_investment_tracker/features/home/presentation/bloc/home_event.dart';
import 'package:orbit_investment_tracker/features/home/presentation/bloc/home_state.dart';
import 'package:orbit_investment_tracker/features/home/presentation/widgets/active_sips_section.dart';
import 'package:orbit_investment_tracker/features/home/presentation/widgets/asset_allocation_card.dart';
import 'package:orbit_investment_tracker/features/home/presentation/widgets/portfolio_summary_card.dart';
import 'package:orbit_investment_tracker/features/home/presentation/widgets/quick_actions_row.dart';
import 'package:orbit_investment_tracker/features/home/presentation/widgets/recent_transactions_section.dart';
import 'package:orbit_investment_tracker/features/shell/presentation/bloc/navigation_cubit.dart';
import 'package:orbit_investment_tracker/features/transactions/presentation/pages/transaction_detail_page.dart';
import 'package:orbit_investment_tracker/features/transactions/presentation/pages/transaction_history_page.dart';

class HomeDashboardPage extends StatelessWidget {
  const HomeDashboardPage({super.key});

  void _openNetworkSimulationSheet(BuildContext context) {
    final controller = sl<MockNetworkController>();
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) {
        return AnimatedBuilder(
          animation: controller,
          builder: (sheetContext, _) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Demo Network & Offline Simulation',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Simulate offline cache fallback, timeouts, or partial section failures during live review.',
                      style: TextStyle(fontSize: 12.5),
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Simulate Offline Mode'),
                      subtitle: const Text(
                        'Serves encrypted Hive cache when available',
                      ),
                      value: controller.simulateOffline,
                      onChanged: controller.setOffline,
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Fail Only Active SIPs Endpoint'),
                      subtitle: const Text(
                        'Verifies isolated section error + Retry',
                      ),
                      value: controller.shouldFailPath(ApiConstants.activeSips),
                      onChanged: (v) =>
                          controller.setPathFailure(ApiConstants.activeSips, v),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Simulate Server 503 (All APIs)'),
                      value: controller.simulateServerError,
                      onChanged: controller.setServerError,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () {
                            controller.resetAll();
                            Navigator.pop(sheetContext);
                            context.read<HomeBloc>().add(
                              const HomeRefreshRequested(),
                            );
                          },
                          child: const Text('Reset & Refresh'),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.pop(sheetContext);
                            context.read<HomeBloc>().add(
                              const HomeRefreshRequested(),
                            );
                          },
                          child: const Text('Apply & Refresh'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final investorName = authState is AuthAuthenticated
        ? authState.session.investorName
        : 'Demo Investor';

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hello, $investorName',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            Text(
              AppStrings.appTitle,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.65),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Toggle theme',
            onPressed: () => context.read<ThemeCubit>().toggleTheme(),
            icon: Icon(
              Theme.of(context).brightness == Brightness.dark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
          ),
          IconButton(
            tooltip: 'Network simulation',
            onPressed: () => _openNetworkSimulationSheet(context),
            icon: const Icon(Icons.tune_rounded),
          ),
          IconButton(
            tooltip: 'Sign out',
            onPressed: () =>
                context.read<AuthBloc>().add(const AuthLogoutRequested()),
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, state) {
          final homeBloc = context.read<HomeBloc>();
          return RefreshIndicator(
            onRefresh: () async {
              homeBloc.add(const HomeRefreshRequested());
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              children: [
                if (state.anyFromCache)
                  OfflineCacheBanner(
                    onRetry: () => homeBloc.add(const HomeRefreshRequested()),
                  ),
                // A. Portfolio Summary + Performance Chart
                switch (state.dashboard.status) {
                  SectionStatus.initial || SectionStatus.loading =>
                    const SkeletonBox(height: 290),
                  SectionStatus.error => SectionErrorCard(
                    title: AppStrings.portfolioSummaryTitle,
                    message:
                        state.dashboard.errorMessage ??
                        AppStrings.errUnexpected,
                    onRetry: () =>
                        homeBloc.add(const HomeRetrySummaryRequested()),
                  ),
                  SectionStatus.empty => const SizedBox.shrink(),
                  SectionStatus.success => PortfolioSummaryCard(
                    dashboard: state.dashboard.data!,
                    isMasked: state.isAmountMasked,
                    onToggleMask: () =>
                        homeBloc.add(const HomePrivacyMaskToggled()),
                    onViewPortfolio: () =>
                        context.read<NavigationCubit>().goToPortfolio(),
                  ),
                },
                const SizedBox(height: 20),
                // B. Quick Actions
                const QuickActionsRow(),
                const SizedBox(height: 20),
                // C. Asset Allocation
                if (state.dashboard.status == SectionStatus.success) ...[
                  AssetAllocationCard(
                    allocations: state.dashboard.data!.assetAllocation,
                    isMasked: state.isAmountMasked,
                  ),
                  const SizedBox(height: 20),
                ] else if (state.dashboard.status == SectionStatus.loading) ...[
                  const SkeletonBox(height: 160),
                  const SizedBox(height: 20),
                ],
                // D. My SIPs
                ActiveSipsSection(
                  sectionState: state.sips,
                  isMasked: state.isAmountMasked,
                  onRetry: () => homeBloc.add(const HomeRetrySipsRequested()),
                  onOpenSipCalculator: () {
                    context.read<CalculatorCubit>().switchMode(
                      CalculatorMode.sip,
                    );
                    context.read<NavigationCubit>().goToCalculator();
                  },
                ),
                const SizedBox(height: 20),
                // E. Recent Transactions
                RecentTransactionsSection(
                  sectionState: state.recentTransactions,
                  isMasked: state.isAmountMasked,
                  onRetry: () =>
                      homeBloc.add(const HomeRetryTransactionsRequested()),
                  onViewAll: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const TransactionHistoryPage(),
                      ),
                    );
                  },
                  onTapTransaction: (txn) {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => TransactionDetailPage(
                          transactionId: txn.transactionId,
                          previewItem: txn,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
