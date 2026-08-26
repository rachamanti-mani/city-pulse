import 'package:flutter/material.dart';

import '../../features/news/models/news_model.dart';
import '../../features/news/services/news_service.dart';
import '../city_update_details/city_update_details_screen.dart';
import '../news/post_news_screen.dart';

class CityNewsScreen extends StatefulWidget {
  const CityNewsScreen({super.key});

  @override
  State<CityNewsScreen> createState() => _CityNewsScreenState();
}

class _CityNewsScreenState extends State<CityNewsScreen> {
  final NewsService _newsService = NewsService.instance;
  List<NewsModel> newsList = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadNews();
  }

  Future<void> loadNews() async {
    _newsService.approvedNewsStream().listen((data) {
      if (!mounted) return;

      setState(() {
        newsList = data;
        isLoading = false;
      });
    });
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

        separatorBuilder: (_, _) =>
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
                    referenceId: news.id,
                    contentType: 'news',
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