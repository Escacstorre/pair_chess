import 'package:flutter/material.dart';

import '../estils.dart';
import '../models.dart';
import 'ajuda.dart';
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
      AjudaPantalla(torneig: _torneig),
    ];

    return Scaffold(
      backgroundColor: suau,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: gradientPri),
        ),
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .22),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const Text(
                '♟',
                style: TextStyle(fontSize: 20, color: Colors.white),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Pair Chess',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Emparellador d\'escacs per equips · ${_torneig.nomVisible}',
                    style: const TextStyle(fontSize: 12),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: pantalles[_seccio],
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        indicatorColor: pri.withValues(alpha: .16),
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
          NavigationDestination(icon: Icon(Icons.help_outline), label: 'Ajuda'),
        ],
      ),
    );
  }
}
