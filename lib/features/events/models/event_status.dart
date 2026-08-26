enum EventStatus {
  pending,
  approved,
  rejected,
}

extension EventStatusExtension on EventStatus {
  String get value {
    switch (this) {
      case EventStatus.pending:
        return 'Pending';

      case EventStatus.approved:
        return 'Approved';

      case EventStatus.rejected:
        return 'Rejected';
    }
  }

  static EventStatus fromString(String value) {
    switch (value) {
      case 'Approved':
        return EventStatus.approved;

      case 'Rejected':
        return EventStatus.rejected;

      default:
        return EventStatus.pending;
    }
  }
}