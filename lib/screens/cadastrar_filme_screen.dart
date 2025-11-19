// screens/cadastrar_filme_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

import '../helpers/db_helper.dart';
import '../models/filme_model.dart';

class CadastrarFilmeScreen extends StatefulWidget {
  final Filme? filme; // Filme recebido para modo de alteração

  CadastrarFilmeScreen({this.filme});

  @override
  _CadastrarFilmeScreenState createState() => _CadastrarFilmeScreenState();
}

class _CadastrarFilmeScreenState extends State<CadastrarFilmeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _dbHelper = DBHelper();

  late TextEditingController _urlImagemController;
  late TextEditingController _tituloController;
  late TextEditingController _generoController;
  late TextEditingController _duracaoController;
  late TextEditingController _descricaoController;
  late TextEditingController _anoController;

  final List<String> _faixasEtarias = ['Livre', '10', '12', '14', '16', '18'];
  String? _faixaEtariaSelecionada;

  double _pontuacao = 3.0;

  bool _isEditMode = false;

  @override
  void initState() {
    super.initState();

    _isEditMode = widget.filme != null;

    _urlImagemController = TextEditingController(text: widget.filme?.urlImagem ?? '');
    _tituloController = TextEditingController(text: widget.filme?.titulo ?? '');
    _generoController = TextEditingController(text: widget.filme?.genero ?? '');
    _duracaoController = TextEditingController(text: widget.filme?.duracao ?? '');
    _descricaoController = TextEditingController(text: widget.filme?.descricao ?? '');
    _anoController = TextEditingController(text: widget.filme?.ano?.toString() ?? '');

    _pontuacao = widget.filme?.pontuacao ?? 3.0;
    _faixaEtariaSelecionada = widget.filme?.faixaEtaria ?? _faixasEtarias.first;
  }

  @override
  void dispose() {
    _urlImagemController.dispose();
    _tituloController.dispose();
    _generoController.dispose();
    _duracaoController.dispose();
    _descricaoController.dispose();
    _anoController.dispose();
    super.dispose();
  }

  String? _validarCampoVazio(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Este campo é obrigatório";
    }
    return null;
  }

  void _salvarFilme() async {
    if (_formKey.currentState!.validate()) {
      final filme = Filme(
        id: widget.filme?.id,
        titulo: _tituloController.text,
        urlImagem: _urlImagemController.text,
        genero: _generoController.text,
        duracao: _duracaoController.text,
        faixaEtaria: _faixaEtariaSelecionada!,
        pontuacao: _pontuacao,
        ano: int.tryParse(_anoController.text) ?? 0,
        descricao: _descricaoController.text,
      );

      if (_isEditMode) {
        await _dbHelper.updateFilme(filme);
      } else {
        await _dbHelper.insertFilme(filme);
      }

      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? "Alterar Filme" : "Cadastrar Filme"),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _urlImagemController,
                decoration: InputDecoration(labelText: "URL da Imagem"),
                validator: _validarCampoVazio,
              ),
              SizedBox(height: 12),

              TextFormField(
                controller: _tituloController,
                decoration: InputDecoration(labelText: "Título"),
                validator: _validarCampoVazio,
              ),
              SizedBox(height: 12),

              TextFormField(
                controller: _generoController,
                decoration: InputDecoration(labelText: "Gênero"),
                validator: _validarCampoVazio,
              ),
              SizedBox(height: 12),

              DropdownButtonFormField<String>(
                value: _faixaEtariaSelecionada,
                decoration: InputDecoration(labelText: "Faixa Etária"),
                items: _faixasEtarias.map((faixa) {
                  return DropdownMenuItem(
                    value: faixa,
                    child: Text(faixa == "Livre" ? "Livre" : "$faixa anos"),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _faixaEtariaSelecionada = value;
                  });
                },
              ),
              SizedBox(height: 12),

              TextFormField(
                controller: _duracaoController,
                decoration: InputDecoration(labelText: "Duração"),
                validator: _validarCampoVazio,
              ),
              SizedBox(height: 12),

              TextFormField(
                controller: _anoController,
                decoration: InputDecoration(labelText: "Ano"),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Obrigatório';
                  if (int.tryParse(value) == null) return 'Insira um ano válido';
                  return null;
                },
              ),
              SizedBox(height: 20),

              Text("Nota", style: TextStyle(fontSize: 16)),
              SizedBox(height: 8),

              Center(
                child: RatingBar.builder(
                  initialRating: _pontuacao,
                  minRating: 0,
                  allowHalfRating: true,
                  itemCount: 5,
                  itemSize: 32,
                  itemBuilder: (context, _) => Icon(Icons.star, color: Colors.amber),
                  onRatingUpdate: (rating) {
                    setState(() {
                      _pontuacao = rating;
                    });
                  },
                ),
              ),

              SizedBox(height: 20),

              TextFormField(
                controller: _descricaoController,
                decoration: InputDecoration(
                  labelText: "Descrição",
                  border: OutlineInputBorder(),
                ),
                maxLines: 5,
                validator: _validarCampoVazio,
              ),
            ],
          ),
        ),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: _salvarFilme,
        child: Icon(Icons.save),
      ),
    );
  }
}
