import 'package:flutter/material.dart';
import '../../widgets/home/header_section.dart';
import '../../widgets/home/weather_hero_card.dart';
import '../../services/location_service.dart';
import 'package:geolocator/geolocator.dart';
import '../favorites/favorite_screen.dart';
import '../profile/profile_screen.dart';
import '../explore/explore_screen.dart';
import '../city_news/city_news_screen.dart';
import '../city_events/city_events_screen.dart';
import '../complaints/complaint_screen.dart';
import '../../models/city_event.dart';
import '../../widgets/home/city_updates_section.dart';
import '../../services/city_event_service.dart';
import '../../widgets/home/citizen_services_section.dart';
import '../../features/news/models/news_model.dart';
import '../../features/news/services/news_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/notification_service.dart';
import '../../services/sos_service.dart';
import '../../services/emergency_service.dart';
import '../../features/alerts/screens/alerts_screen.dart';
import '../../widgets/route_assistant_card.dart';
import '../search/global_search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Position? currentPosition;
  String locationText = "Getting location...";
  int _selectedIndex = 0;

  List<NewsModel> newsList = [];
  List<CityEvent> eventList = [];

  final NewsService _newsService = NewsService.instance;
  final CityEventService _eventService = CityEventService();

  @override
  void initState() {
    super.initState();
    _initializeHome();

    NotificationService.instance.createNotification(
      userId: FirebaseAuth.instance.currentUser!.uid,
      title: "Welcome",
      message: "Notification service is working.",
      type: "app",
      category: "citypulse",
      priority: "low",
      route: "/home",
      referenceId: "",
    );
  }

  Future<void> _initializeHome() async {
    await getLocation();
  }


  Future<void> loadEvents() async {
    try {
      final data = await _eventService.getLatestEvents();
      if (!mounted) return;

      setState(() {
        eventList = data;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load event list'),
          ),
        );
      }
    }
  }

  Future<void> getLocation() async {
    try {
      // Get GPS position first
      final Position position =
      await LocationService().getCurrentLocation();

      if (!mounted) return;

      // Show that GPS location is available immediately
      setState(() {
        currentPosition = position;
        locationText = "Getting address...";
      });

      // Reverse geocoding is a separate operation
      try {
        final String city =
        await LocationService().getCurrentAddress();

        if (!mounted) return;

        setState(() {
          locationText = city;
        });
      } catch (e) {
        debugPrint("Reverse geocoding failed: $e");

        if (!mounted) return;

        // GPS is working even if address lookup fails
        setState(() {
          locationText =
          "${position.latitude.toStringAsFixed(4)}, "
              "${position.longitude.toStringAsFixed(4)}";
        });
      }
    } catch (e) {
      debugPrint("Location error: $e");

      if (!mounted) return;

      setState(() {
        locationText = "Location Unavailable";
      });
    }
  }

  Widget buildSearchBar() {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => GlobalSearchScreen(),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black12.withValues(alpha: .05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: AbsorbPointer(
          child: TextField(
            decoration: InputDecoration(
              hintText: "Search anything in City Pulse...",
              prefixIcon: const Icon(
                Icons.search,
              ),
              suffixIcon: const Icon(
                Icons.tune,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                vertical: 16,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildHealthScore() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black12.withValues(alpha: .05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 30,
            backgroundColor: Colors.green,
            child: Icon(
              Icons.favorite,
              color: Colors.white,
              size: 30,
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  "City Health Score",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  "92 / 100",
                  style: TextStyle(
                    fontSize: 22,
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  "Everything looks good today.",
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),

      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.red,
        icon: const Icon(Icons.sos),
        label: const Text("SOS"),
        onPressed: () async {
          await SOSService.instance.sendSOS();

          if (!context.mounted) return;

          showEmergencyHub(context);
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          if (index == 0) {
            return;
          } else if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ExploreScreen(),
              ),
            );
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const FavoritesScreen(),
              ),
            );
          } else if (index == 3) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const AlertsScreen(),
              ),
            );
          } else if (index == 4) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ProfileScreen(),
              ),
            );
          }

          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.explore),
            label: "Explore",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: "Favorites",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: "Alerts",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: "Profile",
          ),
        ],
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HeaderSection(
                location: locationText,
              ),
              const SizedBox(height: 12),

              const WeatherHeroCard(),

              const SizedBox(height: 20),


              const SizedBox(height: 25),

              const SizedBox(height: 20),



              RouteAssistantCard(
                currentPosition: currentPosition,
              ),

              const SizedBox(height: 20),

              const SizedBox(height: 8),

              _buildHomeQuickActions(),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }


  // ============================================================
  // HOME QUICK ACTIONS
  // News | Events | Services | More
  // ============================================================

  Widget _buildHomeQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Quick Access",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),

        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: _quickActionButton(
                icon: Icons.article_rounded,
                title: "News",
                color: const Color(0xFF1565C0),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CityNewsScreen(),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(width: 10),

            Expanded(
              child: _quickActionButton(
                icon: Icons.event_rounded,
                title: "Events",
                color: const Color(0xFF2E7D32),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CityEventsScreen(),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(width: 10),

            Expanded(
              child: _quickActionButton(
                icon: Icons.account_balance_rounded,
                title: "Services",
                color: const Color(0xFF00897B),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ServicesScreen(),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(width: 10),

            Expanded(
              child: _quickActionButton(
                icon: Icons.grid_view_rounded,
                title: "More",
                color: const Color(0xFF6A1B9A),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const MoreScreen(),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _quickActionButton({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          height: 96,
          padding: const EdgeInsets.symmetric(
            horizontal: 6,
            vertical: 12,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: color.withValues(alpha: 0.12),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 23,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void showEmergencyHub(BuildContext context) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              const Text(
                "🚨 Emergency Assistance",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                "SOS logged successfully.\nChoose an emergency action.",
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 25),

              ListTile(
                leading: const Icon(Icons.local_police, color: Colors.blue),
                title: const Text("Police"),
                trailing: const Icon(Icons.call),
                onTap: () async {
                  Navigator.pop(context);
                  await EmergencyService.instance.callPolice();
                },
              ),

              ListTile(
                leading: const Icon(Icons.local_hospital, color: Colors.red),
                title: const Text("Ambulance"),
                trailing: const Icon(Icons.call),
                onTap: () async {
                  Navigator.pop(context);
                  await EmergencyService.instance.callAmbulance();
                },
              ),

              ListTile(
                leading: const Icon(Icons.local_fire_department, color: Colors.orange),
                title: const Text("Fire"),
                trailing: const Icon(Icons.call),
                onTap: () async {
                  Navigator.pop(context);
                  await EmergencyService.instance.callFire();
                },
              ),

              ListTile(
                leading: const Icon(Icons.woman, color: Colors.pink),
                title: const Text("Women Helpline"),
                trailing: const Icon(Icons.call),
                onTap: () async {
                  Navigator.pop(context);
                  await EmergencyService.instance.callWomenHelpline();
                },
              ),

              ListTile(
                leading: const Icon(Icons.local_hospital, color: Colors.green),
                title: const Text("Nearby Hospital"),
                trailing: const Icon(Icons.location_on),
                onTap: () async {
                  Navigator.pop(context);
                  await EmergencyService.instance.openNearbyHospitals();
                },
              ),

              ListTile(
                leading: const Icon(Icons.map, color: Colors.teal),
                title: const Text("Open My Location"),
                trailing: const Icon(Icons.open_in_new),
                onTap: () async {
                  Navigator.pop(context);

                  final position = await Geolocator.getCurrentPosition();

                  await EmergencyService.instance.openLocation(
                    position.latitude,
                    position.longitude,
                  );
                },
              ),

              ListTile(
                leading: const Icon(Icons.share, color: Colors.deepPurple),
                title: const Text("Share My Location"),
                trailing: const Icon(Icons.send),
                onTap: () async {
                  Navigator.pop(context);

                  final position = await Geolocator.getCurrentPosition();

                  final mapsUrl =
                      "https://maps.google.com/?q=${position.latitude},${position.longitude}";

                  await EmergencyService.instance.shareLocation(mapsUrl);
                },
              ),

              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }
}

// ============================================================
// SERVICES SCREEN
// ============================================================

class ServicesScreen extends StatelessWidget {
  const ServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        title: const Text("Services"),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            "City Services",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            "Access civic services available in City Pulse.",
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 20),

          _ServiceTile(
            icon: Icons.report_problem_rounded,
            color: Colors.orange,
            title: "Complaints",
            subtitle: "Report and track civic issues",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ComplaintScreen(),
                ),
              );
            },
          ),

          const SizedBox(height: 12),

          // Future services can be added here without changing
          // the Home screen.
          _ServiceTile(
            icon: Icons.add_circle_outline,
            color: Colors.grey,
            title: "More services",
            subtitle: "Additional civic services coming soon",
            onTap: () {},
          ),
        ],
      ),
    );
  }
}

class _ServiceTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ServiceTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(15),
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// MORE SCREEN
// ============================================================

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        title: const Text("More"),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            "More City Pulse Features",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            "New features can be added here as City Pulse grows.",
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 20),

          _MoreFeatureTile(
            icon: Icons.auto_awesome,
            color: Colors.purple,
            title: "Future Features",
            subtitle: "Connect new City Pulse modules here",
          ),
        ],
      ),
    );
  }
}

class _MoreFeatureTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;

  const _MoreFeatureTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: color.withValues(alpha: 0.10),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(15),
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.grey.shade600,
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
}
