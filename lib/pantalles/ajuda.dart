import 'package:flutter/material.dart';

import '../estils.dart';
import '../models.dart';
import '../motor.dart';

/// Secció d'ajuda: com funciona l'eina i, segons el mètode triat,
/// com es calcula la classificació i com es desempata.
class AjudaPantalla extends StatelessWidget {
  const AjudaPantalla({super.key, required this.torneig});
  final Torneig torneig;

  Widget _seccio(
    String titolSeccio,
    IconData icona,
    List<Widget> cos, {
    bool oberta = false,
  }) {
    return Container(
      decoration: decoTargeta(),
      child: Material(
        type: MaterialType.transparency,
        child: ExpansionTile(
          initiallyExpanded: oberta,
          leading: Icon(icona, color: pri),
          title: Text(
            titolSeccio,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: titol,
            ),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: cos,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _paragraf(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(text, style: const TextStyle(fontSize: 13.5, color: textCol)),
  );

  Widget _vinyetes(List<String> linies) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final linia in linies)
        Padding(
          padding: const EdgeInsets.only(bottom: 5),
          child: Text(
            '• $linia',
            style: const TextStyle(fontSize: 13.5, color: textCol),
          ),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final perMatchOberta = torneig.metode == MetodeClassificacio.perMatch;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: gradientPri,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Ajuda',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Com funciona Pair Chess, els dos mètodes de '
                'classificació i com es desempata.',
                style: TextStyle(fontSize: 13, color: Colors.white70),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _seccio('Com funciona l\'eina', Icons.info_outline, [
          _vinyetes(const [
            'No desa res a cap servidor: tot viu a la sessió. Abans de tancar la pàgina, descarrega el fitxer del torneig (secció Exporta) i importa\'l el dia següent per continuar.',
            'Els noms d\'equip i de jugador són opcionals: cada equip s\'identifica pel seu número de sorteig i cada jugador pel tauler (sense nom: «Jugador 3.2»). El nom del torneig buit es publica com a «Torneig exemple».',
            'Quan ja hi ha emparellaments generats, la configuració es bloqueja perquè el calendari no canviï a mig torneig.',
            'El nombre d\'equips i de rondes no té tope: es calculen per fórmula. Els taulers per encontre tenen com a màxim tants com equips, neixen amb aquest màxim i només es poden reduir.',
          ]),
        ], oberta: true),
        const SizedBox(height: 10),
        _seccio('Sistemes de joc: suís i tots contra tots', Icons.groups, [
          _vinyetes(const [
            'Suís per equips: ronda a ronda segons la classificació, emparellant equips propers sense repetir rival. Amb un nombre senar d\'equips, descansa l\'últim que encara no hagi descansat.',
            'Tots contra tots (Berger): calendari complet des de l\'inici, per número de sorteig. Rondes per fórmula: n−1 si n és parell, n si és senar (amb un descans per ronda si és senar). L\'opció d\'anada i tornada inverteix la localia a la segona volta.',
          ]),
        ]),
        const SizedBox(height: 10),
        _seccio('Colors i alternança entre rondes', Icons.contrast, [
          _vinyetes(const [
            'L\'equip local juga de blanc als taulers senars (1, 3, 5…) i de negre als parells; el visitant, a l\'inrevés. Els punts de color de cada fila són aquests colors.',
            'Entre rondes, els colors de cada jugador s\'alternen: tauler 1 blanc → negre → blanc… (i el tauler 2 sempre al revés). El motor ho busca sempre; només repeteix color quan dos equips que venien de ser locals s\'enfronten entre ells.',
          ]),
        ]),
        const SizedBox(height: 10),
        _seccio('Resultats per tauler', Icons.checklist, [
          _vinyetes(const [
            '1 - 0 — guanya el jugador de l\'esquerra (el local del tauler).',
            '½ - ½ — taules.',
            '0 - 1 — perd el jugador de l\'esquerra.',
            '+ − / − + — incompareixença (compta com a victòria 1 - 0 / 0 - 1).',
            '0-0 — cap dels dos juga aquell tauler (0 punts per a tothom).',
            'El resultat de l\'encontre és la suma dels taulers (p. ex. 2½–1½) i només es compta quan tots els taulers tenen resultat.',
          ]),
        ]),
        const SizedBox(height: 10),
        _seccio(
          'Mètode per match (punts d\'encontre)',
          Icons.emoji_events_outlined,
          [
            _vinyetes(
              ajudaMetode(MetodeClassificacio.perMatch, torneig.taulers),
            ),
          ],
          oberta: perMatchOberta,
        ),
        const SizedBox(height: 10),
        _seccio(
          'Mètode per punts totals de tauler',
          Icons.table_chart_outlined,
          [
            _vinyetes(
              ajudaMetode(MetodeClassificacio.perTauler, torneig.taulers),
            ),
          ],
          oberta: !perMatchOberta,
        ),
        const SizedBox(height: 10),
        _seccio('Quin mètode triar?', Icons.balance, [
          _paragraf(
            'Per match premia guanyar encontres, encara que sigui per la mínima: '
            'un equip que guanya tres cops per 2½–1½ i en perd un 0–4 suma 6 punts '
            'd\'equip i queda per davant d\'un que empata tot (4 punts), tot i tenir '
            'menys punts totals de tauler (7½ contra 8).',
          ),
          _paragraf(
            'Per tauler premia la quantitat de joc guanyada en total: en l\'exemple '
            'anterior guanyaria el segon equip (8 punts de tauler). És el mètode que '
            'fan servir, per exemple, les copes suïsses on cada tauler compta igual.',
          ),
          _paragraf(
            'El del Memorial2026 és per match. El mètode es tria a Configuració '
            'abans de generar la primera ronda i no es pot canviar amb el torneig '
            'començat.',
          ),
        ]),
        const SizedBox(height: 10),
        _seccio('Desar, importar i publicar', Icons.ios_share, [
          _vinyetes(const [
            'torneig.json: còpia completa del torneig (equips, jugadors, emparellaments i resultats) per continuar un altre dia amb «Importar torneig».',
            'pair_chess.json: fotografia pública amb les taules ja calculades (equips, rondes i classificacions). Guarda\'l a la carpeta de Google Drive del torneig i els scripts de la carpeta Sheets/ el copiaran als fulls públics.',
            'Cada usuari té la seva pròpia sessió: si dos àrbitres treballen alhora, guanya la còpia que es descarregui i es publiqui l\'última. Descarrega sovint.',
          ]),
        ]),
        const SizedBox(height: 10),
      ],
    );
  }
}
