import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../../services/content_report_service.dart';

class ContentReportsScreen extends StatefulWidget {
  const ContentReportsScreen({super.key});

  @override
  State<ContentReportsScreen> createState() =>
      _ContentReportsScreenState();
}

class _ContentReportsScreenState
    extends State<ContentReportsScreen> {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  static const Color primary = Color(0xff1565C0);
  static const Color background = Color(0xffF5F7FB);

  bool _loading = false;

  Future<Map<String, dynamic>?> _getContent(
      String contentId,
      String contentType,
      ) async {
    String collection;

    if (contentType.toLowerCase() == 'news') {
      collection = 'news';
    } else if (contentType.toLowerCase() == 'event') {
      collection = 'city_events';
    } else {
      return null;
    }

    try {
      final doc = await _firestore
          .collection(collection)
          .doc(contentId)
          .get();

      if (!doc.exists) {
        return null;
      }

      return {
        'id': doc.id,
        'collection': collection,
        ...?doc.data(),
      };
    } catch (e) {
      return null;
    }
  }

  Future<void> _updateReports({
    required List<QueryDocumentSnapshot<Map<String, dynamic>>> reports,
    required String decision,
  }) async {
    if (reports.isEmpty) return;

    setState(() {
      _loading = true;
    });

    try {
      final batch = _firestore.batch();
      final now = FieldValue.serverTimestamp();

      // Resolve all reports first.
      for (final report in reports) {
        batch.update(
          report.reference,
          {
            'status': 'resolved',
            'adminDecision': decision,
            'reviewedAt': now,
          },
        );
      }

      // Save moderation decision.
      await batch.commit();

      // ============================================================
      // SEND NOTIFICATION TO CONTENT OWNER
      // ============================================================

      if (decision == 'dismissed') {
        final reportData = reports.first.data();

        final contentId =
        reportData['contentId']?.toString();

        final contentType =
            reportData['contentType']?.toString() ?? '';

        if (contentId != null &&
            contentId.isNotEmpty &&
            contentType.isNotEmpty) {

          final content = await _getContent(
            contentId,
            contentType,
          );

          if (content != null) {
            final title =
                content['title']?.toString() ??
                    'your contribution';

            // News uses reporterId.
            // Events use userId.
            final ownerId =
                content['reporterId']?.toString() ??
                    content['userId']?.toString();

            if (ownerId != null &&
                ownerId.isNotEmpty) {
            }
          }
        }
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            decision == 'dismissed'
                ? 'Report dismissed successfully.'
                : 'Report resolved successfully.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to update report: $e',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }
  Future<void> _removeContent({
    required String contentId,
    required String contentType,
    required List<QueryDocumentSnapshot<Map<String, dynamic>>>
    reports,
  }) async {
    final type = contentType.toLowerCase();

    String? collection;

    if (type == 'news') {
      collection = 'news';
    } else if (type == 'event') {
      collection = 'city_events';
    }

    if (collection == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'This content type cannot be removed from here.',
          ),
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Remove Content?',
          ),
          content: const Text(
            'This will remove the reported content from City Pulse. '
                'The report will remain recorded for moderation history.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              child: const Text('Remove'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    setState(() {
      _loading = true;
    });

    try {
      final batch = _firestore.batch();

      // Remove the content itself.
      final contentReference = _firestore
          .collection(collection)
          .doc(contentId);

      batch.delete(contentReference);

      // Keep the report documents as moderation history.
      final now = FieldValue.serverTimestamp();

      for (final report in reports) {
        batch.update(
          report.reference,
          {
            'status': 'resolved',
            'adminDecision': 'content_removed',
            'reviewedAt': now,
          },
        );
      }

      await batch.commit();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Content removed and report resolved.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to remove content: $e',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  void _openReportDetails(
      BuildContext context,
      String contentId,
      String contentType,
      List<QueryDocumentSnapshot<Map<String, dynamic>>>
      reports,
      ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(28),
        ),
      ),
      builder: (_) {
        return _ReportDetailsSheet(
          contentId: contentId,
          contentType: contentType,
          reports: reports,
          getContent: _getContent,
          updateReports: _updateReports,
          removeContent: _removeContent,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Content Reports',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Stack(
        children: [
          StreamBuilder<
              QuerySnapshot<Map<String, dynamic>>>(
            stream: _firestore
                .collection('content_reports')
                .where('status', isEqualTo: 'pending')
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState ==
                  ConnectionState.waiting &&
                  !snapshot.hasData) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'Unable to load reports.\n\n'
                          '${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }

              final documents =
                  snapshot.data?.docs ?? [];

              if (documents.isEmpty) {
                return _buildEmptyState();
              }

              // Group reports belonging to the same content.
              final Map<String,
                  List<QueryDocumentSnapshot<Map<String, dynamic>>>>
              groupedReports = {};

              for (final report in documents) {
                final data = report.data();

                final contentId =
                data['contentId']?.toString();

                if (contentId == null ||
                    contentId.isEmpty) {
                  continue;
                }

                groupedReports.putIfAbsent(
                  contentId,
                      () => [],
                );

                groupedReports[contentId]!.add(
                  report,
                );
              }

              final entries =
              groupedReports.entries.toList();

              return RefreshIndicator(
                onRefresh: () async {
                  setState(() {});
                },
                child: ListView(
                  physics:
                  const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  children: [
                    _buildHeader(
                      documents.length,
                      entries.length,
                    ),
                    const SizedBox(height: 14),
                    ...entries.map(
                          (entry) {
                        final reports = entry.value;

                        final firstData =
                        reports.first.data();

                        final contentType =
                            firstData['contentType']
                                ?.toString() ??
                                'unknown';

                        return Padding(
                          padding:
                          const EdgeInsets.only(
                            bottom: 14,
                          ),
                          child: _ReportCard(
                            contentId: entry.key,
                            contentType: contentType,
                            reports: reports,
                            getContent: _getContent,
                            onReview: () {
                              _openReportDetails(
                                context,
                                entry.key,
                                contentType,
                                reports,
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ],
                ),
              );
            },
          ),

          if (_loading)
            Container(
              color:
              Colors.black.withValues(alpha: 0.15),
              child: const Center(
                child: Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator(),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeader(
      int totalReports,
      int reportedContentCount,
      ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xff1565C0),
            Color(0xff1976D2),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color:
              Colors.white.withValues(alpha: 0.15),
              borderRadius:
              BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.flag_rounded,
              color: Colors.white,
              size: 29,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                const Text(
                  'Moderation Center',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '$reportedContentCount reported '
                      '${reportedContentCount == 1 ? 'item' : 'items'} • '
                      '$totalReports total '
                      '${totalReports == 1 ? 'report' : 'reports'}',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment:
          MainAxisAlignment.center,
          children: [
            const SizedBox(height: 100),
            Container(
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: Colors.green.withValues(
                  alpha: 0.10,
                ),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.verified_rounded,
                size: 55,
                color: Colors.green,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'No Content Reports',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Reported content will appear here '
                  'for administrator review.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  final String contentId;
  final String contentType;

  final List<
      QueryDocumentSnapshot<Map<String, dynamic>>>
  reports;

  final Future<Map<String, dynamic>?> Function(
      String,
      String,
      ) getContent;

  final VoidCallback onReview;

  const _ReportCard({
    required this.contentId,
    required this.contentType,
    required this.reports,
    required this.getContent,
    required this.onReview,
  });

  @override
  Widget build(BuildContext context) {
    final reasonCounts =
    _getReasonCounts(reports);

    final pendingCount = reports.where((report) {
      final status =
      report.data()['status']
          ?.toString()
          .toLowerCase();

      return status == null ||
          status == 'pending';
    }).length;

    return FutureBuilder<Map<String, dynamic>?>(
      future: getContent(
        contentId,
        contentType,
      ),
      builder: (context, snapshot) {
        final data = snapshot.data;

        final title =
            data?['title']?.toString() ??
                'Content unavailable';

        final contentExists =
            data != null;

        final isPending =
            pendingCount > 0;

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius:
            BorderRadius.circular(20),
            border: Border.all(
              color: isPending
                  ? Colors.orange
                  .withValues(alpha: 0.18)
                  : Colors.green
                  .withValues(alpha: 0.15),
            ),
            boxShadow: [
              BoxShadow(
                color:
                Colors.black.withValues(
                  alpha: 0.06,
                ),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(17),
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: _typeColor(
                          contentType,
                        ).withValues(
                          alpha: 0.12,
                        ),
                        borderRadius:
                        BorderRadius.circular(15),
                      ),
                      child: Icon(
                        _typeIcon(
                          contentType,
                        ),
                        color: _typeColor(
                          contentType,
                        ),
                      ),
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment
                            .start,
                        children: [
                          Text(
                            title,
                            maxLines: 2,
                            overflow:
                            TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight:
                              FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _displayType(
                              contentType,
                            ),
                            style: TextStyle(
                              color:
                              Colors.grey.shade600,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding:
                      const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isPending
                            ? Colors.orange
                            .withValues(
                          alpha: 0.10,
                        )
                            : Colors.green
                            .withValues(
                          alpha: 0.10,
                        ),
                        borderRadius:
                        BorderRadius.circular(20),
                      ),
                      child: Text(
                        isPending
                            ? 'Pending'
                            : 'Resolved',
                        style: TextStyle(
                          color: isPending
                              ? Colors.orange
                              : Colors.green,
                          fontWeight:
                          FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                Container(
                  padding:
                  const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(
                      alpha: 0.07,
                    ),
                    borderRadius:
                    BorderRadius.circular(13),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.flag_rounded,
                        color: Colors.orange,
                        size: 19,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${reports.length} '
                            '${reports.length == 1 ? 'Report' : 'Reports'}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      if (!contentExists)
                        const Text(
                          'Content unavailable',
                          style: TextStyle(
                            color: Colors.red,
                            fontSize: 12,
                          ),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                ...reasonCounts.entries
                    .take(3)
                    .map(
                      (entry) {
                    return Padding(
                      padding:
                      const EdgeInsets.only(
                        bottom: 5,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons
                                .subdirectory_arrow_right,
                            size: 15,
                            color:
                            Colors.grey.shade500,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              entry.key,
                              style: TextStyle(
                                color: Colors
                                    .grey.shade700,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          Text(
                            entry.value
                                .toString(),
                            style:
                            const TextStyle(
                              fontWeight:
                              FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),

                const SizedBox(height: 8),

                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: onReview,
                    icon: const Icon(
                      Icons.visibility_rounded,
                      size: 18,
                    ),
                    label: Text(
                      isPending
                          ? 'Review Report'
                          : 'View Report',
                    ),
                    style:
                    FilledButton.styleFrom(
                      backgroundColor:
                      const Color(0xff1565C0),
                      padding:
                      const EdgeInsets.symmetric(
                        vertical: 13,
                      ),
                      shape:
                      RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(13),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Map<String, int> _getReasonCounts(
      List<
          QueryDocumentSnapshot<
              Map<String, dynamic>>>
      reports,
      ) {
    final Map<String, int> counts = {};

    for (final report in reports) {
      final reason =
      report.data()['reason']
          ?.toString()
          .trim();

      if (reason == null || reason.isEmpty) {
        continue;
      }

      counts[reason] =
          (counts[reason] ?? 0) + 1;
    }

    return counts;
  }

  Color _typeColor(String type) {
    switch (type.toLowerCase()) {
      case 'news':
        return Colors.blue;

      case 'event':
        return Colors.orange;

      default:
        return Colors.grey;
    }
  }

  IconData _typeIcon(String type) {
    switch (type.toLowerCase()) {
      case 'news':
        return Icons.article_rounded;

      case 'event':
        return Icons.event_rounded;

      default:
        return Icons.description_rounded;
    }
  }

  String _displayType(String type) {
    if (type.isEmpty) {
      return 'Unknown';
    }

    return type[0].toUpperCase() +
        type.substring(1).toLowerCase();
  }
}

class _ReportDetailsSheet extends StatefulWidget {
  final String contentId;
  final String contentType;

  final List<
      QueryDocumentSnapshot<Map<String, dynamic>>>
  reports;

  final Future<Map<String, dynamic>?> Function(
      String,
      String,
      ) getContent;

  final Future<void> Function({
  required List<
      QueryDocumentSnapshot<
          Map<String, dynamic>>>
  reports,
  required String decision,
  }) updateReports;

  final Future<void> Function({
  required String contentId,
  required String contentType,
  required List<
      QueryDocumentSnapshot<
          Map<String, dynamic>>>
  reports,
  }) removeContent;

  const _ReportDetailsSheet({
    required this.contentId,
    required this.contentType,
    required this.reports,
    required this.getContent,
    required this.updateReports,
    required this.removeContent,
  });

  @override
  State<_ReportDetailsSheet> createState() =>
      _ReportDetailsSheetState();
}

class _ReportDetailsSheetState
    extends State<_ReportDetailsSheet> {
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>?>(
      future: widget.getContent(
        widget.contentId,
        widget.contentType,
      ),
      builder: (context, snapshot) {
        final content = snapshot.data;

        final title =
            content?['title']?.toString() ??
                'Content unavailable';

        final description =
            content?['description']?.toString() ??
                '';

        final location =
            content?['location']?.toString() ??
                '';

        final pending =
            widget.reports.where((report) {
              final status =
              report.data()['status']
                  ?.toString()
                  .toLowerCase();

              return status == null ||
                  status == 'pending';
            }).isNotEmpty;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              20,
              8,
              20,
              24,
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Report Details',
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 18),

                  _infoRow(
                    Icons.title_rounded,
                    'Content',
                    title,
                  ),

                  const SizedBox(height: 12),

                  _infoRow(
                    _typeIcon(
                      widget.contentType,
                    ),
                    'Type',
                    _displayType(
                      widget.contentType,
                    ),
                  ),

                  if (location.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _infoRow(
                      Icons.location_on_rounded,
                      'Location',
                      location,
                    ),
                  ],

                  if (description.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _infoRow(
                      Icons.description_rounded,
                      'Description',
                      description,
                    ),
                  ],

                  const SizedBox(height: 22),

                  const Text(
                    'Reported Reasons',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  ..._reasonCounts()
                      .entries
                      .map(
                        (entry) {
                      return Container(
                        width:
                        double.infinity,
                        margin:
                        const EdgeInsets
                            .only(
                          bottom: 8,
                        ),
                        padding:
                        const EdgeInsets
                            .symmetric(
                          horizontal: 13,
                          vertical: 12,
                        ),
                        decoration:
                        BoxDecoration(
                          color: Colors.orange
                              .withValues(
                            alpha: 0.08,
                          ),
                          borderRadius:
                          BorderRadius
                              .circular(
                            12,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                entry.key,
                                style:
                                const TextStyle(
                                  fontWeight:
                                  FontWeight
                                      .w500,
                                ),
                              ),
                            ),
                            Text(
                              entry.value
                                  .toString(),
                              style:
                              const TextStyle(
                                color:
                                Colors.orange,
                                fontWeight:
                                FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 12),

                  Container(
                    width: double.infinity,
                    padding:
                    const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: pending
                          ? Colors.orange
                          .withValues(
                        alpha: 0.08,
                      )
                          : Colors.green
                          .withValues(
                        alpha: 0.08,
                      ),
                      borderRadius:
                      BorderRadius.circular(13),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          pending
                              ? Icons
                              .pending_rounded
                              : Icons
                              .check_circle_rounded,
                          color: pending
                              ? Colors.orange
                              : Colors.green,
                        ),
                        const SizedBox(width: 9),
                        Text(
                          pending
                              ? 'Status: Pending Review'
                              : 'Status: Resolved',
                          style: TextStyle(
                            color: pending
                                ? Colors.orange
                                : Colors.green,
                            fontWeight:
                            FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  if (pending) ...[
                    const SizedBox(height: 22),

                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          await ContentReportService.instance.dismissReports(
                            contentId: widget.contentId,
                            contentType: widget.contentType,
                            reports: widget.reports,
                          );

                          if (context.mounted) {
                            Navigator.pop(context);
                          }
                        },
                        icon: const Icon(
                          Icons
                              .check_circle_outline_rounded,
                        ),
                        label: const Text(
                          'Dismiss Report',
                        ),
                        style:
                        OutlinedButton.styleFrom(
                          foregroundColor:
                          Colors.green,
                          side:
                          const BorderSide(
                            color: Colors.green,
                          ),
                          padding:
                          const EdgeInsets
                              .symmetric(
                            vertical: 14,
                          ),
                          shape:
                          RoundedRectangleBorder(
                            borderRadius:
                            BorderRadius.circular(
                              13,
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: content == null
                            ? null
                            : () async {
                          await ContentReportService.instance
                              .removeContent(
                            contentId: widget.contentId,
                            contentType: widget.contentType,
                            reports: widget.reports,
                          );
                          if (context.mounted) {
                            Navigator.pop(
                              context,
                            );
                          }
                        },
                        icon: const Icon(
                          Icons
                              .delete_forever_rounded,
                        ),
                        label: const Text(
                          'Remove Content',
                        ),
                        style:
                        FilledButton.styleFrom(
                          backgroundColor:
                          Colors.red,
                          padding:
                          const EdgeInsets
                              .symmetric(
                            vertical: 14,
                          ),
                          shape:
                          RoundedRectangleBorder(
                            borderRadius:
                            BorderRadius.circular(
                              13,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Map<String, int> _reasonCounts() {
    final Map<String, int> counts = {};

    for (final report in widget.reports) {
      final reason =
      report.data()['reason']
          ?.toString()
          .trim();

      if (reason == null || reason.isEmpty) {
        continue;
      }

      counts[reason] =
          (counts[reason] ?? 0) + 1;
    }

    return counts;
  }

  Widget _infoRow(
      IconData icon,
      String label,
      String value,
      ) {
    return Row(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: Colors.grey.shade600,
          size: 21,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  IconData _typeIcon(String type) {
    switch (type.toLowerCase()) {
      case 'news':
        return Icons.article_rounded;

      case 'event':
        return Icons.event_rounded;

      default:
        return Icons.description_rounded;
    }
  }

  String _displayType(String type) {
    if (type.isEmpty) {
      return 'Unknown';
    }

    return type[0].toUpperCase() +
        type.substring(1).toLowerCase();
  }
}