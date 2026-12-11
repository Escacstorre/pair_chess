import 'package:flutter/material.dart';

import '../estils.dart';
import '../models.dart';
import 'classificacio.dart';
import 'configuracio.dart';
import 'equips.dart';
import 'exporta.dart';
import 'rondes.dart';

class PantallaPrincipal extends StatefulWidget {
  const PantallaPrincipal({super.key});

  @override
  State<PantallaPrincipal> createState() => _PantallaPrincipalState();
}

class _PantallaPrincipalState extends State<PantallaPrincipal> {
  Torneig _torneig = Torneig.nou();
  int _seccio = 0;

  void _refresca() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final pantalles = [
      ConfiguracioPantalla(torneig: _torneig, onChanged: _refresca),
      EquipsPantalla(torneig: _torneig, onChanged: _refresca),
      RondesPantalla(torneig: _torneig, onChanged: _refresca),
      ClassificacioPantalla(torneig: _torneig),
      ExportaPantalla(
        torneig: _torneig,
        onImporta: (n) => setState(() => _torneig = n),
      ),
    ];

    return Scaffold(
      backgroundColor: suau,
      appBar: AppBar(
        backgroundColor: pri,
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'pair_chess — emparellador por equipos',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            Text(
              _torneig.nom.isEmpty ? 'Sense sessió desada' : _torneig.nom,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
      body: pantalles[_seccio],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _seccio,
        onDestinationSelected: (i) => setState(() => _seccio = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.tune), label: 'Config'),
          NavigationDestination(icon: Icon(Icons.groups), label: 'Equips'),
          NavigationDestination(icon: Icon(Icons.list_alt), label: 'Rondes'),
          NavigationDestination(
            icon: Icon(Icons.leaderboard),
            label: 'Classificació',
          ),
          NavigationDestination(icon: Icon(Icons.ios_share), label: 'Exporta'),
        ],
      ),
    );
  }
}
