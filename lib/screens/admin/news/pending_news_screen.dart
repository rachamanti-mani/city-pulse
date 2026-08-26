import 'package:flutter/material.dart';

import '../../../features/news/models/news_model.dart';
import '../../../features/news/services/news_service.dart';
import '../../../services/admin_settings_service.dart';

import 'news_card.dart';
import 'news_details_screen.dart';

class PendingNewsScreen extends StatefulWidget {
  const PendingNewsScreen({super.key});

  @override
  State<PendingNewsScreen> createState() => _PendingNewsScreenState();
}

class _PendingNewsScreenState extends State<PendingNewsScreen> {
  final NewsService _newsService = NewsService.instance;

  Future<void> _approveNews(NewsModel news) async {
    try {
      await _newsService.approveNews(
        newsId: news.id,
        adminId: "admin",
      );

      final shouldNotify =
      await AdminSettingsService.instance
          .getNotifyOnApproval();

      if (shouldNotify) {
        // We'll connect the existing News
        // notification here after checking
        // NewsService's approval behavior.
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("News Approved Successfully"),
        ),
      );
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future<void> _rejectNews(NewsModel news) async {
    final requireReason =
    await AdminSettingsService.instance
        .getRequireRejectionReason();

    String reason = "Rejected by Admin";

    if (requireReason) {
      final controller = TextEditingController();

      final result = await showDialog<String>(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text("Reject News"),
            content: TextField(
              controller: controller,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: "Rejection Reason",
                hintText: "Enter the reason for rejection",
                border: OutlineInputBorder(),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text("Cancel"),
              ),
              ElevatedButton(
                onPressed: () {
                  final text =
                  controller.text.trim();

                  if (text.isEmpty) {
                    return;
                  }

                  Navigator.pop(context, text);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                child: const Text("Reject"),
              ),
            ],
          );
        },
      );

      controller.dispose();

      if (result == null) {
        return;
      }

      reason = result;
    }

    try {
      await _newsService.rejectNews(
        newsId: news.id,
        adminId: "admin",
        reason: reason,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("News Rejected"),
        ),
      );
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Pending News"),
        centerTitle: true,
      ),

      body: StreamBuilder<List<NewsModel>>(
        stream: _newsService.pendingNewsStream(),
        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(snapshot.error.toString()),
            );
          }

          final newsList = snapshot.data ?? [];

          if (newsList.isEmpty) {
            return const Center(
              child: Text(
                "No Pending News",
                style: TextStyle(
                  fontSize: 18,
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: newsList.length,
            itemBuilder: (context, index) {

              final news = newsList[index];

              return NewsCard(
                news: news,

                onView: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => NewsDetailsScreen(
                        news: news,
                      ),
                    ),
                  );
                },

                onApprove: () async {
                  await _approveNews(news);
                },

                onReject: () async {
                  await _rejectNews(news);
                },
              );
            },
          );
        },
      ),
    );
  }
}