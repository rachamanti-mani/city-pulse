class FavoriteModel {
  final String id;
  final String userId;
  final String type;
  final String referenceId;
  final String title;
  final String subtitle;
  final String imageUrl;
  final DateTime? savedAt;

  FavoriteModel({
    required this.id,
    required this.userId,
    required this.type,
    required this.referenceId,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    this.savedAt,
  });

  factory FavoriteModel.fromMap(
      String id,
      Map<String, dynamic> map,
      ) {
    return FavoriteModel(
      id: id,
      userId: map['userId'] ?? '',
      type: map['type'] ?? '',
      referenceId: map['referenceId'] ?? '',
      title: map['title'] ?? '',
      subtitle: map['subtitle'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      savedAt: map['savedAt']?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'type': type,
      'referenceId': referenceId,      'title': title,
      'subtitle': subtitle,
      'imageUrl': imageUrl,
      'savedAt': savedAt,
    };
  }
}