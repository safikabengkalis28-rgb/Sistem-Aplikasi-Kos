import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/payment_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/payment_card.dart';

class AdminPaymentsScreen extends StatelessWidget {
  const AdminPaymentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () => context.read<PaymentProvider>().fetchPayments(),
        color: AppTheme.primary,
        backgroundColor: AppTheme.bgCard,
        child: Consumer<PaymentProvider>(
          builder: (_, payments, __) {
            final needVerify = payments.pendingVerification;
            final paid = payments.payments.where((p) => p.isPaid).toList();
            final awaitingProof = payments.payments
                .where((p) => !p.isPaid && !p.hasProof)
                .toList();

            return Scaffold(
              backgroundColor: Colors.transparent,
              floatingActionButton: FloatingActionButton.extended(
                onPressed: () async {
                  await context.read<PaymentProvider>().generateMonthlyBills();
                  final msg = context.read<PaymentProvider>().generateMessage;
                  if (context.mounted && msg != null) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(msg),
                      backgroundColor: AppTheme.success,
                    ));
                  }
                },
                backgroundColor: AppTheme.accent,
                foregroundColor: Colors.black,
                icon: const Icon(Icons.auto_awesome),
                label: const Text('Generate Tagihan'),
              ),
              body: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                      child: Text(
                        'Manajemen Pembayaran',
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
                    if (needVerify.isNotEmpty) ...[
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                          child: Text(
                            'Perlu Verifikasi (${needVerify.length})',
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
                                payment: needVerify[i],
                                showVerifyButton: true,
                              ),
                            ),
                            childCount: needVerify.length,
                          ),
                        ),
                      ),
                    ],
                    if (awaitingProof.isNotEmpty) ...[
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                          child: Text(
                            'Menunggu Bukti Bayar (${awaitingProof.length})',
                            style: const TextStyle(
                                color: AppTheme.info,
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
                              child:
                                  PaymentCard(payment: awaitingProof[i]),
                            ),
                            childCount: awaitingProof.length,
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
                        padding:
                            const EdgeInsets.fromLTRB(20, 0, 20, 100),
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
                              Icon(Icons.payments_outlined,
                                  size: 64, color: AppTheme.textMuted),
                              SizedBox(height: 16),
                              Text('Belum ada pembayaran',
                                  style: TextStyle(
                                      color: AppTheme.textSecondary)),
                              SizedBox(height: 8),
                              Text(
                                'Tap "Generate Tagihan" untuk membuat tagihan bulanan',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    color: AppTheme.textMuted, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

