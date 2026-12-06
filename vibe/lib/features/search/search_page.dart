import 'package:flutter/material.dart';

import '../../core/widgets/soon_placeholder.dart';

class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recherche')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'Titre, artiste, album',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
          const Expanded(
            child: SoonPlaceholder(
              icon: Icons.search,
              message: 'La recherche dans tes musiques arrive en phase 3.',
            ),
          ),
        ],
      ),
    );
  }
}
