import 'agronomic_knowledge_result.dart';
import 'crop.dart';

enum SuggestionRating { excellent, good, acceptable, notRecommended, unknown }

class CropSuggestion {
  final Crop crop;

  /// Punteggio complessivo da 0 a 100.
  final int? score;
  final double coverage;

  /// Valutazioni parziali usate dal motore.
  final int spaceScore;
  final int? rotationScore;
  final int? associationScore;
  final AgronomicKnowledgeMetadata? rotationProvenance;
  final int? plantSpacingCm;
  final AgronomicKnowledgeMetadata? spacingProvenance;

  /// Posizione suggerita nell’aiuola.
  final int startPositionCm;
  final int lengthCm;

  /// Numero indicativo di piante che possono essere collocate.
  final int plantsCount;
  final int rowsCount;

  /// Motivazioni mostrate all’utente.
  final List<String> reasons;

  const CropSuggestion({
    required this.crop,
    required this.score,
    required this.spaceScore,
    required this.rotationScore,
    required this.associationScore,
    required this.startPositionCm,
    required this.lengthCm,
    required this.plantsCount,
    required this.rowsCount,
    required this.reasons,
    this.coverage = 1,
    this.rotationProvenance,
    this.plantSpacingCm,
    this.spacingProvenance,
  });

  int get endPositionCm => startPositionCm + lengthCm;
  int get coveragePercent => (coverage * 100).round();
  bool get isPartial => score != null && coverage < 1 - 0.000001;
  String get scoreLabel => score == null ? 'Dati insufficienti' : '$score/100';
  String get coverageLabel => isPartial
      ? 'Parziale · Copertura $coveragePercent%'
      : 'Copertura $coveragePercent%';

  SuggestionRating get rating {
    final score = this.score;
    if (score == null) {
      return SuggestionRating.unknown;
    }
    if (score >= 85) {
      return SuggestionRating.excellent;
    }

    if (score >= 70) {
      return SuggestionRating.good;
    }

    if (score >= 50) {
      return SuggestionRating.acceptable;
    }

    return SuggestionRating.notRecommended;
  }

  String get ratingLabel {
    switch (rating) {
      case SuggestionRating.excellent:
        return 'Eccellente';
      case SuggestionRating.good:
        return 'Buona';
      case SuggestionRating.acceptable:
        return 'Accettabile';
      case SuggestionRating.notRecommended:
        return 'Non consigliata';
      case SuggestionRating.unknown:
        return 'Dati insufficienti';
    }
  }
}

class SuggestionResult {
  final List<CropSuggestion> suggestions;
  final int analyzedCropsCount;
  final int spacingUnavailableCount;
  final int insufficientSpaceCount;

  const SuggestionResult({
    required this.suggestions,
    required this.analyzedCropsCount,
    this.spacingUnavailableCount = 0,
    this.insufficientSpaceCount = 0,
  });

  bool get hasSuggestions => suggestions.isNotEmpty;

  CropSuggestion? get bestSuggestion {
    if (suggestions.isEmpty) {
      return null;
    }

    return suggestions.first;
  }
}
