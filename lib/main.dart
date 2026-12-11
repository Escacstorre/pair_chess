import 'package:flutter/material.dart';

import 'estils.dart';
import 'pantalles/principal.dart';

void main() {
  runApp(const PairChessApp());
}

class PairChessApp extends StatelessWidget {
  const PairChessApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pair Chess — Emparellador d\'escacs per equips',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: pri, primary: pri),
        scaffoldBackgroundColor: suau,
        useMaterial3: true,
        fontFamily: 'Open Sans',
      ),
      home: const PantallaPrincipal(),
    );
  }
}
