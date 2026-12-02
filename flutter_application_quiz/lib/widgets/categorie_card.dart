import 'package:flutter/material.dart';
import '../models/categorie.dart';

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