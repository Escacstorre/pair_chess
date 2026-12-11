// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:async';
import 'dart:html' as html;

Future<String?> triaArxiuText() {
  final completer = Completer<String?>();
  final inp = html.InputElement(type: 'file')
    ..accept = '.json,.txt,application/json,text/plain'
    ..style.display = 'none';
  html.document.body?.append(inp);
  late StreamSubscription sub;
  sub = inp.onChange.listen((_) async {
    try {
      final f = inp.files?.first;
      if (f == null) {
        completer.complete(null);
        return;
      }
      if (f.size > 5 * 1024 * 1024) {
        completer.completeError('El fitxer supera els 5 MB.');
        return;
      }
      final reader = html.FileReader();
      reader.onLoadEnd.listen((_) {
        completer.complete(reader.result as String?);
      });
      reader.onError.listen((_) {
        completer.completeError('No s\'ha pogut llegir el fitxer.');
      });
      reader.readAsText(f);
    } catch (e) {
      completer.completeError(e);
    } finally {
      sub.cancel();
      inp.remove();
    }
  });
  inp.click();
  return completer.future;
}

void descarregaText(String nom, String contingut, String mime) {
  final tipus = mime.contains('charset') ? mime : '$mime;charset=utf-8';
  final blob = html.Blob([contingut], tipus);
  final url = html.Url.createObjectUrlFromBlob(blob);
  final a = html.AnchorElement(href: url)..download = nom;
  html.document.body?.append(a);
  a.click();
  // No retirar l'enllaç de seguida: alguns navegadors cancel·len la
  // descàrrega si l'element desapareix del DOM just després del clic.
  Future.delayed(const Duration(seconds: 3), () {
    a.remove();
    html.Url.revokeObjectUrl(url);
  });
}
