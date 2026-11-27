
import 'package:flutter/material.dart';

import 'produto_model.dart';
import 'produto_banco_service.dart';

class CardapioScreen extends StatefulWidget {
  const CardapioScreen({super.key});

  @override
  State<CardapioScreen> createState() => _CardapioScreenState();
}

class _CardapioScreenState extends State<CardapioScreen> {

  final ProdutoBancoService banco = ProdutoBancoService();

  List<ProdutoModel> _produtos = [];

  final TextEditingController buscaController = TextEditingController();

  String categoriaSelecionada = 'Todos';
  String pesquisa = '';

  final Color vermelho = const Color(0xFFE53935);
  final Color vermelhoEscuro = const Color(0xFFC62828);
  final Color fundo = const Color(0xFFF8F8FA);
  final Color texto = const Color(0xFF292929);
  final Color cinza = const Color(0xFF777777);

  final List<String> categorias = [
    'Todos',
    'Lanches',
    'Pizzas',
    'Sobremesas',
  ];

  @override
  void initState() {
    super.initState();
    _carregarProdutos();
  }

  // Carregar produtos cadastrados no SQLite.
  Future<void> _carregarProdutos() async {
    final lista = await banco.listaProdutos();

    if (!mounted) return;

    setState(() {
      _produtos = lista;
    });
  }

  // Filtrar produtos por categoria e pesquisa.
  List<ProdutoModel> get produtosFiltrados {
    return _produtos.where((produto) {
      final correspondeCategoria =
          categoriaSelecionada == 'Todos' ||
          produto.categoria == categoriaSelecionada;

      final correspondePesquisa =
          produto.nome.toLowerCase().contains(pesquisa.toLowerCase());

      return correspondeCategoria && correspondePesquisa;
    }).toList();
  }

  // Abrir formulário para adicionar produto.
  Future<void> _abrirFormulario() async {

    final nomeController = TextEditingController();
    final descricaoController = TextEditingController();
    final precoController = TextEditingController();

    String categoria = 'Lanches';

    final ProdutoModel? produto = await showDialog<ProdutoModel>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, atualizarDialog) {
            return AlertDialog(
              title: const Text('Novo produto'),

              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    TextField(
                      controller: nomeController,
                      decoration: const InputDecoration(
                        labelText: 'Nome do produto',
                      ),
                    ),

                    TextField(
                      controller: descricaoController,
                      decoration: const InputDecoration(
                        labelText: 'Descrição',
                      ),
                    ),

                    TextField(
                      controller: precoController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Preço',
                        prefixText: 'R\$ ',
                      ),
                    ),

                    const SizedBox(height: 15),

                    DropdownButtonFormField<String>(
                      value: categoria,
                      decoration: const InputDecoration(
                        labelText: 'Categoria',
                      ),
                      items: categorias
                          .where((item) => item != 'Todos')
                          .map((item) {
                        return DropdownMenuItem(
                          value: item,
                          child: Text(item),
                        );
                      }).toList(),
                      onChanged: (valor) {
                        if (valor != null) {
                          atualizarDialog(() {
                            categoria = valor;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),

              actions: [

                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancelar'),
                ),

                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: vermelho,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    final preco = double.tryParse(
                      precoController.text.replaceAll(',', '.'),
                    );

                    if (nomeController.text.trim().isEmpty ||
                        descricaoController.text.trim().isEmpty ||
                        preco == null ||
                        preco <= 0) {
                      return;
                    }

                    Navigator.pop(
                      context,
                      ProdutoModel(
                        nome: nomeController.text.trim(),
                        descricao: descricaoController.text.trim(),
                        preco: preco,
                        categoria: categoria,
                        imagem: 'assets/hamburguer.jpg',
                      ),
                    );
                  },
                  child: const Text('Salvar'),
                ),
              ],
            );
          },
        );
      },
    );

    nomeController.dispose();
    descricaoController.dispose();
    precoController.dispose();

    if (produto != null) {
      final sucesso = await banco.inserirProduto(produto);

      if (!mounted) return;

      if (sucesso) {
        await _carregarProdutos();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Produto cadastrado com sucesso!'),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    buscaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    final produtos = produtosFiltrados;

    return Scaffold(
      backgroundColor: fundo,

      body: SafeArea(
        child: Column(
          children: [

            // CABEÇALHO.
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(22, 28, 22, 22),
              color: Colors.white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text(
                    'DELIVERY APP',
                    style: TextStyle(
                      fontSize: 10,
                      letterSpacing: 1.3,
                      color: vermelho,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    'Nosso cardápio',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: texto,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    'Escolha seu prato favorito!',
                    style: TextStyle(
                      fontSize: 13,
                      color: cinza,
                    ),
                  ),
                ],
              ),
            ),

            // PESQUISA E CATEGORIAS.
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              child: Column(
                children: [

                  TextField(
                    controller: buscaController,
                    onChanged: (valor) {
                      setState(() {
                        pesquisa = valor;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Buscar produtos...',
                      prefixIcon: Icon(
                        Icons.search,
                        color: cinza,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 14,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(13),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  SizedBox(
                    height: 40,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: categorias.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(width: 9),
                      itemBuilder: (context, index) {

                        final categoria = categorias[index];

                        final selecionada =
                            categoriaSelecionada == categoria;

                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              categoriaSelecionada = categoria;
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 17,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: selecionada
                                  ? vermelho
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              categoria,
                              style: TextStyle(
                                color: selecionada
                                    ? Colors.white
                                    : texto,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            // TÍTULO DA LISTA.
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 22,
                vertical: 8,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [

                  Text(
                    'Produtos disponíveis',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: texto,
                    ),
                  ),

                  Text(
                    '${produtos.length} produtos',
                    style: TextStyle(
                      fontSize: 11,
                      color: cinza,
                    ),
                  ),
                ],
              ),
            ),

            // LISTA DE PRODUTOS DO SQLITE.
            Expanded(
              child: produtos.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.fastfood_outlined,
                            size: 55,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Nenhum produto encontrado.',
                            style: TextStyle(color: cinza),
                          ),
                        ],
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.fromLTRB(
                        20, 5, 20, 20,
                      ),
                      itemCount: produtos.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 13,
                        mainAxisSpacing: 13,
                        childAspectRatio: 0.72,
                      ),
                      itemBuilder: (context, index) {

                        final produto = produtos[index];

                        return Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [

                              // IMAGEM DO PRODUTO.
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(16),
                                  ),
                                  child: SizedBox(
                                    width: double.infinity,
                                    child: Image.asset(
                                      produto.imagem,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) {
                                        return Container(
                                          color: fundo,
                                          child: Icon(
                                            Icons.fastfood,
                                            color: cinza,
                                            size: 40,
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              ),

                              // INFORMAÇÕES DO PRODUTO.
                              Padding(
                                padding: const EdgeInsets.all(11),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [

                                    Text(
                                      produto.categoria.toUpperCase(),
                                      style: TextStyle(
                                        fontSize: 9,
                                        color: vermelho,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),

                                    const SizedBox(height: 4),

                                    Text(
                                      produto.nome,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: texto,
                                      ),
                                    ),

                                    const SizedBox(height: 4),

                                    Text(
                                      produto.descricao,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: cinza,
                                      ),
                                    ),

                                    const SizedBox(height: 10),

                                    Text(
                                      'R\$ ${produto.preco.toStringAsFixed(2).replaceAll('.', ',')}',
                                      style: TextStyle(
                                        fontSize: 15,
                                        color: vermelho,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),

      // BOTÃO PARA ADICIONAR PRODUTOS.
      floatingActionButton: FloatingActionButton(
        onPressed: _abrirFormulario,
        backgroundColor: vermelho,
        foregroundColor: Colors.white,
        tooltip: 'Adicionar produto',
        child: const Icon(Icons.add),
      ),
    );
  }
}
