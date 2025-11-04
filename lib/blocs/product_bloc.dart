import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_bloc_pattern/flutter_bloc_pattern.dart';
import 'package:rxdart/rxdart.dart';

class ProductBloc extends BaseBloc {
  String? categoryID;
  DocumentSnapshot? product;

  final _dataController = BehaviorSubject<Map<String, dynamic>>();
  final _loadingController = BehaviorSubject<bool>();
  final _createdController = BehaviorSubject<bool>();

  Stream<Map<String, dynamic>> get outData => _dataController.stream;
  Stream<bool> get outLoading => _loadingController.stream;
  Stream<bool> get outCreated => _createdController.stream;

  Map<String, dynamic>? unsaveData;

  ProductBloc({this.categoryID, this.product}) {
    if (product != null) {
      // CORREÇÃO: Lê os dados do snapshot de forma segura.
      final data = product!.data() as Map<String, dynamic>?;
      unsaveData = {
        "title": data?['title'],
        "description": data?['description'],
        "price": data?['price'],
        // Se o campo 'images' não existir, usa uma lista vazia como padrão.
        "images": List.from(data?['images'] ?? []),
        "styles": List.from(data?['styles'] ?? []),
      };
      // CORREÇÃO: Usando o controller correto para o tipo booleano.
      _createdController.add(true);
    } else {
      unsaveData = {
        "title": null,
        "description": null,
        "price": null,
        "images": [],
        "styles": [],
      };
      // CORREÇÃO: Usando o controller correto para o tipo booleano.
      _createdController.add(false);
    }
    // Envia os dados iniciais do produto para a tela.
    _dataController.add(unsaveData!);
  }

  @override
  void onInit() {}

  @override
  void dispose() {
    _dataController.close();
    _loadingController.close();
    _createdController.close();
  }

  void saveTitle(String? title) {
    unsaveData!["title"] = title;
  }

  void saveDescription(String? description) {
    unsaveData!["description"] = description;
  }

  void savePrice(String? price) {
    unsaveData!["price"] = double.tryParse(price?.replaceAll(",", ".") ?? "0");
  }

  void saveImages(List? images) {
    unsaveData!["images"] = images;
  }

  void saveStyles(List? styles) {
    unsaveData!["styles"] = styles;
  }

  Future<bool> saveProduct() async {
    _loadingController.add(true);
    try {
      if (product != null) {
        // Editando um produto existente
        await _uploadImages(product!.id);
        await product!.reference.update(unsaveData!);
      } else {
        // Criando um novo produto
        Map<String, dynamic> dataToSave = Map.from(unsaveData!);
        dataToSave.remove("images");

        DocumentReference dr = await FirebaseFirestore.instance
            .collection("products")
            .doc(categoryID)
            .collection("items")
            .add(dataToSave);

        await _uploadImages(dr.id);
        await dr.update({"images": unsaveData!["images"]});
      }

      // CORREÇÃO: Usando o controller correto para o tipo booleano.
      _createdController.add(true);
      _loadingController.add(false);
      return true;
    } catch (e) {
      print("Erro ao salvar produto: $e");
      _loadingController.add(false);
      return false;
    }
  }

  Future<void> _uploadImages(String productId) async {
    for (int i = 0; i < unsaveData!["images"].length; i++) {
      // Se for uma String, já é uma URL, então pula para a próxima.
      if (unsaveData!["images"][i] is String) continue;

      Reference storageRef = FirebaseStorage.instance
          .ref()
          .child(categoryID!)
          .child(productId)
          .child(DateTime.now().millisecondsSinceEpoch.toString());

      UploadTask uploadTask = storageRef.putFile(
        unsaveData!["images"][i] as File,
      );

      TaskSnapshot snapshot = await uploadTask;

      String downloadUrl = await snapshot.ref.getDownloadURL();

      unsaveData!["images"][i] = downloadUrl;
    }
  }

  void deleteProduct() {
    product!.reference.delete();
  }
}
