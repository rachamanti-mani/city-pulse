import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../../widgets/location_bar.dart';
import '../../widgets/search_box.dart';
import '../../widgets/weather_card.dart';
import '../../widgets/service_card.dart';
import '../../widgets/news_card.dart';

import '../../services/location_service.dart';
import '../../services/weather_service.dart';

import '../map/map_screen.dart';
import '../nearby/nearby_screen.dart';
import '../traffic/traffic_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String selectedCity = "Getting location...";

  final LocationService locationService = LocationService();
  final WeatherService weatherService = WeatherService();

  Map<String, dynamic>? weatherData;
  Position? currentPosition;

  final List<Map<String, dynamic>> services = [
    {
      "title": "Nearby",
      "icon": Icons.near_me,
    },
    {
      "title": "Traffic",
      "icon": Icons.traffic,
    },
    {
      "title": "Public Transport",
      "icon": Icons.directions_bus,
    },
    {
      "title": "Utilities",
      "icon": Icons.electric_bolt,
    },
    {
      "title": "Emergency",
      "icon": Icons.emergency,
    },
    {
      "title": "Civic Services",
      "icon": Icons.account_balance,
    },
    {
      "title": "Tourism",
      "icon": Icons.travel_explore,
    },
  ];

  @override
  void initState() {
    super.initState();
    getLocation();
  }

  Future<void> getLocation() async {
    try {
      currentPosition = await locationService.getCurrentLocation();

      weatherData = await weatherService.getWeather(
        currentPosition!.latitude,
        currentPosition!.longitude,
      );

      setState(() {
        selectedCity =
        "${currentPosition!.latitude.toStringAsFixed(4)}, ${currentPosition!.longitude.toStringAsFixed(4)}";
      });
    } catch (e) {
      debugPrint("Weather Error: $e");

      setState(() {
        selectedCity = "Location Unavailable";
      });
    }
  }

  void openService(String title) {
    switch (title) {
      case "Nearby":
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const NearbyScreen(),
          ),
        );
        break;

      case "Traffic":
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const TrafficScreen(),
          ),
        );
        break;

      default:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("$title - Coming Soon"),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("City Pulse"),
        centerTitle: true,
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const MapScreen(),
              ),
            );
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: "Map",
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

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            /// LOCATION
            LocationBar(
              city: selectedCity,
              onNotificationTap: () {},
            ),

            const SizedBox(height: 20),

            const Text(
              "Good Morning 👋",
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              "Welcome to $selectedCity",
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 20),

            const SearchBox(),

            const SizedBox(height: 20),

            WeatherCard(
              city: selectedCity,
              weatherData: weatherData,
            ),

            const SizedBox(height: 25),

            const Text(
              "Quick Services",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: services.length,
              gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1,
              ),
              itemBuilder: (context, index) {
                return ServiceCard(
                  icon: services[index]["icon"],
                  title: services[index]["title"],
                  onTap: () => openService(
                    services[index]["title"],
                  ),
                );
              },
            ),

            const SizedBox(height: 30),

            const Text(
              "Latest News",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            NewsCard(
              title: "Heavy rain expected today",
              subtitle: "Tap to read more",
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Opening News..."),
                  ),
                );
              },
            ),

            NewsCard(
              title: "Water supply interruption tomorrow",
              subtitle: "Tap to read more",
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Opening News..."),
                  ),
                );
              },
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}