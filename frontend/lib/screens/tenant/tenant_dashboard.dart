import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../providers/room_provider.dart';
import '../../providers/booking_provider.dart';
import '../../providers/payment_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/room_card.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/payment_card.dart';
import 'room_list_screen.dart';
import 'my_bookings_screen.dart';
import 'my_payments_screen.dart';

class TenantDashboard extends StatefulWidget {
  const TenantDashboard({super.key});

  @override
  State<TenantDashboard> createState() => _TenantDashboardState();
}

class _TenantDashboardState extends State<TenantDashboard> {
  int _currentIndex = 0;

  late final List<Widget> _tabs = [
    _HomeTab(onNavigate: (i) => setState(() => _currentIndex = i)),
    const RoomListScreen(),
    const MyBookingsScreen(),
    const MyPaymentsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  void _loadData() {
    context.read<RoomProvider>().fetchRooms();
    context.read<BookingProvider>().fetchBookings();
    context.read<PaymentProvider>().fetchPayments();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _tabs),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          border: Border(
            top: BorderSide(color: AppTheme.bgCardLight, width: 1),
          ),
        ),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          currentIndex: _currentIndex,
          onTap: (i) => setState(() => _currentIndex = i),
          items: const [
            BottomNavigationBarItem(
                icon: Icon(Icons.dashboard_outlined),
                activeIcon: Icon(Icons.dashboard),
                label: 'Beranda'),
            BottomNavigationBarItem(
                icon: Icon(Icons.hotel_outlined),
                activeIcon: Icon(Icons.hotel),
                label: 'Kamar'),
            BottomNavigationBarItem(
                icon: Icon(Icons.bookmark_border_outlined),
                activeIcon: Icon(Icons.bookmark),
                label: 'Booking'),
            BottomNavigationBarItem(
                icon: Icon(Icons.receipt_long_outlined),
                activeIcon: Icon(Icons.receipt_long),
                label: 'Tagihan'),
          ],
        ),
      ),
    );
  }
}

class _HomeTab extends StatelessWidget {
  final Function(int) onNavigate;
  const _HomeTab({required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final rooms = context.watch<RoomProvider>();
    final bookings = context.watch<BookingProvider>();
    final payments = context.watch<PaymentProvider>();
    final currency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    final activeBooking = bookings.bookings
        .where((b) => b.isActive)
        .firstOrNull;
    final unpaidCount = payments.unpaidPayments.length;

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () async {
          context.read<RoomProvider>().fetchRooms();
          context.read<BookingProvider>().fetchBookings();
          context.read<PaymentProvider>().fetchPayments();
        },
        color: AppTheme.primary,
        backgroundColor: AppTheme.bgCard,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Halo, ${auth.user?.name.split(' ').first ?? ''}! 👋',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: AppTheme.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Selamat datang kembali',
                      style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                    ),
                  ],
                ),
                PopupMenuButton(
                  icon: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        auth.user?.name.substring(0, 1).toUpperCase() ?? 'U',
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 18),
                      ),
                    ),
                  ),
                  color: AppTheme.bgCard,
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      value: 'logout',
                      child: Row(
                        children: [
                          Icon(Icons.logout, color: AppTheme.error, size: 18),
                          SizedBox(width: 8),
                          Text('Logout', style: TextStyle(color: AppTheme.error)),
                        ],
                      ),
                    ),
                  ],
                  onSelected: (v) {
                    if (v == 'logout') context.read<AuthProvider>().logout();
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Active booking card
            if (activeBooking != null)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.home, color: Colors.white, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Kamar Aktif',
                          style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.8),
                              fontSize: 13),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Kamar ${activeBooking.room?.number ?? '-'}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${activeBooking.room?.type ?? ''} • ${currency.format(activeBooking.room?.price ?? 0)}/bln',
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8), fontSize: 14),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        _InfoChip(
                          label: 'Mulai: ${activeBooking.startDate}',
                          icon: Icons.calendar_today,
                        ),
                        const SizedBox(width: 8),
                        _InfoChip(
                          label: '${activeBooking.durationMonths} bln',
                          icon: Icons.timer_outlined,
                        ),
                      ],
                    ),
                  ],
                ),
              )
            else
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.bgCard,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: AppTheme.primary.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.search, color: AppTheme.primary, size: 32),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Belum ada kamar aktif',
                            style: TextStyle(
                                color: AppTheme.textPrimary,
                                fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Temukan dan booking kamar sekarang',
                            style: TextStyle(
                                color: AppTheme.textSecondary, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 20),

            // Stats row
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    title: 'Kamar Tersedia',
                    value: rooms.availableRooms.length.toString(),
                    icon: Icons.hotel_outlined,
                    color: AppTheme.success,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatCard(
                    title: 'Tagihan Belum Lunas',
                    value: unpaidCount.toString(),
                    icon: Icons.receipt_long_outlined,
                    color: unpaidCount > 0 ? AppTheme.warning : AppTheme.success,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Unpaid bills
            if (payments.unpaidPayments.isNotEmpty) ...[
              Text(
                'Tagihan Belum Lunas',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 12),
              ...payments.unpaidPayments.take(3).map(
                    (p) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: PaymentCard(payment: p),
                    ),
                  ),
            ],

            // Available rooms section
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Kamar Tersedia',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                TextButton(
                  onPressed: () => onNavigate(1),
                  child: const Text('Lihat Semua'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (rooms.isLoading)
              const Center(child: CircularProgressIndicator())
            else
              ...rooms.availableRooms.map(
                (r) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: RoomCard(room: r, showBookButton: true),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  final IconData icon;

  const _InfoChip({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.white),
          const SizedBox(width: 4),
          Text(label,
              style: const TextStyle(color: Colors.white, fontSize: 11)),
        ],
      ),
    );
  }
}

