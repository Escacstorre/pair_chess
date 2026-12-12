import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:pair_chess/models.dart';
import 'package:pair_chess/motor.dart';

Torneig torneigAmbEquips(
  int n, {
  Sistema sistema = Sistema.berger,
  int taulers = 2,
  bool anadaTornada = false,
  bool ambElo = true,
}) {
  final t = Torneig(
    nom: 'Prova',
    sistema: sistema,
    anadaTornada: anadaTornada,
    taulers: taulers,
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
      for (final tab in e.taulers) {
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
      final ronda = generaRondaSuissa(t);
      expect(ronda.equipDescansaId, isNull);
      expect(parellesDe(ronda, t), {'1-2', '3-4', '5-6'});
    });

    test('amb 5 equips la primera ronda fa descansar l\'últim', () {
      final t = torneigAmbEquips(5, sistema: Sistema.suis);
      final ronda = generaRondaSuissa(t);
      expect(t.equipPerId(ronda.equipDescansaId!)!.numeroSorteig, 5);
      expect(ronda.encontres.length, 2);
    });

    test('la segona ronda no repeteix cap encontre de la primera', () {
      final t = torneigAmbEquips(6, sistema: Sistema.suis);
      final r1 = generaRondaSuissa(t);
      final p1 = parellesDe(r1, t);
      // Els locals guanyen tots els taulers de la ronda 1.
      for (final e in r1.encontres) {
        for (final tab in e.taulers) {
          tab.resultat = '1';
        }
      }
      final r2 = generaRondaSuissa(t);
      expect(parellesDe(r2, t).intersection(p1), isEmpty);
    });

    test('no genera la ronda següent si l\'anterior no està completa', () {
      final t = torneigAmbEquips(4, sistema: Sistema.suis);
      generaRondaSuissa(t);
      expect(() => generaRondaSuissa(t), throwsStateError);
    });
  });

  group('Classificació', () {
    test('victòria 2-0 dona 2 punts d\'equip i 2 de tauler; el descans, 2', () {
      final t = torneigAmbEquips(5, sistema: Sistema.berger);
      generaBerger(t);
      ompleResultats(t, '1'); // guanya sempre el local de cada tauler
      final files = calculaClassificacio(t);
      final primer = files.first;
      expect(primer.ptsEquip, greaterThanOrEqualTo(2));
      expect(primer.descansos, 1);
      for (final f in files) {
        expect(f.descansos, 1, reason: 'tothom descansa un cop al Berger de 5');
        expect(f.guanyats + f.empatats + f.perduts, 4);
      }
      final totals = files.fold<double>(0, (s, f) => s + f.ptsTauler);
      expect(totals, 20, reason: '2 encontres x 2 taulers x 5 rondes');
    });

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
      // Un resultat a la ronda 1, taula 1, tauler 1.
      t.rondes.first.encontres.first.taulers.first.resultat = '½';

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
        restaurat.rondes.first.encontres.first.taulers.first.resultat,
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
      expect((r1.first as List).first, 'Taula');
      expect((r1[1] as List).last, '2–0');

      final classificacions = pub['classificacions'] as Map;
      expect(classificacions['5'], isNotNull);
      final header = (classificacions['5'] as List).first as List;
      expect(header, contains('Pts equip'));
    });
  });

  group('Opcionals per defecte (mana el número)', () {
    test('torneig nou: Berger, 5 equips amb número i Torneig exemple', () {
      final t = Torneig.nou();
      expect(t.sistema, Sistema.berger);
      expect(t.equips.length, 5);
      expect(t.equips.map((e) => e.numeroSorteig), [1, 2, 3, 4, 5]);
      expect(t.nomVisible, 'Torneig exemple');
    });

    test('sense noms d\'equip ni de jugador el Berger genera igualment', () {
      final t = Torneig.nou();
      final rondes = generaBerger(t);
      expect(rondes.length, 5);
      // La foto dels taulers usa l\'etiqueta Jugador <equip>.<tauler>.
      final primer = rondes.first.encontres.first.taulers.first;
      expect(primer.jugadorLocal, startsWith('Jugador '));
      expect(etiquetaEquip(t, t.equips[2]), 'Equip 3');
      expect(etiquetaJugador(t, t.equips[2], 1), 'Jugador 3.2');

      ompleResultats(t, '1');
      final pub = exportacioPublicacio(t);
      expect(pub['torneig'], 'Torneig exemple');
      final equips = pub['equips'] as List;
      expect((equips[1] as List)[1], 'Equip 1');
      expect((equips[1] as List)[3], 'Jugador 1.1');
    });

    test('els colors del tauler 1 s\'alternen entre rondes (Berger 5)', () {
      final t = Torneig.nou();
      generaBerger(t);
      // Local = blanc al tauler 1 (i negre al 2); visitant, al revés.
      // Cada equip ha d'alternar localia entre rondes jugades tant com
      // el calendari permet: la primera transició ha de ser perfecta.
      final seq = <String, List<bool>>{};
      for (final ronda in t.rondes) {
        for (final e in ronda.encontres) {
          (seq[e.equipLocalId] ??= []).add(true);
          (seq[e.equipVisitantId] ??= []).add(false);
        }
      }
      var repeticions = 0;
      for (final s in seq.values) {
        expect(s.length, 4, reason: 'cada equip juga 4 encontres');
        expect(s[1], isNot(s[0]), reason: 'ronda 1 -> 2: alterna sempre');
        for (var i = 1; i < s.length; i++) {
          if (s[i] == s[i - 1]) repeticions++;
        }
      }
      expect(repeticions, lessThanOrEqualTo(3));
    });

    test('taulers: el màxim són tants com equips, i només es pot baixar', () {
      final t = Torneig.nou(); // 5 equips, neix amb 5 taulers (el màxim)
      expect(t.taulers, maxTaulers(t));
      ajustaTaulers(t, 99);
      expect(t.taulers, 5);
      ajustaTaulers(t, 2);
      expect(t.taulers, 2);
      expect(t.equips.first.jugadors.length, 2);
    });

    test('sense tope: 30 equips Berger = 29 rondes per fórmula', () {
      final t = Torneig(sistema: Sistema.berger, taulers: 1);
      ajustaEquips(t, 30);
      final rondes = generaBerger(t);
      expect(rondes.length, 29); // n-1 amb n parell, sense descansos
      expect(rondes.first.encontres.length, 15);
      expect(rondes.every((r) => r.equipDescansaId == null), isTrue);
    });

    test('la ronda oberta per defecte és la primera no tancada', () {
      final t = Torneig.nou();
      generaBerger(t);
      expect(indexPrimeraRondaOberta(t), 0);
      t.rondes[0].tancada = true;
      expect(indexPrimeraRondaOberta(t), 1);
      t.rondes[1].tancada = true;
      expect(indexPrimeraRondaOberta(t), 2);
      for (final r in t.rondes) {
        r.tancada = true;
      }
      expect(indexPrimeraRondaOberta(t), -1);
    });

    test('amb noms escrits, les etiquetes són els noms', () {
      final t = torneigAmbEquips(3);
      expect(etiquetaEquip(t, t.equips[1]), 'Equip 2');
      expect(etiquetaJugador(t, t.equips[0], 0), 'Jugador 1.1');
    });
  });

  group('Mètodes de classificació', () {
    Torneig escenariDoble() {
      // 5 equips Berger de 4 taulers: l'1 guanya per 2½–1½ a 2, 3 i 4 i
      // perd 0–4 contra el 5; la resta d'encontres, empats 2–2.
      final t = torneigAmbEquips(5, taulers: 4);
      generaBerger(t);
      for (final ronda in t.rondes) {
        for (final enc in ronda.encontres) {
          final nl = t.equipPerId(enc.equipLocalId)!.numeroSorteig;
          final nv = t.equipPerId(enc.equipVisitantId)!.numeroSorteig;
          final parell = [nl, nv]..sort();
          final List<String> res;
          if (parell[0] == 1 && parell[1] == 5) {
            res = nl == 5 ? ['1', '1', '1', '1'] : ['0', '0', '0', '0'];
          } else if (parell.contains(1)) {
            // L'1 guanya 2½–1½: si és visitant, el local només treu 1½.
            res = nl == 1 ? ['1', '1', '½', '0'] : ['1', '½', '0', '0'];
          } else {
            res = ['1', '0', '1', '0'];
          }
          for (var i = 0; i < enc.taulers.length; i++) {
            enc.taulers[i].resultat = res[i];
          }
        }
      }
      return t;
    }

    test('per match mana el guanyador d\'encontres; per tauler, el total', () {
      final t = escenariDoble();
      t.metode = MetodeClassificacio.perMatch;
      final perMatch = calculaClassificacio(t);
      expect(perMatch.first.equip.numeroSorteig, 1);
      expect(
        perMatch.first.ptsEquip,
        8,
      ); // 3 victòries + la victòria del descans

      t.metode = MetodeClassificacio.perTauler;
      final perTauler = calculaClassificacio(t);
      expect(perTauler.first.equip.numeroSorteig, 5);
      expect(perTauler.first.ptsTauler, 14); // 10 de taulers + 4 del descans
      // Empatats a 7½ (1,2,3,4): el directe posa l'1 primer del grup.
      expect(perTauler[1].equip.numeroSorteig, 1);
      expect(perTauler[1].puntsDirecte, 7.5);
    });

    test('al mètode per tauler el descans compta com el màxim de taulers', () {
      final t = Torneig.nou()..metode = MetodeClassificacio.perTauler;
      generaBerger(t);
      for (final tab in t.rondes.first.encontres.first.taulers) {
        tab.resultat = '1';
      }
      final files = calculaClassificacio(t, finsRonda: 1);
      final descansa = files.firstWhere(
        (f) => f.equip.id == t.rondes.first.equipDescansaId,
      );
      expect(descansa.descansos, 1);
      expect(descansa.ptsTauler, t.taulers.toDouble());
    });

    test('JSON: antic sense camp = perMatch; nou conserva perTauler', () {
      final antic = Torneig.deJson({
        'versio': 1,
        'torneig': {'nom': 'Antic'},
        'equips': [
          {'id': 'e1', 'jugadors': []},
          {'id': 'e2', 'jugadors': []},
        ],
        'rondes': [],
      });
      expect(antic.metode, MetodeClassificacio.perMatch);

      final t = Torneig.nou()..metode = MetodeClassificacio.perTauler;
      final restaurat = Torneig.deJson(jsonDecode(jsonEncode(t.toJson())));
      expect(restaurat.metode, MetodeClassificacio.perTauler);
    });

    test('exportació perTauler: capçaleres amb Directe i camp mètode', () {
      final t = escenariDoble()..metode = MetodeClassificacio.perTauler;
      final pub = exportacioPublicacio(t);
      expect(pub['metodeClassificacio'], 'perTauler');
      final header = (pub['classificacions']['5'] as List).first as List;
      expect(header, contains('Pts tauler'));
      expect(header, contains('Directe'));
      expect(header, isNot(contains('Pts equip')));
    });
  });
}
