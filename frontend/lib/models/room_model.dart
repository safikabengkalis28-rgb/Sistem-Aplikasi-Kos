class RoomModel {
  final int id;
  final String number;
  final String type;
  final double price;
  final String status;
  final String? description;

  RoomModel({
    required this.id,
    required this.number,
    required this.type,
    required this.price,
    required this.status,
    this.description,
  });

  factory RoomModel.fromJson(Map<String, dynamic> json) {
    return RoomModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      number: json['room_number'] ?? json['number'] ?? '',
      type: json['type'],
      price: double.parse(json['price'].toString()),
      status: json['status'],
      description: json['description'],
    );
  }

  bool get isAvailable => status == 'tersedia';
}

