import 'package:flutter/foundation.dart';
import '../models/payment_model.dart';
import '../services/api_client.dart';

class PaymentProvider extends ChangeNotifier {
  final ApiClient _api;

  List<PaymentModel> _payments = [];
  bool _isLoading = false;
  String? _error;
  String? _generateMessage;

  PaymentProvider(this._api);

  List<PaymentModel> get payments => _payments;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get generateMessage => _generateMessage;
  List<PaymentModel> get unpaidPayments =>
      _payments.where((p) => !p.isPaid).toList();
  List<PaymentModel> get pendingVerification =>
      _payments.where((p) => !p.isPaid && p.hasProof).toList();

  Future<void> fetchPayments() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final response = await _api.getPayments();
      final List data = response.data['data'] ?? response.data;
      _payments = data.map((e) => PaymentModel.fromJson(e)).toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = 'Gagal memuat pembayaran.';
      notifyListeners();
    }
  }

  Future<bool> uploadProof(int paymentId, String fileName, List<int> bytes) async {
    try {
      await _api.uploadPaymentProof(paymentId, fileName, bytes);
      await fetchPayments();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> verifyPayment(int id) async {
    try {
      await _api.verifyPayment(id);
      await fetchPayments();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> generateMonthlyBills() async {
    _isLoading = true;
    _generateMessage = null;
    notifyListeners();
    try {
      final response = await _api.generateMonthlyBills();
      final count = response.data['generated_bills_count'];
      final month = response.data['billing_month'];
      _generateMessage =
          'Berhasil generate $count tagihan untuk bulan $month.';
      await fetchPayments();
    } catch (_) {
      _generateMessage = 'Gagal generate tagihan.';
    }
    _isLoading = false;
    notifyListeners();
  }
}

