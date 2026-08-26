import 'package:flutter/material.dart';

import '../../models/city_event.dart';
import '../../services/city_event_service.dart';
import '../city_update_details/city_update_details_screen.dart';
import '../events/post_event_screen.dart';
import 'package:share_plus/share_plus.dart';

class CityEventsScreen extends StatefulWidget {
  const CityEventsScreen({super.key});

  @override
  State<CityEventsScreen> createState() => _CityEventsScreenState();
}

class _CityEventsScreenState extends State<CityEventsScreen> {
  final CityEventService _eventService = CityEventService();

  List<CityEvent> eventList = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadEvents();
  }

  Future<void> loadEvents() async {
    try {
      final data = await _eventService.getAllEvents();

      setState(() {
        eventList = data;
        isLoading = false;
      });
    } catch (e) {
      debugPrint(e.toString());

      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("City Events"),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : eventList.isEmpty
          ? const Center(
        child: Text(
          "No events available",
          style: TextStyle(fontSize: 16),
        ),
      )
          : ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: eventList.length,
        separatorBuilder: (_, _) =>
        const Divider(height: 30),
        itemBuilder: (context, index) {
          final event = eventList[index];

          return InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CityUpdateDetailsScreen(
                    title: event.title,
                    description: event.description,
                    location: event.location,
                    date: event.date,
                    time: event.time,
                    referenceId: event.id,
                    contentType: 'event',
                  ),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    event.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text("Post Event"),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const PostEventScreen(),
            ),
          );
        },
      ),
    );
  }
}