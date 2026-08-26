import 'package:flutter/material.dart';

enum SearchDestinationType {
  exploreCategory,
  news,
  events,
  complaints,
  myContributions,
  profile,
  emergency,
  adminDashboard,
  pendingNews,
  pendingEvents,
  complaintManagement,
  adminSettings,
  analytics,
  userManagement,
}

class SearchItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<String> keywords;
  final String minimumRole;

  // Used for Explore categories.
  final SearchDestinationType destinationType;
  final String? placeType;

  const SearchItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.keywords,
    required this.destinationType,
    this.placeType,
    this.minimumRole = 'citizen',
  });
}

class GlobalSearchService {
  GlobalSearchService._();

  static final GlobalSearchService instance =
  GlobalSearchService._();

  // ============================================================
  // ROLE ACCESS
  // ============================================================

  bool _hasAccess(
      String userRole,
      String minimumRole,
      ) {
    final role = userRole.toLowerCase().trim();

    if (minimumRole == 'citizen') {
      return true;
    }

    if (minimumRole == 'admin') {
      return role == 'admin' ||
          role == 'super_admin';
    }

    if (minimumRole == 'super_admin') {
      return role == 'super_admin';
    }

    return false;
  }

  // ============================================================
  // SEARCH CATALOG
  // ============================================================

  final List<SearchItem> _items = const [

    // ==========================================================
    // CITY CONTENT
    // ==========================================================

    SearchItem(
      title: 'News',
      subtitle: 'Latest city news and updates',
      icon: Icons.article,
      destinationType: SearchDestinationType.news,
      keywords: [
        'news',
        'city news',
        'latest news',
        'updates',
        'headlines',
      ],
    ),

    SearchItem(
      title: 'Events',
      subtitle: 'Discover events happening in the city',
      icon: Icons.event,
      destinationType: SearchDestinationType.events,
      keywords: [
        'event',
        'events',
        'programs',
        'activities',
      ],
    ),

    SearchItem(
      title: 'Complaints',
      subtitle: 'Report and track civic complaints',
      icon: Icons.report_problem,
      destinationType: SearchDestinationType.complaints,
      keywords: [
        'complaint',
        'complaints',
        'report',
        'civic issue',
        'problem',
      ],
    ),

    // ==========================================================
    // EXPLORE CATEGORIES
    // ==========================================================

    SearchItem(
      title: 'Hospitals',
      subtitle: 'Find nearby hospitals',
      icon: Icons.local_hospital,
      destinationType:
      SearchDestinationType.exploreCategory,
      placeType: 'hospital',
      keywords: [
        'hospital',
        'hospitals',
        'medical',
        'health',
        'healthcare',
      ],
    ),

    SearchItem(
      title: 'Police',
      subtitle: 'Find nearby police stations',
      icon: Icons.local_police,
      destinationType:
      SearchDestinationType.exploreCategory,
      placeType: 'police',
      keywords: [
        'police',
        'police station',
        'station',
        'law',
        'security',
      ],
    ),

    SearchItem(
      title: 'Fire Station',
      subtitle: 'Find nearby fire stations',
      icon: Icons.local_fire_department,
      destinationType:
      SearchDestinationType.exploreCategory,
      placeType: 'fire_station',
      keywords: [
        'fire',
        'fire station',
        'emergency',
      ],
    ),

    SearchItem(
      title: 'Transport',
      subtitle: 'Find buses and transport services',
      icon: Icons.directions_bus,
      destinationType:
      SearchDestinationType.exploreCategory,
      placeType: 'bus_station',
      keywords: [
        'transport',
        'bus',
        'buses',
        'bus station',
        'travel',
      ],
    ),

    SearchItem(
      title: 'Parking',
      subtitle: 'Find nearby parking places',
      icon: Icons.local_parking,
      destinationType:
      SearchDestinationType.exploreCategory,
      placeType: 'parking',
      keywords: [
        'parking',
        'car parking',
        'bike parking',
      ],
    ),

    SearchItem(
      title: 'Hotels',
      subtitle: 'Find nearby hotels',
      icon: Icons.hotel,
      destinationType:
      SearchDestinationType.exploreCategory,
      placeType: 'hotel',
      keywords: [
        'hotel',
        'hotels',
        'stay',
        'accommodation',
      ],
    ),

    SearchItem(
      title: 'Restaurants',
      subtitle: 'Find nearby restaurants',
      icon: Icons.restaurant,
      destinationType:
      SearchDestinationType.exploreCategory,
      placeType: 'restaurant',
      keywords: [
        'restaurant',
        'restaurants',
        'food',
        'eat',
        'dining',
      ],
    ),

    SearchItem(
      title: 'Pharmacy',
      subtitle: 'Find nearby pharmacies',
      icon: Icons.local_pharmacy,
      destinationType:
      SearchDestinationType.exploreCategory,
      placeType: 'pharmacy',
      keywords: [
        'pharmacy',
        'medicine',
        'medicines',
        'medical store',
      ],
    ),

    SearchItem(
      title: 'Petrol',
      subtitle: 'Find nearby petrol stations',
      icon: Icons.local_gas_station,
      destinationType:
      SearchDestinationType.exploreCategory,
      placeType: 'gas_station',
      keywords: [
        'petrol',
        'petrol pump',
        'fuel',
        'gas station',
      ],
    ),

    SearchItem(
      title: 'Shopping',
      subtitle: 'Find shopping places nearby',
      icon: Icons.shopping_bag,
      destinationType:
      SearchDestinationType.exploreCategory,
      placeType: 'shopping_mall',
      keywords: [
        'shopping',
        'mall',
        'shopping mall',
        'stores',
        'shops',
      ],
    ),

    SearchItem(
      title: 'Tourism',
      subtitle: 'Explore tourist attractions',
      icon: Icons.travel_explore,
      destinationType:
      SearchDestinationType.exploreCategory,
      placeType: 'tourist_attraction',
      keywords: [
        'tourism',
        'tourist',
        'places',
        'tourist places',
        'attractions',
        'travel',
      ],
    ),

    SearchItem(
      title: 'Banks',
      subtitle: 'Find nearby banks',
      icon: Icons.account_balance,
      destinationType:
      SearchDestinationType.exploreCategory,
      placeType: 'bank',
      keywords: [
        'bank',
        'banks',
        'atm',
        'money',
      ],
    ),

    // ==========================================================
    // PERSONAL FEATURES
    // ==========================================================

    SearchItem(
      title: 'My Contributions',
      subtitle: 'View your News, Events and Complaints',
      icon: Icons.volunteer_activism,
      destinationType:
      SearchDestinationType.myContributions,
      keywords: [
        'my contributions',
        'contributions',
        'my news',
        'my events',
        'my complaints',
        'posted',
      ],
    ),

    SearchItem(
      title: 'Profile',
      subtitle: 'Manage your City Pulse profile',
      icon: Icons.person,
      destinationType:
      SearchDestinationType.profile,
      keywords: [
        'profile',
        'account',
        'my account',
      ],
    ),

    SearchItem(
      title: 'Emergency',
      subtitle: 'Access emergency services',
      icon: Icons.emergency,
      destinationType:
      SearchDestinationType.emergency,
      keywords: [
        'emergency',
        'help',
        'ambulance',
        'emergency services',
      ],
    ),

    // ==========================================================
    // ADMIN FEATURES
    // ==========================================================

    SearchItem(
      title: 'Admin Panel',
      subtitle: 'Manage City Pulse administration',
      icon: Icons.dashboard,
      destinationType:
      SearchDestinationType.adminDashboard,
      keywords: [
        'admin',
        'admin panel',
        'admin dashboard',
        'management',
      ],
      minimumRole: 'admin',
    ),

    SearchItem(
      title: 'Pending News',
      subtitle: 'Review submitted news',
      icon: Icons.fact_check,
      destinationType:
      SearchDestinationType.pendingNews,
      keywords: [
        'pending news',
        'review news',
        'approve news',
        'news approval',
      ],
      minimumRole: 'admin',
    ),

    SearchItem(
      title: 'Pending Events',
      subtitle: 'Review submitted events',
      icon: Icons.event_available,
      destinationType:
      SearchDestinationType.pendingEvents,
      keywords: [
        'pending events',
        'review events',
        'approve events',
        'event approval',
      ],
      minimumRole: 'admin',
    ),

    SearchItem(
      title: 'Complaint Management',
      subtitle: 'Manage citizen complaints',
      icon: Icons.assignment_late,
      destinationType:
      SearchDestinationType.complaintManagement,
      keywords: [
        'complaint management',
        'manage complaints',
        'pending complaints',
        'resolve complaints',
      ],
      minimumRole: 'admin',
    ),

    SearchItem(
      title: 'Admin Settings',
      subtitle: 'Manage administration settings',
      icon: Icons.settings,
      destinationType:
      SearchDestinationType.adminSettings,
      keywords: [
        'admin settings',
        'settings',
        'administration settings',
      ],
      minimumRole: 'admin',
    ),

    // ==========================================================
    // SUPER ADMIN FEATURES
    // ==========================================================

    SearchItem(
      title: 'Analytics',
      subtitle: 'View City Pulse analytics',
      icon: Icons.analytics,
      destinationType:
      SearchDestinationType.analytics,
      keywords: [
        'analytics',
        'statistics',
        'stats',
        'reports',
        'analytics dashboard',
      ],
      minimumRole: 'super_admin',
    ),

    SearchItem(
      title: 'User Management',
      subtitle: 'Manage City Pulse users and roles',
      icon: Icons.manage_accounts,
      destinationType:
      SearchDestinationType.userManagement,
      keywords: [
        'users',
        'user management',
        'manage users',
        'roles',
        'accounts',
      ],
      minimumRole: 'super_admin',
    ),
  ];

  // ============================================================
  // ITEMS AVAILABLE FOR ROLE
  // ============================================================

  List<SearchItem> getItemsForRole(
      String userRole,
      ) {
    return _items
        .where(
          (item) => _hasAccess(
        userRole,
        item.minimumRole,
      ),
    )
        .toList();
  }

  // ============================================================
  // SEARCH
  // ============================================================

  List<SearchItem> search(
      String query,
      String userRole,
      ) {
    final text = query.trim().toLowerCase();

    if (text.isEmpty) {
      return [];
    }

    final availableItems =
    getItemsForRole(userRole);

    return availableItems.where((item) {
      final titleMatch =
      item.title.toLowerCase().contains(text);

      final subtitleMatch =
      item.subtitle.toLowerCase().contains(text);

      final keywordMatch = item.keywords.any(
            (keyword) =>
            keyword.toLowerCase().contains(text),
      );

      return titleMatch ||
          subtitleMatch ||
          keywordMatch;
    }).toList();
  }
}