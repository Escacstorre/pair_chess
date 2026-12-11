import 'package:flutter_test/flutter_test.dart';
import 'package:pair_chess/main.dart';

void main() {
  testWidgets('mostra la pantalla de configuració', (tester) async {
    await tester.pumpWidget(const PairChessApp());
    await tester.pump();

    expect(find.text('Configuració del torneig'), findsOneWidget);
    expect(find.text('pair_chess — emparellador por equipos'), findsOneWidget);
  });
}
