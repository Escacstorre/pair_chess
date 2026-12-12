import 'package:flutter/material.dart';

import '../estils.dart';
import '../models.dart';
import '../motor.dart';

Widget _centrat(Widget w) => Center(child: w);

class ClassificacioPantalla extends StatelessWidget {
  const ClassificacioPantalla({super.key, required this.torneig});
  final Torneig torneig;

  @override
  Widget build(BuildContext context) {
    final perTauler = torneig.metode == MetodeClassificacio.perTauler;
    final files = calculaClassificacio(torneig);
    final teResultats = torneig.rondes.any(
      (r) => r.encontres.any((e) => e.complet),
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: decoTargeta(),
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
              Text(
                'Mètode: ${titolMetode(torneig.metode)}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: pri,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                perTauler
                    ? 'Punts totals de tauler → directe → Sonneborn-Berger de tauler → victòries. '
                          'El descans compta com el màxim de taulers.'
                    : 'Punts d\'equip → punts de tauler → Sonneborn-Berger → victòries. '
                          'El descans compta com a victòria d\'encontre (2).',
                style: const TextStyle(fontSize: 13, color: textCol),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (!teResultats)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: decoTargeta(),
            child: const Text('Encara no hi ha cap encontre complet.'),
          )
        else
          Container(
            decoration: decoTargeta(),
            padding: const EdgeInsets.all(8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: [
                  const DataColumn(
                    headingRowAlignment: MainAxisAlignment.center,
                    label: Text('Pos'),
                  ),
                  const DataColumn(
                    headingRowAlignment: MainAxisAlignment.center,
                    label: Text('Nº'),
                  ),
                  const DataColumn(
                    headingRowAlignment: MainAxisAlignment.center,
                    label: Text('Equip'),
                  ),
                  if (perTauler)
                    const DataColumn(
                      headingRowAlignment: MainAxisAlignment.center,
                      label: Text('Pts tauler'),
                    )
                  else ...[
                    const DataColumn(
                      headingRowAlignment: MainAxisAlignment.center,
                      label: Text('Pts equip'),
                    ),
                    const DataColumn(
                      headingRowAlignment: MainAxisAlignment.center,
                      label: Text('Pts tauler'),
                    ),
                  ],
                  const DataColumn(
                    headingRowAlignment: MainAxisAlignment.center,
                    label: Text('G'),
                  ),
                  const DataColumn(
                    headingRowAlignment: MainAxisAlignment.center,
                    label: Text('E'),
                  ),
                  const DataColumn(
                    headingRowAlignment: MainAxisAlignment.center,
                    label: Text('P'),
                  ),
                  const DataColumn(
                    headingRowAlignment: MainAxisAlignment.center,
                    label: Text('Descansos'),
                  ),
                  if (perTauler)
                    const DataColumn(
                      headingRowAlignment: MainAxisAlignment.center,
                      label: Text('Directe'),
                    ),
                  const DataColumn(
                    headingRowAlignment: MainAxisAlignment.center,
                    label: Text('Desempat'),
                  ),
                ],
                rows: [
                  for (var i = 0; i < files.length; i++)
                    DataRow(
                      color: i == 0
                          ? WidgetStatePropertyAll(
                              taronja.withValues(alpha: .18),
                            )
                          : null,
                      cells: [
                        DataCell(
                          _centrat(
                            CircleAvatar(
                              radius: 13,
                              backgroundColor: i == 0
                                  ? taronja
                                  : i == 1
                                  ? const Color(0xFFBDBDBD)
                                  : i == 2
                                  ? const Color(
                                      0xFFB76E79,
                                    ) // or rosa, com la tercera torre
                                  : suau,
                              child: Text(
                                '${i + 1}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: i < 3 ? Colors.white : textCol,
                                ),
                              ),
                            ),
                          ),
                        ),
                        DataCell(
                          _centrat(
                            Text(
                              files[i].equip.numeroSorteig == 0
                                  ? ''
                                  : '${files[i].equip.numeroSorteig}',
                            ),
                          ),
                        ),
                        DataCell(
                          _centrat(
                            Text(etiquetaEquip(torneig, files[i].equip)),
                          ),
                        ),
                        if (perTauler)
                          DataCell(
                            _centrat(
                              Text(
                                formatPunts(files[i].ptsTauler),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: pri,
                                ),
                              ),
                            ),
                          )
                        else ...[
                          DataCell(
                            _centrat(
                              Text(
                                formatPunts(files[i].ptsEquip),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: pri,
                                ),
                              ),
                            ),
                          ),
                          DataCell(
                            _centrat(Text(formatPunts(files[i].ptsTauler))),
                          ),
                        ],
                        DataCell(_centrat(Text('${files[i].guanyats}'))),
                        DataCell(_centrat(Text('${files[i].empatats}'))),
                        DataCell(_centrat(Text('${files[i].perduts}'))),
                        DataCell(_centrat(Text('${files[i].descansos}'))),
                        if (perTauler)
                          DataCell(
                            _centrat(Text(formatPunts(files[i].puntsDirecte))),
                          ),
                        DataCell(
                          _centrat(
                            Text(
                              formatPunts(
                                perTauler
                                    ? files[i].sonnenbornTauler
                                    : files[i].sonnenborn,
                              ),
                            ),
                          ),
                        ),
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
