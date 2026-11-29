import 'package:flutter_test/flutter_test.dart';

import 'package:orto_app/data/models/bed_analysis_result.dart';
import 'package:orto_app/data/models/crop.dart';
import 'package:orto_app/data/models/crop_association.dart';
import 'package:orto_app/data/models/planting.dart';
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
      final result = RecommendationPipeline.generate(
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
      );

      final suggestion = result.suggestions.single;
      expect(suggestion.crop.id, candidate.id);
      expect(suggestion.rotationScore, 35);
      expect(suggestion.associationScore, 50);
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
          Crop(
            id: '2',
            name: 'Coltura buona',
            plantSpacingCm: 110,
            botanicalFamilyId: 'family-FamigliaB',

            botanicalFamily: 'FamigliaB',
            rotationSeasons: 3,
          ),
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
        expect(result.suggestions[0].score, 85);

        expect(result.suggestions[1].crop.id, '2');
        expect(result.suggestions[1].score, 77);
      },
    );
  });
}
