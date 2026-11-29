import '../../../data/models/association_result.dart';
import '../../../data/models/rotation_result.dart';
import '../models/candidate_agronomic_evaluation.dart';
import '../models/planting_recommendation.dart';
import '../scoring/decision_weights.dart';

class DecisionEngine {
  DecisionEngine({this.weights = DecisionWeights.standard}) {
    if (!weights.isValid) {
      throw ArgumentError('La configurazione dei pesi deve essere valida.');
    }
  }

  /// Pesi applicati ai diversi criteri agronomici.
  final DecisionWeights weights;

  /// Valuta candidati già arricchiti con i risultati agronomici.
  ///
  /// Questa è l'API utilizzata dalla RecommendationPipeline.
  List<PlantingRecommendation> evaluateAgronomic({
    required List<CandidateAgronomicEvaluation> evaluations,
  }) {
    final recommendations = evaluations.map((evaluation) {
      final rotationWeight =
          evaluation.rotationResult.rating == RotationRating.unknown
          ? 0.0
          : weights.rotation;
      final associationWeight =
          evaluation.associationResult.rating == AssociationRating.unknown
          ? 0.0
          : weights.association;
      final coverage = weights.space + rotationWeight + associationWeight;
      final weightedScore =
          (evaluation.spaceScore * weights.space) +
          (evaluation.rotationResult.score * rotationWeight) +
          (evaluation.associationResult.score * associationWeight);

      return PlantingRecommendation(
        candidate: evaluation.candidate,
        score: coverage == 0 ? null : weightedScore / coverage,
        coverage: coverage,
        reasons: [
          'La coltura è compatibile con lo spazio disponibile.',
          ...evaluation.rotationResult.reasons,
          ...evaluation.associationResult.reasons,
        ],
      );
    }).toList();

    recommendations.sort((a, b) => (b.score ?? -1).compareTo(a.score ?? -1));

    return recommendations;
  }
}
