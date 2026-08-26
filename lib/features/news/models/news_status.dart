enum NewsStatus {
  pending,
  approved,
  rejected,
}

extension NewsStatusExtension on NewsStatus {
  String get value {
    switch (this) {
      case NewsStatus.pending:
        return 'Pending';

      case NewsStatus.approved:
        return 'Approved';

      case NewsStatus.rejected:
        return 'Rejected';
    }
  }

  static NewsStatus fromString(String value) {
    switch (value) {
      case 'Approved':
        return NewsStatus.approved;

      case 'Rejected':
        return NewsStatus.rejected;

      default:
        return NewsStatus.pending;
    }
  }
}