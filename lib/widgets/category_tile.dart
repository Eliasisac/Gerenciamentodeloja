import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../Screen/product_screen.dart';
import 'edit_category_dialog.dart';

class CategoryTile extends StatelessWidget {
  const CategoryTile({super.key, required this.category});

  final DocumentSnapshot category;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Card(
        child: ExpansionTile(
          leading: GestureDetector(
            onTap: () {
              showDialog(
                context: context,
                builder: (context) {
                  return EditCategoryDialog(category: category);
                },
              );
            },
            child: CircleAvatar(
              backgroundImage: NetworkImage(category['icon']),
              backgroundColor: Colors.transparent,
            ),
          ),
          title: Text(
            category['title'],
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              color: Colors.grey,
            ),
          ),
          children: <Widget>[
            FutureBuilder(
              future: category.reference.collection('items').get(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return Container();
                }
                return Column(
                  children:
                      snapshot.data!.docs.map((doc) {
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundImage: NetworkImage(doc['images'][0]),
                            backgroundColor: Colors.transparent,
                          ),
                          title: Text(doc['title']),
                          trailing: Text(
                            "R\$ ${doc['price'].toStringAsFixed(2)}",
                          ),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => ProductScreen(
                                  categoryID: category.id,
                                  product: doc,
                                ),
                              ),
                            );
                          },
                        );
                      }).toList()..add(
                        ListTile(
                          leading: const Icon(Icons.add),
                          title: const Text("Adicionar"),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) =>
                                    ProductScreen(categoryID: category.id),
                              ),
                            );
                          },
                        ),
                      ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
