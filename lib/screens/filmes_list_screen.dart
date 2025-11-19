// screens/filmes_list_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

import 'cadastrar_filme_screen.dart';
import '../helpers/db_helper.dart';
import '../models/filme_model.dart';
import 'detalhes_filme_screen.dart';

class FilmesListScreen extends StatefulWidget {
  @override
  _FilmesListScreenState createState() => _FilmesListScreenState();
}

class _FilmesListScreenState extends State<FilmesListScreen> {
  late Future<List<Filme>> _filmesFuture;
  final DBHelper _dbHelper = DBHelper();

  @override
  void initState() {
    super.initState();
    _refreshFilmes();
  }

  void _refreshFilmes() {
    setState(() {
      _filmesFuture = _dbHelper.getFilmes();
    });
  }

  void _deletarFilme(int id) {
    _dbHelper.deleteFilme(id).then((_) {
      _refreshFilmes();
    });
  }

  void _showTeamDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Equipe"),
          content: Text("Inara Pereira\n"),
          actions: [
            TextButton(
              child: Text("OK"),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        );
      },
    );
  }

  void _showOptions(BuildContext context, Filme filme) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Wrap(
          children: [
            ListTile(
              leading: Icon(Icons.info_outline),
              title: Text("Exibir Dados"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DetalhesFilmeScreen(filme: filme),
                  ),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.edit),
              title: Text("Alterar"),
              onTap: () {
                Navigator.pop(context);
                _navigateToCadastro(filme: filme);
              },
            ),
          ],
        );
      },
    );
  }

  void _navigateToCadastro({Filme? filme}) async {
    final bool? resultado = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CadastrarFilmeScreen(filme: filme),
      ),
    );

    if (resultado == true) {
      _refreshFilmes();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Filmes"),
        actions: [
          IconButton(
            icon: Icon(Icons.info_outline),
            onPressed: _showTeamDialog,
          ),
        ],
      ),

      body: FutureBuilder<List<Filme>>(
        future: _filmesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("Erro ao carregar filmes"));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text("Nenhum filme cadastrado"));
          }

          final filmes = snapshot.data!;

          return ListView.builder(
            itemCount: filmes.length,
            itemBuilder: (context, index) {
              final filme = filmes[index];

              return Dismissible(
                key: Key(filme.id.toString()),
                direction: DismissDirection.endToStart,
                onDismissed: (direction) {
                  _deletarFilme(filme.id!);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("${filme.titulo} deletado")),
                  );
                },
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerRight,
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Icon(Icons.delete, color: Colors.white),
                ),

                child: Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 3,
                  margin: EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Image.network(
                            filme.urlImagem,
                            width: 95,
                            height: 120,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: 95,
                                height: 120,
                                color: Colors.grey[300],
                                child: Icon(Icons.broken_image,
                                    size: 40, color: Colors.grey),
                              );
                            },
                          ),
                        ),

                        SizedBox(width: 12),

                        Expanded(
                          child: GestureDetector(
                            onTap: () => _showOptions(context, filme),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  filme.titulo,
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                SizedBox(height: 6),

                                // ⭐ CORREÇÃO AQUI ⭐
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      filme.genero,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                    SizedBox(height: 3),
                                    Text(
                                      filme.duracao,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),

                                SizedBox(height: 10),

                                RatingBarIndicator(
                                  rating: filme.pontuacao,
                                  itemSize: 22,
                                  itemBuilder: (context, _) => Icon(
                                    Icons.star,
                                    color: Colors.amber,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        // Define a cor de fundo do botão para azul
        backgroundColor: Colors.blue,
        // Define a cor do ícone para branco
        child: Icon(Icons.add, color: Colors.white),
        onPressed: () => _navigateToCadastro(),
      ),
    );
  }
}
