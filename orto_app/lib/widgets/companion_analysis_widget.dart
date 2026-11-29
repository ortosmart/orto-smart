import 'package:flutter/material.dart';

import '../core/agronomy/engines/bed_companion_analyzer.dart';
import '../core/agronomy/models/bed_companion_analysis.dart';
import '../core/agronomy/models/companion_rule.dart';
import '../data/models/crop.dart';
import '../data/models/published_crop_association.dart';
import '../data/repositories/crop_association_repository.dart';

class PublishedCompanionAnalysisWidget extends StatefulWidget {
  final CropAssociationRepository repository;
  final Iterable<String> cropIds;
  final Map<String, Crop> cropsById;
  final String? evaluatedCropId;

  const PublishedCompanionAnalysisWidget({
    super.key,
    required this.repository,
    required this.cropIds,
    required this.cropsById,
    this.evaluatedCropId,
  });

  @override
  State<PublishedCompanionAnalysisWidget> createState() =>
      _PublishedCompanionAnalysisWidgetState();
}

class _PublishedCompanionAnalysisWidgetState
    extends State<PublishedCompanionAnalysisWidget> {
  Future<List<PublishedCropAssociation>>? _associations;

  @override
  void didUpdateWidget(covariant PublishedCompanionAnalysisWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.repository != widget.repository) {
      _associations = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ids = widget.cropIds.toSet();
    final evaluated = widget.evaluatedCropId;
    if (evaluated == null
        ? ids.length < 2
        : !ids.any((id) => id != evaluated)) {
      return CompanionAnalysisWidget(
        analysis: const BedCompanionAnalysis(pairs: []),
        cropsById: widget.cropsById,
        directional: true,
        emptyMessage: evaluated == null ? null : 'Dati insufficienti',
      );
    }

    return FutureBuilder<List<PublishedCropAssociation>>(
      future: _associations ??= Future.sync(
        widget.repository.getPublishedAssociations,
      ),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const LinearProgressIndicator(
            semanticsLabel: 'Caricamento consociazioni',
          );
        }
        if (snapshot.hasError) {
          return ListTile(
            title: const Text('Impossibile caricare le consociazioni.'),
            trailing: TextButton(
              onPressed: () => setState(() => _associations = null),
              child: const Text('Riprova'),
            ),
          );
        }
        return CompanionAnalysisWidget(
          analysis: BedCompanionAnalyzer.analyzePublished(
            cropIds: ids,
            associations: snapshot.requireData,
            evaluatedCropId: evaluated,
          ),
          cropsById: widget.cropsById,
          directional: true,
        );
      },
    );
  }
}

/// Visualizza il riepilogo e il dettaglio delle consociazioni
/// tra le colture presenti in un'aiuola.
///
/// Il widget non esegue calcoli agronomici: riceve un'analisi già
/// elaborata da [BedAnalysisService].
class CompanionAnalysisWidget extends StatelessWidget {
  final BedCompanionAnalysis analysis;
  final Map<String, Crop> cropsById;
  final bool directional;
  final String? emptyMessage;

  const CompanionAnalysisWidget({
    super.key,
    required this.analysis,
    required this.cropsById,
    this.directional = false,
    this.emptyMessage,
  });

  @override
  Widget build(BuildContext context) {
    if (analysis.totalPairs == 0) {
      return _EmptyCompanionAnalysisCard(message: emptyMessage);
    }

    final theme = Theme.of(context);
    final hasIncompatibilities = analysis.hasIncompatibilities;
    final unknownPairs = analysis.unknownPairs;
    final summary = switch ((hasIncompatibilities, unknownPairs > 0)) {
      (true, _) => 'Sono presenti consociazioni da verificare.',
      (false, true) => 'Per alcune coppie mancano dati sulla consociazione.',
      (false, false) => 'Non sono state rilevate incompatibilità.',
    };

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.eco_outlined,
                  color: hasIncompatibilities
                      ? theme.colorScheme.error
                      : theme.colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Consociazioni',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(summary, style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _SummaryChip(
                  icon: Icons.compare_arrows,
                  label: directional
                      ? '${analysis.totalPairs} direzioni analizzate'
                      : '${analysis.totalPairs} coppie analizzate',
                ),
                _SummaryChip(
                  icon: Icons.check_circle_outline,
                  label: '${analysis.compatiblePairs} compatibili',
                ),
                _SummaryChip(
                  icon: Icons.warning_amber_rounded,
                  label: '${analysis.incompatiblePairs} da verificare',
                ),
                if (unknownPairs > 0)
                  _SummaryChip(
                    icon: Icons.help_outline,
                    label: '$unknownPairs senza dati',
                  ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 4),
            ...analysis.pairs.map((pair) {
              final cropAName = _cropName(pair.cropAId);
              final cropBName = _cropName(pair.cropBId);
              final presentation = _presentationFor(
                context,
                pair.result.compatibility,
              );

              return _CompanionPairTile(
                cropAName: cropAName,
                cropBName: cropBName,
                directional: directional,
                message: pair.result.message,
                presentation: presentation,
              );
            }),
          ],
        ),
      ),
    );
  }

  String _cropName(String cropId) {
    final cropName = cropsById[cropId]?.name.trim();

    if (cropName == null || cropName.isEmpty) {
      return 'Coltura sconosciuta';
    }

    return cropName;
  }

  _CompatibilityPresentation _presentationFor(
    BuildContext context,
    CompanionCompatibility compatibility,
  ) {
    final colorScheme = Theme.of(context).colorScheme;

    return switch (compatibility) {
      CompanionCompatibility.excellent => _CompatibilityPresentation(
        label: 'Eccellente',
        icon: Icons.stars_rounded,
        color: colorScheme.primary,
      ),
      CompanionCompatibility.good => _CompatibilityPresentation(
        label: directional ? 'Favorevole' : 'Buona',
        icon: Icons.check_circle_outline,
        color: colorScheme.secondary,
      ),
      CompanionCompatibility.neutral => _CompatibilityPresentation(
        label: 'Neutrale',
        icon: Icons.info_outline,
        color: colorScheme.onSurfaceVariant,
      ),
      CompanionCompatibility.bad => _CompatibilityPresentation(
        label: 'Sconsigliata',
        icon: Icons.warning_amber_rounded,
        color: colorScheme.error,
      ),
      CompanionCompatibility.incompatible => _CompatibilityPresentation(
        label: directional ? 'Da evitare' : 'Incompatibile',
        icon: Icons.cancel_outlined,
        color: colorScheme.error,
      ),
      CompanionCompatibility.unknown => _CompatibilityPresentation(
        label: 'Dati insufficienti',
        icon: Icons.help_outline,
        color: colorScheme.onSurfaceVariant,
      ),
    };
  }
}

class _CompanionPairTile extends StatelessWidget {
  final String cropAName;
  final String cropBName;
  final String message;
  final bool directional;
  final _CompatibilityPresentation presentation;

  const _CompanionPairTile({
    required this.cropAName,
    required this.cropBName,
    required this.message,
    required this.directional,
    required this.presentation,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(presentation.icon, color: presentation.color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$cropAName ${directional ? '→' : '↔'} $cropBName',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  presentation.label,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: presentation.color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(message),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _SummaryChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Chip(avatar: Icon(icon, size: 18), label: Text(label));
  }
}

class _EmptyCompanionAnalysisCard extends StatelessWidget {
  const _EmptyCompanionAnalysisCard({this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.eco_outlined),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Consociazioni',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    message ??
                        'Servono almeno due colture per analizzare '
                            'le consociazioni dell’aiuola.',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompatibilityPresentation {
  final String label;
  final IconData icon;
  final Color color;

  const _CompatibilityPresentation({
    required this.label,
    required this.icon,
    required this.color,
  });
}
