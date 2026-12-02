import 'package:flutter/material.dart';
import 'screens/categorie_screen.dart';

void main() {
  runApp(const QuizPro());
}

class QuizPro extends StatelessWidget {
  const QuizPro({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'QuizPro',
      home: const CategorieScreen(),
    );
  }
}