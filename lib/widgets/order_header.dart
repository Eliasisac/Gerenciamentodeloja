import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc_pattern/flutter_bloc_pattern.dart';

import '../blocs/user_bloc.dart';

class OrderHeader extends StatelessWidget {
  const OrderHeader({super.key, required this.order});

  final DocumentSnapshot order;

  @override
  Widget build(BuildContext context) {
    final _userBloc = BlocProvider.of<UserBloc>(context);
    final _user = _userBloc.getUser(order['clientId']);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text("Cliente: ${_user['name']}"),
              Text("Endereço: ${_user['address']}"),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            Text(
              "Preço Produtos R\$ ${order['productsPrice'].toStringAsFixed(2)}",
            ),
            Text(
              "Preço do Frete R\$  ${order['shipPrice'].toStringAsFixed(2)}",
            ),
            Text("Preço total R\$  ${order['totalPrice'].toStringAsFixed(2)}"),
          ],
        ),
      ],
    );
  }
}
