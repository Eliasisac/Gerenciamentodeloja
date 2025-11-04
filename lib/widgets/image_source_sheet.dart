import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

class ImageSourceSheet extends StatelessWidget {
  ImageSourceSheet({super.key, required this.onImageSelected});
  final Function(File) onImageSelected;
  final ImagePicker _picker = ImagePicker();

  @override
  Widget build(BuildContext context) {
    // Para centralizar o conteúdo, trocamos ListTile por uma combinação de InkWell e Row.
    return Column(
      mainAxisSize:
          MainAxisSize.min, // Faz a coluna ter o tamanho mínimo necessário.
      children: [
        InkWell(
          onTap: () async {
            final XFile? image = await _picker.pickImage(
              source: ImageSource.camera,
            );
            if (image == null) return;
            imageSelected(image, context);
          },
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.camera_alt),
                SizedBox(width: 8),
                Text('Câmera'),
              ],
            ),
          ),
        ),
        InkWell(
          onTap: () async {
            final XFile? image = await _picker.pickImage(
              source: ImageSource.gallery,
            );
            if (image == null) return;
            imageSelected(image, context);
          },
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.photo_library),
                SizedBox(width: 8),
                Text('Galeria'),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // A função agora recebe um XFile e o BuildContext.
  Future<void> imageSelected(XFile image, BuildContext context) async {
    // A nova API do image_cropper usa uma instância da classe.
    CroppedFile? croppedImage = await ImageCropper().cropImage(
      sourcePath: image.path,
      compressQuality: 100,
      compressFormat: ImageCompressFormat.jpg,
      // O controle do aspecto de proporção agora é feito via uiSettings.
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Recortar Imagem',
          toolbarColor: Theme.of(context).primaryColor,
          toolbarWidgetColor: Colors.white,
          // Inicia a tela de corte com a proporção quadrada.
          initAspectRatio: CropAspectRatioPreset.square,
          // Trava a proporção, impedindo o usuário de alterá-la.
          lockAspectRatio: true,
        ),
        IOSUiSettings(
          title: 'Recortar Imagem',
          cancelButtonTitle: 'Cancelar',
          doneButtonTitle: 'Concluir',
          // Trava a proporção no iOS.
          aspectRatioLockEnabled: true,
          // Esconde o botão que permite ao usuário escolher outras proporções.
          aspectRatioPickerButtonHidden: true,
        ),
      ],
    );
    // Se a imagem foi cortada com sucesso, chama o callback onImageSelected.
    if (croppedImage != null) {
      onImageSelected(File(croppedImage.path));
    }
  }
}
