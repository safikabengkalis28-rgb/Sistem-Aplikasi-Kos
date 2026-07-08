import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiClient {
static const String baseUrl = 'http://localhost:8000/api';

  late Dio _dio;

  ApiClient() {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final prefs = await SharedPreferences.getInstance();
          final token = prefs.getString('access_token');
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException e, handler) {
          return handler.next(e);
        },
      ),
    );
  }

  Dio get dio => _dio;

  // Auth
  Future<Response> register(Map<String, dynamic> data) =>
      _dio.post('/register', data: data);

  Future<Response> login(Map<String, dynamic> data) =>
      _dio.post('/login', data: data);

  Future<Response> logout() => _dio.post('/logout');

  Future<Response> getUser() => _dio.get('/user');

  // Rooms
  Future<Response> getRooms() => _dio.get('/rooms');

  Future<Response> getRoom(int id) => _dio.get('/rooms/$id');

  Future<Response> createRoom(Map<String, dynamic> data) =>
      _dio.post('/rooms', data: data);

  Future<Response> updateRoom(int id, Map<String, dynamic> data) =>
      _dio.put('/rooms/$id', data: data);

  Future<Response> deleteRoom(int id) => _dio.delete('/rooms/$id');

  // Bookings
  Future<Response> getBookings() => _dio.get('/bookings');

  Future<Response> createBooking(Map<String, dynamic> data) =>
      _dio.post('/bookings', data: data);

  Future<Response> confirmBooking(int id) =>
      _dio.put('/bookings/$id/confirm');

  Future<Response> rejectBooking(int id) =>
      _dio.put('/bookings/$id/reject');

  // Payments
  Future<Response> getPayments() => _dio.get('/payments');

  Future<Response> uploadPaymentProof(int paymentId, String fileName, List<int> bytes) async {
    final formData = FormData.fromMap({
      'payment_proof': MultipartFile.fromBytes(bytes, filename: fileName),
    });
    return _dio.post('/payments/$paymentId/confirm',
        data: formData,
        options: Options(contentType: 'multipart/form-data'));
  }

  Future<Response> verifyPayment(int id) => _dio.put('/payments/$id/verify');

  Future<Response> generateMonthlyBills() =>
      _dio.post('/payments/generate');
}

