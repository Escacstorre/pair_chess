enum Sistema { suis, berger }

Sistema sistemaDeJson(dynamic v) =>
    v == 'berger' ? Sistema.berger : Sistema.suis;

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

/// Punts de tablero per al costat local/visitant. Null si no hi ha resultat.
double? puntsresultat(String resultat, {required bool esLocal}) {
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

  factory Equip.buit(String id, int numeroSorteig, int tableros) => Equip(
    id: id,
    numeroSorteig: numeroSorteig,
    jugadors: List.generate(tableros, (_) => Jugador()),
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

/// Foto d'un tablero en el moment de fer l'emparellament.
class ParellTablero {
  ParellTablero({
    required this.tablero,
    this.jugadorLocal = '',
    this.eloLocal,
    this.jugadorVisitant = '',
    this.eloVisitant,
    this.resultat = '',
  });

  final int tablero;
  String jugadorLocal;
  int? eloLocal;
  String jugadorVisitant;
  int? eloVisitant;

  /// '', '1', '½', '0', '+', '-', '0-0'
  String resultat;

  Map<String, dynamic> toJson() => {
    'tablero': tablero,
    'jugadorLocal': jugadorLocal,
    if (eloLocal != null) 'eloLocal': eloLocal,
    'jugadorVisitant': jugadorVisitant,
    if (eloVisitant != null) 'eloVisitant': eloVisitant,
    'resultat': resultat,
  };

  static ParellTablero deJson(dynamic m) {
    final d = _mp(m);
    return ParellTablero(
      tablero: _i(d['tablero']) ?? 1,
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
    required this.mesa,
    required this.equipLocalId,
    required this.equipVisitantId,
    List<ParellTablero>? tableros,
  }) : tableros = tableros ?? [];

  final String id;
  final int mesa;
  String equipLocalId;
  String equipVisitantId;
  List<ParellTablero> tableros;

  bool get complet =>
      tableros.isNotEmpty && tableros.every((t) => t.resultat.isNotEmpty);

  double? get puntsLocal {
    if (!complet) return null;
    var suma = 0.0;
    for (final t in tableros) {
      suma += puntsresultat(t.resultat, esLocal: true) ?? 0;
    }
    return suma;
  }

  double? get puntsVisitant {
    if (!complet) return null;
    var suma = 0.0;
    for (final t in tableros) {
      suma += puntsresultat(t.resultat, esLocal: false) ?? 0;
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
    for (final t in tableros) {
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
    'mesa': mesa,
    'equipLocalId': equipLocalId,
    'equipVisitantId': equipVisitantId,
    'tableros': tableros.map((t) => t.toJson()).toList(),
  };

  static Encontre deJson(dynamic m) {
    final d = _mp(m);
    return Encontre(
      id: _s(d['id']),
      mesa: _i(d['mesa']) ?? 1,
      equipLocalId: _s(d['equipLocalId']),
      equipVisitantId: _s(d['equipVisitantId']),
      tableros: _ll(d['tableros']).map(ParellTablero.deJson).toList(),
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
      encontres.any((e) => e.tableros.any((t) => t.resultat.isNotEmpty));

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
    this.anadaTornada = false,
    this.tableros = 4,
    this.rondesPrevistes = 5,
    List<Equip>? equips,
    List<Ronda>? rondes,
  }) : equips = equips ?? [],
       rondes = rondes ?? [];

  String nom;
  Sistema sistema;
  bool anadaTornada;
  int tableros;
  int rondesPrevistes;
  List<Equip> equips;
  List<Ronda> rondes;

  factory Torneig.nou() => Torneig();

  static const versio = 1;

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
      'anadaTornada': anadaTornada,
      'tablerosPorEncuentro': tableros,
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
      anadaTornada: cfg['anadaTornada'] == true,
      tableros: (_i(cfg['tablerosPorEncuentro']) ?? 4).clamp(1, 16),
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
