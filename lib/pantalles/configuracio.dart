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
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: gradientPri,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: pri.withValues(alpha: .25),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Configuració del torneig',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Sense noms també funciona: cada equip i jugador '
                's\'identifica pel seu número. El nom del torneig va '
                'buit i es diu «Torneig exemple».',
                style: TextStyle(fontSize: 13, color: Colors.white70),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: decoTargeta(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                key: const ValueKey('nom-torneig'),
                initialValue: t.nom,
                enabled: !bloquejat,
                decoration: decoCamp(
                  'Nom del torneig (opcional)',
                  ajuda: 'Si va buit es dirà «Torneig exemple».',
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
              const SizedBox(height: 6),
              SegmentedButton<Sistema>(
                segments: const [
                  ButtonSegment(
                    value: Sistema.suis,
                    icon: Icon(Icons.swap_horiz),
                    label: Text('Suís per equips'),
                  ),
                  ButtonSegment(
                    value: Sistema.berger,
                    icon: Icon(Icons.groups),
                    label: Text('Tots contra tots'),
                  ),
                ],
                selected: {t.sistema},
                showSelectedIcon: false,
                onSelectionChanged: bloquejat
                    ? null
                    : (seleccio) {
                        t.sistema = seleccio.first;
                        _canvi();
                      },
                style: const ButtonStyle(
                  padding: WidgetStatePropertyAll(
                    EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                t.sistema == Sistema.berger
                    ? 'Berger: calendari complet des de l\'inici, per número de sorteig.'
                    : 'Suís: ronda a ronda segons la classificació, sense repetir rival.',
                style: const TextStyle(fontSize: 13, color: textCol),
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
                      decoration: decoCamp('Taulers per encontre'),
                      initialValue: t.taulers,
                      items: [
                        for (var n = 2; n <= 8; n++)
                          DropdownMenuItem(value: n, child: Text('$n taulers')),
                      ],
                      onChanged: bloquejat
                          ? null
                          : (v) {
                              if (v == null) return;
                              t.taulers = v;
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
                      decoration: decoCamp('Nombre d\'equips'),
                      initialValue: _numEquips,
                      items: [
                        for (var n = 2; n <= 20; n++)
                          DropdownMenuItem(value: n, child: Text('$n equips')),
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
                  decoration: decoCamp('Rondes previstes'),
                  initialValue: t.rondesPrevistes,
                  items: [
                    for (var n = 1; n <= 12; n++)
                      DropdownMenuItem(value: n, child: Text('$n rondes')),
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
                  'Rondes del Berger: $rondesBerger'
                  '${t.equips.length.isOdd ? ' (amb 1 descans per ronda)' : ''}',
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
