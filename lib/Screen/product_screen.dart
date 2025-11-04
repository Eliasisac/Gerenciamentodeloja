import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:gereciamentodeloj/validators/product_validator.dart';
import 'package:gereciamentodeloj/widgets/product_size.dart';

import '../blocs/product_bloc.dart';
import '../widgets/images.dart';

class ProductScreen extends StatefulWidget {
  // O mixin não é necessário aqui, pois ele é usado no State.
  ProductScreen({super.key, required this.categoryID, this.product});

  final String categoryID;
  final DocumentSnapshot? product;

  @override
  State<ProductScreen> createState() =>
      _ProductScreenState(categoryID, product);
}

class _ProductScreenState extends State<ProductScreen> with ProductValidator {
  final _formKey = GlobalKey<FormState>();
  final _scaffoldkey = GlobalKey<ScaffoldState>();
  _ProductScreenState(String? categoryID, DocumentSnapshot<Object?>? product)
    : _productBloc = ProductBloc(categoryID: categoryID, product: product);

  final ProductBloc _productBloc;

  @override
  Widget build(BuildContext context) {
    const fieldStyle = TextStyle(color: Colors.white, fontSize: 16);

    InputDecoration _buildDecoration(String label) {
      return InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white),
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey[850],
      appBar: AppBar(
        elevation: 0,
        title: StreamBuilder<bool>(
          stream: _productBloc.outCreated,
          initialData: false,
          builder: (context, asyncSnapshot) {
            return Text(
              asyncSnapshot.data! ? "Editar Produto" : "Novo Produto",
            );
          },
        ),
        centerTitle: true,
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.remove)),
          StreamBuilder<bool>(
            stream: _productBloc.outCreated,
            initialData: false,
            builder: (context, asyncSnapshot) {
              if (asyncSnapshot.data!) {
                return StreamBuilder<bool>(
                  stream: _productBloc.outLoading,
                  initialData: false,
                  builder: (context, asyncSnapshot) {
                    return IconButton(
                      onPressed: asyncSnapshot.data!
                          ? null // Desabilita durante o loading
                          : saveProduct, // Chama a função de salvar.
                      // O `!` é seguro aqui pois o botão só é clicável se o form for criado.
                      icon: const Icon(Icons.save),
                    );
                  },
                );
              } else {
                return Container();
              }
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          Form(
            key: _formKey,
            child: StreamBuilder<Map<String, dynamic>>(
              stream: _productBloc.outData,
              builder: (context, asyncSnapshot) {
                if (!asyncSnapshot.hasData) {
                  // Mostra um indicador de progresso enquanto os dados não estão prontos.
                  return const Center(child: CircularProgressIndicator());
                }

                final priceData = asyncSnapshot.data!['price'];
                final initialPriceString = priceData != null
                    ? (priceData as num).toStringAsFixed(2)
                    : null;

                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    const Text(
                      "Imagens",
                      style: TextStyle(color: Colors.white, fontSize: 20),
                    ),
                    ImagesWidget(
                      onSaved: _productBloc.saveImages,
                      validator: validateImages,
                      // CORREÇÃO: Fornece uma lista vazia se o valor for nulo.
                      initialValue: asyncSnapshot.data!["images"] ?? [],
                      context: context,
                    ),
                    TextFormField(
                      initialValue: asyncSnapshot.data!["title"],
                      style: fieldStyle,
                      decoration: _buildDecoration("Título"),
                      // CORREÇÃO: Passando a referência correta do método do BLoC.
                      onSaved: _productBloc.saveTitle,
                      validator: validateTitle,
                    ),
                    TextFormField(
                      initialValue: asyncSnapshot.data!["description"],
                      style: fieldStyle,
                      maxLines: 6,
                      decoration: _buildDecoration("Descrição"),
                      // CORREÇÃO: Passando a referência correta do método do BLoC.
                      onSaved: _productBloc.saveDescription,
                      validator: validateDescription,
                    ),
                    TextFormField(
                      initialValue: initialPriceString,
                      style: fieldStyle,
                      decoration: _buildDecoration("Preço"),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      // CORREÇÃO: Passando a referência correta do método do BLoC.
                      onSaved: _productBloc.savePrice,
                      validator: validatePrice,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      "Cores",
                      style: TextStyle(color: Colors.white, fontSize: 20),
                    ),
                    ProductStyles(
                      // CORREÇÃO: Fornece uma lista vazia se o valor for nulo.
                      context: context,
                      initialValue: asyncSnapshot.data!["styles"] ?? [],
                      onSaved: _productBloc.saveStyles,
                      validator: (s) {
                        if (s != null && s.isEmpty) {
                          return "Adicione uma cor";
                        }
                        return null;
                      },
                    ),
                  ],
                );
              },
            ),
          ),
          StreamBuilder<bool>(
            stream: _productBloc.outLoading,
            initialData: false,
            builder: (context, asyncSnapshot) {
              return IgnorePointer(
                ignoring: !asyncSnapshot.data!,
                child: Container(
                  color: asyncSnapshot.data!
                      ? Colors.black54
                      : Colors.transparent,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> saveProduct() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Salvando produto",
            style: TextStyle(color: Colors.white),
          ),
        ),
      );

      bool sucess = await _productBloc.saveProduct();
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            sucess ? "Produto salvo com sucesso!" : "Erro ao salvar produto",
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: sucess ? Colors.green : Colors.red,
        ),
      );
    }
  }
}
