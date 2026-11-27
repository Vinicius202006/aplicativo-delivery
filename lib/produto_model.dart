
class ProdutoModel {
  int? id;
  final String nome;
  final String descricao;
  final double preco;
  final String categoria;
  final String imagem;

  ProdutoModel({
    this.id,
    required this.nome,
    required this.descricao,
    required this.preco,
    required this.categoria,
    required this.imagem,
  });

  // Transformar dados do banco em objeto Dart.
  factory ProdutoModel.fromJson(Map<String, dynamic> json) {
    return ProdutoModel(
      id: json['id'],
      nome: json['nome'],
      descricao: json['descricao'],
      preco: (json['preco'] as num).toDouble(),
      categoria: json['categoria'],
      imagem: json['imagem'],
    );
  }

  // Transformar objeto Dart em Map para salvar no banco.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nome': nome,
      'descricao': descricao,
      'preco': preco,
      'categoria': categoria,
      'imagem': imagem,
    };
  }
}
