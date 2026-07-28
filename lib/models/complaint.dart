class Complaint {
  final String id;
  final String category;
  final String title;
  final String description;
  final String location;
  final String status;
  final DateTime date;
  final String? imagePath;

  Complaint({
    required this.id,
    required this.category,
    required this.title,
    required this.description,
    required this.location,
    required this.status,
    required this.date,
    this.imagePath,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category,
      'title': title,
      'description': description,
      'location': location,
      'status': status,
      'date': date.toIso8601String(),
      'imagePath': imagePath,
    };
  }

  factory Complaint.fromJson(Map<String, dynamic> json) {
    return Complaint(
      id: json['id'] as String,
      category: json['category'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      location: json['location'] as String,
      status: json['status'] as String,
      date: DateTime.parse(json['date'] as String),
      imagePath: json['imagePath'] as String?,
    );
  }

  Complaint copyWith({String? status}) {
    return Complaint(
      id: id,
      category: category,
      title: title,
      description: description,
      location: location,
      status: status ?? this.status,
      date: date,
      imagePath: imagePath,
    );
  }
}
