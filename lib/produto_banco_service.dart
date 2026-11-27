
import 'package:flutter/widgets.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'produto_model.dart';

class ProdutoBancoService {

  // Conectar com o banco de dados.
  Future<Database> iniciarBanco() async {
    String caminho = await getDatabasesPath();

    debugPrint(caminho);

    return await openDatabase(
      join(caminho, 'cardapio.db'),

      onCreate: (db, version) async {

        // Criar tabela de produtos.
        await db.execute("""
          CREATE TABLE produto (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nome TEXT,
            descricao TEXT,
            preco REAL,
            categoria TEXT,
            imagem TEXT
          )
        """);

        // Cadastrar produtos iniciais.
        await db.insert('produto', {
          'nome': 'Hambúrguer',
          'descricao': 'Hambúrguer artesanal com queijo.',
          'preco': 25.90,
          'categoria': 'Lanches',
          'imagem': 'assets/hamburguer.jpg',
        });

        await db.insert('produto', {
          'nome': 'Pizza',
          'descricao': 'Pizza deliciosa de mussarela.',
          'preco': 39.90,
          'categoria': 'Pizzas',
          'imagem': 'assets/pizza.jpg',
        });

        await db.insert('produto', {
          'nome': 'Sorvete',
          'descricao': 'Sorvete cremoso de chocolate.',
          'preco': 12.90,
          'categoria': 'Sobremesas',
          'imagem': 'assets/sorvete.jpg',
        });
      },

      version: 1,
    );
  }

  // Listar produtos cadastrados.
  Future<List<ProdutoModel>> listaProdutos() async {
    final db = await iniciarBanco();

    final List<Map<String, dynamic>> json =
        await db.query('produto');

    return json.map((item) => ProdutoModel.fromJson(item)).toList();
  }

  // Inserir produto.
  Future<bool> inserirProduto(ProdutoModel dados) async {
    final db = await iniciarBanco();

    try {
      await db.insert('produto', dados.toJson());
    } catch (error) {
      debugPrint('ERRO ao inserir produto: $error');
      return false;
    }

    return true;
  }
}
