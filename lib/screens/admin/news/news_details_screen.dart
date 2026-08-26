import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../features/news/models/news_model.dart';
import '../../../features/news/services/news_service.dart';
import '../../../services/favorite_service.dart';
import '../../../services/admin_settings_service.dart';

class NewsDetailsScreen extends StatefulWidget {
  final NewsModel news;
  final bool showActions;

  const NewsDetailsScreen({
    super.key,
    required this.news,
    this.showActions = true,
  });

  @override
  State<NewsDetailsScreen> createState() =>
      _NewsDetailsScreenState();
}

class _NewsDetailsScreenState
    extends State<NewsDetailsScreen> {
  final FavoriteService _favoriteService =
  FavoriteService();

  bool _isSaved = false;
  bool _isCheckingSaved = true;
  bool _canSaveContent = true;

  @override
  void initState() {
    super.initState();
    _loadSaveState();
  }

  // ============================================================
  // LOAD SAVE SETTING + CURRENT SAVED STATE
  // ============================================================

  Future<void> _loadSaveState() async {
    try {
      final canSave =
      await AdminSettingsService.instance
          .getAllowSaveContent();

      if (!mounted) return;

      if (!canSave) {
        setState(() {
          _canSaveContent = false;
          _isCheckingSaved = false;
        });
        return;
      }

      final saved =
      await _favoriteService.isFavorite(
        widget.news.id,
      );

      if (!mounted) return;

      setState(() {
        _canSaveContent = true;
        _isSaved = saved;
        _isCheckingSaved = false;
      });
    } catch (e) {
      debugPrint(
        'Failed to load save state: $e',
      );

      if (!mounted) return;

      setState(() {
        _isCheckingSaved = false;
      });
    }
  }

  // ============================================================
  // SAVE / UNSAVE NEWS
  // ============================================================

  Future<void> _toggleSave() async {
    if (!_canSaveContent || _isCheckingSaved) {
      return;
    }

    try {
      if (_isSaved) {
        await _favoriteService.removeFavorite(
          widget.news.id,
        );

        if (!mounted) return;

        setState(() {
          _isSaved = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Removed from Saved News',
            ),
          ),
        );
      } else {
        await _favoriteService.saveFavorite(
          type: 'news',
          referenceId: widget.news.id,
          title: widget.news.title,
          subtitle: widget.news.description,
          imageUrl:
          widget.news.imageUrls.isNotEmpty
              ? widget.news.imageUrls.first
              : '',
        );

        if (!mounted) return;

        setState(() {
          _isSaved = true;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'News saved successfully',
            ),
          ),
        );
      }
    } catch (e) {
      debugPrint(
        'Save news error: $e',
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Unable to save news',
          ),
        ),
      );
    }
  }

  // ============================================================
  // ADMIN APPROVE
  // ============================================================

  Future<void> _approve(
      BuildContext context,
      ) async {
    try {
      await NewsService.instance.approveNews(
        newsId: widget.news.id,
        adminId: "admin",
      );

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("News Approved"),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      debugPrint(e.toString());

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Failed to approve news: $e",
          ),
        ),
      );
    }
  }

  // ============================================================
  // ADMIN REJECT
  // ============================================================

  Future<void> _reject(
      BuildContext context,
      ) async {
    try {
      await NewsService.instance.rejectNews(
        newsId: widget.news.id,
        adminId: "admin",
        reason: "Rejected by Admin",
      );

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("News Rejected"),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      debugPrint(e.toString());

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Failed to reject news: $e",
          ),
        ),
      );
    }
  }

  // ============================================================
  // INFO CARD
  // ============================================================

  Widget infoCard(
      IconData icon,
      String title,
      String value,
      ) {
    return Card(
      margin: const EdgeInsets.only(
        bottom: 15,
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: Colors.blue,
        ),
        title: Text(title),
        subtitle: Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final postedDate = DateFormat(
      "dd MMM yyyy, hh:mm a",
    ).format(widget.news.createdAt);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "News Details",
        ),

        // Bookmark is shown only for citizens.
        // Admin uses showActions = true.
        actions: [
          if (!widget.showActions &&
              _canSaveContent)
            IconButton(
              tooltip: _isSaved
                  ? 'Remove from saved'
                  : 'Save news',
              onPressed:
              _isCheckingSaved
                  ? null
                  : _toggleSave,
              icon: Icon(
                _isSaved
                    ? Icons.bookmark
                    : Icons.bookmark_border,
                color: _isSaved
                    ? Colors.blue
                    : null,
              ),
            ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),

        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,

          children: [

            // ==================================================
            // TITLE
            // ==================================================

            Text(
              widget.news.title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            // ==================================================
            // DESCRIPTION
            // ==================================================

            infoCard(
              Icons.description,
              "Description",
              widget.news.description,
            ),

            // ==================================================
            // CATEGORY
            // ==================================================

            infoCard(
              Icons.category,
              "Category",
              widget.news.category,
            ),

            // ==================================================
            // LOCATION
            // ==================================================

            infoCard(
              Icons.location_on,
              "Location",
              widget.news.location,
            ),

            // ==================================================
            // CITY
            // ==================================================

            infoCard(
              Icons.location_city,
              "City",
              widget.news.city,
            ),

            // ==================================================
            // REPORTER
            // ==================================================

            infoCard(
              Icons.person,
              "Reporter",
              widget.news.reporterName,
            ),

            // ==================================================
            // LIKES
            // ==================================================

            infoCard(
              Icons.favorite,
              "Likes",
              widget.news.likes.toString(),
            ),

            // ==================================================
            // VIEWS
            // ==================================================

            infoCard(
              Icons.visibility,
              "Views",
              widget.news.views.toString(),
            ),

            // ==================================================
            // POSTED DATE
            // ==================================================

            infoCard(
              Icons.schedule,
              "Posted On",
              postedDate,
            ),

            // ==================================================
            // ADMIN ACTIONS
            // ==================================================

            if (widget.showActions) ...[
              const SizedBox(height: 25),

              // APPROVE
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () =>
                      _approve(context),

                  icon: const Icon(
                    Icons.check,
                  ),

                  label: const Text(
                    "Approve",
                  ),

                  style:
                  ElevatedButton.styleFrom(
                    backgroundColor:
                    Colors.green,
                    foregroundColor:
                    Colors.white,
                    minimumSize:
                    const Size.fromHeight(
                      55,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 15),

              // REJECT
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () =>
                      _reject(context),

                  icon: const Icon(
                    Icons.close,
                  ),

                  label: const Text(
                    "Reject",
                  ),

                  style:
                  ElevatedButton.styleFrom(
                    backgroundColor:
                    Colors.red,
                    foregroundColor:
                    Colors.white,
                    minimumSize:
                    const Size.fromHeight(
                      55,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}