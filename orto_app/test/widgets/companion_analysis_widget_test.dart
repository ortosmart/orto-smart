import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orto_app/core/agronomy/engines/bed_companion_analyzer.dart';
import 'package:orto_app/data/models/crop.dart';
import 'package:orto_app/widgets/companion_analysis_widget.dart';

void main() {
  testWidgets('shows a separate count for pairs without a rule', (
    tester,
  ) async {
    const first = Crop(
      id: '11111111-1111-4111-8111-111111111111',
      name: 'Prima coltura',
    );
    const second = Crop(
      id: '22222222-2222-4222-8222-222222222222',
      name: 'Seconda coltura',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CompanionAnalysisWidget(
            analysis: BedCompanionAnalyzer.analyze([first.id, second.id]),
            cropsById: {first.id: first, second.id: second},
          ),
        ),
      ),
    );

    expect(find.text('Prima coltura ↔ Seconda coltura'), findsOneWidget);
    expect(find.text('Dati insufficienti'), findsOneWidget);
    expect(find.text('1 senza dati'), findsOneWidget);
    expect(find.text('0 compatibili'), findsOneWidget);
    expect(find.text('0 da verificare'), findsOneWidget);
    expect(find.text('Non sono state rilevate incompatibilità.'), findsNothing);
  });
}
