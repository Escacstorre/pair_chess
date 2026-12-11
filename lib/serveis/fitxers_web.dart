import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

Future<String?> triaArxiuText() {
  final completer = Completer<String?>();
  var completat = false;
  final inp = web.HTMLInputElement()
    ..type = 'file'
    ..accept = '.json,.txt,application/json,text/plain';
  inp.style.setProperty('display', 'none');
  web.document.body?.append(inp);

  void tanca(String? valor) {
    if (completat) return;
    completat = true;
    inp.remove();
    completer.complete(valor);
  }

  void tancaAmbError(Object error) {
    if (completat) return;
    completat = true;
    inp.remove();
    completer.completeError(error);
  }

  inp.onchange = (web.Event _) {
    try {
      final f = inp.files?.item(0);
      if (f == null) {
        tanca(null);
        return;
      }
      if (f.size > 5 * 1024 * 1024) {
        tancaAmbError('El fitxer supera els 5 MB.');
        return;
      }
      final reader = web.FileReader();
      reader.onloadend = (web.Event _) {
        final resultat = reader.result;
        tanca(resultat == null ? null : (resultat as JSString).toDart);
      }.toJS;
      reader.onerror = (web.Event _) {
        tancaAmbError('No s\'ha pogut llegir el fitxer.');
      }.toJS;
      inp.remove();
      reader.readAsText(f);
    } catch (e) {
      tancaAmbError(e);
    }
  }.toJS;
  inp.oncancel = (web.Event _) {
    tanca(null);
  }.toJS;
  inp.click();
  return completer.future;
}

void descarregaText(String nom, String contingut, String mime) {
  final tipus = mime.contains('charset') ? mime : '$mime;charset=utf-8';
  final blob = web.Blob(
    [contingut.toJS].toJS,
    web.BlobPropertyBag(type: tipus),
  );
  final url = web.URL.createObjectURL(blob);
  final a = web.HTMLAnchorElement()
    ..href = url
    ..download = nom;
  web.document.body?.append(a);
  a.click();
  // No retirar l'enllaç de seguida: alguns navegadors cancel·len la
  // descàrrega si l'element desapareix del DOM just després del clic.
  Future.delayed(const Duration(seconds: 3), () {
    a.remove();
    web.URL.revokeObjectURL(url);
  });
}
