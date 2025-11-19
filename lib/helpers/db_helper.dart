// helpers/db_helper.dart

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/filme_model.dart'; // Importe seu modelo

class DBHelper {
  // Instância única (Singleton)
  static final DBHelper _instance = DBHelper._internal();
  factory DBHelper() => _instance;
  DBHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  // Inicializa o banco de dados
  Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'filmes.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  // Cria a tabela "filmes" quando o DB é criado
  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE filmes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        urlImagem TEXT NOT NULL,
        titulo TEXT NOT NULL,
        genero TEXT NOT NULL,
        faixaEtaria TEXT NOT NULL,
        duracao TEXT NOT NULL,
        pontuacao REAL NOT NULL,
        descricao TEXT NOT NULL,
        ano INTEGER NOT NULL
      )
    ''');
  }

  // --- MÉTODOS CRUD ---

  // C - Cadastrar Filme
  Future<int> insertFilme(Filme filme) async {
    Database db = await database;
    return await db.insert('filmes', filme.toMap());
  }

  // R - Buscar (Listar todos os filmes)
  Future<List<Filme>> getFilmes() async {
    Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query('filmes');
    return List.generate(maps.length, (i) {
      return Filme.fromMap(maps[i]);
    });
  }

  // U - Alterar Filme
  Future<int> updateFilme(Filme filme) async {
    Database db = await database;
    return await db.update(
      'filmes',
      filme.toMap(),
      where: 'id = ?',
      whereArgs: [filme.id],
    );
  }

  // D - Deletar Filme
  Future<int> deleteFilme(int id) async {
    Database db = await database;
    return await db.delete(
      'filmes',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}