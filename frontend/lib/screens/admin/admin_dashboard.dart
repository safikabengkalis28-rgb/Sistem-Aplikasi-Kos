import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/room_provider.dart';
import '../../providers/booking_provider.dart';
import '../../providers/payment_provider.dart';
import '../../providers/admin_provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../theme/app_theme.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/booking_card.dart';
import 'admin_rooms_screen.dart';
import 'admin_bookings_screen.dart';
import 'admin_payments_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _currentIndex = 0;

  late final List<Widget> _tabs = [
    _AdminHomeTab(onNavigate: (i) => setState(() => _currentIndex = i)),
    const AdminRoomsScreen(),
    const AdminBookingsScreen(),
    const AdminPaymentsScreen(),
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
    context.read<AdminProvider>().fetchDashboardStats();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _tabs),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          border: Border(top: BorderSide(color: AppTheme.bgCardLight)),
        ),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          currentIndex: _currentIndex,
          onTap: (i) => setState(() => _currentIndex = i),
          items: const [
            BottomNavigationBarItem(
                icon: Icon(Icons.dashboard_outlined),
                activeIcon: Icon(Icons.dashboard),
                label: 'Dashboard'),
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
                label: 'Pembayaran'),
          ],
        ),
      ),
    );
  }
}

class _AdminHomeTab extends StatelessWidget {
  final Function(int) onNavigate;
  const _AdminHomeTab({required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final admin = context.watch<AdminProvider>();

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () async {
          await context.read<AdminProvider>().fetchDashboardStats();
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
                      'Admin Panel',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: AppTheme.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    Text(
                      'Halo, ${auth.user?.name ?? ''}',
                      style: const TextStyle(
                          color: AppTheme.textSecondary, fontSize: 13),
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
                    child: const Icon(Icons.admin_panel_settings,
                        color: Colors.white, size: 22),
                  ),
                  color: AppTheme.bgCard,
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      value: 'logout',
                      child: Row(
                        children: [
                          Icon(Icons.logout, color: AppTheme.error, size: 18),
                          SizedBox(width: 8),
                          Text('Logout',
                              style: TextStyle(color: AppTheme.error)),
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

            // Welcome banner
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Selamat Datang Kembali! 👋',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Kelola hunian, pantau pembayaran, dan konfirmasi pemesanan sewa kost dengan mudah dalam satu panel kontrol.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            if (admin.isLoading && admin.dashboardData == null)
              const Center(child: Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: CircularProgressIndicator(),
              ))
            else if (admin.error != null && admin.dashboardData == null)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 48, color: AppTheme.error),
                      const SizedBox(height: 16),
                      Text(admin.error!, style: const TextStyle(color: AppTheme.textSecondary)),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => context.read<AdminProvider>().fetchDashboardStats(),
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                ),
              )
            else if (admin.dashboardData != null) ...[
              // Section Title
              Text(
                'Statistik Kost',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 12),
              // Stats grid
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.2,
                children: [
                  StatCard(
                    title: 'Total Penghuni',
                    value: admin.dashboardData!.totalTenants.toString(),
                    icon: Icons.people,
                    color: AppTheme.primary,
                    onTap: () => onNavigate(2), // Navigate to Bookings
                  ),
                  StatCard(
                    title: 'Total Kamar',
                    value: admin.dashboardData!.totalRooms.toString(),
                    icon: Icons.hotel,
                    color: AppTheme.info,
                    onTap: () => onNavigate(1), // Navigate to Rooms
                  ),
                  StatCard(
                    title: 'Kamar Kosong',
                    value: admin.dashboardData!.availableRooms.toString(),
                    icon: Icons.meeting_room,
                    color: AppTheme.warning,
                    onTap: () => onNavigate(1), // Navigate to Rooms
                  ),
                  StatCard(
                    title: 'Pendapatan Bulan Ini',
                    value: 'Rp ${(admin.dashboardData!.paymentsThisMonth / 1000000).toStringAsFixed(1)}jt',
                    icon: Icons.payments,
                    color: AppTheme.success,
                    onTap: () => onNavigate(3), // Navigate to Payments
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // Quick Actions
              Text(
                'Aksi Cepat',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _QuickActionCard(
                      title: 'Kelola Kamar',
                      icon: Icons.hotel,
                      color: AppTheme.primary,
                      onTap: () => onNavigate(1),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickActionCard(
                      title: 'Cek Booking',
                      icon: Icons.bookmark,
                      color: AppTheme.info,
                      onTap: () => onNavigate(2),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickActionCard(
                      title: 'Pembayaran',
                      icon: Icons.payments,
                      color: AppTheme.success,
                      onTap: () => onNavigate(3),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // Chart section
              Text(
                'Grafik Pendapatan (6 Bulan Terakhir)',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 16),
              Container(
                height: 250,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.bgCard,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: LineChart(
                  LineChartData(
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      horizontalInterval: 1000000,
                      getDrawingHorizontalLine: (value) => FlLine(
                        color: AppTheme.bgCardLight.withValues(alpha: 0.5),
                        strokeWidth: 1,
                      ),
                    ),
                    titlesData: FlTitlesData(
                      show: true,
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 30,
                          getTitlesWidget: (value, meta) {
                            if (value.toInt() < 0 || value.toInt() >= admin.dashboardData!.revenueChart.length) {
                              return const Text('');
                            }
                            final monthStr = admin.dashboardData!.revenueChart[value.toInt()].month;
                            final parts = monthStr.split('-');
                            final shortMonth = parts.length == 2 ? '${parts[1]}/${parts[0].substring(2)}' : monthStr;
                            return Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(shortMonth, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
                            );
                          },
                        ),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 40,
                          getTitlesWidget: (value, meta) {
                            if (value == 0) return const Text('');
                            return Text('${(value / 1000000).toStringAsFixed(1)}jt', 
                              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11));
                          },
                        ),
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    minX: 0,
                    maxX: (admin.dashboardData!.revenueChart.length - 1).toDouble(),
                    minY: 0,
                    lineBarsData: [
                      LineChartBarData(
                        spots: admin.dashboardData!.revenueChart.asMap().entries.map((e) {
                          return FlSpot(e.key.toDouble(), e.value.total);
                        }).toList(),
                        isCurved: true,
                        gradient: AppTheme.primaryGradient,
                        barWidth: 4,
                        isStrokeCapRound: true,
                        dotData: const FlDotData(show: true),
                        belowBarData: BarAreaData(
                          show: true,
                          gradient: LinearGradient(
                            colors: [
                              AppTheme.primary.withValues(alpha: 0.3),
                              AppTheme.primary.withValues(alpha: 0.0),
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.bgCardLight),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
