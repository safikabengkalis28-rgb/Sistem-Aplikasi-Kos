import 'package:flutter/foundation.dart';
import '../models/room_model.dart';
import '../services/api_client.dart';

class RoomProvider extends ChangeNotifier {
  final ApiClient _api;

  List<RoomModel> _rooms = [];
  bool _isLoading = false;
  String? _error;

  RoomProvider(this._api);

  List<RoomModel> get rooms => _rooms;
  bool get isLoading => _isLoading;
  String? get error => _error;
  List<RoomModel> get availableRooms =>
      _rooms.where((r) => r.isAvailable).toList();

  Future<void> fetchRooms() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final response = await _api.getRooms();
      final List data = response.data['data'] ?? response.data;
      _rooms = data.map((e) => RoomModel.fromJson(e)).toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = 'Gagal memuat kamar.';
      notifyListeners();
    }
  }

  Future<bool> createRoom(Map<String, dynamic> data) async {
    try {
      await _api.createRoom(data);
      await fetchRooms();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> updateRoom(int id, Map<String, dynamic> data) async {
    try {
      await _api.updateRoom(id, data);
      await fetchRooms();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deleteRoom(int id) async {
    try {
      await _api.deleteRoom(id);
      await fetchRooms();
      return true;
    } catch (_) {
      return false;
    }
  }
}

