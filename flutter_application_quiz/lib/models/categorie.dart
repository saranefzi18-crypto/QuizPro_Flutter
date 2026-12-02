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