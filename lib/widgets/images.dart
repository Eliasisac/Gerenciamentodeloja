import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'image_source_sheet.dart';

// Define um widget de formulário personalizado para lidar com uma lista de imagens.
class ImagesWidget extends FormField<List> {
  ImagesWidget({
    required BuildContext context, // Contexto para a criação do modal.
    // Funções de callback e parâmetros para o FormField.
    required FormFieldSetter<List>
    onSaved, // Chamado quando o formulário é salvo.
    required FormFieldValidator<List> validator, // Valida o valor do campo.
    required List initialValue, // Valor inicial do campo (a lista de imagens).
    bool autoValidate = false, // Se deve validar automaticamente as mudanças.
  }) : super(
         // Passa os parâmetros para o construtor da classe pai (FormField).
         onSaved: onSaved,
         validator: validator,
         initialValue: initialValue,
         // Define o modo de autovalidação com base no parâmetro `autoValidate`.
         autovalidateMode: autoValidate
             ? AutovalidateMode.always
             : AutovalidateMode.disabled,
         // O `builder` é a função que constrói a UI do campo de formulário.
         builder: (state) {
           // `state` contém o estado atual do campo (valor, erros, etc.).
           return Column(
             crossAxisAlignment: CrossAxisAlignment.start,
             children: <Widget>[
               // Container para a lista de imagens.
               Container(
                 height: 124,
                 padding: const EdgeInsets.only(top: 16, bottom: 8),
                 child: ListView(
                   scrollDirection:
                       Axis.horizontal, // Lista rolável horizontalmente.
                   children:
                       state.value!
                           .map<Widget>((i) {
                             return Container(
                               height: 100,
                               width: 100,
                               margin: const EdgeInsets.only(right: 8),
                               child: GestureDetector(
                                 // Ação ao pressionar longamente uma imagem.
                                 onLongPress: () {
                                   // Cria uma nova lista removendo o item `i` e atualiza o estado.
                                   state.didChange(state.value!..remove(i));
                                 },
                                 // Exibe a imagem.
                                 child: i is String
                                     // Se `i` for uma String, assume-se que é uma URL da internet.
                                     ? Image.network(i, fit: BoxFit.cover)
                                     // Caso contrário, assume-se que é um arquivo local.
                                     : Image.file(
                                         i as dynamic,
                                         fit: BoxFit.cover,
                                       ),
                               ),
                             );
                           })
                           .toList() // Converte o mapa em uma lista de widgets.
                         // Adiciona o botão de "adicionar foto" no final da lista.
                         ..add(
                           GestureDetector(
                             onTap: () {
                               showModalBottomSheet(
                                 context: context,
                                 builder: (BuildContext context) {
                                   // CORREÇÃO: Retorna o widget para o builder.
                                   return ImageSourceSheet(
                                     onImageSelected: (image) {
                                       state.didChange(
                                         state.value!..add(image),
                                       );
                                       // Fecha o modal após a seleção da imagem.
                                       Navigator.of(context).pop();
                                     },
                                   );
                                 },
                               );
                             },
                             child: Container(
                               height: 100,
                               width: 100,
                               color: Colors.white.withAlpha(
                                 50,
                               ), // Cor semitransparente.
                               child: const Icon(
                                 Icons.add_a_photo,
                                 size: 50,
                                 color: Colors.white,
                               ),
                             ),
                           ),
                         ),
                 ),
               ),
               // Exibe a mensagem de erro se houver um erro de validação.
               if (state.hasError)
                 Padding(
                   padding: const EdgeInsets.only(left: 8, top: 4),
                   child: Text(
                     state
                         .errorText!, // O texto do erro fornecido pelo validator.
                     style: const TextStyle(color: Colors.red, fontSize: 12),
                   ),
                 ),
             ],
           );
         },
       );
}
