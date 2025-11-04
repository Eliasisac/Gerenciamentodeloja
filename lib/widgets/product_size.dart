import 'package:flutter/material.dart';

import 'add_style_dialog.dart';

class ProductStyles extends FormField<List> {
  ProductStyles({
    required BuildContext context,
    List? initialValue,
    required FormFieldSetter<List> onSaved,
    required FormFieldValidator<List> validator,
  }) : super(
         initialValue: initialValue ?? [],
         onSaved: onSaved,
         validator: validator,
         builder: (state) {
           // CORREÇÃO: Envolve o widget em uma coluna para adicionar o texto de erro abaixo.
           return Column(
             crossAxisAlignment: CrossAxisAlignment.start,
             children: [
               SizedBox(
                 height: 34,
                 child: GridView(
                   padding: const EdgeInsets.symmetric(vertical: 4),
                   scrollDirection: Axis.horizontal,
                   gridDelegate:
                       const SliverGridDelegateWithFixedCrossAxisCount(
                         crossAxisCount: 1,
                         mainAxisSpacing: 8,
                         childAspectRatio: 0.5,
                       ),
                   children:
                       (state.value ?? []).map<Widget>((style) {
                         return GestureDetector(
                           onLongPress: () {
                             state.didChange(
                               List.from(state.value ?? [])..remove(style),
                             );
                           },
                           child: Container(
                             decoration: BoxDecoration(
                               borderRadius: BorderRadius.circular(4),
                               border: Border.all(
                                 // A borda também fica vermelha em caso de erro.
                                 color: state.hasError
                                     ? Colors.red
                                     : Colors.pink,
                                 width: 3,
                               ),
                             ),
                             alignment: Alignment.center,
                             child: Text(
                               style,
                               style: const TextStyle(
                                 color: Colors.white,
                                 fontSize: 12,
                               ),
                             ),
                           ),
                         );
                       }).toList()..add(
                         GestureDetector(
                           onTap: () async {
                             String? style = await showDialog(
                               context: context,
                               builder: (context) => AddStyleDialog(),
                             );
                             if (style != null && style.isNotEmpty) {
                               state.didChange(
                                 List.from(state.value ?? [])..add(style),
                               );
                             }
                           },
                           child: Container(
                             decoration: BoxDecoration(
                               borderRadius: BorderRadius.circular(4),
                               border: Border.all(
                                 color: state.hasError
                                     ? Colors.red
                                     : Colors.pink,
                                 width: 3,
                               ),
                             ),
                             alignment: Alignment.center,
                             child: Text(
                               "+",
                               style: TextStyle(
                                 // O texto do `+` fica vermelho em caso de erro.
                                 color: state.hasError
                                     ? Colors.red
                                     : Colors.white,
                                 fontSize: 12,
                               ),
                             ),
                           ),
                         ),
                       ),
                 ),
               ),
               // CORREÇÃO: Adiciona o texto de erro se a validação falhar.
               if (state.hasError)
                 Padding(
                   padding: const EdgeInsets.only(top: 8.0),
                   child: Text(
                     state.errorText ?? "",
                     style: const TextStyle(color: Colors.red, fontSize: 12),
                   ),
                 ),
             ],
           );
         },
       );
}
