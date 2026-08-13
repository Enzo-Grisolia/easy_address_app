// Importa os componentes básicos do Flutter,
// como StatelessWidget, MaterialApp, ThemeData, Colors etc.
import 'package:flutter/material.dart';

// Importa a tela principal do aplicativo.
// Essa será a primeira tela que o usuário verá.
import 'screens/address_list_screen.dart';

// ============================================================
// MAIN
// ============================================================
//
// A função main() é o ponto de entrada do aplicativo Flutter.
//
// É a primeira função executada quando o aplicativo começa.

void main() {
  // runApp() inicia o aplicativo Flutter.
  //
  // Aqui estamos dizendo:
  //
  // "Inicie o aplicativo usando o widget EasyAddressApp."
  runApp(const EasyAddressApp());
}

// ============================================================
// APLICAÇÃO
// ============================================================
//
// Essa classe representa a configuração principal
// do aplicativo.

class EasyAddressApp extends StatelessWidget {
  const EasyAddressApp({super.key});

  // ==========================================================
  // BUILD
  // ==========================================================
  //
  // O build() define como o aplicativo será construído.

  @override
  Widget build(BuildContext context) {
    // MaterialApp é o widget principal de aplicativos
    // que utilizam o Material Design.
    return MaterialApp(
      // Remove a faixa vermelha "DEBUG"
      // que aparece no canto superior direito.
      debugShowCheckedModeBanner: false,

      // Nome do aplicativo.
      title: 'Easy Address',

      // ========================================================
      // TEMA
      // ========================================================
      //
      // Define a aparência geral do aplicativo.
      theme: ThemeData(
        // Define a cor principal do aplicativo.
        //
        // Nesse caso, estamos usando azul.
        colorSchemeSeed: Colors.blue,

        // Ativa o Material 3.
        useMaterial3: true,
      ),

      // ========================================================
      // HOME
      // ========================================================
      //
      // Define qual será a primeira tela apresentada
      // quando o aplicativo abrir.
      //
      // Aqui estamos dizendo:
      //
      // "A primeira tela será AddressListScreen."
      home: const AddressListScreen(),
    );
  }
}
