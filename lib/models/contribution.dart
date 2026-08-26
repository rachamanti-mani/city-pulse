class Contribution {
  final String id;
  final String title;
  final String type;
  final String status;
  final DateTime date;
  final String? rejectionReason;

  Contribution({
    required this.id,
    required this.title,
    required this.type,
    required this.status,
    required this.date,
    this.rejectionReason,
  });
}