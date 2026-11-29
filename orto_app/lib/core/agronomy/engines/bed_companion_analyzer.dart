import '../../../data/models/published_crop_association.dart';
import '../models/bed_companion_analysis.dart';
import '../models/companion_pair_analysis.dart';
import '../models/companion_result.dart';
import '../models/companion_rule.dart';
import 'companion_engine.dart';

class BedCompanionAnalyzer {
  static BedCompanionAnalysis analyzePublished({
    required Iterable<String> cropIds,
    required List<PublishedCropAssociation> associations,
    String? evaluatedCropId,
  }) {
    final ids = cropIds.toSet();
    final byDirection = {
      for (final association in associations)
        (association.cropId, association.associatedCropId): association,
    };
    final pairs = <CompanionPairAnalysis>[];
    for (final cropId in evaluatedCropId == null ? ids : [evaluatedCropId]) {
      for (final associatedCropId in ids) {
        if (cropId == associatedCropId) {
          continue;
        }
        final association = byDirection[(cropId, associatedCropId)];
        pairs.add(
          CompanionPairAnalysis(
            cropAId: cropId,
            cropBId: associatedCropId,
            result: association == null
                ? const CompanionResult.unknown()
                : CompanionResult(
                    compatible:
                        association.relationship !=
                        PublishedAssociationRelationship.incompatible,
                    compatibility: switch (association.relationship) {
                      PublishedAssociationRelationship.beneficial =>
                        CompanionCompatibility.good,
                      PublishedAssociationRelationship.neutral =>
                        CompanionCompatibility.neutral,
                      PublishedAssociationRelationship.incompatible =>
                        CompanionCompatibility.incompatible,
                    },
                    message: association.rationale,
                  ),
          ),
        );
      }
    }
    return BedCompanionAnalysis(pairs: pairs);
  }

  static BedCompanionAnalysis analyze(List<String> cropIds) {
    final pairs = <CompanionPairAnalysis>[];

    for (var i = 0; i < cropIds.length; i++) {
      for (var j = i + 1; j < cropIds.length; j++) {
        final result = CompanionEngine.analyze(cropIds[i], cropIds[j]);

        pairs.add(
          CompanionPairAnalysis(
            cropAId: cropIds[i],
            cropBId: cropIds[j],
            result: result,
          ),
        );
      }
    }

    return BedCompanionAnalysis(pairs: pairs);
  }
}
