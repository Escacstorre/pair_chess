import 'package:flutter/material.dart';

import '../estils.dart';
import '../models.dart';
import '../motor.dart';

class ClassificacioPantalla extends StatelessWidget {
  const ClassificacioPantalla({super.key, required this.torneig});
  final Torneig torneig;

  @override
  Widget build(BuildContext context) {
    final files = calculaClassificacio(torneig);
    final teResultats = torneig.rondes.any(
      (r) => r.encontres.any((e) => e.complet),
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: decoCard(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Classificació',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: titol,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Puntos de equipo → puntos de tablero → Sonneborn-Berger → victorias. '
                'El descanso puntúa como victoria de encuentro (2).',
                style: TextStyle(fontSize: 13, color: textCol),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (!teResultats)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: decoCard(),
            child: const Text('Encara no hi ha cap encuentro complet.'),
          )
        else
          Container(
            decoration: decoCard(),
            padding: const EdgeInsets.all(8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('Pos')),
                  DataColumn(label: Text('Nº')),
                  DataColumn(label: Text('Equip')),
                  DataColumn(label: Text('Pts equip')),
                  DataColumn(label: Text('Pts tablero')),
                  DataColumn(label: Text('G')),
                  DataColumn(label: Text('E')),
                  DataColumn(label: Text('P')),
                  DataColumn(label: Text('Descansos')),
                  DataColumn(label: Text('Desempate')),
                ],
                rows: [
                  for (var i = 0; i < files.length; i++)
                    DataRow(
                      cells: [
                        DataCell(Text('${i + 1}')),
                        DataCell(
                          Text(
                            files[i].equip.numeroSorteig == 0
                                ? ''
                                : '${files[i].equip.numeroSorteig}',
                          ),
                        ),
                        DataCell(Text(files[i].equip.nom)),
                        DataCell(
                          Text(
                            formatPunts(files[i].ptsEquip),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        DataCell(Text(formatPunts(files[i].ptsTablero))),
                        DataCell(Text('${files[i].guanyats}')),
                        DataCell(Text('${files[i].empatats}')),
                        DataCell(Text('${files[i].perduts}')),
                        DataCell(Text('${files[i].descansos}')),
                        DataCell(Text(formatPunts(files[i].sonnenborn))),
                      ],
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
