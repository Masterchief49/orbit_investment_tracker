import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:orbit_investment_tracker/core/constants/app_colors.dart';
import 'package:orbit_investment_tracker/core/constants/app_strings.dart';
import 'package:orbit_investment_tracker/core/di/injection_container.dart';
import 'package:orbit_investment_tracker/core/utils/formatters.dart';
import 'package:orbit_investment_tracker/core/widgets/state_views.dart';
import 'package:orbit_investment_tracker/features/transactions/domain/entities/transaction_detail.dart';
import 'package:orbit_investment_tracker/features/transactions/domain/entities/transaction_item.dart';
import 'package:orbit_investment_tracker/features/transactions/presentation/bloc/transaction_detail_bloc.dart';
import 'package:orbit_investment_tracker/features/transactions/presentation/widgets/status_badge.dart';
import 'package:orbit_investment_tracker/features/transactions/presentation/widgets/status_timeline.dart';
import 'package:share_plus/share_plus.dart';

class TransactionDetailPage extends StatelessWidget {
  const TransactionDetailPage({
    super.key,
    required this.transactionId,
    this.previewItem,
  });

  final String transactionId;
  final TransactionItem? previewItem;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          sl<TransactionDetailBloc>()
            ..add(TransactionDetailRequested(transactionId)),
      child: _TransactionDetailView(
        transactionId: transactionId,
        previewItem: previewItem,
      ),
    );
  }
}

class _TransactionDetailView extends StatelessWidget {
  const _TransactionDetailView({
    required this.transactionId,
    this.previewItem,
  });

  final String transactionId;
  final TransactionItem? previewItem;

  void _shareDetail(TransactionDetail detail) {
    final summary =
        '''
Orbit Mutual Fund - Transaction Receipt
Scheme: ${detail.schemeName}
Transaction ID: ${detail.transactionId}
Type: ${Formatters.transactionTypeLabel(detail.transactionType)}
Date: ${Formatters.date(detail.transactionDate)}
Amount: ${Formatters.currency(detail.amount)}
Status: ${Formatters.transactionStatusLabel(detail.status)}
Net Amount: ${Formatters.currency(detail.netAmount)}
''';
    SharePlus.instance.share(
      ShareParams(text: summary.trim(), subject: 'Orbit MF Transaction Receipt'),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TransactionDetailBloc, TransactionDetailState>(
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: const Text(AppStrings.transactionDetailsTitle),
            actions: [
              if (state is TransactionDetailLoaded)
                IconButton(
                  tooltip: 'Share receipt',
                  onPressed: () => _shareDetail(state.detail),
                  icon: const Icon(Icons.share_outlined),
                ),
            ],
          ),
          body: switch (state) {
            TransactionDetailLoading() => _LoadingWithPreview(
              previewItem: previewItem,
            ),
            TransactionDetailNotFound() => FullScreenErrorView(
              icon: Icons.search_off_rounded,
              message: AppStrings.transactionNotFound,
              actionLabel: 'Go Back',
              onRetry: () => Navigator.of(context).maybePop(),
            ),
            TransactionDetailError(message: final msg) => FullScreenErrorView(
              message: msg,
              onRetry: () => context.read<TransactionDetailBloc>().add(
                TransactionDetailRequested(transactionId),
              ),
            ),
            TransactionDetailLoaded(detail: final detail) => _DetailBody(
              detail: detail,
            ),
          },
        );
      },
    );
  }
}

class _LoadingWithPreview extends StatelessWidget {
  const _LoadingWithPreview({this.previewItem});
  final TransactionItem? previewItem;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (previewItem != null) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        Formatters.currency(previewItem!.amount),
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      StatusBadge(status: previewItem!.status),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    previewItem!.schemeName,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
        const SkeletonBox(height: 160),
        const SizedBox(height: 14),
        const SkeletonBox(height: 130),
        const SizedBox(height: 14),
        const SkeletonBox(height: 120),
      ],
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({required this.detail});
  final TransactionDetail detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isPending = detail.status.toUpperCase() == 'PENDING';
    final isFailed = detail.status.toUpperCase() == 'FAILED';

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        if (detail.isFromCache) const OfflineCacheBanner(),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        Formatters.currency(detail.amount),
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    StatusBadge(status: detail.status),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  detail.statusMessage,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.78),
                  ),
                ),
                const Divider(height: 24),
                Text(
                  detail.schemeName,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  Formatters.categoryLabel(detail.category),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.secondaryBlue,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (isFailed &&
            detail.failureReason != null &&
            detail.failureReason!.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.lossRed.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppColors.lossRed.withValues(alpha: 0.45),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: AppColors.lossRed,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Failure Reason',
                        style: TextStyle(
                          color: AppColors.lossRed,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        detail.failureReason!,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        _SectionCard(
          title: 'Order Summary',
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Transaction ID',
                    style: TextStyle(fontSize: 13.5),
                  ),
                ),
                SelectableText(
                  detail.transactionId,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                IconButton(
                  tooltip: 'Copy Transaction ID',
                  visualDensity: VisualDensity.compact,
                  onPressed: () {
                    Clipboard.setData(
                      ClipboardData(text: detail.transactionId),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Transaction ID copied to clipboard'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                  icon: const Icon(Icons.copy_rounded, size: 17),
                ),
              ],
            ),
            _KeyValueRow(
              label: 'Transaction Type',
              value: Formatters.transactionTypeLabel(detail.transactionType),
            ),
            _KeyValueRow(
              label: 'Transaction Date',
              value: Formatters.date(detail.transactionDate),
            ),
            _KeyValueRow(label: 'Folio Number', value: detail.folioNumber),
            if (detail.sipId != null && detail.sipId!.isNotEmpty)
              _KeyValueRow(label: 'SIP ID', value: detail.sipId!),
            if (detail.instalmentNumber != null)
              _KeyValueRow(
                label: 'Instalment Number',
                value: '#${detail.instalmentNumber}',
              ),
          ],
        ),

        if (isPending ||
            detail.nav != null ||
            detail.navDate != null ||
            detail.units != null) ...[
          const SizedBox(height: 12),
          _SectionCard(
            title: 'NAV & Units Allotment',
            children: [
              if (detail.nav != null || isPending)
                _KeyValueRow(
                  label: 'NAV',
                  value: detail.nav != null
                      ? Formatters.nav(detail.nav!)
                      : AppStrings.awaitingAllotment,
                ),
              if (detail.navDate != null || isPending)
                _KeyValueRow(
                  label: 'NAV Date',
                  value: detail.navDate != null
                      ? Formatters.date(detail.navDate)
                      : AppStrings.awaitingAllotment,
                ),
              if (detail.units != null || isPending)
                _KeyValueRow(
                  label: 'Units',
                  value: detail.units != null
                      ? Formatters.units(detail.units!)
                      : AppStrings.awaitingAllotment,
                ),
            ],
          ),
        ],
        const SizedBox(height: 12),
        _SectionCard(
          title: 'Charges & Net Amount',
          children: [
            _KeyValueRow(
              label: 'Stamp Duty',
              value: Formatters.currency(detail.charges.stampDuty),
            ),
            _KeyValueRow(
              label: 'STT',
              value: Formatters.currency(detail.charges.stt),
            ),
            _KeyValueRow(
              label: 'Exit Load',
              value: Formatters.currency(detail.charges.exitLoad),
            ),
            _KeyValueRow(
              label: 'Total Charges',
              value: Formatters.currency(detail.charges.totalCharges),
            ),
            const Divider(height: 18),
            _KeyValueRow(
              label: 'Net Amount',
              value: Formatters.currency(detail.netAmount),
              boldValue: true,
            ),
          ],
        ),
        const SizedBox(height: 12),
        _SectionCard(
          title: 'Payment Details',
          children: [
            _KeyValueRow(
              label: 'Payment Mode',
              value: Formatters.paymentModeLabel(detail.paymentMode),
            ),
            _KeyValueRow(label: 'Bank Name', value: detail.bankName),
            _KeyValueRow(
              label: 'Account Number',
              value: detail.maskedAccountNumber,
            ),
          ],
        ),
        if (detail.statusHistory.isNotEmpty) ...[
          const SizedBox(height: 12),
          _SectionCard(
            title: 'Status Timeline',
            children: [
              StatusTimeline(
                steps: detail.statusHistory,
                finalStatus: detail.status,
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _KeyValueRow extends StatelessWidget {
  const _KeyValueRow({
    required this.label,
    required this.value,
    this.boldValue = false,
  });

  final String label;
  final String value;
  final bool boldValue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.68),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 6,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: boldValue ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
