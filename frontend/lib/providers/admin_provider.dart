import 'package:flutter/foundation.dart';
import '../services/api_client.dart';

class AdminDashboardModel {
  final int totalTenants;
  final int totalRooms;
  final int availableRooms;
  final double paymentsThisMonth;
  final List<RevenueChartData> revenueChart;

  AdminDashboardModel({
    required this.totalTenants,
    required this.totalRooms,
    required this.availableRooms,
    required this.paymentsThisMonth,
    required this.revenueChart,
  });

  factory AdminDashboardModel.fromJson(Map<String, dynamic> json) {
    return AdminDashboardModel(
      totalTenants: json['total_tenants'] ?? 0,
      totalRooms: json['total_rooms'] ?? 0,
      availableRooms: json['available_rooms'] ?? 0,
      paymentsThisMonth: double.parse((json['payments_this_month'] ?? 0).toString()),
      revenueChart: (json['revenue_chart'] as List? ?? [])
          .map((e) => RevenueChartData.fromJson(e))
          .toList(),
    );
  }
}

class RevenueChartData {
  final String month;
  final double total;

  RevenueChartData({required this.month, required this.total});

  factory RevenueChartData.fromJson(Map<String, dynamic> json) {
    return RevenueChartData(
      month: json['month'],
      total: double.parse(json['total'].toString()),
    );
  }
}

class AdminProvider extends ChangeNotifier {
  final ApiClient _api;

  AdminDashboardModel? _dashboardData;
  bool _isLoading = false;
  String? _error;

  AdminProvider(this._api);

  AdminDashboardModel? get dashboardData => _dashboardData;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchDashboardStats() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final response = await _api.dio.get('/dashboard');
      _dashboardData = AdminDashboardModel.fromJson(response.data);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = 'Gagal memuat statistik dashboard.';
      notifyListeners();
    }
  }
}
