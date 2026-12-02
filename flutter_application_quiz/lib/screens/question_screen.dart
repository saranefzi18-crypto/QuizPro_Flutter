import 'package:flutter/material.dart';

import '../models/question.dart';
import '../models/quiz.dart';
import '../services/api_service.dart';
import '../services/scores.dart';

class QuestionScreen extends StatefulWidget {
  final Quiz quiz;
  const QuestionScreen({super.key, required this.quiz});

  @override
  State<QuestionScreen> createState() => _QuestionScreenState();
}

class _QuestionScreenState extends State<QuestionScreen> {
  late Future<List<Question>> _futureQuestions;
  final TextEditingController _controller = TextEditingController();
  int _index = 0;
  int _bonnes = 0;
  bool _fin = false;

  @override
  void initState() {
    super.initState();
    _futureQuestions = ApiService.AllQuestion(widget.quiz.id);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _suivant(List<Question> questions) {
    final q = questions[_index];
    if (_controller.text.trim().toLowerCase() == q.reponceCorrect.trim().toLowerCase()) {
      _bonnes++;
    }
    _controller.clear();

    if (_index + 1 < questions.length) {
      setState(() => _index++);
    } else {
      scores[widget.quiz.id] = _bonnes * 100 / questions.length;
      setState(() => _fin = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.quiz.titre)),
      body: FutureBuilder(
        future: _futureQuestions,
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
                      _futureQuestions = ApiService.AllQuestion(widget.quiz.id);
                    }),
                    icon: const Icon(Icons.refresh),
                    label: Text('Réessayer'),
                  ),
                ],
              ),
            );
          }

          final questions = snapshot.data ?? [];
          if (questions.isEmpty) {
            return Center(child: Text('Ce quiz ne contient aucune question'));
          }

          if (_fin) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Votre score', style: TextStyle(fontSize: 18)),
                  SizedBox(height: 10),
                  Text('${scores[widget.quiz.id]!.round()} %',
                      style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold)),
                  SizedBox(height: 10),
                  Text('$_bonnes / ${questions.length} bonnes réponses'),
                  SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Retour'),
                  ),
                ],
              ),
            );
          }

          final q = questions[_index];
          return Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Question ${_index + 1} / ${questions.length}'),
                SizedBox(height: 10),
                Text(q.contenu, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                SizedBox(height: 10),
                TextField(
                  controller: _controller,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Votre réponse',
                  ),
                ),
                SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () => _suivant(questions),
                  child: Text(_index + 1 < questions.length ? 'Suivant' : 'Terminer'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}