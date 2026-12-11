import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../estils.dart';
import '../models.dart';
import '../motor.dart';

class EquipsPantalla extends StatefulWidget {
  const EquipsPantalla({
    super.key,
    required this.torneig,
    required this.onChanged,
  });
  final Torneig torneig;
  final VoidCallback onChanged;

  @override
  State<EquipsPantalla> createState() => _EquipsPantallaState();
}

class _EquipsPantallaState extends State<EquipsPantalla> {
  void _refresca() {
    widget.onChanged();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.torneig;
    for (final e in t.equips) {
      ajustaJugadors(e, t.taulers);
    }
    final errors = valida(t);
    final sorteigBloquejat = t.sistema == Sistema.berger && t.rondes.isNotEmpty;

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
                'Equips i jugadors',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: titol,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Jugadors ordenats per tauler (el primer juga el tauler 1). '
                'Hi ha ${t.taulers} taulers per encontre. Els noms són '
                'opcionals: sense nom, cada equip i jugador s\'identifica '
                'pel seu número (p. ex. Jugador 3.2).',
                style: const TextStyle(fontSize: 13, color: textCol),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  FilledButton.icon(
                    onPressed: sorteigBloquejat || t.equips.length < 2
                        ? null
                        : () {
                            assignaNumerosSorteig(t.equips);
                            _refresca();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Números de sorteig assignats.'),
                              ),
                            );
                          },
                    icon: const Icon(Icons.casino),
                    label: const Text('Sortir números'),
                    style: FilledButton.styleFrom(backgroundColor: pri),
                  ),
                  const Text(
                    'El número identifica cada equip (1 contra 2, …) en els emparellaments Berger.',
                    style: TextStyle(fontSize: 13, color: textCol),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (t.equips.isEmpty)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: decoTargeta(),
            child: const Text(
              'Encara no hi ha equips. A Configuració, tria el número d\'equips i es crearan les fitxes buides.',
            ),
          )
        else
          for (var i = 0; i < t.equips.length; i++) ...[
            _targetaEquip(t, t.equips[i], i),
            const SizedBox(height: 12),
          ],
        if (errors.isNotEmpty)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: decoTargeta().copyWith(
              color: vermell.withValues(alpha: .08),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pendent de completar',
                  style: TextStyle(fontWeight: FontWeight.bold, color: vermell),
                ),
                const SizedBox(height: 6),
                for (final e in errors.take(12))
                  Text(
                    '• $e',
                    style: const TextStyle(fontSize: 13, color: textCol),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _targetaEquip(Torneig t, Equip e, int index) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: decoTargeta(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 21,
                backgroundColor: pri,
                child: Text(
                  '${e.numeroSorteig > 0 ? e.numeroSorteig : index + 1}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      etiquetaEquip(t, e),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: titol,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      e.sumaElo > 0
                          ? 'Suma Elo ${e.sumaElo}'
                          : 'Sense noms: mana el número',
                      style: const TextStyle(fontSize: 12, color: textCol),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 150,
                child: DropdownButtonFormField<int>(
                  decoration: decoCamp('Nº sorteig'),
                  initialValue: e.numeroSorteig,
                  items: [
                    const DropdownMenuItem(
                      value: 0,
                      child: Text('Sense número'),
                    ),
                    for (var n = 1; n <= t.equips.length; n++)
                      DropdownMenuItem(value: n, child: Text('Nº $n')),
                  ],
                  onChanged: t.rondes.isNotEmpty
                      ? null
                      : (v) {
                          if (v == null) return;
                          e.numeroSorteig = v;
                          _refresca();
                        },
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextFormField(
            key: ValueKey('equip-${e.id}-nom'),
            initialValue: e.nom,
            decoration: decoCamp('Nom de l\'equip (opcional)'),
            onChanged: (v) {
              e.nom = v;
              widget.onChanged();
            },
          ),
          const SizedBox(height: 12),
          for (var b = 0; b < e.jugadors.length; b++) ...[
            Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: b.isEven ? Colors.white : titol,
                    border: Border.all(color: textCol.withValues(alpha: .55)),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '${b + 1}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: b.isEven ? titol : Colors.white,
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    key: ValueKey('equip-${e.id}-jugador-$b'),
                    initialValue: e.jugadors[b].nom,
                    decoration: decoCamp('Jugador ${b + 1} (opcional)'),
                    onChanged: (v) {
                      e.jugadors[b].nom = v;
                      widget.onChanged();
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    key: ValueKey('equip-${e.id}-elo-$b'),
                    initialValue: e.jugadors[b].elo?.toString() ?? '',
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: decoCamp('Elo'),
                    onChanged: (v) {
                      e.jugadors[b].elo = int.tryParse(v);
                      widget.onChanged();
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}
