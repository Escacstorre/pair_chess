import 'package:flutter/material.dart';

import '../estils.dart';
import '../models.dart';
import '../motor.dart';

class ConfiguracioPantalla extends StatefulWidget {
  const ConfiguracioPantalla({
    super.key,
    required this.torneig,
    required this.onChanged,
  });
  final Torneig torneig;
  final VoidCallback onChanged;

  @override
  State<ConfiguracioPantalla> createState() => _ConfiguracioPantallaState();
}

class _ConfiguracioPantallaState extends State<ConfiguracioPantalla> {
  late int _numEquips;

  @override
  void initState() {
    super.initState();
    _numEquips = widget.torneig.equips.isEmpty
        ? 5
        : widget.torneig.equips.length;
  }

  void _canvi() {
    widget.onChanged();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.torneig;
    final bloquejat = t.bloquejat;
    final rondesBerger = t.equips.isEmpty
        ? 0
        : (t.equips.length.isOdd ? t.equips.length : t.equips.length - 1) *
              (t.anadaTornada ? 2 : 1);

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
                'Configuració del torneig',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: titol,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Aquesta eina no desa res al servidor: tot viu a la sessió. '
                'Abans de tancar la pàgina, descarrega el fitxer del torneig a Exportar.',
                style: TextStyle(fontSize: 13, color: textCol),
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const ValueKey('nom-torneig'),
                initialValue: t.nom,
                enabled: !bloquejat,
                decoration: decoCamp(
                  'Nom del torneig',
                  ajuda: 'p. ex. Memorial Ferran Bechini Bassons 2026',
                ),
                onChanged: (v) {
                  t.nom = v;
                  widget.onChanged();
                },
              ),
              const SizedBox(height: 14),
              const Text(
                'Sistema d\'emparellament',
                style: TextStyle(fontWeight: FontWeight.w600, color: titol),
              ),
              Material(
                type: MaterialType.transparency,
                child: RadioGroup<Sistema>(
                  groupValue: t.sistema,
                  onChanged: (v) {
                    if (v == null) return;
                    t.sistema = v;
                    _canvi();
                  },
                  child: Column(
                    children: [
                      RadioListTile<Sistema>(
                        value: Sistema.suis,
                        enabled: !bloquejat,
                        title: const Text('Suís per equips'),
                        subtitle: const Text(
                          'Ronda a ronda segons la classificació, sense repetir rival',
                        ),
                      ),
                      RadioListTile<Sistema>(
                        value: Sistema.berger,
                        enabled: !bloquejat,
                        title: const Text('Tots contra tots (Berger)'),
                        subtitle: const Text(
                          'Calendari complet des de l\'inici, per número de sorteig',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (t.sistema == Sistema.berger)
                Material(
                  type: MaterialType.transparency,
                  child: SwitchListTile(
                    value: t.anadaTornada,
                    onChanged: bloquejat
                        ? null
                        : (v) {
                            t.anadaTornada = v;
                            _canvi();
                          },
                    title: const Text('Anada i tornada'),
                    subtitle: const Text(
                      'La segona volta inverteix la localia',
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      decoration: decoCamp('Tableros por encuentro'),
                      initialValue: t.tableros,
                      items: [
                        for (var n = 2; n <= 8; n++)
                          DropdownMenuItem(
                            value: n,
                            child: Text('$n tableros'),
                          ),
                      ],
                      onChanged: bloquejat
                          ? null
                          : (v) {
                              if (v == null) return;
                              t.tableros = v;
                              for (final e in t.equips) {
                                ajustaJugadors(e, v);
                              }
                              _canvi();
                            },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      decoration: decoCamp('Número de equipos'),
                      initialValue: _numEquips,
                      items: [
                        for (var n = 2; n <= 20; n++)
                          DropdownMenuItem(value: n, child: Text('$n equipos')),
                      ],
                      onChanged: bloquejat
                          ? null
                          : (v) {
                              if (v == null) return;
                              setState(() => _numEquips = v);
                              ajustaEquips(t, v);
                              _canvi();
                            },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (t.sistema == Sistema.suis)
                DropdownButtonFormField<int>(
                  decoration: decoCamp('Rondas previstas'),
                  initialValue: t.rondesPrevistes,
                  items: [
                    for (var n = 1; n <= 12; n++)
                      DropdownMenuItem(value: n, child: Text('$n rondas')),
                  ],
                  onChanged: bloquejat
                      ? null
                      : (v) {
                          if (v == null) return;
                          t.rondesPrevistes = v;
                          _canvi();
                        },
                )
              else
                Text(
                  'Rondas del Berger: $rondesBerger'
                  '${t.equips.length.isOdd ? ' (amb 1 descanso por ronda)' : ''}',
                  style: const TextStyle(color: textCol),
                ),
              if (bloquejat) ...[
                const SizedBox(height: 12),
                const Chip(
                  avatar: Icon(Icons.lock, size: 18),
                  label: Text(
                    'La configuració queda bloquejada quan ja hi ha emparellaments generats',
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
