import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';


class AdminSettingsService {
  AdminSettingsService._();

  static final AdminSettingsService instance =
  AdminSettingsService._();

  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth =
      FirebaseAuth.instance;

  // ============================================================
  // CURRENT USER ROLE
  // ============================================================

  Future<String> getCurrentUserRole() async {
    try {
      final user = _auth.currentUser;

      if (user == null) {
        return 'citizen';
      }

      final doc = await _firestore
          .collection('users')
          .doc(user.uid)
          .get();

      if (!doc.exists || doc.data() == null) {
        return 'citizen';
      }

      return (doc.data()?['role'] ?? 'citizen')
          .toString()
          .trim()
          .toLowerCase();
    } catch (e) {
      return 'citizen';
    }
  }

  // ============================================================
  // ROLE CHECK
  // ============================================================

  bool _isPrivilegedRole(String role) {
    return role == 'admin' ||
        role == 'super_admin';
  }

  // ============================================================
  // NEWS SUBMISSION
  // ============================================================

  Future<bool> canSubmitNews() async {
    final role = await getCurrentUserRole();

    // Admin and Super Admin are not restricted
    // by citizen contribution settings.
    if (_isPrivilegedRole(role)) {
      return true;
    }

    // Citizen follows the Admin Contribution Rule.
    return _getBooleanSetting(
      'allowNewsSubmissions',
      true,
    );
  }

  // ============================================================
  // EVENT SUBMISSION
  // ============================================================

  Future<bool> canSubmitEvent() async {
    final role = await getCurrentUserRole();

    // Admin and Super Admin are not restricted
    // by citizen contribution settings.
    if (_isPrivilegedRole(role)) {
      return true;
    }

    // Citizen follows the Admin Contribution Rule.
    return _getBooleanSetting(
      'allowEventSubmissions',
      true,
    );
  }

  // ============================================================
  // RAW SETTINGS
  // ============================================================

  Future<bool> getNewsSubmissionsEnabled() async {
    return _getBooleanSetting(
      'allowNewsSubmissions',
      true,
    );
  }

  Future<bool> getEventSubmissionsEnabled() async {
    return _getBooleanSetting(
      'allowEventSubmissions',
      true,
    );
  }
  Future<bool> getRequireAdminApproval() async {
    return _getBooleanSetting(
      'requireAdminApproval',
      true,
    );
  }
  Future<bool> getAllowEditingAfterSubmission() async {
    return _getBooleanSetting(
      'allowEditingAfterSubmission',
      false,
    );
  }
  Future<bool> getAllowDeletePendingSubmissions() async {
    return _getBooleanSetting(
      'allowDeletePendingSubmissions',
      false,
    );
  }
  Future<bool> getRequireTitle() async {
    return _getBooleanSetting(
      'requireTitle',
      true,
    );
  }

  Future<bool> getRequireDescription() async {
    return _getBooleanSetting(
      'requireDescription',
      true,
    );
  }

  Future<int> getMinimumDescriptionLength() async {
    try {
      final doc = await _firestore
          .collection('settings')
          .doc('admin')
          .get();

      if (!doc.exists || doc.data() == null) {
        return 50;
      }

      final value =
      doc.data()?['minimumDescriptionLength'];

      if (value is int) {
        return value;
      }

      if (value is num) {
        return value.toInt();
      }

      return 50;
    } catch (e) {
      return 50;
    }
  }

  Future<bool> getRequireLocation() async {
    return _getBooleanSetting(
      'requireLocation',
      true,
    );
  }

  Future<bool> getRequireImage() async {
    return _getBooleanSetting(
      'requireImage',
      true,
    );
  }

  Future<bool> getAllowExternalLinks() async {
    return _getBooleanSetting(
      'allowExternalLinks',
      false,
    );
  }
  // ============================================================
  // INTERNAL BOOLEAN READER
  // ============================================================

  Future<bool> _getBooleanSetting(
      String field,
      bool defaultValue,
      ) async {
    try {
      final doc = await _firestore
          .collection('settings')
          .doc('admin')
          .get();

      if (!doc.exists || doc.data() == null) {
        return defaultValue;
      }

      final value = doc.data()![field];

      if (value is bool) {
        return value;
      }

      return defaultValue;
    } catch (e) {
      return defaultValue;
    }
  }
  Future<void> saveContentQualitySettings({
    required bool requireTitle,
    required bool requireDescription,
    required int minimumDescriptionLength,
    required bool requireLocation,
    required bool requireImage,
    required bool allowExternalLinks,
  }) async {
    await _firestore
        .collection('settings')
        .doc('admin')
        .set(
      {
        'requireTitle': requireTitle,
        'requireDescription': requireDescription,
        'minimumDescriptionLength':
        minimumDescriptionLength,
        'requireLocation': requireLocation,
        'requireImage': requireImage,
        'allowExternalLinks': allowExternalLinks,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<bool> getRequireRejectionReason() async {
    return _getBooleanSetting(
      'requireRejectionReason',
      true,
    );
  }

  Future<bool> getNotifyOnApproval() async {
    return _getBooleanSetting(
      'notifyOnApproval',
      true,
    );
  }

  Future<bool> getNotifyOnRejection() async {
    return _getBooleanSetting(
      'notifyOnRejection',
      true,
    );
  }

  Future<void> saveModerationWorkflowSettings({
    required bool requireRejectionReason,
    required bool notifyOnApproval,
    required bool notifyOnRejection,
  }) async {
    await _firestore
        .collection('settings')
        .doc('admin')
        .set(
      {

        'requireRejectionReason':
        requireRejectionReason,

        'notifyOnApproval':
        notifyOnApproval,

        'notifyOnRejection':
        notifyOnRejection,

        'updatedAt':
        FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }
  // ============================================================
  // CITIZEN EXPERIENCE
  // ============================================================

  Future<bool> getShowRejectedContributions() async {
    return _getBooleanSetting(
      'showRejectedContributions',
      true,
    );
  }

  Future<bool> getShowRejectionReason() async {
    return _getBooleanSetting(
      'showRejectionReason',
      true,
    );
  }

  Future<bool> getAllowSaveContent() async {
    return _getBooleanSetting(
      'allowSaveContent',
      true,
    );
  }

  Future<bool> getAllowShareContent() async {
    return _getBooleanSetting(
      'allowShareContent',
      true,
    );
  }

  Future<bool> getAllowReportContent() async {
    return _getBooleanSetting(
      'allowReportContent',
      true,
    );
  }

  Future<void> saveCitizenExperienceSettings({
    required bool showRejectedContributions,
    required bool showRejectionReason,
    required bool allowSaveContent,
    required bool allowShareContent,
    required bool allowReportContent,
  }) async {
    await _firestore
        .collection('settings')
        .doc('admin')
        .set(
      {
        'showRejectedContributions':
        showRejectedContributions,
        'showRejectionReason':
        showRejectionReason,
        'allowSaveContent':
        allowSaveContent,
        'allowShareContent':
        allowShareContent,
        'allowReportContent':
        allowReportContent,
        'updatedAt':
        FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }
}