// lib/tabs/products_tab.dart (VERSÃO CORRIGIDA E COMPLETA)

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:gereciamentodeloj/widgets/category_tile.dart';

class ProductsTab extends StatefulWidget {
  const ProductsTab({super.key});

  @override
  State<ProductsTab> createState() => _ProductsTabState();
}

class _ProductsTabState extends State<ProductsTab>
    with AutomaticKeepAliveClientMixin<ProductsTab> {
  @override
  Widget build(BuildContext context) {
    // Usamos um StreamBuilder para ouvir as mudanças na coleção de produtos em tempo real.
    return StreamBuilder<QuerySnapshot>(
      // CORREÇÃO: A consulta agora aponta para a coleção de nível raiz 'products'.
      stream: FirebaseFirestore.instance.collection('products').snapshots(),
      builder: (context, snapshot) {
        // ESTADO DE CARREGAMENTO: Se ainda não há dados, mostra um indicador de progresso.
        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation(Colors.white),
            ),
          );
        }
        // ESTADO VAZIO: Se há dados, mas a lista de documentos está vazia.
        if (snapshot.data!.docs.isEmpty) {
          return const Center(
            child: Text(
              "Nenhuma categoria encontrada",
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
          );
        }

        // ESTADO COM DADOS: Se tudo correu bem, constrói a lista.
        return ListView.builder(
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            // Passa o DocumentSnapshot da categoria para o CategoryTile.
            return CategoryTile(category: snapshot.data!.docs[index]);
          },
        );
      },
    );
  }

  @override
  bool get wantKeepAlive => true;
}
