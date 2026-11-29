import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:orto_app/core/agronomy/engines/bed_companion_analyzer.dart';
import 'package:orto_app/data/models/crop.dart';
import 'package:orto_app/data/models/published_crop_association.dart';
import 'package:orto_app/data/repositories/crop_association_repository.dart';
import 'package:orto_app/widgets/companion_analysis_widget.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _first = Crop(id: '11111111-1111-4111-8111-111111111111', name: 'Prima');
const _second = Crop(
  id: '22222222-2222-4222-8222-222222222222',
  name: 'Seconda',
);

class _PublishedRepository extends CropAssociationRepository {
  const _PublishedRepository();

  @override
  Future<List<PublishedCropAssociation>> getPublishedAssociations() async {
    return [
      PublishedCropAssociation(
        cropId: _first.id,
        associatedCropId: _second.id,
        relationship: PublishedAssociationRelationship.neutral,
        rationale: 'Relazione neutra approvata.',
      ),
    ];
  }
}

void main() {
  test('reads the approved outcomes from the published view', () async {
    final client = MockClient((request) async {
      expect(request.url.path, '/rest/v1/crop_associations_read');
      return http.Response(
        jsonEncode([
          {
            'crop_id': _first.id,
            'associated_crop_id': _second.id,
            'relationship': 'neutral',
            'rationale': 'Relazione neutra approvata.',
          },
        ]),
        200,
        headers: {'content-type': 'application/json'},
        request: request,
      );
    });
    final supabase = SupabaseClient(
      'https://orto-smart-test.invalid',
      'chiave-fittizia',
      httpClient: client,
      authOptions: const AuthClientOptions(autoRefreshToken: false),
    );
    addTearDown(supabase.dispose);

    final associations = await CropAssociationRepository(
      supabase: supabase,
    ).getPublishedAssociations();
    expect(associations.single.cropId, _first.id);
    expect(associations.single.associatedCropId, _second.id);
    expect(
      associations.single.relationship,
      PublishedAssociationRelationship.neutral,
    );
  });

  testWidgets('displays the two published directions separately', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PublishedCompanionAnalysisWidget(
            repository: const _PublishedRepository(),
            cropIds: [_first.id, _second.id],
            cropsById: {_first.id: _first, _second.id: _second},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Prima → Seconda'), findsOneWidget);
    expect(find.text('Seconda → Prima'), findsOneWidget);
    expect(find.text('Neutrale'), findsOneWidget);
    expect(find.text('Dati insufficienti'), findsOneWidget);
    expect(find.text('2 direzioni analizzate'), findsOneWidget);
    expect(find.text('1 senza dati'), findsOneWidget);
  });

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
