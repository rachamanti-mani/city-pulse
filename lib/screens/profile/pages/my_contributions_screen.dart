import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../models/contribution.dart';
import '../../../services/contribution_service.dart';
import '../../../services/admin_settings_service.dart';
import '../../../services/content_report_service.dart';
import '../../news/post_news_screen.dart';
import '../../events/post_event_screen.dart';
import '../../../services/notification_service.dart';

class MyContributionsScreen extends StatefulWidget {
  const MyContributionsScreen({super.key});

  @override
  State<MyContributionsScreen> createState() =>
      _MyContributionsScreenState();
}

class _MyContributionsScreenState
    extends State<MyContributionsScreen> {
  final ContributionService _service = ContributionService();
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;
  List<Contribution> contributions = [];

  bool isLoading = true;

  String selectedFilter = 'All';

  bool _allowEditingAfterSubmission = false;

  bool _allowDeletePendingSubmissions = false;

  bool _showRejectedContributions = true;

  bool _showRejectionReason = true;

  @override
  void initState() {
    super.initState();

    loadContributions();
    loadEditingSetting();
    loadDeleteSetting();
    loadRejectedContributionsSetting();
    loadRejectionReasonSetting();
  }
  String _reportDescription(
      List<Map<String, dynamic>> reports,
      ) {
    if (reports.isEmpty) {
      return '';
    }

    final pending = reports.any(
          (report) =>
      (report['status'] ?? 'pending')
          .toString()
          .toLowerCase() ==
          'pending',
    );

    if (pending) {
      return 'An administrator will review the reported content.';
    }

    final removed = reports.any(
          (report) =>
      (report['adminDecision'] ?? '')
          .toString()
          .toLowerCase() ==
          'content_removed',
    );

    if (removed) {
      return 'Your contribution was removed after moderation review.';
    }

    final dismissed = reports.any(
          (report) =>
      (report['adminDecision'] ?? '')
          .toString()
          .toLowerCase() ==
          'dismissed',
    );

    if (dismissed) {
      return 'The report was reviewed and no action was taken.';
    }

    return 'An administrator will review the reported content.';
  }
  Future<void> loadRejectionReasonSetting() async {
    final enabled =
    await AdminSettingsService.instance
        .getShowRejectionReason();

    if (!mounted) return;

    setState(() {
      _showRejectionReason = enabled;
    });
  }

  Future<void> loadEditingSetting() async {
    final enabled =
    await AdminSettingsService.instance
        .getAllowEditingAfterSubmission();

    if (!mounted) return;

    setState(() {
      _allowEditingAfterSubmission = enabled;
    });
  }

  Future<void> loadDeleteSetting() async {
    final enabled =
    await AdminSettingsService.instance
        .getAllowDeletePendingSubmissions();

    if (!mounted) return;

    setState(() {
      _allowDeletePendingSubmissions = enabled;
    });
  }

  Future<void> loadRejectedContributionsSetting() async {
    final enabled =
    await AdminSettingsService.instance
        .getShowRejectedContributions();

    if (!mounted) return;

    setState(() {
      _showRejectedContributions = enabled;
    });
  }

  Future<void> loadContributions() async {
    try {
      final data = await _service.getMyContributions();

      if (!mounted) return;

      setState(() {
        contributions = data;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });
    }
  }

  List<Contribution> get filteredContributions {
    List<Contribution> visible =
    List<Contribution>.from(contributions);

    if (!_showRejectedContributions) {
      visible = visible
          .where(
            (item) =>
        item.status.toLowerCase() != 'rejected',
      )
          .toList();
    }

    if (selectedFilter == 'All') {
      return visible;
    }

    return visible
        .where((item) => item.type == selectedFilter)
        .toList();
  }

  int get approvedCount {
    return contributions
        .where(
          (item) =>
      item.status.toLowerCase() == 'approved',
    )
        .length;
  }

  int get pendingCount {
    return contributions
        .where(
          (item) =>
      item.status.toLowerCase() == 'pending',
    )
        .length;
  }

  int get rejectedCount {
    if (!_showRejectedContributions) {
      return 0;
    }

    return contributions
        .where(
          (item) =>
      item.status.toLowerCase() == 'rejected',
    )
        .length;
  }

  int get newsCount {
    return contributions
        .where(
          (item) =>
      item.type.toLowerCase() == 'news',
    )
        .length;
  }

  int get eventCount {
    return contributions
        .where(
          (item) =>
      item.type.toLowerCase() == 'event',
    )
        .length;
  }

  int get complaintCount {
    return contributions
        .where(
          (item) =>
      item.type.toLowerCase() == 'complaint',
    )
        .length;
  }

  int get visibleContributionCount {
    if (_showRejectedContributions) {
      return contributions.length;
    }

    return contributions
        .where(
          (item) =>
      item.status.toLowerCase() != 'rejected',
    )
        .length;
  }

  Color typeColor(String type) {
    switch (type.toLowerCase()) {
      case 'news':
        return Colors.blue;

      case 'event':
        return Colors.orange;

      case 'complaint':
        return Colors.red;

      default:
        return Colors.grey;
    }
  }

  IconData typeIcon(String type) {
    switch (type.toLowerCase()) {
      case 'news':
        return Icons.article_rounded;

      case 'event':
        return Icons.event_rounded;

      case 'complaint':
        return Icons.report_problem_rounded;

      default:
        return Icons.description_rounded;
    }
  }

  String statusDescription(
      String status,
      String type,
      String? rejectionReason,
      ) {
    final normalized = status.toLowerCase();

    if (type == 'Complaint') {
      switch (normalized) {
        case 'submitted':
          return 'Submitted for review';

        case 'in progress':
          return 'Being handled';

        case 'resolved':
          return 'Issue resolved';

        default:
          return 'Status updated';
      }
    }

    switch (normalized) {
      case 'pending':
        return 'Waiting for admin review';

      case 'approved':
        return 'Published successfully';

      case 'rejected':
        if (_showRejectionReason &&
            rejectionReason != null &&
            rejectionReason.trim().isNotEmpty) {
          return 'Reason: ${rejectionReason.trim()}';
        }

        return 'Not approved';

      default:
        return 'Status updated';
    }
  }

  Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
      case 'resolved':
        return Colors.green;

      case 'pending':
      case 'submitted':
        return Colors.orange;

      case 'in progress':
        return Colors.blue;

      case 'rejected':
        return Colors.red;

      default:
        return Colors.grey;
    }
  }

  String displayStatus(String status) {
    if (status.isEmpty) {
      return 'Unknown';
    }

    return status
        .split(' ')
        .map(
          (word) => word.isEmpty
          ? word
          : word[0].toUpperCase() +
          word.substring(1),
    )
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final filtered = filteredContributions;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Contributions',
          style: TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : RefreshIndicator(
        onRefresh: loadContributions,
        child: CustomScrollView(
          physics:
          const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: _buildHeader(),
            ),
            SliverToBoxAdapter(
              child: _buildSummary(),
            ),
            SliverToBoxAdapter(
              child: _buildFilters(),
            ),
            if (filtered.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _buildEmptyState(),
              )
            else
              SliverPadding(
                padding:
                const EdgeInsets.fromLTRB(
                  16,
                  4,
                  16,
                  24,
                ),
                sliver: SliverList(
                  delegate:
                  SliverChildBuilderDelegate(
                        (context, index) {
                      final item =
                      filtered[index];

                      return Padding(
                        padding:
                        const EdgeInsets.only(
                          bottom: 14,
                        ),
                        child: ContributionCard(
                          item: item,
                          icon:
                          typeIcon(item.type),
                          color:
                          typeColor(item.type),
                          statusColor:
                          statusColor(
                            item.status,
                          ),
                          statusDescription:
                          statusDescription(
                            item.status,
                            item.type,
                            item.rejectionReason,
                          ),
                          displayStatus:
                          displayStatus(
                            item.status,
                          ),
                          showEdit:
                          _allowEditingAfterSubmission &&
                              item.status
                                  .toLowerCase() ==
                                  'pending' &&
                              (item.type
                                  .toLowerCase() ==
                                  'news' ||
                                  item.type
                                      .toLowerCase() ==
                                      'event'),
                          showDelete:
                          _allowDeletePendingSubmissions &&
                              item.status
                                  .toLowerCase() ==
                                  'pending' &&
                              (item.type
                                  .toLowerCase() ==
                                  'news' ||
                                  item.type
                                      .toLowerCase() ==
                                      'event'),
                          onDeleted: () {
                            setState(() {
                              contributions
                                  .removeWhere(
                                    (contribution) =>
                                contribution.id ==
                                    item.id,
                              );
                            });
                          },
                        ),
                      );
                    },
                    childCount: filtered.length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding:
      const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          Text(
            'Your Civic Activity',
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Track everything you have shared with your city.',
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummary() {
    return Container(
      margin:
      const EdgeInsets.fromLTRB(16, 12, 16, 16),
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 18,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          colors: [
            Colors.blue.shade600,
            Colors.blue.shade400,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color:
            Colors.blue.withValues(alpha: 0.20),
            blurRadius: 14,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Row(
        children: [
          _summaryItem(
            visibleContributionCount.toString(),
            'Total',
            Icons.layers_rounded,
          ),
          _summaryDivider(),
          _summaryItem(
            approvedCount.toString(),
            'Approved',
            Icons.check_circle_rounded,
          ),
          _summaryDivider(),
          _summaryItem(
            pendingCount.toString(),
            'Pending',
            Icons.schedule_rounded,
          ),
          _summaryDivider(),
          _summaryItem(
            rejectedCount.toString(),
            'Rejected',
            Icons.cancel_rounded,
          ),
        ],
      ),
    );
  }

  Widget _summaryItem(
      String value,
      String label,
      IconData icon,
      ) {
    return Expanded(
      child: Column(
        children: [
          Icon(
            icon,
            color: Colors.white,
            size: 20,
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color:
              Colors.white.withValues(alpha: 0.9),
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryDivider() {
    return Container(
      height: 48,
      width: 1,
      color: Colors.white.withValues(alpha: 0.25),
    );
  }

  Widget _buildFilters() {
    final filters = [
      'All',
      'News',
      'Event',
      'Complaint',
    ];

    return SizedBox(
      height: 52,
      child: ListView.separated(
        padding:
        const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        separatorBuilder: (_, __) =>
        const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final filter = filters[index];
          final selected =
              selectedFilter == filter;

          return ChoiceChip(
            label: Text(
              filter == 'All'
                  ? 'All ($visibleContributionCount)'
                  : filter == 'News'
                  ? 'News ($newsCount)'
                  : filter == 'Event'
                  ? 'Events ($eventCount)'
                  : 'Complaints ($complaintCount)',
            ),
            selected: selected,
            onSelected: (_) {
              setState(() {
                selectedFilter = filter;
              });
            },
            avatar: Icon(
              filter == 'All'
                  ? Icons.grid_view_rounded
                  : typeIcon(
                filter == 'Event'
                    ? 'Event'
                    : filter,
              ),
              size: 18,
            ),
          );
        },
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
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color:
                Colors.blue.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.volunteer_activism_rounded,
                size: 54,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              selectedFilter == 'All'
                  ? 'No Contributions Yet'
                  : 'No $selectedFilter Contributions',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Your News, Events and Complaints will appear here.',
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

class ContributionCard extends StatelessWidget {
  final Contribution item;
  final IconData icon;
  final Color color;
  final Color statusColor;
  final String statusDescription;
  final String displayStatus;
  final bool showEdit;
  final bool showDelete;
  final VoidCallback onDeleted;

  const ContributionCard({
    super.key,
    required this.item,
    required this.icon,
    required this.color,
    required this.statusColor,
    required this.statusDescription,
    required this.displayStatus,
    required this.showEdit,
    required this.showDelete,
    required this.onDeleted,
  });

  String _reportStatusText(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> reports,
      ) {
    if (reports.isEmpty) {
      return '';
    }

    final pending = reports.any(
          (report) =>
      (report.data()['status'] ?? 'pending')
          .toString()
          .toLowerCase() ==
          'pending',
    );

    if (pending) {
      return 'Under Review';
    }

    final removed = reports.any(
          (report) =>
      (report.data()['adminDecision'] ?? '')
          .toString()
          .toLowerCase() ==
          'content_removed',
    );

    if (removed) {
      return 'Content Removed';
    }

    final dismissed = reports.any(
          (report) =>
      (report.data()['adminDecision'] ?? '')
          .toString()
          .toLowerCase() ==
          'dismissed',
    );

    if (dismissed) {
      return 'No Action Taken';
    }

    return 'Under Review';
  }

  String _reportDescription(String status) {
    switch (status) {
      case 'Content Removed':
        return 'Your contribution was removed after moderation review.';
      case 'No Action Taken':
        return 'The report was reviewed and no action was taken.';
      default:
        return 'An administrator will review the reported content.';
    }
  }

  void _showReportSummary(
      BuildContext context,
      List<QueryDocumentSnapshot<Map<String, dynamic>>> reports,
      String status,
      Color reportColor,
      IconData reportIcon,
      ) {
    final Map<String, int> reasonCounts = {};

    for (final report in reports) {
      final reason =
      (report.data()['reason'] ?? 'Other').toString().trim();

      if (reason.isEmpty) {
        continue;
      }

      reasonCounts[reason] =
          (reasonCounts[reason] ?? 0) + 1;
    }

    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              20,
              8,
              20,
              24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.flag_rounded,
                      color: reportColor,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Content Reports',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Your contribution has received '
                      '${reports.length} '
                      '${reports.length == 1 ? 'report' : 'reports'}.',
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 18),
                if (reasonCounts.isEmpty)
                  const Text(
                    'No report reason available.',
                  )
                else
                  ...reasonCounts.entries.map(
                        (entry) {
                      return Padding(
                        padding:
                        const EdgeInsets.only(bottom: 10),
                        child: Container(
                          width: double.infinity,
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
                            BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  entry.key,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight:
                                    FontWeight.w500,
                                  ),
                                ),
                              ),
                              Text(
                                entry.value.toString(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.orange,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: reportColor.withValues(
                      alpha: 0.08,
                    ),
                    borderRadius:
                    BorderRadius.circular(13),
                  ),
                  child: Row(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Icon(
                        reportIcon,
                        color: reportColor,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Text(
                              status,
                              style: TextStyle(
                                color: reportColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              _reportDescription(status),
                              style: TextStyle(
                                color: Colors.grey.shade700,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final formattedDate =
    DateFormat('dd MMM yyyy').format(item.date);

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream:
      ContentReportService.instance
          .reportsForContent(item.id),
      builder: (context, snapshot) {
        final reports =
            snapshot.data?.docs ?? [];

        final reportCount = reports.length;

        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color:
              color.withValues(alpha: 0.10),
            ),
            boxShadow: [
              BoxShadow(
                color:
                Colors.black.withValues(alpha: 0.07),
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
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: color.withValues(
                          alpha: 0.12,
                        ),
                        borderRadius:
                        BorderRadius.circular(16),
                      ),
                      child: Icon(
                        icon,
                        color: color,
                        size: 27,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            maxLines: 2,
                            overflow:
                            TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight:
                              FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Row(
                            children: [
                              Icon(
                                _typeSmallIcon(
                                  item.type,
                                ),
                                size: 15,
                                color:
                                Colors.grey.shade600,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                item.type,
                                style: TextStyle(
                                  color:
                                  Colors.grey.shade600,
                                  fontSize: 13,
                                  fontWeight:
                                  FontWeight.w500,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '•',
                                style: TextStyle(
                                  color:
                                  Colors.grey.shade400,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                Icons
                                    .calendar_today_rounded,
                                size: 13,
                                color:
                                Colors.grey.shade500,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                formattedDate,
                                style: TextStyle(
                                  color:
                                  Colors.grey.shade600,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Existing status section
                Container(
                  padding:
                  const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(
                      alpha: 0.08,
                    ),
                    borderRadius:
                    BorderRadius.circular(13),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _statusIcon(item.status),
                        color: statusColor,
                        size: 19,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Text(
                              displayStatus,
                              style: TextStyle(
                                color: statusColor,
                                fontWeight:
                                FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              statusDescription,
                              style: TextStyle(
                                color:
                                Colors.grey.shade700,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: ContentReportService.instance
                      .reportsForContent(item.id),
                  builder: (context, reportSnapshot) {
                    final reports =
                        reportSnapshot.data?.docs ?? [];

                    if (reports.isEmpty) {
                      return const SizedBox.shrink();
                    }

                    final status = _reportStatusText(reports);
                    final isPending = status == 'Under Review';
                    final isRemoved = status == 'Content Removed';

                    final reportColor = isPending
                        ? Colors.orange
                        : isRemoved
                        ? Colors.red
                        : Colors.green;

                    final reportIcon = isPending
                        ? Icons.pending_rounded
                        : isRemoved
                        ? Icons.delete_forever_rounded
                        : Icons.check_circle_rounded;

                    return Container(
                      margin: const EdgeInsets.only(top: 10),
                      decoration: BoxDecoration(
                        color: reportColor.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: reportColor.withValues(alpha: 0.30),
                        ),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          _showReportSummary(
                            context,
                            reports,
                            status,
                            reportColor,
                            reportIcon,
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 13,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.flag_rounded,
                                color: reportColor,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      isPending
                                          ? 'Reported by users'
                                          : status,
                                      style: TextStyle(
                                        color: reportColor,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      '${reports.length} '
                                          '${reports.length == 1 ? 'report' : 'reports'}'
                                          ' • $status',
                                      style: TextStyle(
                                        color: Colors.grey.shade700,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.chevron_right_rounded,
                                color: Colors.grey.shade500,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),

                if (showEdit) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        if (item.type
                            .toLowerCase() ==
                            'news') {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  PostNewsScreen(
                                    editNewsId: item.id,
                                  ),
                            ),
                          );
                        } else if (item.type
                            .toLowerCase() ==
                            'event') {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  PostEventScreen(
                                    editEventId: item.id,
                                  ),
                            ),
                          );
                        }
                      },
                      icon: const Icon(
                        Icons.edit_rounded,
                      ),
                      label: const Text(
                        'Edit Contribution',
                      ),
                      style:
                      OutlinedButton.styleFrom(
                        padding:
                        const EdgeInsets.symmetric(
                          vertical: 13,
                        ),
                        shape:
                        RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],

                if (showDelete) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final confirmed =
                        await showDialog<bool>(
                          context: context,
                          builder:
                              (dialogContext) {
                            return AlertDialog(
                              title: const Text(
                                'Delete Contribution?',
                              ),
                              content: Text(
                                'Are you sure you want to delete '
                                    '"${item.title}"? '
                                    'This action cannot be undone.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(
                                      dialogContext,
                                      false,
                                    );
                                  },
                                  child:
                                  const Text(
                                    'Cancel',
                                  ),
                                ),
                                FilledButton(
                                  onPressed: () {
                                    Navigator.pop(
                                      dialogContext,
                                      true,
                                    );
                                  },
                                  style:
                                  FilledButton
                                      .styleFrom(
                                    backgroundColor:
                                    Colors.red,
                                  ),
                                  child:
                                  const Text(
                                    'Delete',
                                  ),
                                ),
                              ],
                            );
                          },
                        );

                        if (confirmed != true) {
                          return;
                        }

                        try {
                          await ContributionService()
                              .deleteMyPendingContribution(
                            item,
                          );

                          if (!context.mounted) {
                            return;
                          }

                          onDeleted();

                          ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Contribution deleted successfully.',
                              ),
                            ),
                          );
                        } catch (e) {
                          if (!context.mounted) {
                            return;
                          }

                          ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Failed to delete contribution: $e',
                              ),
                            ),
                          );
                        }
                      },
                      icon: const Icon(
                        Icons
                            .delete_outline_rounded,
                      ),
                      label: const Text(
                        'Delete Contribution',
                      ),
                      style:
                      OutlinedButton.styleFrom(
                        foregroundColor:
                        Colors.red,
                        side: const BorderSide(
                          color: Colors.red,
                        ),
                        padding:
                        const EdgeInsets.symmetric(
                          vertical: 13,
                        ),
                        shape:
                        RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  IconData _typeSmallIcon(String type) {
    switch (type.toLowerCase()) {
      case 'news':
        return Icons.article_rounded;

      case 'event':
        return Icons.event_rounded;

      case 'complaint':
        return Icons.report_problem_rounded;

      default:
        return Icons.description_rounded;
    }
  }

  IconData _statusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
      case 'resolved':
        return Icons.check_circle_rounded;

      case 'pending':
      case 'submitted':
        return Icons.schedule_rounded;

      case 'in progress':
        return Icons.build_rounded;

      case 'rejected':
        return Icons.cancel_rounded;

      default:
        return Icons.info_rounded;
    }
  }
}
