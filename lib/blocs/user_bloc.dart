import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc_pattern/flutter_bloc_pattern.dart';
import 'package:rxdart/rxdart.dart';

class UserBloc extends BaseBloc {
  // Corrigido para o tipo de dado real: uma lista de Mapas
  final _usersController = BehaviorSubject<List<Map<String, dynamic>>>();

  Map<String, Map<String, dynamic>> _users = {};
  FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Corrigido para anunciar o tipo de dado real
  Stream<List<Map<String, dynamic>>> get outUsers => _usersController.stream;

  UserBloc() {
    _addUsersListener();
  }

  void _addUsersListener() {
    _firestore.collection('users').snapshots().listen((snapshot) {
      snapshot.docChanges.forEach((change) {
        String uid = change.doc.id;
        switch (change.type) {
          case DocumentChangeType.added:
            _users[uid] = change.doc.data()!;
            _subscribeToOrders(uid);
            // Removido o .cast() que causava o erro
            _usersController.add(_users.values.toList());
            break;
          case DocumentChangeType.modified:
            _users[uid]!.addAll(change.doc.data()!);
            _usersController.add(_users.values.toList());
            break;
          case DocumentChangeType.removed:
            _users.remove(uid);
            _unsubscribe(uid);
            _usersController.add(_users.values.toList());
            break;
        }
      });
    });
  }

  void _subscribeToOrders(String uid) {
    _users[uid]!["subscription"] = _firestore
        .collection('users')
        .doc(uid)
        .collection('orders')
        .snapshots()
        .listen((orders) async {
          int numOrders = orders.docs.length;
          double money = 0.0;

          // 1. O loop agora SÓ ACUMULA o valor de 'money'.
          for (DocumentSnapshot doc in orders.docs) {
            DocumentSnapshot order = await _firestore
                .collection('orders')
                .doc(doc.id)
                .get();

            if (!order.exists) {
              continue;
            }

            var orderData = order.data() as Map<String, dynamic>;
            if (orderData.containsKey('product') &&
                orderData['product'] is List) {
              for (var productItem in (orderData['product'] as List<dynamic>)) {
                // VERIFICAÇÃO DE SEGURANÇA ADICIONADA AQUI
                if (productItem is Map &&
                    productItem.containsKey('price') &&
                    productItem['price'] != null) {
                  // Verifica se não é nulo
                  final int quantity =
                      productItem.containsKey('quantity') &&
                          productItem['quantity'] is int
                      ? productItem['quantity']
                      : 1;

                  // Usa 'as num' com segurança agora
                  money += (productItem['price'] as num) * quantity;
                }
              }
            }
          }

          // 2. A atualização acontece UMA ÚNICA VEZ, DEPOIS que o loop terminou.
          // Isso garante que o valor de 'money' é o total de TODOS os pedidos.
          // E também executa se o usuário tiver 0 pedidos, adicionando numOrders: 0 e money: 0.0.
          _users[uid]!.addAll({'numOrders': numOrders, 'money': money});
          _usersController.add(_users.values.toList());
        });
  }

  Map<String, dynamic> getUser(String uid) {
    return _users[uid]!;
  }

  void _unsubscribe(String uid) {
    _users[uid]!["subscription"].cancel();
  }

  @override
  void dispose() {
    _usersController.close();
  }

  void onChangedSearch(String search) {
    if (search.trim().isEmpty) {
      _usersController.add(_users.values.toList());
    } else {
      _usersController.add(_filter(search.trim()));
    }
  }

  List<Map<String, dynamic>> _filter(String search) {
    List<Map<String, dynamic>> filteredUsers = List.from(
      _users.values.toList(),
    );
    filteredUsers.retainWhere((user) {
      final name = user['name'] as String? ?? '';
      return name.toUpperCase().contains(search.toUpperCase());
    });
    return filteredUsers;
  }
}
