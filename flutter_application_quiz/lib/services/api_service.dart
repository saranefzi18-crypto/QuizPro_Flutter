import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/categorie.dart';
import '../models/quiz.dart';
import '../models/question.dart';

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

