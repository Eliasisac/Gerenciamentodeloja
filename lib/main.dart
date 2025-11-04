import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:gereciamentodeloj/Screen/login_screen.dart';
// Importe as opções de plataforma geradas
import 'firebase_options.dart';

void main() async {
  // Garante que o Flutter está pronto para usar as bibliotecas nativas (necessário para o Firebase)
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializa o Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: LoginScreen());
  }
}
