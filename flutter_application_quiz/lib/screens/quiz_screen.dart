import 'package:flutter/material.dart';

import '../models/categorie.dart';
import '../models/quiz.dart';
import '../services/api_service.dart';
import '../services/scores.dart';
import 'detail_quiz_screen.dart';


class QuizScreen extends StatefulWidget {
  final Categorie categorie;
  const QuizScreen({super.key, required this.categorie});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  bool _dejaPasses = false;

  late Future<List<Quiz>> _futureQuiz;

  List<Quiz> _afficher(List<Quiz> l) =>
      _dejaPasses ? l.where((q) => scores.containsKey(q.id)).toList() : l;

  @override
  void initState() {
    super.initState();
    _futureQuiz = ApiService.QuizParCategorie(widget.categorie.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.categorie.nom)),
      body: Column(
        children: [
          SwitchListTile(
            title: Text('Quiz déjà passés'),
            value: _dejaPasses,
            onChanged: (valeur) => setState(() => _dejaPasses = valeur),
          ),
          Expanded(
            child: FutureBuilder(
              future: _futureQuiz,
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
                            _futureQuiz = ApiService.QuizParCategorie(widget.categorie.id);
                          }),
                          icon: const Icon(Icons.refresh),
                          label: Text('Réessayer'),
                        ),
                      ],
                    ),
                  );
                }

                final quizs = _afficher(snapshot.data ?? []);
                return ListView.builder(
                  itemCount: quizs.length,
                  itemBuilder: (context, index) {
                    final q = quizs[index];
                    return Card(
                      child: ListTile(
                        title: Text(q.titre),
                        subtitle: Text('${q.duree} min'),
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => DetailQuizScreen(quiz: q)),
                          );
                          setState(() {});
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}