import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'order_header.dart';

class OrderTile extends StatelessWidget {
  OrderTile({super.key, required this.orderSnapshot}); // Renomeado para clareza
  final DocumentSnapshot orderSnapshot;

  final states = [
    "",
    "Em preparação",
    "Em transporte",
    "A caminho",
    "Entregue",
  ];

  @override
  Widget build(BuildContext context) {
    // Envolvemos tudo com um StreamBuilder que ouve o documento específico
    return StreamBuilder<DocumentSnapshot>(
      stream: orderSnapshot.reference
          .snapshots(), // Ouve as mudanças neste pedido!
      builder: (context, snapshot) {
        // Se não há dados novos, mostra a versão antiga (evita piscar)
        if (!snapshot.hasData) {
          return Container(); // Ou um widget de carregamento
        }

        // Usa os dados mais recentes do stream!
        DocumentSnapshot order = snapshot.data!;

        return Container(
          margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Card(
            child: ExpansionTile(
              key: Key(order.id),
              initiallyExpanded: order['status'] == 4,
              // AGORA O TÍTULO E A COR SE ATUALIZAM SOZINHOS!
              title: Text(
                "Pedido: ${order.id.substring(order.id.length - 7, order.id.length)}-${states[(order.data() as Map<String, dynamic>).containsKey('status') ? order['status'] : 0]}",
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  // A cor agora usa o 'status' atualizado do 'order' do stream
                  color: order['status'] == 4 ? Colors.green : Colors.orange,
                ),
              ),
              children: <Widget>[
                Padding(
                  padding: EdgeInsets.only(
                    left: 16,
                    right: 16,
                    top: 0,
                    bottom: 8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      OrderHeader(order: order),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: (order['product'] as List<dynamic>).map<Widget>((
                          p,
                        ) {
                          return ListTile(
                            title: Text(
                              "${p['quantity']} x ${p['title']}",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            contentPadding: EdgeInsets.zero,
                            trailing: Text(
                              // LINHA CORRIGIDA - Garante que ambos são 'num' antes de multiplicar
                              "R\$ ${((p['price'] as num) * (p['quantity'] as num)).toStringAsFixed(2)}",
                              style: TextStyle(fontSize: 16),
                            ),
                          );
                        }).toList(),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          TextButton(
                            onPressed: () {
                              FirebaseFirestore.instance
                                  .collection('users')
                                  .doc(order['clientId'])
                                  .collection('orders')
                                  .doc(order.id)
                                  .delete();
                              order.reference.delete();
                            },
                            child: Text(
                              "Excluir",
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                          TextButton(
                            // O botão agora usa o 'status' atualizado
                            onPressed: order['status'] > 1
                                ? () {
                                    order.reference.update({
                                      'status': order['status'] - 1,
                                    });
                                  }
                                : null,
                            child: Text(
                              "Regredir",
                              style: TextStyle(
                                color: order['status'] > 1
                                    ? Colors.blue
                                    : Colors.grey,
                              ),
                            ),
                          ),
                          TextButton(
                            // O botão agora usa o 'status' atualizado
                            onPressed: order['status'] < 4
                                ? () {
                                    order.reference.update({
                                      'status': order['status'] + 1,
                                    });
                                  }
                                : null,
                            child: Text(
                              "Avançar",
                              style: TextStyle(
                                color: order['status'] < 4
                                    ? Colors.blue
                                    : Colors.grey,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
