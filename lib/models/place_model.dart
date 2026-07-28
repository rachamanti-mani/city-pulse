class PlaceModel {
  final String name;
  final double latitude;
  final double longitude;
  final String? address;
  final double? rating;
  final bool? openNow;
  final String? placeId;
  final String? phoneNumber;
  final String? website;
  final List<String>? openingHours;
  final List<dynamic>? photos;
  final String? googleMapsUri;
  final bool? dineIn;
  final bool? takeaway;
  final bool? delivery;
  final bool? wheelchairAccessible;
  final bool? parking;

  PlaceModel({
    required this.name,
    required this.latitude,
    required this.longitude,
    this.address,
    this.rating,
    this.openNow,
    this.placeId,
    this.phoneNumber,
    this.website,
    this.openingHours,
    this.photos,
    this.googleMapsUri,
    this.dineIn,
    this.takeaway,
    this.delivery,
    this.wheelchairAccessible,
    this.parking,
  });

  factory PlaceModel.fromJson(Map<String, dynamic> json) {
    return PlaceModel(
      name: json["displayName"]?["text"] ?? "Unknown Place",

      latitude: (json["location"]?["latitude"] ?? 0).toDouble(),

      longitude: (json["location"]?["longitude"] ?? 0).toDouble(),

      address: json["formattedAddress"],

      rating: json["rating"]?.toDouble(),

      openNow: json["currentOpeningHours"]?["openNow"],

      placeId: json["id"],

      phoneNumber: json["nationalPhoneNumber"],

      website: json["websiteUri"],

      googleMapsUri: json["googleMapsUri"],

      openingHours:
      (json["regularOpeningHours"]?["weekdayDescriptions"] as List?)
          ?.map((e) => e.toString())
          .toList(),

      photos: json["photos"],

      dineIn: json["dineIn"],

      takeaway: json["takeout"],

      delivery: json["delivery"],

      wheelchairAccessible:
      json["accessibilityOptions"]
      ?["wheelchairAccessibleEntrance"],

      parking:
      json["parkingOptions"]
      ?["freeParkingLot"] ??
          json["parkingOptions"]
          ?["paidParkingLot"],
    );
  }
}