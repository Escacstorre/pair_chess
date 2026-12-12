enum Sistema { suis, berger }

Sistema sistemaDeJson(dynamic v) =>
    v == 'berger' ? Sistema.berger : Sistema.suis;

/// Com es calcula la classificació:
/// - perMatch: punts d'encontre (2 victòria, 1 empat, 0 derrota).
/// - perTauler: només la suma de punts de tauler de tot el torneig.
enum MetodeClassificacio { perMatch, perTauler }

MetodeClassificacio metodeDeJson(dynamic v) => v == 'perTauler'
    ? MetodeClassificacio.perTauler
    : MetodeClassificacio.perMatch;

String _s(dynamic v) => v == null ? '' : '$v';

int? _i(dynamic v) {
  if (v is num) return v.toInt();
  return int.tryParse(_s(v).trim());
}

List<dynamic> _ll(dynamic v) => v is List ? v : const [];

Map<String, dynamic> _mp(dynamic v) =>
    v is Map ? v.cast<String, dynamic>() : <String, dynamic>{};

/// 2.0 -> "2"; 2.5 -> "2½"; 0.5 -> "½"
String formatPunts(double v) {
  if (v == v.truncateToDouble()) return v.toInt().toString();
  final sencer = v.truncate();
  final frac = v - sencer;
  if ((frac - 0.5).abs() < 0.001) return sencer == 0 ? '½' : '$sencer½';
  final net = v.toString().replaceAll('.', ',');
  return net.endsWith(',0') ? net.substring(0, net.length - 2) : net;
}

/// Punts de tauler per al costat local/visitant. Null si no hi ha resultat.
double? puntsResultat(String resultat, {required bool esLocal}) {
  final r = resultat.trim();
  if (r.isEmpty) return null;
  if (r == '½') return 0.5;
  if (r == '0-0') return 0;
  if (esLocal) {
    if (r == '1' || r == '+') return 1;
    if (r == '0' || r == '-') return 0;
  } else {
    if (r == '1' || r == '+') return 0;
    if (r == '0' || r == '-') return 1;
  }
  return null;
}

class Jugador {
  Jugador({this.nom = '', this.elo});
  String nom;
  int? elo;

  Jugador clona() => Jugador(nom: nom, elo: elo);

  Map<String, dynamic> toJson() => {'nom': nom, if (elo != null) 'elo': elo};

  static Jugador deJson(dynamic m) {
    final d = _mp(m);
    return Jugador(nom: _s(d['nom']), elo: _i(d['elo']));
  }
}

class Equip {
  Equip({
    required this.id,
    this.numeroSorteig = 0,
    this.nom = '',
    List<Jugador>? jugadors,
  }) : jugadors = jugadors ?? [];

  final String id;
  int numeroSorteig;
  String nom;
  List<Jugador> jugadors;

  factory Equip.buit(String id, int numeroSorteig, int taulers) => Equip(
    id: id,
    numeroSorteig: numeroSorteig,
    jugadors: List.generate(taulers, (_) => Jugador()),
  );

  int get sumaElo => jugadors.fold(0, (suma, j) => suma + (j.elo ?? 0));

  Map<String, dynamic> toJson() => {
    'id': id,
    'numeroSorteig': numeroSorteig,
    'nom': nom,
    'jugadors': jugadors.map((j) => j.toJson()).toList(),
  };

  static Equip deJson(dynamic m) {
    final d = _mp(m);
    return Equip(
      id: _s(d['id']),
      numeroSorteig: _i(d['numeroSorteig']) ?? 0,
      nom: _s(d['nom']),
      jugadors: _ll(d['jugadors']).map(Jugador.deJson).toList(),
    );
  }
}

/// Foto d'un tauler en el moment de fer l'emparellament.
class ParellTauler {
  ParellTauler({
    required this.tauler,
    this.jugadorLocal = '',
    this.eloLocal,
    this.jugadorVisitant = '',
    this.eloVisitant,
    this.resultat = '',
  });

  final int tauler;
  String jugadorLocal;
  int? eloLocal;
  String jugadorVisitant;
  int? eloVisitant;

  /// '', '1', '½', '0', '+', '-', '0-0'
  String resultat;

  Map<String, dynamic> toJson() => {
    'tauler': tauler,
    'jugadorLocal': jugadorLocal,
    if (eloLocal != null) 'eloLocal': eloLocal,
    'jugadorVisitant': jugadorVisitant,
    if (eloVisitant != null) 'eloVisitant': eloVisitant,
    'resultat': resultat,
  };

  static ParellTauler deJson(dynamic m) {
    final d = _mp(m);
    return ParellTauler(
      tauler: _i(d['tauler']) ?? 1,
      jugadorLocal: _s(d['jugadorLocal']),
      eloLocal: _i(d['eloLocal']),
      jugadorVisitant: _s(d['jugadorVisitant']),
      eloVisitant: _i(d['eloVisitant']),
      resultat: _s(d['resultat']),
    );
  }
}

class Encontre {
  Encontre({
    required this.id,
    required this.taula,
    required this.equipLocalId,
    required this.equipVisitantId,
    List<ParellTauler>? taulers,
  }) : taulers = taulers ?? [];

  final String id;
  final int taula;
  String equipLocalId;
  String equipVisitantId;
  List<ParellTauler> taulers;

  bool get complet =>
      taulers.isNotEmpty && taulers.every((t) => t.resultat.isNotEmpty);

  double? get puntsLocal {
    if (!complet) return null;
    var suma = 0.0;
    for (final t in taulers) {
      suma += puntsResultat(t.resultat, esLocal: true) ?? 0;
    }
    return suma;
  }

  double? get puntsVisitant {
    if (!complet) return null;
    var suma = 0.0;
    for (final t in taulers) {
      suma += puntsResultat(t.resultat, esLocal: false) ?? 0;
    }
    return suma;
  }

  String get resultatEquip {
    final l = puntsLocal;
    final v = puntsVisitant;
    if (l == null || v == null) return '';
    return '${formatPunts(l)}–${formatPunts(v)}';
  }

  void intercanviaLocalVisitant() {
    final id = equipLocalId;
    equipLocalId = equipVisitantId;
    equipVisitantId = id;
    for (final t in taulers) {
      final nom = t.jugadorLocal;
      final elo = t.eloLocal;
      t.jugadorLocal = t.jugadorVisitant;
      t.eloLocal = t.eloVisitant;
      t.jugadorVisitant = nom;
      t.eloVisitant = elo;
      t.resultat = switch (t.resultat) {
        '1' => '0',
        '0' => '1',
        '+' => '-',
        '-' => '+',
        _ => t.resultat,
      };
    }
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'taula': taula,
    'equipLocalId': equipLocalId,
    'equipVisitantId': equipVisitantId,
    'taulers': taulers.map((t) => t.toJson()).toList(),
  };

  static Encontre deJson(dynamic m) {
    final d = _mp(m);
    return Encontre(
      id: _s(d['id']),
      taula: _i(d['taula']) ?? 1,
      equipLocalId: _s(d['equipLocalId']),
      equipVisitantId: _s(d['equipVisitantId']),
      taulers: _ll(d['taulers']).map(ParellTauler.deJson).toList(),
    );
  }
}

class Ronda {
  Ronda({
    required this.numero,
    List<Encontre>? encontres,
    this.equipDescansaId,
    this.tancada = false,
  }) : encontres = encontres ?? [];

  final int numero;
  List<Encontre> encontres;
  String? equipDescansaId;
  bool tancada;

  bool get complet => encontres.isNotEmpty && encontres.every((e) => e.complet);

  bool get teResultats =>
      encontres.any((e) => e.taulers.any((t) => t.resultat.isNotEmpty));

  Map<String, dynamic> toJson() => {
    'numero': numero,
    'tancada': tancada,
    if (equipDescansaId != null) 'equipDescansaId': equipDescansaId,
    'encontres': encontres.map((e) => e.toJson()).toList(),
  };

  static Ronda deJson(dynamic m) {
    final d = _mp(m);
    return Ronda(
      numero: _i(d['numero']) ?? 1,
      tancada: d['tancada'] == true,
      equipDescansaId: _s(d['equipDescansaId']).isEmpty
          ? null
          : _s(d['equipDescansaId']),
      encontres: _ll(d['encontres']).map(Encontre.deJson).toList(),
    );
  }
}

class Torneig {
  Torneig({
    this.nom = '',
    this.sistema = Sistema.suis,
    this.metode = MetodeClassificacio.perMatch,
    this.anadaTornada = false,
    this.taulers = 4,
    this.rondesPrevistes = 5,
    List<Equip>? equips,
    List<Ronda>? rondes,
  }) : equips = equips ?? [],
       rondes = rondes ?? [];

  String nom;
  Sistema sistema;
  MetodeClassificacio metode;
  bool anadaTornada;
  int taulers;
  int rondesPrevistes;
  List<Equip> equips;
  List<Ronda> rondes;

  /// Torneig per defecte: tots contra tots (Berger), 5 equips amb número
  /// de sorteig 1..5 i tants taulers com equips (el màxim; es pot reduir).
  /// Els noms són buits: són opcionals, mana el número.
  factory Torneig.nou() => Torneig(
    sistema: Sistema.berger,
    taulers: 5,
    equips: [for (var i = 1; i <= 5; i++) Equip.buit('e$i', i, 5)],
  );

  static const versio = 1;

  /// Nom visible: si no s'ha escrit cap nom, el torneig es diu «Torneig exemple».
  String get nomVisible => nom.trim().isEmpty ? 'Torneig exemple' : nom.trim();

  bool get bloquejat => rondes.isNotEmpty;

  Equip? equipPerId(String id) {
    for (final e in equips) {
      if (e.id == id) return e;
    }
    return null;
  }

  String nomEquip(String id) => equipPerId(id)?.nom ?? id;

  Map<String, dynamic> toJson() => {
    'versio': versio,
    'torneig': {
      'nom': nom,
      'sistema': sistema.name,
      'metodeClassificacio': metode.name,
      'anadaTornada': anadaTornada,
      'taulersPerEncontre': taulers,
      'rondesPrevistes': rondesPrevistes,
    },
    'equips': equips.map((e) => e.toJson()).toList(),
    'rondes': rondes.map((r) => r.toJson()).toList(),
  };

  static Torneig deJson(dynamic m) {
    final d = _mp(m);
    if (d.isEmpty) throw const FormatException('Fitxer buit o no vàlid.');
    final v = _i(d['versio']) ?? 0;
    if (v != versio) {
      throw FormatException(
        'Versió de fitxer no reconeguda ($v). Aquesta eina llegeix la versió $versio.',
      );
    }
    final cfg = _mp(d['torneig']);
    final t = Torneig(
      nom: _s(cfg['nom']),
      sistema: sistemaDeJson(cfg['sistema']),
      // Els fitxers antics no tenen aquest camp: per defecte, per match.
      metode: metodeDeJson(cfg['metodeClassificacio']),
      anadaTornada: cfg['anadaTornada'] == true,
      taulers: (_i(cfg['taulersPerEncontre']) ?? 4).clamp(1, 16),
      rondesPrevistes: (_i(cfg['rondesPrevistes']) ?? 5).clamp(1, 50),
      equips: _ll(d['equips']).map(Equip.deJson).toList(),
      rondes: _ll(d['rondes']).map(Ronda.deJson).toList(),
    );
    if (t.equips.isEmpty) {
      throw const FormatException('El fitxer no conté equips.');
    }
    return t;
  }
}
