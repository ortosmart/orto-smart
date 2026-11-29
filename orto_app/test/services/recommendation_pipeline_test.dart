import 'package:flutter_test/flutter_test.dart';

import 'package:orto_app/data/models/agronomic_knowledge_result.dart';
import 'package:orto_app/data/models/bed_analysis_result.dart';
import 'package:orto_app/data/models/crop.dart';
import 'package:orto_app/data/models/crop_association.dart';
import 'package:orto_app/data/models/planting.dart';
import 'package:orto_app/data/models/published_crop_association.dart';
import 'package:orto_app/data/models/suggestion_result.dart';
import 'package:orto_app/services/free_space.dart';
import 'package:orto_app/services/recommendation_pipeline.dart';
import 'package:orto_app/core/agronomy/models/family_crop_need.dart';

void main() {
  group('RecommendationPipeline', () {
    test('usa le colture disattivate solo per valutare la rotazione', () {
      const candidate = Crop(
        id: 'candidate',
        name: 'Coltura candidata',
        botanicalFamilyId: 'family',
        plantSpacingCm: 40,
      );
      const archived = Crop(
        id: 'archived',
        name: 'Coltura disattivata',
        botanicalFamilyId: 'family',
        isActive: false,
      );
      final date = DateTime(DateTime.now().year - 1, 1, 1);
      CropSuggestion evaluate([
        AgronomicKnowledgeResult? knowledge,
        AgronomicKnowledgeResult? spacing,
      ]) => RecommendationPipeline.generate(
        rotationKnowledge: {if (knowledge != null) candidate.id: knowledge},
        spacingKnowledge: spacing == null ? null : {candidate.id: spacing},
        availableCrops: const [candidate],
        existingPlantings: [
          Planting(
            id: 'historic',
            profileId: 'profile',
            gardenId: 'garden',
            seasonId: 'season',
            bedId: 'bed',
            cropId: archived.id,
            cultivarId: null,
            startMethod: 'direct_rows',
            startDate: date,
            endDate: date,
            startPositionCm: 0,
            lengthCm: 100,
            plantSpacingCm: 40,
            rowSpacingCm: null,
            rowsCount: 1,
            occupiedWidthCm: 40,
            plantsCount: 2,
            seedQuantityG: null,
            status: 'finished',
            notes: null,
            createdAt: date,
            updatedAt: date,
            rowVersion: 1,
          ),
        ],
        cropsById: const {'candidate': candidate},
        rotationCropsById: const {'candidate': candidate, 'archived': archived},
        associations: const [
          CropAssociation(
            id: 'association',
            cropId: 'candidate',
            associatedCropId: 'archived',
            relationship: 'incompatible',
            score: -100,
            notes: null,
          ),
        ],
        bedAnalysis: const BedAnalysisResult(
          freeSpaces: [FreeSpace(startCm: 0, endCm: 200)],
          suggestedSpace: null,
        ),
      ).suggestions.single;

      final suggestion = evaluate();
      expect(suggestion.crop.id, candidate.id);
      expect(suggestion.rotationScore, 35);
      expect(suggestion.associationScore, isNull);
      expect(suggestion.coveragePercent, 70);
      expect(suggestion.isPartial, isTrue);

      AgronomicKnowledgeMetadata metadata(
        String kind, {
        String parameterCode = 'MIN_ROTATION_SEASONS',
      }) => AgronomicKnowledgeMetadata.fromMap({
        'assertion_id': '04900000-0000-4000-8000-000000000001',
        'revision_no': 2,
        'parameter_code': parameterCode,
        'kind': kind,
        'value_schema': 'NUMERIC_SCALAR',
        'parameter_id': '04900000-0000-4000-8000-000000000002',
        'crop_id': '04900000-0000-4000-8000-000000000003',
        'cultivar_id': null,
        'production_context_id': null,
        'protection_context_id': null,
        'training_context_id': null,
        'harvest_purpose_id': null,
      });
      final unit = AgronomicUnit.fromMap({
        'id': '04900000-0000-4000-8000-000000000004',
        'code': 'ANNUAL_SEASON',
        'name': 'Stagione annuale',
        'symbol': 'stag.',
        'quantity_kind': 'ANNUAL_SEASON_COUNT',
      });
      final published = metadata('VALUE');
      final resolved = evaluate(
        AgronomicResolved(published, AgronomicNumericScalar(1, unit)),
      );
      expect(resolved.rotationScore, greaterThan(35));
      expect(resolved.rotationProvenance, same(published));
      expect(resolved.coveragePercent, 70);
      final spacingMetadata = metadata(
        'VALUE',
        parameterCode: 'IN_ROW_PLANT_SPACING',
      );
      final centimetre = AgronomicUnit.fromMap({
        'id': '04900000-0000-4000-8000-000000000005',
        'code': 'CM',
        'name': 'Centimetro',
        'symbol': 'cm',
        'quantity_kind': 'LENGTH',
      });
      final withPublishedSpacing = evaluate(
        AgronomicResolved(published, AgronomicNumericScalar(1, unit)),
        AgronomicResolved(
          spacingMetadata,
          AgronomicNumericScalar(30, centimetre),
        ),
      );
      expect(withPublishedSpacing.plantsCount, 6);
      expect(withPublishedSpacing.lengthCm, 180);
      expect(withPublishedSpacing.plantSpacingCm, 30);
      expect(withPublishedSpacing.spacingProvenance, same(spacingMetadata));
      expect(withPublishedSpacing.rotationScore, resolved.rotationScore);
      expect(withPublishedSpacing.coveragePercent, 70);

      final fallback = evaluate(AgronomicNoApprovedValue(const {}));
      expect(fallback.rotationScore, suggestion.rotationScore);
      expect(fallback.reasons, contains(contains('soglia predefinita di 3')));

      final notApplicable = metadata('NOT_APPLICABLE');
      for (final (knowledge, reason, provenance) in [
        (
          AgronomicNotApplicable(notApplicable),
          'Non applicabile',
          notApplicable,
        ),
        (
          AgronomicResolutionConflict('conflict', published),
          'conflitto',
          published,
        ),
        (const AgronomicResolverFailure('lookup_failed', null), 'errore', null),
        (
          AgronomicResolved(published, AgronomicNumericScalar(2.5, unit)),
          'non valida',
          published,
        ),
      ]) {
        final excluded = evaluate(knowledge);
        expect(excluded.rotationScore, isNull);
        expect(excluded.coveragePercent, 40);
        expect(excluded.reasons, contains(contains(reason)));
        expect(excluded.rotationProvenance, same(provenance));
      }
    });

    test('punteggia gli esiti per direzione e solo con colture presenti', () {
      const first = Crop(
        id: 'a',
        name: 'Coltura A',
        botanicalFamilyId: 'a-family',
        plantSpacingCm: 40,
      );
      const second = Crop(
        id: 'b',
        name: 'Coltura B',
        botanicalFamilyId: 'b-family',
        plantSpacingCm: 40,
      );
      final start = DateTime(DateTime.now().year - 1, 1, 1);

      CropSuggestion evaluate(Crop candidate, Crop present, {DateTime? end}) {
        return RecommendationPipeline.generate(
          availableCrops: [candidate],
          existingPlantings: [
            Planting(
              id: 'planting',
              profileId: 'profile',
              gardenId: 'garden',
              seasonId: 'season',
              bedId: 'bed',
              cropId: present.id,
              cultivarId: null,
              startMethod: 'direct_rows',
              startDate: start,
              endDate: end,
              startPositionCm: 0,
              lengthCm: 100,
              plantSpacingCm: 40,
              rowSpacingCm: null,
              rowsCount: 1,
              occupiedWidthCm: 40,
              plantsCount: 2,
              seedQuantityG: null,
              status: end == null ? 'growing' : 'finished',
              notes: null,
              createdAt: start,
              updatedAt: start,
              rowVersion: 1,
            ),
          ],
          cropsById: const {'a': first, 'b': second},
          associations: const [],
          publishedAssociations: const [
            PublishedCropAssociation(
              cropId: 'a',
              associatedCropId: 'b',
              relationship: PublishedAssociationRelationship.neutral,
              rationale: 'Esito neutro pubblicato.',
            ),
            PublishedCropAssociation(
              cropId: 'b',
              associatedCropId: 'a',
              relationship: PublishedAssociationRelationship.incompatible,
              rationale: 'Esito da evitare pubblicato.',
            ),
          ],
          bedAnalysis: const BedAnalysisResult(
            freeSpaces: [FreeSpace(startCm: 0, endCm: 200)],
            suggestedSpace: null,
          ),
        ).suggestions.single;
      }

      final neutral = evaluate(first, second);
      expect(neutral.associationScore, 50);
      expect(neutral.coveragePercent, 100);
      expect(neutral.isPartial, isFalse);
      final incompatible = evaluate(second, first);
      expect(incompatible.associationScore, 0);
      expect(incompatible.coveragePercent, 100);
      expect(evaluate(first, second, end: start).associationScore, isNull);
    });

    test('analizza i candidati prodotti dalla nuova pipeline', () {
      const bedAnalysis = BedAnalysisResult(
        freeSpaces: [FreeSpace(startCm: 0, endCm: 200)],
        suggestedSpace: null,
      );

      const crops = [
        Crop(
          id: '1',
          name: 'Pomodoro',
          plantSpacingCm: 40,
          botanicalFamilyId: 'family-Solanaceae',

          botanicalFamily: 'Solanaceae',
          rotationSeasons: 3,
        ),
        Crop(
          id: '2',
          name: 'Lattuga',
          plantSpacingCm: 20,
          botanicalFamilyId: 'family-Asteraceae',

          botanicalFamily: 'Asteraceae',
          rotationSeasons: 2,
        ),
      ];

      final result = RecommendationPipeline.generate(
        availableCrops: crops,
        existingPlantings: const [],
        cropsById: {'1': crops[0], '2': crops[1]},
        associations: const [],
        bedAnalysis: bedAnalysis,
      );

      expect(result.suggestions.length, 2);
      expect(result.analyzedCropsCount, 2);

      final suggestionsByCropName = {
        for (final suggestion in result.suggestions)
          suggestion.crop.name: suggestion,
      };

      expect(suggestionsByCropName['Pomodoro']?.plantsCount, 5);
      expect(suggestionsByCropName['Lattuga']?.plantsCount, 10);
    });
    test(
      'usa la priorità familiare per ordinare colture nella stessa fascia',
      () {
        const bedAnalysis = BedAnalysisResult(
          freeSpaces: [FreeSpace(startCm: 0, endCm: 200)],
          suggestedSpace: null,
        );

        const crops = [
          Crop(
            id: '1',
            name: 'Pomodoro',
            plantSpacingCm: 40,
            botanicalFamilyId: 'family-Solanaceae',

            botanicalFamily: 'Solanaceae',
            rotationSeasons: 3,
          ),
          Crop(
            id: '2',
            name: 'Lattuga',
            plantSpacingCm: 20,
            botanicalFamilyId: 'family-Asteraceae',

            botanicalFamily: 'Asteraceae',
            rotationSeasons: 2,
          ),
        ];

        final result = RecommendationPipeline.generate(
          availableCrops: crops,
          existingPlantings: const [],
          cropsById: {'1': crops[0], '2': crops[1]},
          associations: const [],
          bedAnalysis: bedAnalysis,
          familyNeeds: const [
            FamilyCropNeed(cropId: '1', priority: FamilyNeedPriority.medium),
            FamilyCropNeed(cropId: '2', priority: FamilyNeedPriority.high),
          ],
        );

        expect(result.suggestions.length, 2);

        expect(result.suggestions.first.crop.id, '2');
      },
    );
    test(
      'non permette alla priorità familiare di superare una fascia agronomica superiore',
      () {
        const bedAnalysis = BedAnalysisResult(
          freeSpaces: [FreeSpace(startCm: 0, endCm: 200)],
          suggestedSpace: null,
        );

        const crops = [
          Crop(
            id: '1',
            name: 'Coltura eccellente',
            plantSpacingCm: 40,
            botanicalFamilyId: 'family-FamigliaA',

            botanicalFamily: 'FamigliaA',
            rotationSeasons: 3,
          ),
          Crop(id: '2', name: 'Coltura buona', plantSpacingCm: 110),
        ];

        final result = RecommendationPipeline.generate(
          availableCrops: crops,
          existingPlantings: const [],
          cropsById: {'1': crops[0], '2': crops[1]},
          associations: const [],
          bedAnalysis: bedAnalysis,
          familyNeeds: const [
            FamilyCropNeed(cropId: '1', priority: FamilyNeedPriority.none),
            FamilyCropNeed(cropId: '2', priority: FamilyNeedPriority.high),
          ],
        );

        expect(result.suggestions.length, 2);

        expect(result.suggestions[0].crop.id, '1');
        expect(result.suggestions[0].score, 100);

        expect(result.suggestions[1].crop.id, '2');
        expect(result.suggestions[1].score, 80);
      },
    );
  });
}
