// lib/Screen/home_screen.dart (VERSÃO FINAL E CORRIGIDA)

import 'package:flutter/material.dart';
import 'package:flutter_bloc_pattern/flutter_bloc_pattern.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:gereciamentodeloj/blocs/user_bloc.dart';
import 'package:gereciamentodeloj/tabs/products_tab.dart';
import 'package:gereciamentodeloj/widgets/edit_category_dialog.dart';

import '../blocs/orders_bloc.dart';
import '../tabs/orders_tab.dart';
import '../tabs/user_tab.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  PageController? _pageController;
  int _page = 0;
  // REMOVA as instâncias de BLoC daqui. O BlocProvider vai gerenciá-las.

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    // REMOVA a inicialização dos BLoCs daqui.
  }

  @override
  void dispose() {
    _pageController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // O BlocProvider será a fonte única para criar e fornecer os BLoCs.
    // O MaterialApp ou uma tela de nível superior deveria envolver isso,
    // mas para manter a estrutura atual, vamos usar o Builder.
    return BlocProvider<UserBloc>(
      initBloc: (context) => UserBloc(),
      child: BlocProvider<OrdersBloc>(
        initBloc: (context) => OrdersBloc(),
        // O Builder nos dá um novo 'context' que está ABAIXO dos BlocProviders,
        // então ele consegue encontrar os BLoCs.
        child: Builder(
          builder: (context) {
            // AGORA SIM: Este 'context' enxerga o OrdersBloc.
            final ordersBloc = BlocProvider.of<OrdersBloc>(context);

            return Scaffold(
              backgroundColor: Colors.grey[850],
              bottomNavigationBar: Theme(
                data: Theme.of(context).copyWith(
                  canvasColor: Colors.grey[850],
                  primaryColor: Colors.green,
                  textTheme: Theme.of(
                    context,
                  ).textTheme.apply(bodyColor: Colors.blue),
                ),
                child: BottomNavigationBar(
                  currentIndex: _page,
                  onTap: (pagina) {
                    _pageController?.animateToPage(
                      pagina,
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.ease,
                    );
                  },
                  items: const [
                    BottomNavigationBarItem(
                      icon: Icon(Icons.person_2),
                      label: "Clientes",
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.shopping_cart),
                      label: "Pedidos",
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.storage),
                      label: "Produtos",
                    ),
                  ],
                ),
              ),
              body: SafeArea(
                // O PageView está dentro do Builder, então as tabs (UserTab, OrdersTab)
                // também usarão este 'context' e encontrarão seus respectivos BLoCs.
                child: PageView(
                  controller: _pageController,
                  onPageChanged: (pagina) {
                    setState(() {
                      _page = pagina;
                    });
                  },
                  children: [UserTab(), OrdersTab(), ProductsTab()],
                ),
              ),
              // O FloatingActionButton agora é construído com o 'context' correto
              // e recebe a instância única do ordersBloc.
              floatingActionButton: _buildFloating(ordersBloc),
            );
          },
        ),
      ),
    );
  }

  // O método agora recebe a instância correta como parâmetro.
  Widget? _buildFloating(OrdersBloc ordersBloc) {
    switch (_page) {
      case 2:
        return FloatingActionButton(
          onPressed: () {
            showDialog(
              context: context,
              builder: (context) => EditCategoryDialog(),
            );
          },
          backgroundColor: Colors.pinkAccent,
          child: const Icon(Icons.add),
        );
      case 1:
        return SpeedDial(
          backgroundColor: Colors.green,
          overlayColor: Colors.black,
          overlayOpacity: 0.4,
          child: const Icon(Icons.sort),
          children: [
            SpeedDialChild(
              backgroundColor: Colors.red,
              child: const Icon(Icons.arrow_downward, color: Colors.white),
              label: "Concluidos Abaixo",
              labelStyle: const TextStyle(fontSize: 18.0),
              onTap: () {
                // Agora chama setSortCriteria na instância correta!
                ordersBloc.setSortCriteria(SortCriteria.Ready_First);
              },
            ),
            SpeedDialChild(
              backgroundColor: Colors.red,
              child: const Icon(Icons.arrow_upward, color: Colors.white),
              label: "Concluidos Acima",
              labelStyle: const TextStyle(fontSize: 18.0),
              onTap: () {
                // Agora chama setSortCriteria na instância correta!
                ordersBloc.setSortCriteria(SortCriteria.Ready_Last);
              },
            ),
          ],
        );
    }
  }
}
