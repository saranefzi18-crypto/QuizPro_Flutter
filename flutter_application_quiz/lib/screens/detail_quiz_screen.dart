import 'package:flutter/material.dart';

import '../models/quiz.dart';
import 'question_screen.dart';

class DetailQuizScreen extends StatelessWidget {
  final Quiz quiz;
  const DetailQuizScreen({super.key, required this.quiz});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(quiz.titre)),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          Text(quiz.titre, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
          SizedBox(height: 10),
          Text(quiz.description),
          SizedBox(height: 10),
          Text('Durée : ${quiz.duree} min'),
          SizedBox(height: 10),
          ElevatedButton(
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => QuestionScreen(quiz: quiz)),
              );
              if (context.mounted) Navigator.pop(context);
            },
            child: Text('Commencer'),
          ),
        ],
      ),
    );
  }
}