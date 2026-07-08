import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/payment_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/payment_card.dart';

class MyPaymentsScreen extends StatelessWidget {
  const MyPaymentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () => context.read<PaymentProvider>().fetchPayments(),
        color: AppTheme.primary,
        backgroundColor: AppTheme.bgCard,
        child: Consumer<PaymentProvider>(
          builder: (_, payments, __) {
            final unpaid = payments.unpaidPayments;
            final paid = payments.payments.where((p) => p.isPaid).toList();

            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
                    child: Text(
                      'Tagihan Saya',
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(
                            color: AppTheme.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                ),
                if (payments.isLoading)
                  const SliverFillRemaining(
                      child: Center(child: CircularProgressIndicator()))
                else ...[
                  if (unpaid.isNotEmpty) ...[
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                        child: Text(
                          'Belum Lunas (${unpaid.length})',
                          style: const TextStyle(
                              color: AppTheme.warning,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (_, i) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: PaymentCard(
                                payment: unpaid[i], showUploadButton: true),
                          ),
                          childCount: unpaid.length,
                        ),
                      ),
                    ),
                  ],
                  if (paid.isNotEmpty) ...[
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                        child: Text(
                          'Lunas (${paid.length})',
                          style: const TextStyle(
                              color: AppTheme.success,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (_, i) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: PaymentCard(payment: paid[i]),
                          ),
                          childCount: paid.length,
                        ),
                      ),
                    ),
                  ],
                  if (payments.payments.isEmpty)
                    const SliverFillRemaining(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.receipt_long_outlined,
                                size: 64, color: AppTheme.textMuted),
                            SizedBox(height: 16),
                            Text('Belum ada tagihan',
                                style:
                                    TextStyle(color: AppTheme.textSecondary)),
                          ],
                        ),
                      ),
                    ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

