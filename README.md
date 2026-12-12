# Pair Chess — Emparellador d'escacs per equips

Eina web (Flutter Web) per organitzar tornejos d'escacs **per equips**: crear els equips i els seus jugadors, emparellar les rondes, introduir els resultats per tauler i publicar els emparellaments, els resultats i la classificació en una pàgina web.

No té inici de sessió ni base de dades. Tota la feina es desa **en memòria durant la sessió**: si tanques o recarregues la pàgina sense haver descarregat el fitxer del torneig, es perd. Està pensada perquè la faci servir l'àrbitre al seu navegador.

## Origen: el Memorial2026

Aquesta eina va néixer per al **Memorial Ferran Bechini Bassons 2026**, un torneig per equips en memòria de Ferran Bechini Bassons (1937–2026), jugador del Club d'Escacs Torredembarra durant les seves dues darreres dècades, amb més de 2000 punts Elo, vocal de la junta del club i jugador en actiu del Campionat de Catalunya per Equips fins a aquesta mateixa temporada.

El Memorial2026 es juga a **tots contra tots (Berger) entre 5 equips**: un sorteig assigna un número de l'1 al 5 a cada equip i els emparellaments es fan per número (l'1 contra el 2, el 2 contra el 5…). Cada equip descansa una ronda i els tres primers classificats reben una torre commemorativa, com la de la foto de Ferran. Es disputa —aquest és el motiu de crear l'eina— el dissabte 12 de desembre de 2026 a les 10:00 al Casal Municipal de Torredembarra (Carrer de la Capella, 6).

L'eina és genèrica: serveix per a aquest memorial i per a qualsevol altre torneig per equips, de qualsevol nombre d'equips i de taulers.

## Què fa

- Configurar un torneig: nom, nombre de rondes, taulers per encontre i equips.
- Registrar equips amb els jugadors **ordenats per tauler** (tauler 1, 2, 3…), amb Elo opcional. Els noms d'equip i de jugador són **opcionals**: sense nom s'usen les etiquetes «Equip \<número\>» i «Jugador \<equip\>.\<tauler\>» (p. ex. `Jugador 3.2`), i el nom del torneig buit es publica com a «Torneig exemple». El torneig nou neix amb el Berger per defecte, amb 5 equips numerats de l'1 al 5, llest per generar sense escriure cap nom.
- **Sorteig de números**: botó per assignar a l'atzar un número únic a cada equip (1..n) o edició manual. El número identifica l'equip en els emparellaments Berger.
- Emparellar rondes en dos sistemes:
  - **Suís per equips**, ronda a ronda segons la classificació.
  - **Tots contra tots (Berger)**, amb el calendari complet generat des de l'inici.
- Introduir resultats per tauler i veure el resultat de l'encontre i la classificació a l'instant.
- Exportar el torneig per continuar-lo un altre dia, i exportar les dades per publicar-les a la web.

## Què no fa

- No desa res a cap servidor: ni comptes, ni núvol, ni base de dades. La còpia vàlida del torneig és el fitxer descarregat.
- No sincronitza diversos àrbitres alhora: cada navegador té la seva pròpia sessió.
- No llegeix dades de cap club ni federació: els jugadors s'escriuen a l'eina.

## Sistemes de joc

### Suís per equips

A cada ronda s'ordenen els equips per classificació (punts d'equip → punts de tauler → desempat → ordre inicial) i s'emparella de dalt a baix **sense repetir rival** en tot el torneig. Si hi ha un nombre senar d'equips, l'últim de la classificació que no hagi tingut descans rep un *bye*. La localia i els colors s'equilibren entre rondes.

### Tots contra tots (Berger)

Tots contra tots un cop (opcionalment d'anada i tornada, invertint la localia a la segona volta). Amb un nombre senar d'equips s'hi afegeix un equip fictici de descans: hi ha una ronda més i cada equip descansa un cop. El calendari segueix la taula Berger clàssica fent servir el **número de sorteig** de cada equip.

Exemple amb 5 equips:

| Ronda | Encontres | Descansa |
|---|---|---|
| 1 | 2–5, 3–4 | 1 |
| 2 | 1–5, 2–3 | 4 |
| 3 | 1–4, 3–5 | 2 |
| 4 | 1–3, 2–4 | 5 |
| 5 | 1–2, 4–5 | 3 |

### Colors i localia

L'equip local juga amb blanques als taulers senars (1, 3, 5…) i amb negres als parells; el visitant, a l'inrevés. Entre rondes, els colors de cada jugador s'alternen: qui juga de blanc al tauler 1 una ronda, juga de negre a la següent (i el tauler 2 sempre al revés del tauler 1). El motor tria la localia buscant aquesta alternança ronda a ronda —al Berger, mirant també la ronda següent— i només la trenca quan el calendari obliga dos equips que venen de ser locals a enfrontar-se entre ells. El nombre d'equips i de rondes no té tope (les rondes del Berger surten per fórmula: n−1 amb n parell, n amb n senar); els taulers per encontre tenen com a màxim tants com equips, neixen amb aquest màxim i només es poden reduir.

## Puntuació i classificació (valors per defecte)

- Resultat per tauler: `1` (guanya el local del tauler), `½`, `0`, `+`/`-` (guanya/perd per incompareixença, compta 1/0), `0-0`.
- Resultat de l'encontre: suma de punts de tauler, p. ex. `2½–1½`.
- El mètode de classificació es tria a la configuració (i queda bloquejat en generar la primera ronda):
  - **Per match (punts d'encontre), per defecte:** victòria **2**, empat **1**, derrota **0** segons qui treu més punts de tauler a l'encontre (amb 4 taulers, guanyar comença a 2½–1½). Ordenació: punts d'equip → punts de tauler totals → Sonneborn-Berger (punts d'equip dels rivals guanyats/empatats) → nombre de victòries → suma d'Elo → número de sorteig.
  - **Per punts totals de tauler:** no hi ha punts d'encontre; mana la suma de punts de tauler de tot el torneig. Ordenació: punts de tauler totals → directe (punts de tauler només contra els equips amb els mateixos totals) → Sonneborn-Berger de tauler → nombre de victòries d'encontre → suma d'Elo → número de sorteig.
- *Bye*/descans: al mètode per match compta com a victòria d'encontre (2 punts d'equip); al de tauler compta com el màxim de taulers (com un 4–0 amb 4 taulers).
- Els fitxers de torneig antics, sense el camp nou del mètode, s'importen com a *per match*.
- La secció **Ajuda** de l'app (i el panell contextual de Configuració) explica com es calcula cada mètode i com es desempata, segons el que tinguis seleccionat.

Només es pot generar la ronda següent quan l'anterior està completa (o es confirma explícitament), i els emparellaments d'una ronda amb resultats ja no es recalculen sense avís.

## Flux d'ús (àrbitre)

1. **Crear el torneig**: nom, sistema (suís o Berger), mètode de classificació (per match o per punts totals de tauler), taulers per encontre i nombre d'equips.
2. **Equips i jugadors**: afegeix cada equip amb els jugadors en ordre de tauler (el primer juga el tauler 1). L'Elo és opcional, però ordena el sorteig inicial del suís.
3. **Sortir els números** (Berger): el botó assigna l'1..n a l'atzar; els pots canviar a mà.
4. **Emparellaments**: al Berger el calendari complet apareix en generar-lo; al suís es genera ronda a ronda. Pots corregir creuaments abans de començar la ronda.
5. **Resultats**: per tauler, amb un desplegable `1 - 0 / ½ - ½ / 0 - 1 / + − / − + / 0 - 0` (les incomparecències, amb el menys tipogràfic en negreta). El resultat de l'encontre es calcula sol.
6. **Publicar**: descarrega `pair_chess.json` i desa'l a la carpeta de Drive (a baix s'explica).
7. **Desar el torneig**: descarrega el JSON intern abans de tancar, per poder-lo importar i continuar un altre dia.

## Els dos fitxers JSON

L'eina treballa amb **dos fitxers diferents**. No els confonguis:

### 1. Fitxer de torneig (`torneig.json`) — per continuar jugant

És l'estat complet i editable de l'organització: configuració, equips amb jugadors i Elo, número de sorteig, sistema, rondes amb els emparellaments i els resultats. Serveix per aturar un dia i continuar-ne un altre.

```json
{
  "versio": 1,
  "torneig": {
    "nom": "Memorial Ferran Bechini Bassons 2026",
    "sistema": "berger",
    "anadaTornada": false,
    "taulersPerEncontre": 4,
    "rondesPrevistes": 5
  },
  "equips": [
    {
      "id": "e1",
      "numeroSorteig": 1,
      "nom": "Nom de l'equip",
      "jugadors": [
        {"nom": "Cognoms, Nom", "elo": 2100}
      ]
    }
  ],
  "rondes": [
    {
      "numero": 1,
      "tancada": true,
      "encontres": [
        {
          "id": "1-1-e1-e2",
          "taula": 1,
          "equipLocalId": "e1",
          "equipVisitantId": "e2",
          "taulers": [
            {"tauler": 1, "jugadorLocal": "Cognoms, Nom", "eloLocal": 2100, "jugadorVisitant": "Cognoms, Nom", "eloVisitant": 1980, "resultat": "1"},
            {"tauler": 2, "jugadorLocal": "Cognoms, Nom", "jugadorVisitant": "Cognoms, Nom", "resultat": "1/2"}
          ]
        }
      ]
    }
  ]
}
```

Per llegir-lo fora de l'app només cal un editor de text (UTF-8) o qualsevol lector JSON: l'estructura és la que veus a dalt; els equips es relacionen entre ells per `id` i els resultats van en l'ordre de taulers 1..n, dins de cada objecte de tauler. Dins de l'app, el botó **Importar torneig** valida la versió i l'estructura abans de carregar res; si el fitxer està corrupte o és d'una altra versió, avisa i no canvia la sessió actual.

### 2. Fitxer de publicació (`pair_chess.json`) — per a la web

És una *foto* llegible per màquina de les taules ja calculades, pensada perquè un script les copiï a un full de càlcul públic. Cada clau és una taula llesta per pintar; la primera fila de cada taula és la capçalera:

```json
{
  "versio": 1,
  "torneig": "Memorial Ferran Bechini Bassons 2026",
  "equips": [
    ["Nº sorteig", "Equip", "Tauler", "Jugador", "Elo"],
    ["1", "Nom de l'equip", "1", "Cognoms, Nom", "2100"]
  ],
  "rondes": {
    "1": [
      ["Taula", "Tauler", "Nº Local", "Equip Local", "Jugador Local", "Elo Local", "Nº Visitant", "Equip Visitant", "Jugador Visitant", "Elo Visitant", "Resultat tauler", "Resultat encontre"],
      ["1", "1", "1", "Equip A", "Cognoms, Nom", "2100", "2", "Equip B", "Cognoms, Nom", "1980", "1", "2½–1½"]
    ]
  },
  "classificacions": {
    "1": [
      ["Pos", "Nº sorteig", "Equip", "Pts equip", "Pts tauler", "G", "E", "P", "Descansos", "Desempat"],
      ["1", "1", "Equip A", "2", "2½", "1", "0", "0", "0", "0"]
    ]
  }
}
```

Claus: `versio` (enter, avui `1`), `torneig` (nom), `equips` (una fila per jugador), `rondes` (objecte ronda → taula d'emparellaments/resultats, una fila per tauler) i `classificacions` (objecte ronda → taula de classificació després d'aquella ronda).

## Com es llegeix el JSON a la web (sense tocar l'eina)

El circuit complet, igual que als altres tornejos del club, és:

```
Flutter ──descàrrega──▶ pair_chess.json ──desat a──▶ carpeta de Google Drive sincronitzada
        ──Apps Script (mode «pair_chess»)──▶ pestanyes Equips / Ronda N / Classificació N d'un Sheet públic
        ──HTML (gviz CSV)──▶ pàgina del torneig a escacstorre.com
```

1. L'àrbitre descarrega `pair_chess.json` des de l'eina i el desa (sobre-escrivint el mateix nom) a la carpeta sincronitzada de Drive del torneig. Com que està enllaçada com a disc a l'ordinador, es puja sola.
2. Un projecte Apps Script vinculat al full públic llegeix el fitxer amb `JSON.parse` (UTF-8), comprova la data de modificació per no reprocessar el mateix, i bolca cada taula a la seva pestanya: `equips` → `Equips`, cada `rondes[N]` → `Ronda N`, cada `classificacions[N]` → `Classificació N`. El script conserva a més el mode clàssic d'importació per TXT d'altres programes (Chess-Results/Swiss), sense modificar-lo: `pair_chess` és una opció més del menú.
3. El fragment HTML de la pàgina del torneig detecta quines pestanyes `Ronda N` existeixen i llegeix les taules del Sheet públic amb `gviz` (CSV), igual que a l'Open i als tornejos senzills del club. L'HTML no necessita saber res del JSON: llegeix les pestanyes ja escrites.

Regles per a qui reutilitzi el format:

- Nom de fitxer fix: `pair_chess.json`; actualitzar = sobre-escriure aquell fitxer.
- Codificació UTF-8, sense BOM. Respectar les claus (`versio`, `torneig`, `equips`, `rondes`, `classificacions`) i que la primera fila de cada taula sigui la capçalera.
- Els noms de jugador/equip poden contenir comes, accents i guions: com que és JSON no hi ha problema de separadors. Evita salts de línia dins dels noms.
- Si algun dia canvia l'esquema, s'incrementarà `versio` i el lector haurà de comprovar-ho abans de processar.

## Desenvolupament

Requisits: Flutter (canal estable o master) amb suport web.

```powershell
flutter pub get
flutter analyze
flutter test
flutter run -d chrome        # desenvolupament
flutter build web --release --base-href /pair_chess/
```

L'app és una sola pàgina web sense dependències de servidor: el `build/web` resultant és el que es publica a GitHub Pages. No hi ha variables d'entorn ni claus: no hi ha cap servidor on connectar.

## Privacitat i limitacions

- Només es publiquen les dades que l'àrbitre escriu: noms d'equip i de jugador i Elo. No es demanen DNI, telèfons ni correus.
- És una eina d'un sol usuari per sessió: si dos àrbitres treballen alhora, cadascú té la seva còpia i guanya la que es descarregui i es publiqui l'última. Descarrega el fitxer de torneig sovint.
- El navegador descarrega a la carpeta habitual (Descàrregues): mou el `pair_chess.json` a la carpeta sincronitzada de Drive perquè es publiqui.
- Els noms buits o els equips incomplets s'avisen, però es permeten tancaments amb incompareixences (`+`/`-`) per no bloquejar una ronda real.

## Llicència i contacte

Eina interna del Club d'Escacs Torredembarra, creada per al Memorial2026 i reutilitzable per qualsevol que organitzi un torneig per equips. Dubtes o millores: a través del club.
