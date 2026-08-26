import 'package:flutter/material.dart';

class SearchCard extends StatelessWidget {
  final String currentLocation;
  final TextEditingController controller;
  final FocusNode focusNode;
  final List<Map<String, dynamic>> suggestions;
  final bool isLoading;
  final ValueChanged<String> onSearch;
  final Function(Map<String, dynamic>) onSuggestionTap;

  const SearchCard({
    super.key,
    required this.currentLocation,
    required this.controller,
    required this.focusNode,
    required this.suggestions,
    required this.isLoading,
    required this.onSearch,
    required this.onSuggestionTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// FROM
            const Row(
              children: [
                Icon(
                  Icons.my_location,
                  color: Colors.blue,
                ),
                SizedBox(width: 10),
                Text(
                  "From",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            Text(
              currentLocation,
              style: const TextStyle(
                fontSize: 18,
              ),
            ),

            const SizedBox(height: 18),

            const Divider(),

            const SizedBox(height: 18),

            /// TO
            const Row(
              children: [
                Icon(
                  Icons.location_on,
                  color: Colors.red,
                ),
                SizedBox(width: 10),
                Text(
                  "Destination",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller,
              builder: (context, value, child) {
                return TextField(
                  controller: controller,
                  focusNode: focusNode,

                  decoration: InputDecoration(
                    hintText: "Search destination...",

                    prefixIcon: const Icon(Icons.search),

                    suffixIcon: value.text.isEmpty
                        ? null
                        : IconButton(
                      icon: const Icon(Icons.close),

                      onPressed: () {

                        controller.clear();

                        onSearch("");

                      },
                    ),

                    filled: true,
                    fillColor: Colors.grey.shade100,

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),

                  onChanged: onSearch,
                );
              },
            ),

            if (isLoading)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              ),

            if (!isLoading && suggestions.isNotEmpty)
              const SizedBox(height: 15),

    if (!isLoading && suggestions.isNotEmpty)
    const SizedBox(height: 12),

    if (!isLoading && suggestions.isNotEmpty)
    SizedBox(
    height: 220,
    child: ListView.separated(
    itemCount: suggestions.length,

    separatorBuilder: (_, _) =>
    const Divider(height: 1),

    itemBuilder: (context, index) {

    final place = suggestions[index];

    return ListTile(

    leading: const CircleAvatar(
    radius: 18,
    child: Icon(
    Icons.location_on,
    size: 18,
    ),
    ),

    title: Text(
    place["text"],
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    ),

    trailing: const Icon(
    Icons.north_west,
    size: 18,
    ),

    onTap: () => onSuggestionTap(place),
    );
    },
    ),
    ),
          ],
        ),
      ),
    );
  }
}