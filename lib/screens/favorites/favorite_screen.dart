import 'package:flutter/material.dart';
import 'saved_places_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),

      appBar: AppBar(
        title: const Text("Favorites"),
        centerTitle: true,
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [

          _favoriteCard(
            context,
            icon: Icons.place,
            color: Colors.red,
            title: "Saved Places",
            subtitle: "Save and access your favourite places",onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>  SavedPlacesScreen(),
              ),
            );
          },
          ),

          const SizedBox(height: 18),

          _favoriteCard(
            context,
            icon: Icons.article,
            color: Colors.blue,
            title: "Saved News",
            subtitle: "Coming Soon",
            onTap: () {},
          ),

          const SizedBox(height: 18),

          _favoriteCard(
            context,
            icon: Icons.event,
            color: Colors.orange,
            title: "Saved Events",
            subtitle: "Coming Soon",
            onTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _favoriteCard(
      BuildContext context, {
        required IconData icon,
        required Color color,
        required String title,
        required String subtitle,
        required VoidCallback onTap,
      }) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [

              CircleAvatar(
                radius: 28,
                backgroundColor: color.withOpacity(0.15),
                child: Icon(
                  icon,
                  color: color,
                  size: 28,
                ),
              ),

              const SizedBox(width: 18),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons.arrow_forward_ios,
                size: 18,
                color: Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }
}