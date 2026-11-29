import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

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

// ---------------- Classes ----------------

class Categorie {
  int id;
  String nom;
  String description;
  Categorie({required this.id, required this.nom, required this.description});

  factory Categorie.formJson(Map<String, dynamic> json) {
    return Categorie(
      id: json['idCat'],
      nom: json['nom'] ?? '',
      description: json['description'] ?? '',
    );
  }
}

class Quiz {
  int id;
  String titre;
  String description;
  int duree;
  int idCat;
  Quiz({
    required this.id,
    required this.titre,
    required this.description,
    required this.duree,
    required this.idCat,
  });

  factory Quiz.formJson(Map<String, dynamic> json) {
    return Quiz(
      id: json['idQuiz'],
      titre: json['titre'] ?? '',
      description: json['description'] ?? '',
      duree: json['duree'] ?? 0,
      idCat: json['categorie'] == null ? 0 : json['categorie']['idCat'],
    );
  }
}

class Question {
  int id;
  String contenu;
  String reponceCorrect;
  Question({required this.id, required this.contenu, required this.reponceCorrect});

  factory Question.formJson(Map<String, dynamic> json) {
    return Question(
      id: json['idQuest'],
      contenu: json['contenu'] ?? '',
      reponceCorrect: json['reponceCorrect'] ?? '',
    );
  }
}

// ---------------- API ----------------

class ApiService {
  static const String url = 'http://localhost:8081/api';

  static Future<List<Categorie>> AllCategorie() async {
    final response = await http.get(Uri.parse('$url/cat')).timeout(Duration(seconds: 10));
    final data = jsonDecode(response.body);

    final List<Categorie> categories = [];
    for (var i in data) {
      if (i['status'] == 'Acceptee') {
        categories.add(Categorie.formJson(i));
      }
    }
    return categories;
  }

  static Future<List<Quiz>> QuizParCategorie(int idCat) async {
    final response = await http.get(Uri.parse('$url/quiz/listAccept')).timeout(Duration(seconds: 10));
    final data = jsonDecode(response.body);

    final List<Quiz> quizs = [];
    for (var i in data) {
      final q = Quiz.formJson(i);
      if (q.idCat == idCat) {
        quizs.add(q);
      }
    }
    return quizs;
  }

  static Future<List<Question>> AllQuestion(int idQuiz) async {
    final response = await http.get(Uri.parse('$url/ques/listQues/Quiz/$idQuiz')).timeout(Duration(seconds: 10));
    final data = jsonDecode(response.body);

    final List<Question> questions = [];
    for (var i in data) {
      questions.add(Question.formJson(i));
    }
    return questions;
  }
}

// les quiz déjà passés : id du quiz => score
Map<int, double> scores = {};

// ---------------- Carte catégorie ----------------

Widget buildCategorieCard(Categorie c, {VoidCallback? onTap}) {
  return Card(
    elevation: 4,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              c.nom,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            SizedBox(height: 8),
            Text(
              c.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    ),
  );
}

// ---------------- Écran 1 : les catégories ----------------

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

// ---------------- Écran 2 : les quiz d'une catégorie ----------------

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

// ---------------- Écran 3 : détail du quiz ----------------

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

// ---------------- Écran 4 : les questions une par une + score ----------------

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

          // page du score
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

          // une question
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
