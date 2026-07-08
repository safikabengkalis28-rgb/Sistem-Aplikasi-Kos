import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/booking_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/booking_card.dart';

class AdminBookingsScreen extends StatelessWidget {
  const AdminBookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () => context.read<BookingProvider>().fetchBookings(),
        color: AppTheme.primary,
        backgroundColor: AppTheme.bgCard,
        child: Consumer<BookingProvider>(
          builder: (_, bookings, __) {
            final pending = bookings.pendingBookings;
            final others =
                bookings.bookings.where((b) => !b.isPending).toList();

            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                    child: Text(
                      'Manajemen Booking',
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
                if (bookings.isLoading)
                  const SliverFillRemaining(
                      child: Center(child: CircularProgressIndicator()))
                else ...[
                  if (pending.isNotEmpty) ...[
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                        child: Text(
                          'Menunggu Konfirmasi (${pending.length})',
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
                            child: BookingCard(
                              booking: pending[i],
                              showAdminActions: true,
                            ),
                          ),
                          childCount: pending.length,
                        ),
                      ),
                    ),
                  ],
                  if (others.isNotEmpty) ...[
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                        child: Text(
                          'Riwayat Booking (${others.length})',
                          style: const TextStyle(
                              color: AppTheme.textSecondary,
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
                            child: BookingCard(booking: others[i]),
                          ),
                          childCount: others.length,
                        ),
                      ),
                    ),
                  ],
                  if (bookings.bookings.isEmpty)
                    const SliverFillRemaining(
                      child: Center(
                        child: Text('Belum ada booking',
                            style: TextStyle(color: AppTheme.textSecondary)),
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

