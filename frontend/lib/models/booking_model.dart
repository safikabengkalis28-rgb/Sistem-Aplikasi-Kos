import 'user_model.dart';
import 'room_model.dart';

class BookingModel {
  final int id;
  final int userId;
  final int roomId;
  final String startDate;
  final int durationMonths;
  final String status;
  final UserModel? user;
  final RoomModel? room;

  BookingModel({
    required this.id,
    required this.userId,
    required this.roomId,
    required this.startDate,
    required this.durationMonths,
    required this.status,
    this.user,
    this.room,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      userId: int.tryParse(json['user_id'].toString()) ?? 0,
      roomId: int.tryParse(json['room_id'].toString()) ?? 0,
      startDate: json['start_date'].toString(),
      durationMonths: int.tryParse(json['duration_months'].toString()) ?? 0,
      status: json['status'].toString(),
      user: json['user'] != null ? UserModel.fromJson(json['user']) : null,
      room: json['room'] != null ? RoomModel.fromJson(json['room']) : null,
    );
  }

  bool get isPending => status == 'pending';
  bool get isActive => status == 'active';
}

