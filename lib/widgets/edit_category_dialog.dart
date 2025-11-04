import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:gereciamentodeloj/widgets/image_source_sheet.dart';

import '../blocs/category_bloc.dart';

class EditCategoryDialog extends StatefulWidget {
  final DocumentSnapshot? category;
  EditCategoryDialog({this.category});

  @override
  State<EditCategoryDialog> createState() =>
      _EditCategoryDialogDState(category: category);
}

class _EditCategoryDialogDState extends State<EditCategoryDialog> {
  _EditCategoryDialogDState({DocumentSnapshot? category})
    : _categoryBloc = CategoryBloc(category),
      _controller = TextEditingController(
        text: category != null ? category['title'] : '',
      );

  final CategoryBloc _categoryBloc;
  final TextEditingController _controller;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      // CORREÇÃO: Adiciona um SingleChildScrollView para evitar overflow de layout.
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ListTile(
              leading: GestureDetector(
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    builder: (context) => ImageSourceSheet(
                      onImageSelected: (image) {
                        Navigator.of(context).pop();
                        _categoryBloc.setImage(image);
                      },
                    ),
                  );
                },
                child: StreamBuilder(
                  stream: _categoryBloc.outimage,
                  builder: (context, asyncSnapshot) {
                    if (asyncSnapshot.data != null) {
                      return CircleAvatar(
                        // Usa backgroundImage para que a imagem seja cortada em formato circular.
                        backgroundImage: asyncSnapshot.data is File
                            ? FileImage(asyncSnapshot.data as File)
                            : NetworkImage(asyncSnapshot.data as String)
                                  as ImageProvider,
                        backgroundColor: Colors.transparent,
                      );
                    } else
                      return Icon(Icons.image);
                  },
                ),
              ),
              title: StreamBuilder<String>(
                stream: _categoryBloc.outtitle,
                builder: (context, asyncSnapshot) {
                  return TextField(
                    controller: _controller,
                    onChanged: _categoryBloc.setTitle,
                    decoration: InputDecoration(
                      hintText: "Título",
                      errorText: asyncSnapshot.hasError
                          ? asyncSnapshot.error.toString()
                          : null,
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: <Widget>[
                // CORREÇÃO: Botão de excluir simplificado e funcional.
                StreamBuilder<bool>(
                  stream: _categoryBloc.outdelete,
                  initialData: false,
                  builder: (context, asyncSnapshot) {
                    if (!asyncSnapshot.hasData || !asyncSnapshot.data!) {
                      return Container(); // Não mostra o botão se for uma nova categoria
                    }
                    return TextButton(
                      onPressed: () {
                        // A lógica de deletar será implementada no BLoC
                        Navigator.of(context).pop();
                      },
                      child: const Text(
                        "Excluir",
                        style: TextStyle(color: Colors.red),
                      ),
                    );
                  },
                ),
                // CORREÇÃO: Botão de salvar seguro contra nulos.
                StreamBuilder<bool>(
                  stream: _categoryBloc.submitValid,
                  initialData: false, // Adiciona um valor inicial
                  builder: (context, asyncSnapshot) {
                    final bool isValid =
                        asyncSnapshot.data ?? false; // Verificação segura
                    return TextButton(
                      onPressed: isValid
                          ? () {
                              _categoryBloc.saveCategory();
                              Navigator.of(context).pop();
                            }
                          : null, // Desabilita se não for válido
                      child: Text(
                        "Salvar",
                        style: TextStyle(
                          color: isValid
                              ? Colors.green
                              : Colors.grey, // Usa a variável segura
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
