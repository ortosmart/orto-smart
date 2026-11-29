import '../core/agronomy/engines/bed_companion_analyzer.dart';
import '../core/agronomy/models/bed_companion_analysis.dart';
import '../data/models/agronomic_knowledge_result.dart';
import '../data/models/bed_analysis_result.dart';
import '../data/models/crop.dart';
import '../data/models/crop_association.dart';
import '../data/models/planting.dart';
import '../data/models/published_crop_association.dart';
import '../data/models/suggestion_result.dart';
import '../data/repositories/agronomic_knowledge_repository.dart';
import '../data/repositories/agronomic_parameter_repository.dart';
import 'bed_analyzer.dart';
import 'recommendation_pipeline.dart';

/// Coordina le analisi agronomiche relative a un'aiuola.
///
/// Questa classe non contiene logica agronomica propria:
/// delega i calcoli ai motori specializzati.
class BedAnalysisService {
  const BedAnalysisService._();

  static Future<Map<String, AgronomicKnowledgeResult>> loadRotationKnowledge(
    Iterable<Crop> crops, {
    AgronomicParameterRepository? parameterRepository,
    AgronomicKnowledgeRepository? knowledgeRepository,
  }) => _loadKnowledge(
    crops,
    'MIN_ROTATION_SEASONS',
    parameterRepository: parameterRepository,
    knowledgeRepository: knowledgeRepository,
  );

  static Future<Map<String, AgronomicKnowledgeResult>> loadSpacingKnowledge(
    Iterable<Crop> crops,
  ) => _loadKnowledge(crops, 'IN_ROW_PLANT_SPACING');

  static Future<Map<String, AgronomicKnowledgeResult>> _loadKnowledge(
    Iterable<Crop> crops,
    String parameterCode, {
    AgronomicParameterRepository? parameterRepository,
    AgronomicKnowledgeRepository? knowledgeRepository,
  }) async {
    final cropIds = crops.map((crop) => crop.id).toSet().toList();
    if (cropIds.isEmpty) return const {};

    const lookupFailure = AgronomicResolverFailure('lookup_failed', null);
    try {
      final parameter =
          await (parameterRepository ?? AgronomicParameterRepository())
              .getAgronomicParameterByCode(parameterCode);
      if (parameter == null) return const {};
      if (!parameter.isActive) {
        return {for (final id in cropIds) id: lookupFailure};
      }
      final resolver = knowledgeRepository ?? AgronomicKnowledgeRepository();
      final results = <String, AgronomicKnowledgeResult>{};
      const batchSize = 8;
      for (var offset = 0; offset < cropIds.length; offset += batchSize) {
        await Future.wait(
          cropIds.skip(offset).take(batchSize).map((id) async {
            try {
              results[id] = await resolver.resolve(
                AgronomicKnowledgeRequest(
                  parameterId: parameter.id,
                  cropId: id,
                  cultivarId: null,
                  productionContextId: null,
                  protectionContextId: null,
                  trainingContextId: null,
                  harvestPurposeId: null,
                ),
              );
            } on Exception {
              results[id] = lookupFailure;
            }
          }),
        );
      }
      return results;
    } on Exception {
      return {for (final id in cropIds) id: lookupFailure};
    }
  }

  /// Analizza gli spazi occupati e liberi dell'aiuola.
  static BedAnalysisResult analyzeSpace({
    required double bedLengthCm,
    required double requiredLengthCm,
    required List<Planting> plantings,
  }) {
    return BedAnalyzer.analyze(
      bedLengthCm: bedLengthCm,
      requiredLengthCm: requiredLengthCm,
      plantings: plantings,
    );
  }

  /// Analizza tutte le coppie di colture presenti nell'aiuola.
  static BedCompanionAnalysis analyzeCompanions({
    required List<Planting> plantings,
  }) {
    final cropIds = plantings.map((planting) => planting.cropId).toList();

    return BedCompanionAnalyzer.analyze(cropIds);
  }

  /// Genera i suggerimenti delle colture adatte agli spazi disponibili.
  static SuggestionResult generateSuggestions({
    required List<Crop> availableCrops,
    required List<Planting> existingPlantings,
    required Map<String, Crop> cropsById,
    required List<CropAssociation> associations,
    required BedAnalysisResult bedAnalysis,
    Map<String, Crop>? rotationCropsById,
    List<PublishedCropAssociation> publishedAssociations = const [],
    Map<String, AgronomicKnowledgeResult> rotationKnowledge = const {},
    Map<String, AgronomicKnowledgeResult>? spacingKnowledge,
  }) {
    return RecommendationPipeline.generate(
      availableCrops: availableCrops,
      existingPlantings: existingPlantings,
      cropsById: cropsById,
      associations: associations,
      bedAnalysis: bedAnalysis,
      rotationCropsById: rotationCropsById,
      publishedAssociations: publishedAssociations,
      rotationKnowledge: rotationKnowledge,
      spacingKnowledge: spacingKnowledge,
    );
  }
}
