import 'package:flutter/material.dart';

import '../estils.dart';
import '../models.dart';
import '../motor.dart';

/// Opcions del desplegable de resultat de cada tauler: (valor intern, text).
const _opcionsResultat = [
  ('', '—'),
  ('1', '1 - 0'),
  ('½', '½ - ½'),
  ('0', '0 - 1'),
  ('+', '+ −'),
  ('-', '− +'),
  ('0-0', '0 - 0'),
];

class RondesPantalla extends StatefulWidget {
  const RondesPantalla({
    super.key,
    required this.torneig,
    required this.onChanged,
  });
  final Torneig torneig;
  final VoidCallback onChanged;

  @override
  State<RondesPantalla> createState() => _RondesPantallaState();
}

class _RondesPantallaState extends State<RondesPantalla> {
  void _refresca() {
    widget.onChanged();
    setState(() {});
  }

  void _error(Object e) {
    final msg = e is StateError ? e.message : '$e';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void _genera() {
    try {
      if (widget.torneig.sistema == Sistema.berger) {
        generaBerger(widget.torneig);
      } else {
        generaRondaSuissa(widget.torneig);
      }
      _refresca();
    } catch (e) {
      _error(e);
    }
  }

  Future<void> _reiniciaBerger() async {
    final t = widget.torneig;
    if (t.rondes.any((r) => r.teResultats)) {
      _error('Ja hi ha resultats: no es pot reiniciar el calendari.');
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Reiniciar el calendari Berger?'),
        content: const Text('Es tornaran a generar totes les rondes.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel·lar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sí, reiniciar'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      generaBerger(t);
      _refresca();
    } catch (e) {
      _error(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.torneig;
    final errors = valida(t);
    final potGenerar = t.sistema == Sistema.berger ? t.rondes.isEmpty : true;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: decoTargeta(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t.sistema == Sistema.berger
                    ? 'Calendari Berger (tots contra tots)'
                    : 'Emparellaments suïssos per equips',
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: titol,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                t.sistema == Sistema.berger
                    ? 'El calendari sencer es genera ara; introdueix els resultats ronda a ronda.'
                    : 'Cada ronda es genera amb la classificació del moment i sense repetir rival.',
                style: const TextStyle(fontSize: 13, color: textCol),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  FilledButton.icon(
                    onPressed: potGenerar ? _genera : null,
                    icon: const Icon(Icons.play_arrow),
                    label: Text(
                      t.sistema == Sistema.berger
                          ? 'Generar calendari'
                          : 'Generar ronda ${t.rondes.length + 1}',
                    ),
                    style: FilledButton.styleFrom(backgroundColor: pri),
                  ),
                  if (t.sistema == Sistema.berger && t.rondes.isNotEmpty)
                    OutlinedButton.icon(
                      onPressed: _reiniciaBerger,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Reiniciar calendari'),
                    ),
                ],
              ),
              if (errors.isNotEmpty && t.rondes.isEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  errors.first,
                  style: const TextStyle(fontSize: 13, color: vermell),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (t.rondes.isEmpty)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: decoTargeta(),
            child: const Text('Encara no s\'ha generat cap ronda.'),
          )
        else
          for (var i = 0; i < t.rondes.length; i++) ...[
            _targetaRonda(
              t,
              t.rondes[i],
              // S'obre per defecte la primera ronda no tancada (en curs);
              // si totes són tancades, l'última.
              (indexPrimeraRondaOberta(t) == -1 && i == t.rondes.length - 1) ||
                  i == indexPrimeraRondaOberta(t),
            ),
            const SizedBox(height: 12),
          ],
      ],
    );
  }

  Widget _targetaRonda(Torneig t, Ronda ronda, bool expandedInicial) {
    final descansa = ronda.equipDescansaId == null
        ? null
        : t.equipPerId(ronda.equipDescansaId!);
    return Container(
      decoration: decoTargeta(),
      child: Material(
        type: MaterialType.transparency,
        child: ExpansionTile(
          // La clau canvia en tancar la ronda perquè s'obri la següent.
          key: ValueKey('ronda-${ronda.numero}-$expandedInicial'),
          initiallyExpanded: expandedInicial,
          title: Text(
            'Ronda ${ronda.numero}'
            '${descansa != null ? ' · descansa ${descansa.nom.isEmpty ? 'Equip ${descansa.numeroSorteig}' : descansa.nom}' : ''}',
            style: const TextStyle(fontWeight: FontWeight.bold, color: titol),
          ),
          subtitle: Text(
            ronda.tancada
                ? 'Tancada'
                : ronda.complet
                ? 'Completa — pendent de tancar'
                : 'En curs',
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Column(
                children: [
                  for (final enc in ronda.encontres) ...[
                    _targetaEncontre(t, ronda, enc),
                    const SizedBox(height: 10),
                  ],
                  Row(
                    children: [
                      if (!ronda.tancada)
                        FilledButton.icon(
                          onPressed: ronda.complet
                              ? () {
                                  ronda.tancada = true;
                                  _refresca();
                                }
                              : null,
                          icon: const Icon(Icons.lock),
                          label: const Text('Tancar ronda'),
                          style: FilledButton.styleFrom(backgroundColor: verd),
                        )
                      else
                        OutlinedButton.icon(
                          onPressed: () {
                            ronda.tancada = false;
                            _refresca();
                          },
                          icon: const Icon(Icons.lock_open),
                          label: const Text('Reobrir ronda'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _targetaEncontre(Torneig t, Ronda ronda, Encontre enc) {
    final local = t.equipPerId(enc.equipLocalId);
    final visitant = t.equipPerId(enc.equipVisitantId);
    String etiqueta(Equip? e) => e == null ? '?' : etiquetaEquip(t, e);
    final bloquejat = ronda.tancada;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: suau,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Taula ${enc.taula}',
            style: const TextStyle(fontSize: 12, color: textCol),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  etiqueta(local),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: titol,
                  ),
                ),
              ),
              const CircleAvatar(
                radius: 15,
                backgroundColor: pri,
                child: Text(
                  'VS',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  etiqueta(visitant),
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: titol,
                  ),
                ),
              ),
            ],
          ),
          if (enc.resultatEquip.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Chip(
                backgroundColor: pri.withValues(alpha: .10),
                side: BorderSide.none,
                label: Text(
                  enc.resultatEquip,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: pri,
                  ),
                ),
              ),
            ),
          const SizedBox(height: 6),
          for (final tab in enc.taulers) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: tab.tauler.isOdd ? Colors.white : titol,
                      border: Border.all(color: textCol.withValues(alpha: .55)),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${tab.tauler}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: tab.tauler.isOdd ? titol : Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    tab.jugadorLocal,
                    style: const TextStyle(fontSize: 13, color: titol),
                  ),
                ),
                Container(
                  width: 108,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: pri.withValues(alpha: .30)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: .04),
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: DropdownButton<String>(
                    value: tab.resultat,
                    isDense: true,
                    isExpanded: true,
                    alignment: Alignment.center,
                    icon: const Icon(
                      Icons.arrow_drop_down,
                      color: pri,
                      size: 20,
                    ),
                    underline: const SizedBox.shrink(),
                    dropdownColor: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    elevation: 6,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: pri,
                    ),
                    items: [
                      for (final (valor, etiqueta) in _opcionsResultat)
                        DropdownMenuItem(
                          value: valor,
                          // Amplada fixa centrada: el DropdownButton centra
                          // l'ítem dins d'aquesta caixa, no dins de la pastilla.
                          child: SizedBox(
                            width: 68,
                            child: Text(
                              etiqueta,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: pri,
                              ),
                            ),
                          ),
                        ),
                    ],
                    onChanged: bloquejat
                        ? null
                        : (v) {
                            tab.resultat = v ?? '';
                            _refresca();
                          },
                  ),
                ),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      // Color del visitant: el contrari del local
                      // (negre al tauler 1, blanc al 2, alternant).
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: tab.tauler.isOdd ? titol : Colors.white,
                          border: Border.all(
                            color: textCol.withValues(alpha: .55),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          tab.jugadorVisitant,
                          textAlign: TextAlign.end,
                          style: const TextStyle(fontSize: 13, color: titol),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
          ],
          Row(
            children: [
              TextButton.icon(
                onPressed: bloquejat
                    ? null
                    : () {
                        enc.intercanviaLocalVisitant();
                        _refresca();
                      },
                icon: const Icon(Icons.swap_horiz, size: 18),
                label: const Text('Intercanvia local/visitant'),
              ),
              TextButton.icon(
                onPressed: bloquejat
                    ? null
                    : () {
                        for (final tab in enc.taulers) {
                          tab.resultat = '';
                        }
                        _refresca();
                      },
                icon: const Icon(Icons.clear, size: 18),
                label: const Text('Neteja resultats'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
