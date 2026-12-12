import 'dart:math';

import 'models.dart';

// ---------------------------------------------------------------------------
// Ajustos y validació
// ---------------------------------------------------------------------------

String _nouIdEquip(Torneig t) {
  var max = 0;
  for (final e in t.equips) {
    final n = int.tryParse(e.id.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    if (n > max) max = n;
  }
  return 'e${max + 1}';
}

void ajustaJugadors(Equip e, int taulers) {
  while (e.jugadors.length < taulers) {
    e.jugadors.add(Jugador());
  }
  if (e.jugadors.length > taulers) {
    e.jugadors.length = taulers;
  }
}

/// Deixa exactament [numEquips] equips, conservant els existents per ordre.
void ajustaEquips(Torneig t, int numEquips) {
  while (t.equips.length < numEquips) {
    final id = _nouIdEquip(t);
    t.equips.add(Equip.buit(id, t.equips.length + 1, t.taulers));
  }
  if (t.equips.length > numEquips) {
    t.equips.length = numEquips;
  }
  if (t.taulers > maxTaulers(t)) t.taulers = maxTaulers(t);
  for (final e in t.equips) {
    ajustaJugadors(e, t.taulers);
  }
}

/// Nombre màxim de taulers per encontre: tants com equips hi ha.
/// Per defecte el torneig neix amb aquest màxim i només es pot reduir.
int maxTaulers(Torneig t) => t.equips.isEmpty ? 1 : t.equips.length;

/// Fixa els taulers per encontre, sempre entre 1 i [maxTaulers].
void ajustaTaulers(Torneig t, int n) {
  t.taulers = n.clamp(1, maxTaulers(t));
  for (final e in t.equips) {
    ajustaJugadors(e, t.taulers);
  }
}

/// Assigna els números 1..n a l'atzar (sorteig). Retorna els números assignats
/// en l'ordre de la llista d'equips.
List<int> assignaNumerosSorteig(List<Equip> equips, [Random? random]) {
  final rnd = random ?? Random();
  final numeros = List<int>.generate(equips.length, (i) => i + 1)..shuffle(rnd);
  for (var i = 0; i < equips.length; i++) {
    equips[i].numeroSorteig = numeros[i];
  }
  return numeros;
}

/// Etiqueta d'un equip: el nom si n'hi ha, si no «Equip `<número>`»
/// (el número de sorteig, o la posició si no s'ha sorteat).
String etiquetaEquip(Torneig t, Equip e) {
  if (e.nom.trim().isNotEmpty) return e.nom.trim();
  final idx = t.equips.indexOf(e);
  final num = e.numeroSorteig > 0 ? e.numeroSorteig : idx + 1;
  return 'Equip $num';
}

/// Etiqueta d'un jugador: el nom si n'hi ha, si no «Jugador `<equip>.<tauler>`».
String etiquetaJugador(Torneig t, Equip e, int indexTauler) {
  final j = indexTauler < e.jugadors.length ? e.jugadors[indexTauler] : null;
  if (j != null && j.nom.trim().isNotEmpty) return j.nom.trim();
  final idx = t.equips.indexOf(e);
  final numEquip = e.numeroSorteig > 0 ? e.numeroSorteig : idx + 1;
  return 'Jugador $numEquip.${indexTauler + 1}';
}

List<String> valida(Torneig t) {
  final errors = <String>[];
  if (t.equips.length < 2) {
    errors.add('Calen com a mínim 2 equips.');
  }
  // Els noms d'equip i de jugador són opcionals: el número de sorteig
  // i el tauler ja identifiquen cadascú. Només es vigilen els duplicats.
  final noms = <String>{};
  for (final e in t.equips) {
    final nom = e.nom.trim();
    if (nom.isNotEmpty && !noms.add(nom.toLowerCase())) {
      errors.add('Nom d\'equip repetit: $nom.');
    }
  }
  if (t.sistema == Sistema.berger) {
    final numeros = t.equips.map((e) => e.numeroSorteig).toList();
    if (numeros.any((n) => n < 1 || n > t.equips.length) ||
        numeros.toSet().length != numeros.length) {
      errors.add(
        'Al Berger cada equip ha de tenir un número de sorteig únic de l\'1 al ${t.equips.length}.',
      );
    }
  }
  return errors;
}

void _comprova(Torneig t) {
  final errors = valida(t);
  if (errors.isNotEmpty) {
    throw StateError(errors.first);
  }
}

// ---------------------------------------------------------------------------
// Classificació
// ---------------------------------------------------------------------------

class FilaClassificacio {
  FilaClassificacio(this.equip);
  final Equip equip;

  /// Punts d'encontre (2/1/0): criteri principal del mètode perMatch.
  double ptsEquip = 0;

  /// Suma de punts de tauler: criteri principal del mètode perTauler.
  double ptsTauler = 0;
  int guanyats = 0;
  int empatats = 0;
  int perduts = 0;
  int descansos = 0;

  /// Sonneborn-Berger per punts d'equip (mètode perMatch).
  double sonnenborn = 0;

  /// Sonneborn-Berger per punts de tauler (mètode perTauler).
  double sonnenbornTauler = 0;

  /// Punts de tauler només contra els equips empatats a totals (perTauler).
  double puntsDirecte = 0;
}

List<FilaClassificacio> calculaClassificacio(Torneig t, {int? finsRonda}) {
  final files = {for (final e in t.equips) e.id: FilaClassificacio(e)};
  final limit = finsRonda ?? 1 << 30;
  final rondes = t.rondes.where((r) => r.numero <= limit).toList()
    ..sort((a, b) => a.numero.compareTo(b.numero));

  for (final ronda in rondes) {
    final descansa = ronda.equipDescansaId;
    if (descansa != null &&
        files.containsKey(descansa) &&
        (ronda.tancada || ronda.encontres.any((e) => e.complet))) {
      final f = files[descansa]!;
      if (t.metode == MetodeClassificacio.perTauler) {
        // Al mètode per tauler el descans compta com el màxim de taulers
        // (com un 4–0), perquè no penalitzi qui descansa.
        f.ptsTauler += t.taulers;
      } else {
        f.ptsEquip += 2; // el descans compta com a victòria d'encontre
      }
      f.descansos++;
    }
    for (final enc in ronda.encontres) {
      final pl = enc.puntsLocal;
      final pv = enc.puntsVisitant;
      if (pl == null || pv == null) continue;
      final fl = files[enc.equipLocalId];
      final fv = files[enc.equipVisitantId];
      if (fl == null || fv == null) continue;
      fl.ptsTauler += pl;
      fv.ptsTauler += pv;
      if (pl > pv) {
        fl.ptsEquip += 2;
        fl.guanyats++;
        fv.perduts++;
      } else if (pl < pv) {
        fv.ptsEquip += 2;
        fv.guanyats++;
        fl.perduts++;
      } else {
        fl.ptsEquip += 1;
        fv.ptsEquip += 1;
        fl.empatats++;
        fv.empatats++;
      }
    }
  }

  // Sonneborn-Berger per punts d'equip: rivals guanyats + meitat dels empatats.
  for (final ronda in rondes) {
    for (final enc in ronda.encontres) {
      final pl = enc.puntsLocal;
      final pv = enc.puntsVisitant;
      if (pl == null || pv == null) continue;
      final fl = files[enc.equipLocalId];
      final fv = files[enc.equipVisitantId];
      if (fl == null || fv == null) continue;
      if (pl > pv) {
        fl.sonnenborn += fv.ptsEquip;
      } else if (pl < pv) {
        fv.sonnenborn += fl.ptsEquip;
      } else {
        fl.sonnenborn += fv.ptsEquip / 2;
        fv.sonnenborn += fl.ptsEquip / 2;
      }
    }
  }

  // Sonneborn-Berger de tauler: punts de tauler totals dels rivals guanyats
  // + meitat dels empatats (mètode perTauler).
  for (final ronda in rondes) {
    for (final enc in ronda.encontres) {
      final pl = enc.puntsLocal;
      final pv = enc.puntsVisitant;
      if (pl == null || pv == null) continue;
      final fl = files[enc.equipLocalId];
      final fv = files[enc.equipVisitantId];
      if (fl == null || fv == null) continue;
      if (pl > pv) {
        fl.sonnenbornTauler += fv.ptsTauler;
      } else if (pl < pv) {
        fv.sonnenbornTauler += fl.ptsTauler;
      } else {
        fl.sonnenbornTauler += fv.ptsTauler / 2;
        fv.sonnenbornTauler += fl.ptsTauler / 2;
      }
    }
  }

  // Directe (mètode perTauler): per a cada grup d'equips empatats a punts
  // totals de tauler, els punts de tauler aconseguits només contra els
  // altres equips del mateix grup.
  if (t.metode == MetodeClassificacio.perTauler) {
    final grups = <double, List<String>>{};
    for (final f in files.values) {
      (grups[f.ptsTauler] ??= []).add(f.equip.id);
    }
    for (final grup in grups.values) {
      if (grup.length < 2) continue;
      final delGrup = grup.toSet();
      for (final ronda in rondes) {
        for (final enc in ronda.encontres) {
          if (!delGrup.contains(enc.equipLocalId) ||
              !delGrup.contains(enc.equipVisitantId)) {
            continue;
          }
          final pl = enc.puntsLocal;
          final pv = enc.puntsVisitant;
          if (pl == null || pv == null) continue;
          files[enc.equipLocalId]!.puntsDirecte += pl;
          files[enc.equipVisitantId]!.puntsDirecte += pv;
        }
      }
    }
  }

  final llista = files.values.toList();
  llista.sort((a, b) {
    var c = 0;
    if (t.metode == MetodeClassificacio.perTauler) {
      c = b.ptsTauler.compareTo(a.ptsTauler);
      if (c != 0) return c;
      c = b.puntsDirecte.compareTo(a.puntsDirecte);
      if (c != 0) return c;
      c = b.sonnenbornTauler.compareTo(a.sonnenbornTauler);
      if (c != 0) return c;
    } else {
      c = b.ptsEquip.compareTo(a.ptsEquip);
      if (c != 0) return c;
      c = b.ptsTauler.compareTo(a.ptsTauler);
      if (c != 0) return c;
      c = b.sonnenborn.compareTo(a.sonnenborn);
      if (c != 0) return c;
    }
    c = b.guanyats.compareTo(a.guanyats);
    if (c != 0) return c;
    c = b.equip.sumaElo.compareTo(a.equip.sumaElo);
    if (c != 0) return c;
    final na = a.equip.numeroSorteig == 0 ? 9999 : a.equip.numeroSorteig;
    final nb = b.equip.numeroSorteig == 0 ? 9999 : b.equip.numeroSorteig;
    return na.compareTo(nb);
  });
  return llista;
}

/// Índex de la primera ronda no tancada (la que s'ha d'obrir per defecte
/// a la pantalla de rondes), o −1 si totes són tancades.
int indexPrimeraRondaOberta(Torneig t) =>
    t.rondes.indexWhere((r) => !r.tancada);

/// Títol llegible de cada mètode de classificació.
String titolMetode(MetodeClassificacio m) => switch (m) {
  MetodeClassificacio.perMatch => 'Per match (punts d\'encontre)',
  MetodeClassificacio.perTauler => 'Per punts totals de tauler',
};

/// Ajuda del mètode seleccionat: com es calcula i com es desempaten.
/// La fan servir el panell contextual de Configuració, la pantalla
/// Classificació i la secció Ajuda, perquè el text no es contradigui mai.
List<String> ajudaMetode(MetodeClassificacio m, int taulers) {
  final meitat = formatPunts(taulers / 2);
  final minimaGuanyadora = formatPunts(taulers / 2 + 0.5);
  final minimaPerdedora = formatPunts(taulers / 2 - 0.5);
  if (m == MetodeClassificacio.perMatch) {
    return [
      'Es compta per encontre (match): guanyar l\'encontre —treure més punts de tauler que el rival— són 2 punts d\'equip; empatar-ne, 1 per a cada equip.',
      'Amb $taulers taulers: l\'empat és $meitat–$meitat i la victòria més petita és $minimaGuanyadora–$minimaPerdedora.',
      'El descans compta com a victòria d\'encontre: 2 punts d\'equip.',
      'Desempats, en aquest ordre: punts totals de tauler → Sonneborn-Berger (punts d\'equip dels rivals guanyats i la meitat dels empatats) → victòries d\'encontre → suma d\'Elo → número de sorteig.',
    ];
  }
  return [
    'No hi ha punts d\'encontre: la classificació és la suma de tots els punts de tauler guanyats en tot el torneig (1 per tauler guanyat, ½ per taules).',
    'Amb $taulers taulers, guanyar 2½–1½ suma 2½, i un descans compta com el màxim —${formatPunts(taulers.toDouble())}–0— perquè no penalitzi qui descansa.',
    'Desempats, en aquest ordre: directe (punts de tauler aconseguits només contra els equips amb els mateixos punts totals) → Sonneborn-Berger de tauler (punts de tauler totals dels rivals guanyats i la meitat dels empatats) → victòries d\'encontre → suma d\'Elo → número de sorteig.',
    'Exemple: guanyar tres encontres per 2½–1½ i perdre un 0–4 dona 7½ punts de tauler; empatar els quatre a 2–2 dona 8 i guanya en aquest mètode, encara que al mètode per match perdria (4 punts contra 6).',
  ];
}

// ---------------------------------------------------------------------------
// Creació d'encontres
// ---------------------------------------------------------------------------

Encontre _creaEncontre(Torneig t, Equip local, Equip visitant, int taula) {
  Jugador? jugadorDe(Equip e, int i) =>
      i < e.jugadors.length ? e.jugadors[i] : null;
  return Encontre(
    id: '${t.rondes.length + 1}-$taula-${local.id}-${visitant.id}',
    taula: taula,
    equipLocalId: local.id,
    equipVisitantId: visitant.id,
    taulers: List.generate(t.taulers, (i) {
      final jl = jugadorDe(local, i);
      final jv = jugadorDe(visitant, i);
      return ParellTauler(
        tauler: i + 1,
        jugadorLocal: etiquetaJugador(t, local, i),
        eloLocal: jl?.elo,
        jugadorVisitant: etiquetaJugador(t, visitant, i),
        eloVisitant: jv?.elo,
      );
    }),
  );
}

/// Estadístiques de localia història per equilibrar els colors.
class _EquilibriLocalia {
  final locals = <String, int>{};
  final visitants = <String, int>{};

  final ultimaLocalia = <String, bool>{};

  void registra(String local, String visitant) {
    locals[local] = (locals[local] ?? 0) + 1;
    visitants[visitant] = (visitants[visitant] ?? 0) + 1;
    ultimaLocalia[local] = true;
    ultimaLocalia[visitant] = false;
  }

  int _nLocals(String id) => locals[id] ?? 0;
  int _nVisitants(String id) => visitants[id] ?? 0;

  bool? ultimLocalDe(String id) => ultimaLocalia[id];

  /// Cost de fer jugar de local [local] contra [visitant]: desequilibri
  /// casa/fora + penalització per repetir localia respecte a la darrera
  /// ronda jugada (els colors del tauler 1 s'han d'alternar cada ronda:
  /// blanc, negre, blanc…; i el tauler 2 sempre al revés del tauler 1).
  int cost(Equip local, Equip visitant) {
    var c =
        ((_nLocals(local.id) + 1 - _nVisitants(local.id)).abs()) +
        ((_nLocals(visitant.id) - (_nVisitants(visitant.id) + 1)).abs());
    if (ultimaLocalia[local.id] == true) c += 10;
    if (ultimaLocalia[visitant.id] == false) c += 10;
    return c;
  }

  /// Tria qui juga de local minimitzant el cost (alternança primer).
  (Equip, Equip) assigna(Equip a, Equip b) {
    if (cost(a, b) <= cost(b, a)) return (a, b);
    return (b, a);
  }
}

_EquilibriLocalia _equilibriDe(Torneig t) {
  final l = _EquilibriLocalia();
  for (final r in t.rondes) {
    for (final e in r.encontres) {
      l.registra(e.equipLocalId, e.equipVisitantId);
    }
  }
  return l;
}

// ---------------------------------------------------------------------------
// Berger (tots contra tots)
// ---------------------------------------------------------------------------

/// Genera el calendari Berger complet. Amb un nombre senar d'equips s'hi
/// afegeix un equip fictici: a cada ronda descansa un equip.
List<Ronda> generaBerger(Torneig t) {
  _comprova(t);
  final ordenats = [...t.equips]
    ..sort((a, b) => a.numeroSorteig.compareTo(b.numeroSorteig));
  final n = ordenats.length;
  final ambForat = <Equip?>[...ordenats, if (n.isOdd) null];
  final m = ambForat.length;
  final localia = _EquilibriLocalia();
  final idPerNum = {for (final e in ordenats) e.id: e};

  var arr = List<Equip?>.from(ambForat);
  final definicions = <({List<(Equip, Equip)> parelles, Equip? descansa})>[];

  for (var ronda = 0; ronda < m - 1; ronda++) {
    final parelles = <(Equip, Equip)>[];
    Equip? descansa;
    for (var i = 0; i < m ~/ 2; i++) {
      final a = arr[i];
      final b = arr[m - 1 - i];
      if (a == null || b == null) {
        descansa = a ?? b;
        continue;
      }
      parelles.add((a, b));
    }
    definicions.add((parelles: parelles, descansa: descansa));
    // Rotació circular: el primer es queda fix, la resta gira a la dreta.
    final fix = arr[0];
    final cua = arr.sublist(1);
    cua.insert(0, cua.removeLast());
    arr = [fix, ...cua];
  }

  final rondes = <Ronda>[];
  final resoltesAnada = <List<(Equip, Equip)>>[];

  // Mirada a la ronda següent: en triar la localia d'aquesta ronda, penalitza
  // les orientacions que la ronda que ve forçarien a repetir colors (dos
  // equips amb la mateixa localia que s'hi enfronten no poden alternar tots dos).
  (Equip, Equip) assignaAmbMirada(
    int indexRonda,
    Equip a,
    Equip b,
    Map<String, bool> decidides,
  ) {
    String? seguentRivalDe(String id) {
      if (indexRonda + 1 >= definicions.length) return null;
      for (final (x, y) in definicions[indexRonda + 1].parelles) {
        if (x.id == id) return y.id;
        if (y.id == id) return x.id;
      }
      return null;
    }

    bool? estatDespresDeRonda(String id, Equip loc, Equip vis) {
      if (decidides.containsKey(id)) return decidides[id];
      if (id == loc.id) return true;
      if (id == vis.id) return false;
      return localia.ultimLocalDe(id);
    }

    int puntuacio(Equip loc, Equip vis) {
      var p = localia.cost(loc, vis);
      for (final e in [loc, vis]) {
        final rival = seguentRivalDe(e.id);
        if (rival == null) continue;
        final estatRival = estatDespresDeRonda(rival, loc, vis);
        if (estatRival != null && estatRival == (e.id == loc.id)) p += 5;
      }
      return p;
    }

    return puntuacio(a, b) <= puntuacio(b, a) ? (a, b) : (b, a);
  }

  List<(Equip, Equip)> afegeix(
    List<(Equip, Equip)> parelles,
    Equip? descansa,
    bool inverteix, [
    int? indexRonda,
  ]) {
    var taula = 1;
    final encontres = <Encontre>[];
    final resoltes = <(Equip, Equip)>[];
    final decidides = <String, bool>{};
    for (final (a, b) in parelles) {
      Equip local;
      Equip visitant;
      if (inverteix) {
        // La segona volta inverteix la localia de la primera, tal com va
        // quedar resolta a l'anada.
        local = b;
        visitant = a;
      } else if (indexRonda != null) {
        (local, visitant) = assignaAmbMirada(indexRonda, a, b, decidides);
      } else {
        (local, visitant) = localia.assigna(a, b);
      }
      decidides[local.id] = true;
      decidides[visitant.id] = false;
      resoltes.add((local, visitant));
      localia.registra(local.id, visitant.id);
      encontres.add(_creaEncontre(t, local, visitant, taula++));
    }
    rondes.add(
      Ronda(
        numero: rondes.length + 1,
        encontres: encontres,
        equipDescansaId: descansa?.id,
      ),
    );
    return resoltes;
  }

  for (var i = 0; i < definicions.length; i++) {
    resoltesAnada.add(
      afegeix(definicions[i].parelles, definicions[i].descansa, false, i),
    );
  }
  if (t.anadaTornada) {
    // La tornada rep les parelles ja resoltes de l'anada i les inverteix.
    for (var i = 0; i < definicions.length; i++) {
      afegeix(resoltesAnada[i], definicions[i].descansa, true);
    }
  }
  assert(idPerNum.isNotEmpty);
  t.rondes = rondes;
  return rondes;
}

// ---------------------------------------------------------------------------
// Suís per equips
// ---------------------------------------------------------------------------

bool _sHanEnfrontat(Torneig t, String a, String b) {
  for (final r in t.rondes) {
    for (final e in r.encontres) {
      if ((e.equipLocalId == a && e.equipVisitantId == b) ||
          (e.equipLocalId == b && e.equipVisitantId == a)) {
        return true;
      }
    }
  }
  return false;
}

/// Genera i afegeix la ronda suïssa següent. Retorna la ronda creada.
Ronda generaRondaSuissa(Torneig t) {
  _comprova(t);
  if (t.rondes.length >= t.rondesPrevistes) {
    throw StateError(
      'Ja s\'han generat les ${t.rondesPrevistes} rondes previstes.',
    );
  }
  if (t.rondes.isNotEmpty && !t.rondes.last.complet) {
    throw StateError(
      'La ronda ${t.rondes.last.numero} encara no té tots els resultats.',
    );
  }

  final ranking = calculaClassificacio(t).map((f) => f.equip).toList();
  final restants = [...ranking];
  Equip? descansa;
  if (restants.length.isOdd) {
    // El último que no haya descansado nunca.
    for (var i = restants.length - 1; i >= 0; i--) {
      final candidat = restants[i];
      final jaHaDescansat = t.rondes.any(
        (r) => r.equipDescansaId == candidat.id,
      );
      if (!jaHaDescansat) {
        descansa = candidat;
        restants.removeAt(i);
        break;
      }
    }
    descansa ??= restants.removeLast();
  }

  var passos = 0;
  List<(Equip, Equip)>? solucio;

  bool busca(List<Equip> pendents, List<(Equip, Equip)> parelles) {
    if (pendents.isEmpty) {
      solucio = List.of(parelles);
      return true;
    }
    if (++passos > 50000) return false;
    final primer = pendents.first;
    for (var i = 1; i < pendents.length; i++) {
      final candidat = pendents[i];
      if (_sHanEnfrontat(t, primer.id, candidat.id)) continue;
      final nova = [...pendents]
        ..removeAt(i)
        ..removeAt(0);
      parelles.add((primer, candidat));
      if (busca(nova, parelles)) return true;
      parelles.removeLast();
    }
    return false;
  }

  if (!busca(restants, [])) {
    // Sin solución sin repetir (grupo muy cerrado): voraz permitiendo la
    // repetición más antigua posible, que la búsqueda anterior ya evitó
    // hasta donde pudo.
    final pendents = [...restants];
    final parelles = <(Equip, Equip)>[];
    while (pendents.isNotEmpty) {
      final primer = pendents.removeAt(0);
      var triat = pendents.firstWhere(
        (c) => !_sHanEnfrontat(t, primer.id, c.id),
        orElse: () => pendents.first,
      );
      pendents.remove(triat);
      parelles.add((primer, triat));
    }
    solucio = parelles;
  }

  final localia = _equilibriDe(t);
  final encontres = <Encontre>[];
  var taula = 1;
  for (final (a, b) in solucio!) {
    final (local, visitant) = localia.assigna(a, b);
    localia.registra(local.id, visitant.id);
    encontres.add(_creaEncontre(t, local, visitant, taula++));
  }

  final ronda = Ronda(
    numero: t.rondes.length + 1,
    encontres: encontres,
    equipDescansaId: descansa?.id,
  );
  t.rondes.add(ronda);
  return ronda;
}

// ---------------------------------------------------------------------------
// Exportació per a la web (pair_chess.json)
// ---------------------------------------------------------------------------

Map<String, dynamic> exportacioPublicacio(Torneig t) {
  String nomDe(String id) {
    final e = t.equipPerId(id);
    return e == null ? id : etiquetaEquip(t, e);
  }

  String numDe(String id) {
    final e = t.equipPerId(id);
    return (e == null || e.numeroSorteig == 0)
        ? ''
        : e.numeroSorteig.toString();
  }

  final equipsRows = <List<String>>[
    ['Nº sorteig', 'Equip', 'Tauler', 'Jugador', 'Elo'],
  ];
  final equipsOrdenats = [...t.equips]
    ..sort((a, b) {
      final na = a.numeroSorteig == 0 ? 9999 : a.numeroSorteig;
      final nb = b.numeroSorteig == 0 ? 9999 : b.numeroSorteig;
      return na.compareTo(nb);
    });
  for (final e in equipsOrdenats) {
    for (var i = 0; i < e.jugadors.length; i++) {
      final j = e.jugadors[i];
      equipsRows.add([
        numDe(e.id),
        etiquetaEquip(t, e),
        '${i + 1}',
        etiquetaJugador(t, e, i),
        j.elo?.toString() ?? '',
      ]);
    }
  }

  final rondesMap = <String, dynamic>{};
  final classificacionsMap = <String, dynamic>{};
  final rondes = [...t.rondes]..sort((a, b) => a.numero.compareTo(b.numero));
  for (final ronda in rondes) {
    final rows = <List<String>>[
      [
        'Taula',
        'Tauler',
        'Nº Local',
        'Equip Local',
        'Jugador Local',
        'Elo Local',
        'Nº Visitant',
        'Equip Visitant',
        'Jugador Visitant',
        'Elo Visitant',
        'Resultat tauler',
        'Resultat encontre',
      ],
    ];
    for (final enc in ronda.encontres) {
      for (final tab in enc.taulers) {
        rows.add([
          '${enc.taula}',
          '${tab.tauler}',
          numDe(enc.equipLocalId),
          nomDe(enc.equipLocalId),
          tab.jugadorLocal,
          tab.eloLocal?.toString() ?? '',
          numDe(enc.equipVisitantId),
          nomDe(enc.equipVisitantId),
          tab.jugadorVisitant,
          tab.eloVisitant?.toString() ?? '',
          tab.resultat,
          enc.resultatEquip,
        ]);
      }
    }
    rondesMap['${ronda.numero}'] = rows;

    if (rondes.any((r) => r.numero <= ronda.numero && r.complet)) {
      final files = calculaClassificacio(t, finsRonda: ronda.numero);
      final perTauler = t.metode == MetodeClassificacio.perTauler;
      classificacionsMap['${ronda.numero}'] = <List<String>>[
        if (perTauler)
          [
            'Pos',
            'Nº sorteig',
            'Equip',
            'Pts tauler',
            'G',
            'E',
            'P',
            'Descansos',
            'Directe',
            'Desempat',
          ]
        else
          [
            'Pos',
            'Nº sorteig',
            'Equip',
            'Pts equip',
            'Pts tauler',
            'G',
            'E',
            'P',
            'Descansos',
            'Desempat',
          ],
        for (var i = 0; i < files.length; i++)
          if (perTauler)
            [
              '${i + 1}',
              numDe(files[i].equip.id),
              etiquetaEquip(t, files[i].equip),
              formatPunts(files[i].ptsTauler),
              '${files[i].guanyats}',
              '${files[i].empatats}',
              '${files[i].perduts}',
              '${files[i].descansos}',
              formatPunts(files[i].puntsDirecte),
              formatPunts(files[i].sonnenbornTauler),
            ]
          else
            [
              '${i + 1}',
              numDe(files[i].equip.id),
              etiquetaEquip(t, files[i].equip),
              formatPunts(files[i].ptsEquip),
              formatPunts(files[i].ptsTauler),
              '${files[i].guanyats}',
              '${files[i].empatats}',
              '${files[i].perduts}',
              '${files[i].descansos}',
              formatPunts(files[i].sonnenborn),
            ],
      ];
    }
  }

  return {
    'versio': Torneig.versio,
    'torneig': t.nomVisible,
    'metodeClassificacio': t.metode.name,
    'equips': equipsRows,
    'rondes': rondesMap,
    'classificacions': classificacionsMap,
  };
}
