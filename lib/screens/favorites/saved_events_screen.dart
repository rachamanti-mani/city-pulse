import 'package:flutter/material.dart';

import '../../services/favorite_service.dart';
import '../../models/favorite_model.dart';

class SavedEventsScreen extends StatelessWidget {
  const SavedEventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favoriteService = FavoriteService();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),

      appBar: AppBar(
        title: const Text("Saved Events"),
        centerTitle: true,
      ),

      body: StreamBuilder<List<FavoriteModel>>(
        stream: favoriteService.getFavorites('event'),
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'Unable to load saved events.',
                style: TextStyle(
                  fontSize: 16,
                ),
              ),
            );
          }

          final eventList = snapshot.data ?? [];

          if (eventList.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.bookmark_border,
                    size: 60,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'No saved events yet',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Events you save will appear here.',
                    style: TextStyle(
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: eventList.length,
            itemBuilder: (context, index) {
              final event = eventList[index];

              return _savedEventCard(
                context,
                event,
                favoriteService,
              );
            },
          );
        },
      ),
    );
  }

  Widget _savedEventCard(
      BuildContext context,
      FavoriteModel event,
      FavoriteService favoriteService,
      ) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor:
              Colors.orange.withValues(alpha: 0.15),
              child: const Icon(
                Icons.event,
                color: Colors.orange,
                size: 28,
              ),
            ),

            const SizedBox(width: 18),

            Expanded(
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
                    event.subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),

            IconButton(
              icon: const Icon(
                Icons.bookmark,
                color: Colors.orange,
              ),
              onPressed: () async {
                await favoriteService
                    .removeFavorite(event.referenceId);
              },
            ),
          ],
        ),
      ),
    );
  }
}