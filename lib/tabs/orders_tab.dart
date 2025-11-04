import 'package:flutter/material.dart';
import 'package:flutter_bloc_pattern/flutter_bloc_pattern.dart';

import '../blocs/orders_bloc.dart';
import '../widgets/order_tile.dart';

class OrdersTab extends StatelessWidget {
  const OrdersTab({super.key});

  @override
  Widget build(BuildContext context) {
    final _ordersBloc = BlocProvider.of<OrdersBloc>(context);

    return StreamBuilder(
      stream: _ordersBloc.outOrders,
      builder: (context, asyncSnapshot) {
        if (!asyncSnapshot.hasData) {
          return Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation(Colors.white),
            ),
          );
        } else if (asyncSnapshot.data!.length == 0) {
          return Center(
            child: Text(
              "Nenhuma ordem encontrada",
              style: TextStyle(color: Colors.white),
            ),
          );
        }
        return Padding(
          padding: EdgeInsets.symmetric(vertical: 16),
          child: ListView.builder(
            itemCount: asyncSnapshot.data!.length,
            itemBuilder: (context, index) {
              return OrderTile(orderSnapshot: asyncSnapshot.data![index]);
            },
          ),
        );
      },
    );
  }
}
