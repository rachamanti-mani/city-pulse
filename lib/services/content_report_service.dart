import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'notification_service.dart';

class ContentReportService {
  ContentReportService._();

  static final ContentReportService instance =
  ContentReportService._();

  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth =
      FirebaseAuth.instance;

  // ============================================================
  // SUBMIT REPORT
  // ============================================================

  Future<void> submitReport({
    required String contentId,
    required String contentType,
    required String reason,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception(
        'User must be logged in to report content.',
      );
    }

    // ------------------------------------------------------------
    // 1. Create the report
    // ------------------------------------------------------------

    await _firestore
        .collection('content_reports')
        .add({
      'contentId': contentId,
      'contentType': contentType,
      'reason': reason,
      'reportedBy': user.uid,
      'createdAt': FieldValue.serverTimestamp(),
      'status': 'pending',
    });

    // ------------------------------------------------------------
    // 2. Find the owner of the reported content
    // ------------------------------------------------------------

    final ownerId = await _getContentOwnerId(
      contentId: contentId,
      contentType: contentType,
    );

    // Owner could not be found.
    if (ownerId == null) {
      return;
    }

    // ------------------------------------------------------------
    // 3. Don't notify someone if they reported their own content
    // ------------------------------------------------------------

    if (ownerId == user.uid) {
      return;
    }

    // ------------------------------------------------------------
    // 4. Get content title
    // ------------------------------------------------------------

    final title = await _getContentTitle(
      contentId: contentId,
      contentType: contentType,
    );

    // ------------------------------------------------------------
    // 5. Notify contributor
    // ------------------------------------------------------------

    await NotificationService.instance.createNotification(
      userId: ownerId,
      title: 'Contribution Reported',
      message:
      'Your contribution "$title" has been '
          'reported by a user and is currently under review.',
      type: 'moderation',
      category: 'content_report',
      priority: 'normal',
      route: 'my_contributions',
      referenceId: contentId,
    );
  }


  // ============================================================
  // GET REPORTS FOR CONTENT
  // ============================================================

  Stream<QuerySnapshot<Map<String, dynamic>>>
  reportsForContent(
      String contentId,
      ) {
    return _firestore
        .collection('content_reports')
        .where(
      'contentId',
      isEqualTo: contentId,
    )
        .snapshots();
  }

  // ============================================================
  // FIND CONTRIBUTOR / CONTENT OWNER
  // ============================================================

  Future<String?> _getContentOwnerId({
    required String contentId,
    required String contentType,
  }) async {
    String collection;

    if (contentType.toLowerCase() == 'news') {
      collection = 'news';
    } else if (contentType.toLowerCase() == 'event') {
      collection = 'city_events';
    } else {
      return null;
    }

    final doc = await _firestore
        .collection(collection)
        .doc(contentId)
        .get();

    if (!doc.exists) {
      return null;
    }

    final data = doc.data();

    if (data == null) {
      return null;
    }

    // Current project supports both fields.
    final userId =
    data['userId']?.toString().trim();

    if (userId != null &&
        userId.isNotEmpty) {
      return userId;
    }

    final reporterId =
    data['reporterId']?.toString().trim();

    if (reporterId != null &&
        reporterId.isNotEmpty) {
      return reporterId;
    }

    return null;
  }

  // ============================================================
  // GET CONTENT TITLE
  // ============================================================

  Future<String> _getContentTitle({
    required String contentId,
    required String contentType,
  }) async {
    String collection;

    if (contentType.toLowerCase() == 'news') {
      collection = 'news';
    } else if (contentType.toLowerCase() == 'event') {
      collection = 'city_events';
    } else {
      return 'Your contribution';
    }

    final doc = await _firestore
        .collection(collection)
        .doc(contentId)
        .get();

    if (!doc.exists) {
      return 'Your contribution';
    }

    final data = doc.data();

    final title =
    data?['title']?.toString().trim();

    if (title == null || title.isEmpty) {
      return contentType.toLowerCase() == 'news'
          ? 'Your news contribution'
          : 'Your event contribution';
    }

    return title;
  }

  // ============================================================
  // DISMISS REPORT
  // ============================================================

  Future<void> dismissReports({
    required String contentId,
    required String contentType,
    required List<
        QueryDocumentSnapshot<
            Map<String, dynamic>>>
    reports,
  }) async {
    if (reports.isEmpty) {
      return;
    }

    final ownerId = await _getContentOwnerId(
      contentId: contentId,
      contentType: contentType,
    );

    final title = await _getContentTitle(
      contentId: contentId,
      contentType: contentType,
    );

    final batch = _firestore.batch();

    for (final report in reports) {
      batch.update(
        report.reference,
        {
          'status': 'resolved',
          'adminDecision': 'dismissed',
          'reviewedAt':
          FieldValue.serverTimestamp(),
        },
      );
    }

    await batch.commit();

    // Notify the actual contributor.
    if (ownerId != null) {
      await NotificationService.instance
          .createNotification(
        userId: ownerId,
        title: 'Report Reviewed',
        message:
        'Your contribution "$title" was '
            'reviewed. No action was taken.',
        type: 'moderation',
        category: 'content_report',
        priority: 'normal',
        route: 'my_contributions',
        referenceId: contentId,
      );
    }
  }

  // ============================================================
  // REMOVE CONTENT
  // ============================================================

  Future<void> removeContent({
    required String contentId,
    required String contentType,
    required List<
        QueryDocumentSnapshot<
            Map<String, dynamic>>>
    reports,
  }) async {
    String? collection;

    if (contentType.toLowerCase() == 'news') {
      collection = 'news';
    } else if (contentType.toLowerCase() == 'event') {
      collection = 'city_events';
    }

    if (collection == null) {
      throw Exception(
        'Unsupported content type.',
      );
    }

    final ownerId = await _getContentOwnerId(
      contentId: contentId,
      contentType: contentType,
    );

    final title = await _getContentTitle(
      contentId: contentId,
      contentType: contentType,
    );

    final batch = _firestore.batch();

    // Delete the actual content.
    batch.delete(
      _firestore
          .collection(collection)
          .doc(contentId),
    );

    // Keep reports as moderation history.
    for (final report in reports) {
      batch.update(
        report.reference,
        {
          'status': 'resolved',
          'adminDecision': 'content_removed',
          'reviewedAt':
          FieldValue.serverTimestamp(),
        },
      );
    }

    await batch.commit();

    // Notify contributor AFTER successful deletion.
    if (ownerId != null) {
      await NotificationService.instance
          .createNotification(
        userId: ownerId,
        title: 'Content Removed',
        message:
        'Your contribution "$title" was '
            'removed after moderation review.',
        type: 'moderation',
        category: 'content_report',
        priority: 'high',
        route: 'my_contributions',
        referenceId: contentId,
      );
    }
  }
}