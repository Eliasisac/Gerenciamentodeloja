import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc_pattern/flutter_bloc_pattern.dart';
import 'package:rxdart/rxdart.dart';

enum SortCriteria { Ready_First, Ready_Last }

class OrdersBloc extends BaseBloc {
  final _ordersController =
      BehaviorSubject<List<DocumentSnapshot>>(); // Tipo especificado
  List<DocumentSnapshot> _orders = [];
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Tipo especificado para o Stream
  Stream<List<DocumentSnapshot>> get outOrders => _ordersController.stream;

  SortCriteria? _criteria;

  OrdersBloc() {
    _addOrdersListener();
  }

  @override
  void dispose() {
    _ordersController.close(); // Sempre feche os controllers
  }

  void _addOrdersListener() {
    _firestore.collection('orders').snapshots().listen((snapshot) {
      // Itera sobre as mudanças do Firebase
      for (var change in snapshot.docChanges) {
        String uid = change.doc.id;
        switch (change.type) {
          case DocumentChangeType.added:
            // Simplesmente adiciona o novo documento
            _orders.add(change.doc);
            break;
          case DocumentChangeType.modified:
            // CORRIGIDO: Remove a versão antiga e adiciona a nova (atualizada)
            _orders.removeWhere((order) => order.id == uid);
            _orders.add(change.doc);
            break;
          case DocumentChangeType.removed:
            // CORRIGIDO: Usa removeWhere para encontrar e remover pelo ID
            _orders.removeWhere((order) => order.id == uid);
            break;
        }
      }

      // Após processar TODAS as mudanças, reordena a lista e notifica a UI UMA VEZ.
      _sort();
    });
  }

  void setSortCriteria(SortCriteria criteria) {
    _criteria = criteria;
    _sort();
  }

  void _sort() {
    // Ordena a lista com base no critério selecionado
    switch (_criteria) {
      case SortCriteria.Ready_First:
        _orders.sort((a, b) => a['status'].compareTo(b['status']));
        break;
      case SortCriteria.Ready_Last:
        _orders.sort((a, b) => b['status'].compareTo(a['status']));
        break;
      case null:
        // Se nenhum critério for definido, não faz nada e mantém a ordem padrão do Firebase.
        break;
    }
    // Adiciona a lista final (atualizada e ordenada) ao stream.
    _ordersController.add(_orders);
  }
}
