import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_bloc_pattern/flutter_bloc_pattern.dart';
import 'package:rxdart/rxdart.dart';

class CategoryBloc extends BaseBloc {
  final _titleController = BehaviorSubject<String>();
  final _imageController = BehaviorSubject();
  final _deleteController = BehaviorSubject<bool>();

  // Validador para o título da categoria
  final StreamTransformer<String, String> _titleValidator =
      StreamTransformer<String, String>.fromHandlers(
        handleData: (title, sink) {
          if (title.isNotEmpty) {
            sink.add(title);
          } else {
            sink.addError("Insira um título para a categoria");
          }
        },
      );

  Stream<String> get outtitle =>
      _titleController.stream.transform(_titleValidator);
  Stream get outimage => _imageController.stream;
  Stream<bool> get outdelete => _deleteController.stream;

  // CORREÇÃO: A lógica agora verifica se a imagem (b) não é nula.
  Stream<bool> get submitValid =>
      Rx.combineLatest2(outtitle, outimage, (a, b) => b != null);

  DocumentSnapshot? category;

  File? image;
  String? title;

  CategoryBloc(this.category) {
    if (category != null) {
      final data = category!.data() as Map<String, dynamic>?;
      // Adiciona os dados existentes, tratando o caso de serem nulos.
      _titleController.add(data?['title'] ?? "");
      _imageController.add(data?['icon']);
      _deleteController.add(true);
    } else {
      // CORREÇÃO: Adiciona valores iniciais para uma nova categoria.
      _titleController.add("");
      _imageController.add(null);
      _deleteController.add(false);
    }
  }

  @override
  void dispose() {
    _titleController.close();
    _imageController.close();
    _deleteController.close();
  }

  void setImage(File file) {
    image = file;
    _imageController.add(file);
  }

  void setTitle(String title) {
    this.title = title;
    _titleController.add(title);
  }

  void saveCategory() async {
    // Se nada mudou, não faz nada.
    final categoryData = category?.data() as Map<String, dynamic>?;
    if (image == null && category != null && title == categoryData?['title'])
      return;

    Map<String, dynamic> dataToUpdate = {};

    if (image != null) {
      // 1. Cria a referência no Firebase Storage.
      Reference storageRef = FirebaseStorage.instance
          .ref()
          .child('icons')
          // Usa o título para nomear o arquivo, garantindo um nome único.
          .child(title!);

      // 2. Inicia o upload e obtém a UploadTask.
      UploadTask uploadTask = storageRef.putFile(image!);

      // 3. Aguarda o upload ser concluído para obter o TaskSnapshot.
      TaskSnapshot taskSnapshot = await uploadTask;

      // 4. Pega a URL de download a partir da referência do snapshot.
      dataToUpdate['icon'] = await taskSnapshot.ref.getDownloadURL();
    }

    // Adiciona o título se ele foi modificado.
    if (title != null) {
      dataToUpdate['title'] = title;
    }

    // Atualiza os dados no Firestore.
    if (category == null || title == categoryData?['title']) {
      // Cria uma nova categoria.
      await FirebaseFirestore.instance.collection('products').add(dataToUpdate);
    } else {
      // Atualiza uma categoria existente.
      await category!.reference.update(dataToUpdate);
    }
  }

  void deleteCategory() {
    if (category != null) {
      category!.reference.delete();
    }
  }
}
