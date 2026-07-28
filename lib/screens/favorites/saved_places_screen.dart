import 'package:flutter/material.dart';

import '../../models/favorite_model.dart';
import '../../services/favorite_service.dart';

class SavedPlacesScreen extends StatelessWidget {
  const SavedPlacesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favoriteService = FavoriteService();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Saved Places"),
        centerTitle: true,
      ),
      body: StreamBuilder<List<FavoriteModel>>(
        stream: favoriteService.getFavorites("place"),
        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(snapshot.error.toString()),
            );
          }

          final favorites = snapshot.data ?? [];

          if (favorites.isEmpty) {
            return const Center(
              child: Text(
                "No Saved Places Yet",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            );
          }

          return ListView.builder(
            itemCount: favorites.length,
            itemBuilder: (context, index) {

              final place = favorites[index];

              return Card(
                margin: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.place),
                  ),

                  title: Text(place.title),

                  subtitle: Text(place.subtitle),

                  trailing: IconButton(
                    icon: const Icon(
                      Icons.favorite,
                      color: Colors.red,
                    ),
                    onPressed: () async {
                      await favoriteService.removeFavorite(
                        place.referenceId,
                      );
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}