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