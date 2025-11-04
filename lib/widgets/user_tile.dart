import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class UserTile extends StatelessWidget {
  const UserTile({super.key, required this.user});

  final Map<String, dynamic> user;

  @override
  Widget build(BuildContext context) {
    if (user.containsKey('money')) {
      // Substituímos o ListTile por um Row para ter controle total do layout.
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),

        child: Row(
          children: [
            // Usamos Expanded para que a coluna com nome e email ocupe todo o espaço disponível à esquerda.
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user['name'] ?? "Nome do Usuário",
                    // Placeholder para o nome
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    user['email'] ??
                        "Email do Usuário", // Placeholder para o email
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
            // Esta é a nossa nova "trailing section".
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  "Pedidos : ${user['numOrders'] != null ? user['numOrders'].toString() : "0"}",
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
                Text(
                  "Valor: ${user['money'] != null ? "R\$ ${user['money'].toStringAsFixed(2)}" : "R\$ 0.00"}",
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
              ],
            ),
            // O ícone agora fica fora da coluna, alinhado ao centro da linha inteira.
            const Padding(
              padding: EdgeInsets.only(left: 16.0),
              child: Icon(Icons.keyboard_arrow_right, color: Colors.white),
            ),
          ],
        ),
      );
    } else {
      return Container(
        margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 20,
              width: 200,
              child: Shimmer.fromColors(
                baseColor: Colors.white,
                highlightColor: Colors.grey,
                child: Container(color: Colors.white),
              ),
            ),

            SizedBox(
              height: 20,
              width: 40,
              child: Shimmer.fromColors(
                baseColor: Colors.white,
                highlightColor: Colors.grey,
                child: Container(color: Colors.white),
              ),
            ),
          ],
        ),
      );
    }
  }
}
