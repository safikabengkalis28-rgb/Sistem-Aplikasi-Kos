import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import '../models/booking_model.dart';
import '../services/api_client.dart';

class BookingProvider extends ChangeNotifier {
  final ApiClient _api;

  List<BookingModel> _bookings = [];
  bool _isLoading = false;
  String? _error;

  BookingProvider(this._api);

  List<BookingModel> get bookings => _bookings;
  bool get isLoading => _isLoading;
  String? get error => _error;
  List<BookingModel> get pendingBookings =>
      _bookings.where((b) => b.isPending).toList();

  Future<void> fetchBookings() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final response = await _api.getBookings();
      final List data = response.data['data'] ?? response.data;
      _bookings = data.map((e) => BookingModel.fromJson(e)).toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = 'Gagal memuat booking.';
      notifyListeners();
    }
  }

  Future<String?> createBooking(Map<String, dynamic> data) async {
    try {
      await _api.createBooking(data);
      await fetchBookings();
      return null;
    } catch (e) {
      if (e is DioException && e.response != null) {
        return 'Gagal: ${e.response?.data['message'] ?? e.response?.data}';
      }
      return 'Error: $e';
    }
  }

  Future<bool> confirmBooking(int id) async {
    try {
      await _api.confirmBooking(id);
      await fetchBookings();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> rejectBooking(int id) async {
    try {
      await _api.rejectBooking(id);
      await fetchBookings();
      return true;
    } catch (_) {
      return false;
    }
  }
}

