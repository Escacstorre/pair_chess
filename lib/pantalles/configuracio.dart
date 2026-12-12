import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
  bool _mostraAjudaMetode = false;
  late int _numEquips;
  late final TextEditingController _cEquips;
  late final TextEditingController _cTaulers;
  late final TextEditingController _cRondes;

  @override
  void initState() {
    super.initState();
    final t = widget.torneig;
    _numEquips = t.equips.isEmpty ? 5 : t.equips.length;
    _cEquips = TextEditingController(text: '$_numEquips');
    _cTaulers = TextEditingController(text: '${t.taulers}');
    _cRondes = TextEditingController(text: '${t.rondesPrevistes}');
  }

  @override
  void dispose() {
    _cEquips.dispose();
    _cTaulers.dispose();
    _cRondes.dispose();
    super.dispose();
  }

  void _canvi() {
    widget.onChanged();
    setState(() {});
  }

  /// Camp numèric amb botons +/-; sense màxim si [maxim] és null
  /// (equips i rondes creixen per fórmula, sense tope).
  Widget _campNumeric({
    required String etiqueta,
    required int valor,
    required int minim,
    int? maxim,
    required TextEditingController controlador,
    required ValueChanged<int> onChanged,
  }) {
    final t = widget.torneig;
    int limita(int n) =>
        maxim == null ? (n < minim ? minim : n) : n.clamp(minim, maxim);
    void aplica(int n) {
      final limitada = limita(n);
      controlador.text = '$limitada';
      onChanged(limitada);
    }

    return TextFormField(
      controller: controlador,
      enabled: !t.bloquejat,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration:
          decoCamp(
            etiqueta,
            ajuda: maxim == null ? 'Sense límit' : 'Màxim: $maxim',
          ).copyWith(
            suffixIcon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline, size: 20),
                  onPressed: t.bloquejat || valor <= minim
                      ? null
                      : () => aplica(valor - 1),
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline, size: 20),
                  onPressed: t.bloquejat || (maxim != null && valor >= maxim)
                      ? null
                      : () => aplica(valor + 1),
                ),
              ],
            ),
          ),
      onChanged: (v) {
        final n = int.tryParse(v);
        if (n == null) return;
        onChanged(limita(n));
      },
    );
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
              const SizedBox(height: 16),
              const Text(
                'Mètode de classificació',
                style: TextStyle(fontWeight: FontWeight.w600, color: titol),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: SegmentedButton<MetodeClassificacio>(
                      segments: const [
                        ButtonSegment(
                          value: MetodeClassificacio.perMatch,
                          icon: Icon(Icons.emoji_events_outlined),
                          label: Text('Per match'),
                        ),
                        ButtonSegment(
                          value: MetodeClassificacio.perTauler,
                          icon: Icon(Icons.table_chart_outlined),
                          label: Text('Per tauler'),
                        ),
                      ],
                      selected: {t.metode},
                      showSelectedIcon: false,
                      onSelectionChanged: bloquejat
                          ? null
                          : (seleccio) {
                              t.metode = seleccio.first;
                              _canvi();
                            },
                      style: const ButtonStyle(
                        padding: WidgetStatePropertyAll(
                          EdgeInsets.symmetric(vertical: 10),
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.help_outline, color: pri, size: 26),
                    tooltip: 'Com es calcula aquest mètode?',
                    onPressed: () => setState(
                      () => _mostraAjudaMetode = !_mostraAjudaMetode,
                    ),
                  ),
                ],
              ),
              if (_mostraAjudaMetode) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: pri.withValues(alpha: .07),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        titolMetode(t.metode),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: pri,
                        ),
                      ),
                      if (_mostraAjudaMetode) ...[
                        const SizedBox(height: 6),
                        for (final linia in ajudaMetode(t.metode, t.taulers))
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(
                              '• $linia',
                              style: const TextStyle(
                                fontSize: 13,
                                color: textCol,
                              ),
                            ),
                          ),
                        const Text(
                          'Tens el detall complet a la secció Ajuda.',
                          style: TextStyle(
                            fontSize: 12,
                            fontStyle: FontStyle.italic,
                            color: textCol,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _campNumeric(
                      controlador: _cTaulers,
                      etiqueta: 'Taulers per encontre',
                      valor: t.taulers,
                      minim: 1,
                      maxim: maxTaulers(t),
                      onChanged: (v) {
                        ajustaTaulers(t, v);
                        _canvi();
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _campNumeric(
                      controlador: _cEquips,
                      etiqueta: 'Nombre d\'equips',
                      valor: _numEquips,
                      minim: 2,
                      onChanged: (v) {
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
                _campNumeric(
                  controlador: _cRondes,
                  etiqueta: 'Rondes previstes',
                  valor: t.rondesPrevistes,
                  minim: 1,
                  onChanged: (v) {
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
