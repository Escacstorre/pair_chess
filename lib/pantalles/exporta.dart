import 'dart:convert';

import 'package:flutter/material.dart';

import '../estils.dart';
import '../models.dart';
import '../motor.dart';
import '../serveis/fitxers.dart';

class ExportaPantalla extends StatefulWidget {
  const ExportaPantalla({
    super.key,
    required this.torneig,
    required this.onImporta,
  });
  final Torneig torneig;
  final ValueChanged<Torneig> onImporta;

  @override
  State<ExportaPantalla> createState() => _ExportaPantallaState();
}

class _ExportaPantallaState extends State<ExportaPantalla> {
  static final _json = JsonEncoder.withIndent('  ');

  void _avisa(String missatge) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(missatge)));
  }

  void _desc() {
    try {
      descarregaText(
        'torneig.json',
        _json.convert(widget.torneig.toJson()),
        'application/json',
      );
      _avisa(
        'S\'ha descarregat torneig.json. Guarda\'l per continuar un altre dia.',
      );
    } catch (e) {
      _avisa('No s\'ha pogut descarregar: $e');
    }
  }

  void _descPairChess() {
    if (widget.torneig.rondes.isEmpty) {
      _avisa('Primer genera el calendari a la pantalla Rondes.');
      return;
    }
    try {
      descarregaText(
        'pair_chess.json',
        _json.convert(exportacioPublicacio(widget.torneig)),
        'application/json',
      );
      _avisa(
        'S\'ha descarregat pair_chess.json. Mou-lo a la carpeta de Drive.',
      );
    } catch (e) {
      _avisa('No s\'ha pogut descarregar: $e');
    }
  }

  Future<void> _importa() async {
    String? text;
    try {
      text = await triaArxiuText();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
      return;
    }
    if (text == null || !mounted) return;

    Torneig nou;
    try {
      nou = Torneig.deJson(jsonDecode(text));
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('No s\'ha pogut importar: $e')));
      return;
    }

    if (widget.torneig.equips.isNotEmpty || widget.torneig.rondes.isNotEmpty) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Importar torneig?'),
          content: Text(
            'Se substituirà el torneig actual (${nou.equips.length} equips, ${nou.rondes.length} rondes) pel fitxer triat.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel·lar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Importar'),
            ),
          ],
        ),
      );
      if (ok != true || !mounted) return;
    }
    widget.onImporta(nou);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Torneig importat correctament.')),
    );
  }

  Widget _targeta(
    String titolCarda,
    String cos,
    List<Widget> botons, {
    IconData icona = Icons.info_outline,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: decoTargeta(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 17,
                backgroundColor: pri.withValues(alpha: .12),
                child: Icon(icona, size: 18, color: pri),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  titolCarda,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: titol,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(cos, style: const TextStyle(fontSize: 13, color: textCol)),
          const SizedBox(height: 12),
          Wrap(spacing: 10, runSpacing: 10, children: botons),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.torneig;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _targeta(
          'Continuar un altre dia',
          'Descarrega el fitxer del torneig abans de tancar la pàgina. '
              'Un altre dia, importa\'l aquí i continuaràs exactament on ho vas deixar. '
              'Aquesta eina no desa res sense aquest fitxer.',
          [
            FilledButton.icon(
              onPressed: _desc,
              icon: const Icon(Icons.download),
              label: const Text('Descarregar torneig (JSON)'),
              style: FilledButton.styleFrom(
                backgroundColor: pri,
                minimumSize: const Size(230, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            OutlinedButton.icon(
              onPressed: _importa,
              icon: const Icon(Icons.upload),
              label: const Text('Importar torneig'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _targeta(
          'Publicar a la web',
          'Descarrega pair_chess.json i guarda\'l (sobreescrivint l\'anterior) a la '
              'carpeta de Google Drive sincronitzada del torneig. L\'Apps Script en mode '
              '«pair_chess» copia les taules al full públic i el fragment HTML de la '
              'notícia les mostra automàticament.',
          [
            FilledButton.icon(
              onPressed: _descPairChess,
              icon: const Icon(Icons.public),
              label: const Text('Descarregar pair_chess.json'),
              style: FilledButton.styleFrom(
                backgroundColor: verd,
                minimumSize: const Size(230, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _targeta(
          'Estat actual',
          '${t.equips.length} equips · ${t.rondes.length} rondes generades · '
              '${t.rondes.where((r) => r.complet).length} rondes completes.\n'
              'Sistema: ${t.sistema == Sistema.berger ? 'Tots contra tots (Berger)' : 'Suís per equips'} · '
              'Mètode: ${titolMetode(t.metode)} · '
              '${t.taulers} taulers per encontre.',
          const [],
        ),
      ],
    );
  }
}
