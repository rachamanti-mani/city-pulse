import 'package:flutter/material.dart';

import '../../services/favorite_service.dart';
import '../../services/admin_settings_service.dart';

import 'package:share_plus/share_plus.dart';
import '../../services/content_report_service.dart';

class CityUpdateDetailsScreen extends StatefulWidget {
  final String title;
  final String description;
  final String date;
  final String time;
  final String location;

  // Actual Firestore document ID of the news/event.
  final String? referenceId;

  // For now we use "news".
  // Later we can use the same screen for "event".
  final String contentType;

  const CityUpdateDetailsScreen({
    super.key,
    required this.title,
    required this.description,
    required this.date,
    required this.time,
    required this.location,
    this.referenceId,
    this.contentType = 'news',
  });

  @override
  State<CityUpdateDetailsScreen> createState() =>
      _CityUpdateDetailsScreenState();
}

class _CityUpdateDetailsScreenState
    extends State<CityUpdateDetailsScreen> {

  final FavoriteService _favoriteService =
  FavoriteService();

  bool _isSaved = false;
  bool _isCheckingSaved = true;
  bool _canSaveContent = true;
  bool _canShareContent = true;
  bool _isCheckingShare = true;
  bool _canReportContent = true;
  bool _isCheckingReport = true;

  @override
  void initState() {
    super.initState();
    _loadSaveState();
  }

  // ============================================================
  // LOAD SAVE SETTING + CURRENT SAVE STATE
  // ============================================================

  Future<void> _loadSaveState() async {
    if (widget.referenceId == null ||
        widget.referenceId!.isEmpty) {
      if (!mounted) return;

      setState(() {
        _canSaveContent = false;
        _canShareContent = false;
        _isCheckingSaved = false;
        _isCheckingShare = false;
      });

      return;
    }

    try {
      final canSave =
      await AdminSettingsService.instance
          .getAllowSaveContent();

      final canShare =
      await AdminSettingsService.instance
          .getAllowShareContent();

      final canReport =
      await AdminSettingsService.instance
          .getAllowReportContent();

      bool saved = false;

      if (canSave) {
        saved = await _favoriteService.isFavorite(
          widget.referenceId!,
        );
      }

      if (!mounted) return;

      setState(() {
        _canSaveContent = canSave;
        _canShareContent = canShare;
        _isSaved = saved;
        _isCheckingSaved = false;
        _isCheckingShare = false;
        _canReportContent = canReport;
        _isCheckingReport = false;
      });
    } catch (e) {
      debugPrint(
        'Failed to load save/share state: $e',
      );

      if (!mounted) return;

      setState(() {
        _isCheckingSaved = false;
        _isCheckingShare = false;
        _isCheckingReport = false;
      });
    }
  }

  // ============================================================
  // SAVE / UNSAVE
  // ============================================================

  Future<void> _toggleSave() async {
    if (!_canSaveContent ||
        _isCheckingSaved ||
        widget.referenceId == null ||
        widget.referenceId!.isEmpty) {
      return;
    }

    try {
      if (_isSaved) {
        // ------------------------------------------
        // REMOVE FROM SAVED
        // ------------------------------------------

        await _favoriteService.removeFavorite(
          widget.referenceId!,
        );

        if (!mounted) return;

        setState(() {
          _isSaved = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.contentType == 'event'
                  ? 'Removed from Saved Events'
                  : 'Removed from Saved News',
            ),
          ),
        );
      } else {
        // ------------------------------------------
        // SAVE
        // ------------------------------------------

        await _favoriteService.saveFavorite(
          type: widget.contentType,
          referenceId: widget.referenceId!,
          title: widget.title,
          subtitle: widget.description,
          imageUrl: '',
        );

        if (!mounted) return;

        setState(() {
          _isSaved = true;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.contentType == 'event'
                  ? 'Event saved successfully'
                  : 'News saved successfully',
            ),
          ),
        );
      }
    } catch (e) {
      debugPrint(
        'Save content error: $e',
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to save content: $e',
          ),
        ),
      );
    }
  }

  Future<void> _shareContent() async {
    if (!_canShareContent || _isCheckingShare) {
      return;
    }

    final String contentType =
    widget.contentType == 'event'
        ? 'Event'
        : 'News';

    final String text = '''
$contentType: ${widget.title}

${widget.description}

Location: ${widget.location}

Date: ${widget.date}
Time: ${widget.time}

Shared from City Pulse
''';

    try {
      await Share.share(text);
    } catch (e) {
      debugPrint(
        'Share content error: $e',
      );
    }
  }
  Future<void> _showReportDialog() async {
    if (!_canReportContent ||
        _isCheckingReport ||
        widget.referenceId == null ||
        widget.referenceId!.isEmpty) {
      return;
    }

    String selectedReason = 'Incorrect information';

    final reasons = [
      'Incorrect information',
      'Spam',
      'Inappropriate content',
      'Misleading content',
      'Other',
    ];

    final reason = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text(
                'Report Content',
              ),

              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Why are you reporting this?',
                  ),

                  const SizedBox(height: 12),

                  ...reasons.map(
                        (item) {
                      return RadioListTile<String>(
                        contentPadding: EdgeInsets.zero,
                        title: Text(item),
                        value: item,
                        groupValue: selectedReason,
                        onChanged: (value) {
                          if (value == null) return;

                          setDialogState(() {
                            selectedReason = value;
                          });
                        },
                      );
                    },
                  ),
                ],
              ),

              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Cancel'),
                ),

                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(
                      dialogContext,
                      selectedReason,
                    );
                  },
                  child: const Text('Report'),
                ),
              ],
            );
          },
        );
      },
    );

    if (reason == null) {
      return;
    }

    try {
      await ContentReportService.instance.submitReport(
        contentId: widget.referenceId!,
        contentType: widget.contentType,
        reason: reason,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Report submitted successfully',
          ),
        ),
      );
    } catch (e) {
      debugPrint(
        'Report content error: $e',
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Unable to submit report',
          ),
        ),
      );
    }
  }
  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Details"),

        // Show bookmark only when we have a real
        // News/Event reference ID and saving is allowed.
        actions: [

          // SHARE
          if (widget.referenceId != null &&
              widget.referenceId!.isNotEmpty &&
              _canShareContent)
            IconButton(
              tooltip: 'Share',
              onPressed: _isCheckingShare
                  ? null
                  : _shareContent,
              icon: const Icon(
                Icons.share,
              ),
            ),

          // SAVE
          if (widget.referenceId != null &&
              widget.referenceId!.isNotEmpty &&
              _canSaveContent)
            IconButton(
              tooltip: _isSaved
                  ? 'Remove from saved'
                  : 'Save',
              onPressed: _isCheckingSaved
                  ? null
                  : _toggleSave,
              icon: Icon(
                _isSaved
                    ? Icons.bookmark
                    : Icons.bookmark_border,
              ),
            ),
          if (widget.referenceId != null &&
              widget.referenceId!.isNotEmpty &&
              _canReportContent)
            PopupMenuButton<String>(
              tooltip: 'More',
              onSelected: (value) {
                if (value == 'report') {
                  _showReportDialog();
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem<String>(
                  value: 'report',
                  child: Row(
                    children: [
                      Icon(
                        Icons.flag_outlined,
                        color: Colors.red,
                      ),
                      SizedBox(width: 10),
                      Text('Report Content'),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Card(
          elevation: 2,

          shape: RoundedRectangleBorder(
            borderRadius:
            BorderRadius.circular(18),
          ),

          child: Padding(
            padding: const EdgeInsets.all(20),

            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,

              children: [

                // ==================================================
                // TITLE
                // ==================================================

                Text(
                  widget.title,

                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 20),

                // ==================================================
                // DESCRIPTION
                // ==================================================

                const Text(
                  "Description",

                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  widget.description,
                ),

                const SizedBox(height: 24),

                const Divider(),

                // ==================================================
                // LOCATION
                // ==================================================

                ListTile(
                  leading: const Icon(
                    Icons.location_on,
                  ),

                  title: const Text(
                    "Location",
                  ),

                  subtitle: Text(
                    widget.location,
                  ),
                ),

                // ==================================================
                // DATE
                // ==================================================

                ListTile(
                  leading: const Icon(
                    Icons.calendar_today,
                  ),

                  title: const Text(
                    "Date",
                  ),

                  subtitle: Text(
                    widget.date,
                  ),
                ),

                // ==================================================
                // TIME
                // ==================================================

                ListTile(
                  leading: const Icon(
                    Icons.access_time,
                  ),

                  title: const Text(
                    "Time",
                  ),

                  subtitle: Text(
                    widget.time,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}