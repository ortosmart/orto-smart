import 'companion_pair_analysis.dart';
import 'companion_rule.dart';

class BedCompanionAnalysis {
  final List<CompanionPairAnalysis> pairs;

  const BedCompanionAnalysis({required this.pairs});

  int get totalPairs => pairs.length;

  int get compatiblePairs => pairs.where((p) => p.result.compatible).length;

  int get incompatiblePairs => pairs
      .where(
        (p) => p.result.compatibility == CompanionCompatibility.incompatible,
      )
      .length;

  int get unknownPairs => pairs
      .where((p) => p.result.compatibility == CompanionCompatibility.unknown)
      .length;

  bool get hasIncompatibilities => incompatiblePairs > 0;
}
