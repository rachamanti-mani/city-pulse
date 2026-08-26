import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/constants/firestore_collections.dart';
import '../models/news_model.dart';
import '../models/news_status.dart';

import '../../../services/notification_service.dart';
import '../../../services/admin_settings_service.dart';

class NewsService {
  NewsService._();

  static final NewsService instance = NewsService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _newsRef =>
      _firestore.collection(FirestoreCollections.news);

  // ============================================================
  // Create News
  // ============================================================
  Future<void> createNews(NewsModel news) async {
    await _newsRef.doc(news.id).set(news.toMap());
  }

  // ============================================================
  // Update News
  // ============================================================
  Future<void> updateNews({
    required String newsId,
    required String title,
    required String description,
    required String location,
    required String category,
  }) async {
    await _newsRef.doc(newsId).update({
      'title': title,
      'description': description,
      'location': location,
      'category': category,
      'updatedAt': Timestamp.now(),
    });
  }
  Future<NewsModel?> getNewsById(String newsId) async {
    final doc = await _newsRef.doc(newsId).get();

    if (!doc.exists || doc.data() == null) {
      return null;
    }

    return NewsModel.fromMap(doc.data()!);
  }
  // ============================================================
  // Approved News
  // ============================================================

  Stream<List<NewsModel>> approvedNewsStream() {
    return _newsRef
        .where('status', isEqualTo: NewsStatus.approved.value)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
          .map((doc) => NewsModel.fromMap(doc.data()))
          .toList(),
    );
  }
// ============================================================
// Latest News (Home)
// ============================================================

  Future<List<NewsModel>> getLatestNews() async {
    final snapshot = await _newsRef
        .where(
      'status',
      isEqualTo: NewsStatus.approved.value,
    )
        .orderBy(
      'createdAt',
      descending: true,
    )
        .limit(4)
        .get();

    return snapshot.docs
        .map((doc) => NewsModel.fromMap(doc.data()))
        .toList();
  }
  // ============================================================
  // Pending News (Admin)
  // ============================================================

  Stream<List<NewsModel>> pendingNewsStream() {
    return _newsRef
        .where('status', isEqualTo: NewsStatus.pending.value)
        .orderBy('createdAt')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
          .map((doc) => NewsModel.fromMap(doc.data()))
          .toList(),
    );
  }

  // ============================================================
  // My News
  // ============================================================

  Stream<List<NewsModel>> myNewsStream() {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Stream.empty();
    }

    return _newsRef
        .where('reporterId', isEqualTo: user.uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
          .map((doc) => NewsModel.fromMap(doc.data()))
          .toList(),
    );
  }

  // ============================================================
  // Approve News
  // ============================================================

  Future<void> approveNews({
    required String newsId,
    required String adminId,
  }) async {

    final newsDoc = await _newsRef.doc(newsId).get();

    final news = newsDoc.data();

    if (news == null) return;

    await _newsRef.doc(newsId).update({
      'status': NewsStatus.approved.value,
      'approvedAt': Timestamp.now(),
      'approvedBy': adminId,
    });

    final shouldNotify =
    await AdminSettingsService.instance
        .getNotifyOnApproval();

    if (shouldNotify) {
      await NotificationService.instance.createNotification(
        userId: news['reporterId'],
        title: "News Approved",
        message:
        "Your news has been approved by the City Pulse administration.",
        type: "news",
        category: "approval",
        priority: "medium",
        route: "/my-news",
        referenceId: newsId,
      );
    }
  }

  // ============================================================
  // Reject News
  // ============================================================

  Future<void> rejectNews({
    required String newsId,
    required String adminId,
    required String reason,
  }) async {

    final newsDoc = await _newsRef.doc(newsId).get();

    final news = newsDoc.data();

    if (news == null) return;

    await _newsRef.doc(newsId).update({
      'status': NewsStatus.rejected.value,
      'approvedAt': Timestamp.now(),
      'approvedBy': adminId,
      'rejectionReason': reason,
    });

    final shouldNotify =
    await AdminSettingsService.instance
        .getNotifyOnRejection();

    if (shouldNotify) {
      await NotificationService.instance.createNotification(
        userId: news['reporterId'],
        title: "News Rejected",
        message:
        "Your news was rejected.\nReason: $reason",
        type: "news",
        category: "approval",
        priority: "high",
        route: "/my-news",
        referenceId: newsId,
      );
    }
  }
  }
