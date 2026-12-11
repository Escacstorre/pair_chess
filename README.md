# pair_chess — Emparellador por equipos

Herramienta web (Flutter Web) para organizar torneos de ajedrez **por equipos**: crear los equipos y sus jugadores, emparejar las rondas, introducir los resultados por tablero y publicar los emparejamientos, los resultados y la clasificación en una página web.

No tiene login ni base de datos. Todo el trabajo se guarda **en memoria durante la sesión**: si cierras o recargas la página sin haber descargado el archivo del torneo, se pierde. Está pensado para que lo use el árbitro en su navegador.

## Origen: el Memorial2026

Esta herramienta nació para el **Memorial Ferran Bechini Bassons 2026**, un torneo por equipos en memoria de Ferran Bechini Bassons (1937–2026), jugador del Club d'Escacs Torredembarra durante sus dos últimas décadas, con más de 2000 puntos Elo, vocal de la junta del club y jugador en activo del Campeonato de Catalunya por Equipos hasta esta misma temporada.

El Memorial2026 se juega a **tots contra tots (Berger) entre 5 equipos**: un sorteo asigna un número del 1 al 5 a cada equipo y los emparejamientos se hacen por número (el 1 contra el 2, el 2 contra el 5…). Cada equipo descansa una ronda y los tres primeros clasificados reciben una torre conmemorativa, como la de la foto de Ferran. Se disputa —ese es el motivo de crear la herramienta— el sábado 12 de diciembre de 2026 a las 10:00 en el Casal Municipal de Torredembarra (Carrer de la Capella, 6).

La herramienta es genérica: sirve para este memorial y para cualquier otro torneo por equipos, de cualquier número de equipos y tableros.

## Qué hace

- Configurar un torneo: nombre, número de rondas, tableros por encuentro y equipos.
- Registrar equipos con sus jugadores **ordenados por tablero** (tablero 1, 2, 3…), con Elo opcional.
- **Sorteo de números**: botón para asignar al azar un número único a cada equipo (1..n) o edición manual. El número identifica al equipo en los emparejamientos Berger.
- Emparejar rondas en dos sistemas:
  - **Suizo por equipos**, ronda a ronda según la clasificación.
  - **Tots contra tots (Berger)**, con el calendario completo generado desde el inicio.
- Introducir resultados por tablero y ver el resultado del encuentro y la clasificación en directo.
- Exportar el torneo para continuarlo otro día, y exportar los datos para publicarlos en la web.

## Qué no hace

- No guarda nada en servidores: ni cuentas, ni nube, ni base de datos. La copia válida del torneo es el archivo descargado.
- No sincroniza a varios árbitros a la vez: cada navegador tiene su propia sesión.
- No lee datos de ningún club ni federación: los jugadores se escriben en la herramienta.

## Modos de juego

### Suizo por equipos

En cada ronda se ordenan los equipos por clasificación (puntos de equipo → puntos de tablero → desempate → orden inicial) y se empareja de arriba abajo **sin repetir rival** en todo el torneo. Si hay un número impar de equipos, el último de la clasificación que no haya tenido descanso recibe un *bye*. La localía y los colores se equilibran entre rondas.

### Tots contra tots (Berger)

Todos contra todos una vez (opcionalmente ida y vuelta, invirtiendo la localía en la segunda vuelta). Con un número impar de equipos se añade un equipo ficticio de descanso: hay una ronda más y cada equipo descansa una vez. El calendario sigue la tabla Berger clásica usando el **número de sorteo** de cada equipo.

Ejemplo con 5 equipos:

| Ronda | Encuentros | Descansa |
|---|---|---|
| 1 | 2–5, 3–4 | 1 |
| 2 | 1–5, 2–3 | 4 |
| 3 | 1–4, 3–5 | 2 |
| 4 | 1–3, 2–4 | 5 |
| 5 | 1–2, 4–5 | 3 |

### Colores y localía

El equipo local juega con blancas en los tableros impares (1, 3, 5…) y con negras en los pares. El motor equilibra para que ningún equipo acumule demasiadas rondas como local.

## Puntuación y clasificación (valores por defecto)

- Resultado por tablero: `1` (gana el local del tablero), `½`, `0`, `+`/`-` (inaugurado/incomparecencia, puntúa 1/0), `0-0`.
- Resultado del encuentro: suma de puntos de tablero, p. ej. `2½–1½`.
- Puntos de equipo: victoria **2**, empate **1**, derrota **0**.
- Clasificación: 1º puntos de equipo · 2º puntos de tablero totales · 3º Sonneborn-Berger (puntos de equipo de rivales ganados/empatados) · 4º número de victorias · 5º suma Elo · 6º número de sorteig/orden inicial.
- *Bye*/descanso: cuenta como victoria de encuentro (2 puntos de equipo) salvo que se configure otra cosa.

Solo se puede generar la siguiente ronda cuando la anterior está completa (o se confirma explícitamente), y los emparejamientos de una ronda con resultados ya no se recalculan sin aviso.

## Flujo de uso (árbitro)

1. **Crear torneo**: nombre, sistema (suizo o Berger), tableros por encuentro y número de rondas.
2. **Equipos y jugadores**: añade cada equipo con sus jugadores en orden de tablero (el primero es el tablero 1). El Elo es opcional pero ordena el sorteo inicial del suizo.
3. **Sortear números** (Berger): el botón asigna el 1..n al azar; puedes cambiarlos a mano.
4. **Emparejamientos**: en Berger el calendario completo aparece al generar; en suizo se genera ronda a ronda. Puedes corregir cruces antes de empezar la ronda.
5. **Resultados**: por tablero, con botones `1 / ½ / 0 / + / - / 0-0`. El resultado del encuentro se calcula solo.
6. **Publicar**: descarga `pair_chess.json` y guárdalo en la carpeta de Drive (abajo se explica).
7. **Guardar torneo**: descarga el JSON interno antes de cerrar, para poder importar y seguir otro día.

## Los dos archivos JSON

La herramienta trabaja con **dos archivos distintos**. No los confundas:

### 1. Archivo de torneo (`torneig.json`) — para continuar jugando

Es el estado completo y editable de la partida de organización: configuración, equipos con jugadores e Elo, número de sorteo, sistema, rondas con sus emparejamientos y resultados. Sirve para parar un día y seguir otro.

```json
{
  "versio": 1,
  "torneig": {
    "nom": "Memorial Ferran Bechini Bassons 2026",
    "sistema": "berger",
    "anadaTornada": false,
    "tablerosPorEncuentro": 4,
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
          "mesa": 1,
          "equipLocalId": "e1",
          "equipVisitantId": "e2",
          "tableros": [
            {"tablero": 1, "jugadorLocal": "Cognoms, Nom", "eloLocal": 2100, "jugadorVisitant": "Cognoms, Nom", "eloVisitant": 1980, "resultat": "1"},
            {"tablero": 2, "jugadorLocal": "Cognoms, Nom", "jugadorVisitant": "Cognoms, Nom", "resultat": "1/2"}
          ]
        }
      ]
    }
  ]
}
```

Para leerlo fuera de la app basta un editor de texto (UTF-8) o cualquier lector JSON: la estructura es la que ves arriba; los equipos se enlazan entre sí por `id` y los resultados van en el orden de tableros 1..n. Dentro de la app, el botón **Importar torneo** valida la versión y la estructura antes de cargar nada; si el archivo está corrupto o es de otra versión, avisa y no cambia la sesión actual.

### 2. Archivo de publicación (`pair_chess.json`) — para la web

Es una *foto* legible por máquina de las tablas ya calculadas, pensada para que un script la copie a una hoja de cálculo pública. Cada clave es una tabla lista para pintar; la primera fila de cada tabla es la cabecera:

```json
{
  "versio": 1,
  "torneig": "Memorial Ferran Bechini Bassons 2026",
  "equips": [
    ["Nº sorteig", "Equip", "Tablero", "Jugador", "Elo"],
    ["1", "Nom de l'equip", "1", "Cognoms, Nom", "2100"]
  ],
  "rondes": {
    "1": [
      ["Mesa", "Tablero", "Nº Local", "Equip Local", "Jugador Local", "Elo Local", "Nº Visitante", "Equip Visitante", "Jugador Visitante", "Elo Visitante", "Resultado tablero", "Resultado encuentro"],
      ["1", "1", "1", "Equip A", "Cognoms, Nom", "2100", "2", "Equip B", "Cognoms, Nom", "1980", "1", "2½–1½"]
    ]
  },
  "classificacions": {
    "1": [
      ["Pos", "Nº sorteig", "Equip", "Pts equipo", "Pts tablero", "G", "E", "P", "Descansos", "Desempate"],
      ["1", "1", "Equip A", "2", "2½", "1", "0", "0", "0", "0"]
    ]
  }
}
```

Claves: `versio` (entero, hoy `1`), `torneig` (nombre), `equips` (una fila por jugador), `rondes` (objeto ronda → tabla de emparejamientos/resultados, una fila por tablero) y `classificacions` (objeto ronda → tabla de clasificación tras esa ronda).

## Cómo se lee el JSON en la web (sin tocar la herramienta)

El circuito completo, igual que en otros torneos del club, es:

```
Flutter ──descarga──▶ pair_chess.json ──guardado en──▶ carpeta de Google Drive sincronizada
        ──Apps Script (modo «pair_chess»)──▶ pestañas Equips / Ronda N / Classificació N de un Sheet público
        ──HTML (gviz CSV)──▶ página del torneo en escacstorre.com
```

1. El árbitro descarga `pair_chess.json` desde la herramienta y lo guarda (sobrescribiendo el mismo nombre) en la carpeta sincronizada de Drive del torneo. Al estar enlazada como disco en el ordenador, se sube sola.
2. Un proyecto Apps Script vinculado a la hoja pública lee el archivo con `JSON.parse` (UTF-8), comprueba su fecha de modificación para no reprocesar lo mismo, y vuelca cada tabla en su pestaña: `equips` → `Equips`, cada `rondes[N]` → `Ronda N`, cada `classificacions[N]` → `Classificació N`. El script conserva además el modo clásico de importación por TXT de otros programas (Chess-Results/Swiss), sin modificarlo: `pair_chess` es una opción más del menú.
3. El fragmento HTML de la página del torneo detecta qué pestañas `Ronda N` existen y lee las tablas del Sheet público con `gviz` (CSV), igual que en el Open y los torneos sencillos del club. El HTML no necesita saber nada del JSON: lee las pestañas ya escritas.

Reglas para quien reutilice el formato:

- Nombre de archivo fijo: `pair_chess.json`; actualizar = sobrescribir ese archivo.
- Codificación UTF-8, sin BOM. Respetar las claves (`versio`, `torneig`, `equips`, `rondes`, `classificacions`) y que la primera fila de cada tabla sea la cabecera.
- Los nombres de jugador/equipo pueden contener comas, acentos y guiones: al ser JSON no hay problema de separadores. Evita saltos de línea dentro de los nombres.
- Si algún día cambia el esquema, se incrementará `versio` y el lector deberá comprobarlo antes de procesar.

## Desarrollo

Requisitos: Flutter (canal estable o master) con soporte web.

```powershell
flutter pub get
flutter analyze
flutter test
flutter run -d chrome        # desarrollo
flutter build web --release --base-href /pair_chess/
```

La app es una sola página web sin dependencias de servidor: el `build/web` resultante es lo que se publica en GitHub Pages. No hay variables de entorno ni claves: no hay backend al que conectar.

## Privacidad y limitaciones

- Solo se publican los datos que el árbitro escribe: nombres de equipo y jugador y Elo. No se piden DNI, teléfonos ni correos.
- Es una herramienta de un solo usuario por sesión: si dos árbitros trabajan a la vez, cada uno tiene su copia y gana la que se descargue y se publique la última. Descarga el archivo de torneo a menudo.
- El navegador descarga a la carpeta habitual (Descargas): mueve el `pair_chess.json` a la carpeta sincronizada de Drive para que se publique.
- Los nombres vacíos o los equipos incompletos se avisan, pero se permiten cierres con incomparecencias (`+`/`-`) para no bloquear una ronda real.

## Licencia y contacto

Herramienta interna del Club d'Escacs Torredembarra, creada para el Memorial2026 y reutilizable por cualquiera que organice un torneo por equipos. Dudas o mejoras: a través del club.
