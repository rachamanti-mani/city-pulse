import 'package:flutter/material.dart';
import '../../widgets/home/header_section.dart';
import '../../widgets/home/weather_hero_card.dart';
import '../../widgets/home/city_status_card.dart';
import '../../widgets/home/quick_actions.dart';
import '../../services/location_service.dart';
import '../../services/geocoding_service.dart';
import 'package:geolocator/geolocator.dart';
import '../favorites/favorite_screen.dart';
import '../profile/profile_screen.dart';
import '../complaints/complaint_screen.dart';
import '../explore/explore_screen.dart';
import '../../models/area_status.dart';
import '../../services/area_status_service.dart';
import '../../models/city_news.dart';
import '../../models/city_event.dart';
import '../../widgets/home/city_updates_section.dart';
import '../../services/city_news_service.dart';
import '../../services/city_event_service.dart';
import '../../widgets/home/citizen_services_section.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Position? currentPosition;
  String locationText = "Getting location...";
  int _selectedIndex = 0;
  AreaStatus? areaStatus;

  final AreaStatusService _areaStatusService = AreaStatusService();
  List<CityNews> newsList = [];
  List<CityEvent> eventList = [];

  final CityNewsService _newsService = CityNewsService();
  final CityEventService _eventService = CityEventService();

  @override
  void initState() {
    super.initState();
    getLocation();
    loadAreaStatus();
    loadNews();
    loadEvents();
  }
  Future<void> loadAreaStatus() async {
    try {
      debugPrint("Loading Firestore document: Bapatla");

      final data = await _areaStatusService.getAreaStatus("Bapatla");

      debugPrint("Traffic: ${data.traffic}");

      if (!mounted) return;

      setState(() {
        areaStatus = data;
      });
    } catch (e) {
      debugPrint("Firestore Error: $e");
    }
  }
  Future<void> loadNews() async {
    try {
      final data = await _newsService.getLatestNews();

      if (!mounted) return;

      setState(() {
        newsList = data;
      });
    } catch (e) {
      debugPrint(e.toString());
    }
  }
  Future<void> loadEvents() async {
    try {
      final data = await _eventService.getLatestEvents();
      if (!mounted) return;

      setState(() {
        eventList = data;
      });
    } catch (e) {
      debugPrint(e.toString());
    }
  }
  Future<void> getLocation() async {
    try {
      Position position = await LocationService().getCurrentLocation();
      String city = await LocationService().getCurrentAddress();

      if (!mounted) return;

      setState(() {
        currentPosition = position;
        locationText = city;
      });
    } catch (e) {
      debugPrint(e.toString());

      if (!mounted) return;

      setState(() {
        locationText = "Location Unavailable";
      });
    }
  }

  Widget buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black12.withOpacity(.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        decoration: InputDecoration(
          hintText: "Search hospitals, buses, places...",
          prefixIcon: const Icon(Icons.search),
          suffixIcon: const Icon(Icons.tune),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 18),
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
            color: Colors.black12.withOpacity(.05),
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
        onPressed: () {},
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
                builder: (_) =>  ExploreScreen(),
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
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Alerts coming soon")),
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

              Row(
                children: const [
                  Icon(
                    Icons.location_on,
                    color: Colors.red,
                    size: 24,
                  ),
                  SizedBox(width: 6),
                  Text(
                    "My Area Status",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 15),

              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                childAspectRatio: 0.95,
                children: [

                  CityStatusCard(
                    icon: Icons.traffic,
                    title: "Traffic",
                    value: areaStatus?.traffic ?? "Loading...",
                    message: areaStatus?.trafficMessage ?? "",
                    color: Colors.orange,
                  ),

                  CityStatusCard(
                    icon: Icons.bolt,
                    title: "Electricity",
                    value: areaStatus?.electricity ?? "Loading...",
                    message: areaStatus?.electricityMessage ?? "",
                    color: Colors.green,
                  ),

                  CityStatusCard(
                    icon: Icons.water_drop,
                    title: "Water Supply",
                    value: areaStatus?.water ?? "Loading...",
                    message: areaStatus?.waterMessage ?? "",
                    color: Colors.blue,
                  ),

                  CityStatusCard(
                    icon: Icons.delete,
                    title: "Waste",
                    value: areaStatus?.waste ?? "Loading...",
                    message: areaStatus?.wasteMessage ?? "",
                    color: Colors.brown,
                  ),
                ],
              ),

              const SizedBox(height: 15),

// GridView.count(
//   ...
// ),


              CityUpdatesSection(
                newsList: newsList,
                eventList: eventList,
              ),
              const SizedBox(height: 16),
              const CitizenServicesSection(),
            ],
          ),
        ),
      ),
    );

  }
}