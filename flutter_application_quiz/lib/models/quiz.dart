class Quiz {
  int id;
  String titre;
  String description;
  int duree;
  int idCat;
  Quiz({required this.id, required this.titre, required this.description, required this.duree, required this.idCat,});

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