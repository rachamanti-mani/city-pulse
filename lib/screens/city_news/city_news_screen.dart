import 'package:flutter/material.dart';

import '../../models/city_news.dart';
import '../../services/city_news_service.dart';
import '../city_update_details/city_update_details_screen.dart';
import '../news/post_news_screen.dart';

class CityNewsScreen extends StatefulWidget {
  const CityNewsScreen({super.key});

  @override
  State<CityNewsScreen> createState() => _CityNewsScreenState();
}

class _CityNewsScreenState extends State<CityNewsScreen> {
  final CityNewsService _newsService = CityNewsService();

  List<CityNews> newsList = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadNews();
  }

  Future<void> loadNews() async {
    try {
      final data = await _newsService.getAllNews();

      setState(() {
        newsList = data.skip(2).toList();
        isLoading = false;
      });
      setState(() {
        newsList = data;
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
        title: const Text("City News"),
      ),

      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : ListView.separated(
        padding: const EdgeInsets.all(16),

        itemCount: newsList.length,

        separatorBuilder: (_, __) =>
        const Divider(height: 30),

        itemBuilder: (context, index) {
          final news = newsList[index];

          return InkWell(
            borderRadius: BorderRadius.circular(12),

            onTap: () {
              print(news.title);
              print(news.description);
              print(news.location);

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CityUpdateDetailsScreen(
                    title: news.title,
                    description: news.description,
                    location: news.location,
                    date: "",
                    time: "",
                  ),
                ),
              );
            },

            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 8,
              ),

              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,

                children: [

                  Text(
                    news.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    news.description,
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
        label: const Text("Post News"),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>  PostNewsScreen(),
            ),
          );
        },
      ),
    );
  }
}