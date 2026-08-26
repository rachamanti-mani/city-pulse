import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../services/global_search_service.dart';

import '../explore/category_explorer_screen.dart';

import '../city_news/city_news_screen.dart';
import '../city_events/city_events_screen.dart';

import '../complaints/complaint_screen.dart';

import '../profile/profile_screen.dart';
import '../profile/pages/my_contributions_screen.dart';

import '../admin/admin_dashboard_screen.dart';
import '../admin/news/pending_news_screen.dart';
import '../admin/events/pending_events_screen.dart';
import '../admin/complaints/complaint_management_screen.dart';
import '../admin/settings/admin_settings_screen.dart';
import '../admin/analytics/analytics_screen.dart';
import '../admin/users/manage_users_screen.dart';

class GlobalSearchScreen extends StatefulWidget {
  const GlobalSearchScreen({super.key});

  @override
  State<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends State<GlobalSearchScreen> {
  final TextEditingController _searchController =
  TextEditingController();

  final FocusNode _searchFocusNode = FocusNode();

  final GlobalSearchService _searchService =
      GlobalSearchService.instance;

  List<SearchItem> _results = [];

  // Temporary role.
  // We will connect this to Firebase user role in the next step.
  String _userRole = 'citizen';
  bool _isLoadingRole = true;

  @override
  void initState() {
    super.initState();

    _searchController.addListener(_performSearch);

    _loadUserRole();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _searchFocusNode.requestFocus();
      }
    });
  }

  void _performSearch() {
    final query = _searchController.text.trim();

    setState(() {
      if (query.isEmpty) {
        _results = [];
      } else {
        _results = _searchService.search(
          query,
          _userRole,
        );
      }
    });
  }
  void _openPopularSearch(String title) {
    final item = _searchService.search(
      title,
      _userRole,
    ).where(
          (item) => item.title.toLowerCase() == title.toLowerCase(),
    ).firstOrNull;

    if (item == null) {
      return;
    }

    _openResult(item);
  }
  Future<void> _loadUserRole() async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        if (!mounted) return;

        setState(() {
          _userRole = 'citizen';
          _isLoadingRole = false;
        });

        return;
      }

      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      final role =
      (doc.data()?['role'] ?? 'citizen')
          .toString()
          .trim()
          .toLowerCase();

      if (!mounted) return;

      setState(() {
        _userRole = role;
        _isLoadingRole = false;
      });

      // Refresh search results if the user already typed something.
      _performSearch();

      debugPrint('GLOBAL SEARCH USER ROLE: $_userRole');
    } catch (e) {
      debugPrint('GLOBAL SEARCH ROLE ERROR: $e');

      if (!mounted) return;

      setState(() {
        _userRole = 'citizen';
        _isLoadingRole = false;
      });
    }
  }
  @override
  void dispose() {
    _searchController.removeListener(_performSearch);
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }
  void _openResult(SearchItem item) {
    Widget? destination;

    switch (item.destinationType) {
    // ==========================================================
    // EXPLORE CATEGORIES
    // ==========================================================

      case SearchDestinationType.exploreCategory:
        if (item.placeType == null) {
          return;
        }

        destination = CategoryExplorerScreen(
          title: item.title,
          placeType: item.placeType!,
          icon: item.icon,
        );
        break;

    // ==========================================================
    // CITIZEN FEATURES
    // ==========================================================

      case SearchDestinationType.news:
        destination = const CityNewsScreen();
        break;

      case SearchDestinationType.events:
        destination = const CityEventsScreen();
        break;

      case SearchDestinationType.complaints:
        destination = const ComplaintScreen();
        break;

      case SearchDestinationType.myContributions:
        destination = const MyContributionsScreen();
        break;

      case SearchDestinationType.profile:
        destination = const ProfileScreen();
        break;

    // ==========================================================
    // ADMIN
    // ==========================================================

      case SearchDestinationType.adminDashboard:
        destination = const AdminDashboardScreen();
        break;

      case SearchDestinationType.pendingNews:
        destination = const PendingNewsScreen();
        break;

      case SearchDestinationType.pendingEvents:
        destination = const PendingEventsScreen();
        break;

      case SearchDestinationType.complaintManagement:
        destination = const ComplaintManagementScreen();
        break;

      case SearchDestinationType.adminSettings:
        destination = const AdminSettingsScreen();
        break;

    // ==========================================================
    // SUPER ADMIN
    // ==========================================================

      case SearchDestinationType.analytics:
        destination = const AnalyticsScreen();
        break;

      case SearchDestinationType.userManagement:
        destination = const ManageUsersScreen();
        break;

    // ==========================================================
    // TEMPORARILY UNCONNECTED
    // ==========================================================

      case SearchDestinationType.emergency:
        return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => destination!,
      ),
    );
  }
  IconData _getIcon(SearchItem item) {
    return item.icon;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),

      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F7FB),
        elevation: 0,

        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: Colors.black87,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),

        title: const Text(
          'Search City Pulse',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: Column(
        children: [

          // =====================================================
          // SEARCH FIELD
          // =====================================================

          Padding(
            padding: const EdgeInsets.fromLTRB(
              20,
              8,
              20,
              16,
            ),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),

              child: TextField(
                controller: _searchController,
                focusNode: _searchFocusNode,

                textInputAction: TextInputAction.search,

                decoration: InputDecoration(
                  hintText:
                  'Search anything in City Pulse...',

                  hintStyle: const TextStyle(
                    color: Colors.grey,
                    fontSize: 16,
                  ),

                  prefixIcon: const Icon(
                    Icons.search,
                    color: Color(0xFF1565C0),
                  ),

                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                    icon: const Icon(
                      Icons.clear,
                      color: Colors.grey,
                    ),
                    onPressed: () {
                      _searchController.clear();
                    },
                  )
                      : null,

                  border: InputBorder.none,

                  contentPadding:
                  const EdgeInsets.symmetric(
                    vertical: 18,
                    horizontal: 10,
                  ),
                ),
              ),
            ),
          ),

          // =====================================================
          // CONTENT
          // =====================================================

          Expanded(
            child: _buildSearchContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchContent() {
    final query = _searchController.text.trim();

    // ---------------------------------------------------------
    // EMPTY SEARCH
    // ---------------------------------------------------------

    if (query.isEmpty) {
      return _buildSuggestions();
    }

    // ---------------------------------------------------------
    // NO RESULTS
    // ---------------------------------------------------------

    if (_results.isEmpty) {
      return _buildNoResults(query);
    }

    // ---------------------------------------------------------
    // RESULTS
    // ---------------------------------------------------------

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        20,
        4,
        20,
        30,
      ),
      children: [

        Text(
          '${_results.length} result${_results.length == 1 ? '' : 's'}',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.grey,
          ),
        ),

        const SizedBox(height: 12),

        ..._results.map(
              (item) => _buildResultCard(item),
        ),
      ],
    );
  }

  // ===========================================================
  // SEARCH SUGGESTIONS
  // ===========================================================

  Widget _buildSuggestions() {
    final suggestions = [
      {
        'title': 'Hospitals',
        'icon': Icons.local_hospital,
      },
      {
        'title': 'Events',
        'icon': Icons.event,
      },
      {
        'title': 'News',
        'icon': Icons.article,
      },
      {
        'title': 'Complaints',
        'icon': Icons.report_problem,
      },
      {
        'title': 'Police',
        'icon': Icons.local_police,
      },
      {
        'title': 'Restaurants',
        'icon': Icons.restaurant,
      },
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        20,
        8,
        20,
        30,
      ),
      children: [

        const Text(
          'What are you looking for?',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 8),

        const Text(
          'Search features, services and information available in City Pulse.',
          style: TextStyle(
            fontSize: 15,
            color: Colors.grey,
          ),
        ),

        const SizedBox(height: 22),

        const Text(
          'Popular searches',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 12),

        _isLoadingRole
            ? const Center(
          child: Padding(
            padding: EdgeInsets.all(12),
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
              ),
            ),
          ),
        )
            : Wrap(
          spacing: 10,
          runSpacing: 10,
          children: suggestions
              .where((item) {
            final items =
            _searchService.getItemsForRole(_userRole);

            return items.any(
                  (available) =>
              available.title == item['title'],
            );
          })
              .map((item) {
            return ActionChip(
              avatar: Icon(
                item['icon'] as IconData,
                size: 19,
                color: const Color(0xFF1565C0),
              ),
              label: Text(
                item['title'] as String,
              ),
              onPressed: () {
                _openPopularSearch(
                  item['title'] as String,
                );
              },
            );
          })
              .toList(),
        ),

        const SizedBox(height: 30),

        _buildSearchInfoCard(),
      ],
    );
  }

  // ===========================================================
  // SEARCH INFO CARD
  // ===========================================================

  Widget _buildSearchInfoCard() {
    return Container(
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF1565C0),
            Color(0xFF42A5F5),
          ],
        ),

        borderRadius: BorderRadius.circular(22),
      ),

      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Icon(
            Icons.explore,
            color: Colors.white,
            size: 32,
          ),

          SizedBox(height: 12),

          Text(
            'Explore City Pulse',
            style: TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),

          SizedBox(height: 8),

          Text(
            'Find city services, places, news, events and features from one search.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 15,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================
  // RESULT CARD
  // ===========================================================

  Widget _buildResultCard(SearchItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),

        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),

      child: InkWell(
        borderRadius: BorderRadius.circular(18),

        onTap: () {
          _openResult(item);
        },

        child: Padding(
          padding: const EdgeInsets.all(16),

          child: Row(
            children: [

              // ICON
              Container(
                width: 54,
                height: 54,

                decoration: BoxDecoration(
                  color: const Color(0xFFE3F2FD),
                  borderRadius: BorderRadius.circular(16),
                ),

                child: Icon(
                  _getIcon(item),
                  color: const Color(0xFF1565C0),
                  size: 28,
                ),
              ),

              const SizedBox(width: 15),

              // TEXT
              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,

                  children: [

                    Text(
                      item.title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      item.subtitle,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons.arrow_forward_ios,
                size: 17,
                color: Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===========================================================
  // NO RESULTS
  // ===========================================================

  Widget _buildNoResults(String query) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            Container(
              width: 90,
              height: 90,

              decoration: BoxDecoration(
                color: const Color(0xFFE3F2FD),
                borderRadius: BorderRadius.circular(45),
              ),

              child: const Icon(
                Icons.search_off,
                size: 45,
                color: Color(0xFF1565C0),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'Nothing found',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'We couldn\'t find anything for "$query".',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Try searching for hospitals, events, news, police, restaurants or other City Pulse features.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}