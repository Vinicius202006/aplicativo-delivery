
import 'package:flutter/material.dart';

import 'home_screen.dart';
import 'search_screen.dart';
import 'cardapio_screen.dart';
import 'pedidos_screen.dart';

class NavegacaoScreen extends StatefulWidget {
  const NavegacaoScreen({super.key});

  @override
  State<NavegacaoScreen> createState() => _NavegacaoScreenState();
}

class _NavegacaoScreenState extends State<NavegacaoScreen> {
  int paginaSelecionada = 0;

  final List<Widget> paginas = const [
    HomeScreen(),
    SearchScreen(),
    CardapioScreen(),
    PedidosScreen(),
  ];

  final List<IconData> icones = [
    Icons.home_rounded,
    Icons.search_rounded,
    Icons.restaurant_menu_rounded,
    Icons.receipt_long_outlined,
  ];

  final List<String> nomes = [
    'Início',
    'Buscar',
    'Cardápio',
    'Pedidos',
  ];

  final Color vermelho = const Color(0xFFE53935);
  final Color cinza = const Color(0xFF777777);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8FA),

      body: IndexedStack(
        index: paginaSelecionada,
        children: paginas,
      ),

      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: const Border(
            top: BorderSide(
              color: Color(0xFFEAEAEA),
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),

        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 65,
            child: Row(
              children: List.generate(
                nomes.length,
                (index) {
                  final selecionado = paginaSelecionada == index;

                  return Expanded(
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          paginaSelecionada = index;
                        });
                      },

                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 19,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: selecionado
                                  ? vermelho.withOpacity(0.10)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(13),
                            ),

                            child: Icon(
                              icones[index],
                              size: 23,
                              color: selecionado ? vermelho : cinza,
                            ),
                          ),

                          const SizedBox(height: 3),

                          Text(
                            nomes[index],
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: selecionado
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: selecionado ? vermelho : cinza,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
