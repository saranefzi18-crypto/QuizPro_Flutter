import 'package:flutter/material.dart';

import '../models/categorie.dart';
import '../services/api_service.dart';
import '../widgets/categorie_card.dart';
import 'quiz_screen.dart';


class CategorieScreen extends StatefulWidget {
  const CategorieScreen({super.key});

  @override
  State<CategorieScreen> createState() => _CategorieScreenState();
}

class _CategorieScreenState extends State<CategorieScreen> {
  late Future<List<Categorie>> _futureCategories;

  @override
  void initState() {
    super.initState();
    _futureCategories = ApiService.AllCategorie();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Catégories')),
      body: FutureBuilder(
        future: _futureCategories,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.wifi_off, size: 64),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: () => setState(() {
                      _futureCategories = ApiService.AllCategorie();
                    }),
                    icon: const Icon(Icons.refresh),
                    label: Text('Réessayer'),
                  ),
                ],
              ),
            );
          }

          final categories = snapshot.data ?? [];
          return GridView.builder(
            itemCount: categories.length,
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 220,
                mainAxisExtent: 160,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12),
            itemBuilder: (context, index) {
              final c = categories[index];
              return Padding(
                padding: EdgeInsets.all(12),
                child: buildCategorieCard(
                  c,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => QuizScreen(categorie: c)),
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