// screens/detalhes_filme_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../models/filme_model.dart';

class DetalhesFilmeScreen extends StatelessWidget {
  final Filme filme;

  DetalhesFilmeScreen({required this.filme});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Detalhes"),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ----------- IMAGEM CENTRALIZADA -----------
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  filme.urlImagem,
                  height: 300,
                  width: 220,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 300,
                      width: 220,
                      color: Colors.grey[300],
                      child: Icon(Icons.movie, size: 80, color: Colors.grey),
                    );
                  },
                ),
              ),
            ),
            SizedBox(height: 20),

            // ----------- TÍTULO + ANO -----------
            Row(
              children: [
                Expanded(
                  child: Text(
                    filme.titulo,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  filme.ano.toString(),
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.grey[700],
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),

            // ----------- CATEGORIA + IDADE -----------
            Row(
              children: [
                Expanded(
                  child: Text(
                    filme.genero,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[700],
                    ),
                  ),
                ),
                Text(
                  "${filme.faixaEtaria} anos",
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[700],
                  ),
                ),
              ],
            ),
            SizedBox(height: 6),

            // ----------- DURAÇÃO + ESTRELAS -----------
            Row(
              children: [
                Expanded(
                  child: Text(
                    filme.duracao,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[700],
                    ),
                  ),
                ),

                RatingBarIndicator(
                  rating: filme.pontuacao,
                  itemCount: 5,
                  itemSize: 22,
                  itemBuilder: (context, _) =>
                      Icon(Icons.star, color: Colors.amber),
                ),
              ],
            ),
            SizedBox(height: 22),

            // ----------- DESCRIÇÃO -----------
            Text(
              "Descrição",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              filme.descricao,
              textAlign: TextAlign.justify,
              style: TextStyle(
                fontSize: 16,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
