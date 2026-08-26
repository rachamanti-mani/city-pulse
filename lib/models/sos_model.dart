import 'package:cloud_firestore/cloud_firestore.dart';

class SOSModel {
  final String id;
  final String userId;
  final String userName;
  final String phone;
  final String city;

  final double latitude;
  final double longitude;
  final String address;
  final String mapsUrl;

  final DateTime createdAt;

  const SOSModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.phone,
    required this.city,
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.mapsUrl,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "userId": userId,
      "userName": userName,
      "phone": phone,
      "city": city,
      "latitude": latitude,
      "longitude": longitude,
      "address": address,
      "mapsUrl": mapsUrl,
      "createdAt": Timestamp.fromDate(createdAt),
    };
  }

  factory SOSModel.fromMap(Map<String, dynamic> map) {
    return SOSModel(
      id: map["id"] ?? "",
      userId: map["userId"] ?? "",
      userName: map["userName"] ?? "",
      phone: map["phone"] ?? "",
      city: map["city"] ?? "",
      latitude: (map["latitude"] ?? 0).toDouble(),
      longitude: (map["longitude"] ?? 0).toDouble(),
      address: map["address"] ?? "",
      mapsUrl: map["mapsUrl"] ?? "",
      createdAt: (map["createdAt"] as Timestamp).toDate(),
    );
  }

  SOSModel copyWith({
    String? id,
    String? userId,
    String? userName,
    String? phone,
    String? city,
    double? latitude,
    double? longitude,
    String? address,
    String? mapsUrl,
    DateTime? createdAt,
  }) {
    return SOSModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      phone: phone ?? this.phone,
      city: city ?? this.city,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      address: address ?? this.address,
      mapsUrl: mapsUrl ?? this.mapsUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}