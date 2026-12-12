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

    // L'ajuda comença amagada: només es veu el símbol ?.
    expect(find.textContaining('2 punts d\'equip'), findsNothing);
    await tester.ensureVisible(find.text('Per tauler'));
    await tester.pump();
    await tester.tap(find.byTooltip('Com es calcula aquest mètode?'));
    await tester.pump();
    expect(find.textContaining('2 punts d\'equip'), findsWidgets);

    await tester.tap(find.text('Per tauler'));
    await tester.pump();
    expect(
      find.textContaining('suma de tots els punts de tauler'),
      findsOneWidget,
    );
  });

  testWidgets('Exporta i Ajuda mostren la seva pantalla, no a l\'inrevés', (
    tester,
  ) async {
    await tester.pumpWidget(const PairChessApp());
    await tester.pump();

    await tester.tap(find.text('Ajuda'));
    await tester.pump();
    expect(find.text('Com funciona l\'eina'), findsOneWidget);

    await tester.tap(find.text('Exporta'));
    await tester.pump();
    expect(find.text('Continuar un altre dia'), findsOneWidget);
  });
}
