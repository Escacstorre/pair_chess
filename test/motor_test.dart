import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:pair_chess/models.dart';
import 'package:pair_chess/motor.dart';

Torneig torneigAmbEquips(
  int n, {
  Sistema sistema = Sistema.berger,
  int tableros = 2,
  bool anadaTornada = false,
  bool ambElo = true,
}) {
  final t = Torneig(
    nom: 'Prova',
    sistema: sistema,
    anadaTornada: anadaTornada,
    tableros: tableros,
    rondesPrevistes: 5,
  );
  ajustaEquips(t, n);
  for (var i = 0; i < t.equips.length; i++) {
    final e = t.equips[i];
    e.nom = 'Equip ${i + 1}';
    e.numeroSorteig = i + 1;
    for (var b = 0; b < e.jugadors.length; b++) {
      e.jugadors[b].nom = 'Jugador ${i + 1}.${b + 1}';
      e.jugadors[b].elo = ambElo ? 2200 - i * 100 - b * 10 : null;
    }
  }
  return t;
}

Set<String> parellesDe(Ronda r, Torneig t) {
  String num(String id) => '${t.equipPerId(id)!.numeroSorteig}';
  return r.encontres
      .map((e) => [num(e.equipLocalId), num(e.equipVisitantId)]..sort())
      .map((p) => p.join('-'))
      .toSet();
}

void ompleResultats(Torneig t, String resultat) {
  for (final r in t.rondes) {
    for (final e in r.encontres) {
      for (final tab in e.tableros) {
        tab.resultat = resultat;
      }
    }
  }
}

void main() {
  group('Sorteig de números', () {
    test('assigna una permutació única 1..n', () {
      final t = torneigAmbEquips(6);
      final numeros = assignaNumerosSorteig(t.equips, Random(42));
      expect(numeros.toSet(), {1, 2, 3, 4, 5, 6});
      expect(t.equips.map((e) => e.numeroSorteig).toSet(), {1, 2, 3, 4, 5, 6});
    });
  });

  group('Berger amb 5 equips (Memorial2026)', () {
    test('genera 5 rondes, cada equip descansa un cop i ningú repeteix', () {
      final t = torneigAmbEquips(5);
      final rondes = generaBerger(t);
      expect(rondes.length, 5);

      final calendaris = [
        {'2-5', '3-4'},
        {'1-5', '2-3'},
        {'1-4', '3-5'},
        {'1-3', '2-4'},
        {'1-2', '4-5'},
      ];
      final descansos = <int>[];
      final vistos = <String>{};
      for (var i = 0; i < 5; i++) {
        expect(
          parellesDe(rondes[i], t),
          calendaris[i],
          reason: 'Ronda ${i + 1}',
        );
        expect(rondes[i].encontres.length, 2);
        descansos.add(t.equipPerId(rondes[i].equipDescansaId!)!.numeroSorteig);
        vistos.addAll(parellesDe(rondes[i], t));
      }
      expect(descansos.toSet(), {1, 2, 3, 4, 5});
      expect(vistos.length, 10, reason: 'tots els enfrontaments, un sol cop');
    });

    test('amb 4 equips no hi ha descansos', () {
      final t = torneigAmbEquips(4);
      final rondes = generaBerger(t);
      expect(rondes.length, 3);
      expect(rondes.every((r) => r.equipDescansaId == null), isTrue);
    });

    test('l\'anada i tornada inverteix la localia de cada encontre', () {
      final t = torneigAmbEquips(4, anadaTornada: true);
      final rondes = generaBerger(t);
      expect(rondes.length, 6);
      for (var i = 0; i < 3; i++) {
        final ida = rondes[i].encontres;
        final volta = rondes[i + 3].encontres;
        for (var m = 0; m < ida.length; m++) {
          expect(volta[m].equipLocalId, ida[m].equipVisitantId);
          expect(volta[m].equipVisitantId, ida[m].equipLocalId);
        }
      }
    });
  });

  group('Suís per equips', () {
    test('la primera ronda emparella per ordre inicial (1-2, 3-4, 5-6)', () {
      final t = torneigAmbEquips(6, sistema: Sistema.suis, ambElo: true);
      // Elo decreixent amb el número: l'ordre inicial és 1,2,3,4,5,6.
      final ronda = generaRondaSuiza(t);
      expect(ronda.equipDescansaId, isNull);
      expect(parellesDe(ronda, t), {'1-2', '3-4', '5-6'});
    });

    test('amb 5 equips la primera ronda fa descansar l\'últim', () {
      final t = torneigAmbEquips(5, sistema: Sistema.suis);
      final ronda = generaRondaSuiza(t);
      expect(t.equipPerId(ronda.equipDescansaId!)!.numeroSorteig, 5);
      expect(ronda.encontres.length, 2);
    });

    test('la segona ronda no repeteix cap encontre de la primera', () {
      final t = torneigAmbEquips(6, sistema: Sistema.suis);
      final r1 = generaRondaSuiza(t);
      final p1 = parellesDe(r1, t);
      // Els locals guanyen tots els tableros de la ronda 1.
      for (final e in r1.encontres) {
        for (final tab in e.tableros) {
          tab.resultat = '1';
        }
      }
      final r2 = generaRondaSuiza(t);
      expect(parellesDe(r2, t).intersection(p1), isEmpty);
    });

    test('no genera la ronda següent si l\'anterior no està completa', () {
      final t = torneigAmbEquips(4, sistema: Sistema.suis);
      generaRondaSuiza(t);
      expect(() => generaRondaSuiza(t), throwsStateError);
    });
  });

  group('Classificació', () {
    test(
      'victòria 2-0 dona 2 punts d\'equip i 2 de tablero; el descans, 2',
      () {
        final t = torneigAmbEquips(5, sistema: Sistema.berger);
        generaBerger(t);
        ompleResultats(t, '1'); // guanya sempre el local de cada tablero
        final files = calculaClassificacio(t);
        final primer = files.first;
        expect(primer.ptsEquip, greaterThanOrEqualTo(2));
        expect(primer.descansos, 1);
        for (final f in files) {
          expect(
            f.descansos,
            1,
            reason: 'tothom descansa un cop al Berger de 5',
          );
          expect(f.guanyats + f.empatats + f.perduts, 4);
        }
        final totals = files.fold<double>(0, (s, f) => s + f.ptsTablero);
        expect(totals, 20, reason: '2 encontres x 2 tableros x 5 rondes');
      },
    );

    test('un encontre incomplet no compta', () {
      final t = torneigAmbEquips(4, sistema: Sistema.berger);
      generaBerger(t);
      final files = calculaClassificacio(t);
      expect(files.every((f) => f.ptsEquip == 0), isTrue);
    });
  });

  group('JSON del torneig (importar/exportar)', () {
    test('anada i tornada conserva equips, números i resultats', () {
      final t = torneigAmbEquips(5);
      generaBerger(t);
      // Un resultat a la ronda 1, mesa 1, tablero 1.
      t.rondes.first.encontres.first.tableros.first.resultat = '½';

      final text = jsonEncode(t.toJson());
      final restaurat = Torneig.deJson(jsonDecode(text));

      expect(restaurat.nom, t.nom);
      expect(restaurat.sistema, Sistema.berger);
      expect(restaurat.equips.length, 5);
      expect(restaurat.equips.map((e) => e.numeroSorteig).toSet(), {
        1,
        2,
        3,
        4,
        5,
      });
      expect(
        restaurat.equips.first.jugadors.first.nom,
        t.equips.first.jugadors.first.nom,
      );
      expect(restaurat.rondes.length, 5);
      expect(
        restaurat.rondes.first.encontres.first.tableros.first.resultat,
        '½',
      );
    });

    test('rebutja versions desconegudes', () {
      expect(
        () => Torneig.deJson({'versio': 99, 'equips': []}),
        throwsFormatException,
      );
    });
  });

  group('Exportació pair_chess.json', () {
    test('té les claus i capçaleres que llegeix l\'Apps Script', () {
      final t = torneigAmbEquips(5);
      generaBerger(t);
      ompleResultats(t, '1');

      final pub = exportacioPublicacio(t);
      expect(pub['versio'], 1);
      expect(pub['torneig'], 'Prova');

      final equips = pub['equips'] as List;
      expect((equips.first as List).first, 'Nº sorteig');
      expect(
        equips.length,
        1 + 5 * 2,
        reason: 'capçalera + 5 equips x 2 jugadors',
      );

      final rondes = pub['rondes'] as Map;
      expect(rondes.keys, {'1', '2', '3', '4', '5'});
      final r1 = rondes['1'] as List;
      expect((r1.first as List).first, 'Mesa');
      expect((r1[1] as List).last, '2–0');

      final classificacions = pub['classificacions'] as Map;
      expect(classificacions['5'], isNotNull);
      final header = (classificacions['5'] as List).first as List;
      expect(header, contains('Pts equipo'));
    });
  });
}
