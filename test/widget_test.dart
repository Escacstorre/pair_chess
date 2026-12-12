import 'package:flutter_test/flutter_test.dart';
import 'package:pair_chess/main.dart';

void main() {
  testWidgets('mostra la pantalla de configuració', (tester) async {
    await tester.pumpWidget(const PairChessApp());
    await tester.pump();

    expect(find.text('Configuració del torneig'), findsOneWidget);
    expect(find.text('Pair Chess'), findsOneWidget);
  });

  testWidgets('l\'ajuda de Configuració canvia amb el mètode triat', (
    tester,
  ) async {
    await tester.pumpWidget(const PairChessApp());
    await tester.pump();

    expect(find.textContaining('2 punts d\'equip'), findsWidgets);
    await tester.ensureVisible(find.text('Per tauler'));
    await tester.pump();
    await tester.tap(find.text('Per tauler'));
    await tester.pump();

    expect(
      find.textContaining('suma de tots els punts de tauler'),
      findsOneWidget,
    );
  });
}
