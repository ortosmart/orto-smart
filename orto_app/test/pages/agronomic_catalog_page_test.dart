import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orto_app/data/repositories/agronomic_parameter_repository.dart';
import 'package:orto_app/data/repositories/catalog_authority_repository.dart';
import 'package:orto_app/data/repositories/botanical_taxon_repository.dart';
import 'package:orto_app/data/repositories/crop_repository.dart';
import 'package:orto_app/data/repositories/crop_cultivar_repository.dart';
import 'package:orto_app/data/repositories/harvest_purpose_repository.dart';
import 'package:orto_app/data/repositories/measurement_unit_repository.dart';
import 'package:orto_app/pages/agronomic_catalog_page.dart';
import 'package:orto_app/pages/agronomic_parameters_page.dart';
import 'package:orto_app/pages/botanical_classification_page.dart';
import 'package:orto_app/pages/crops_and_cultivars_page.dart';
import 'package:orto_app/pages/harvest_purpose_page.dart';
import 'package:orto_app/pages/measurement_units_page.dart';

Widget _testApp({
  required CatalogAuthorityRepository repository,
  BotanicalTaxonRepository? taxonRepository,
  CropRepository? cropRepository,
  CropCultivarRepository? cultivarRepository,
  HarvestPurposeRepository? harvestPurposeRepository,
}) {
  final effectiveTaxonRepository =
      taxonRepository ??
      BotanicalTaxonRepository.withProviders(
        ({bool activeOnly = true}) async => [],
        (functionName, parameters) =>
            throw UnsupportedError('Taxon write not expected in UI test'),
      );
  final effectiveCropRepository =
      cropRepository ??
      CropRepository.withLoader(({bool activeOnly = true}) async => []);

  final effectiveCultivarRepository =
      cultivarRepository ??
      CropCultivarRepository.withLoader(
        ({String? cropId, bool activeOnly = true}) async => [],
      );

  final effectiveHarvestPurposeRepository =
      harvestPurposeRepository ??
      HarvestPurposeRepository.withLoader(
        ({bool activeOnly = true}) async => [],
      );

  return MaterialApp(
    home: AgronomicCatalogPage(
      repository: repository,
      taxonRepository: effectiveTaxonRepository,
      cropRepository: effectiveCropRepository,
      cultivarRepository: effectiveCultivarRepository,
      harvestPurposeRepository: effectiveHarvestPurposeRepository,
      measurementUnitRepository: MeasurementUnitRepository.withLoader(
        ({bool activeOnly = true}) async => [],
      ),
      agronomicParameterRepository: AgronomicParameterRepository.withLoader(
        ({bool activeOnly = true}) async => [],
      ),
    ),
  );
}

void main() {
  for (final canManageIdentity in [true, false]) {
    testWidgets(
      'opens both registries with canManageIdentity=$canManageIdentity',
      (tester) async {
        final repository = CatalogAuthorityRepository.withInvoker((_, _) async {
          return {
            'status': 'ok',
            'can_manage_identity': canManageIdentity,
            'can_ingest': true,
            'can_review': false,
            'can_publish': false,
            'row_version': 1,
          };
        });

        await tester.pumpWidget(_testApp(repository: repository));
        await tester.pumpAndSettle();

        final createButtonCount = canManageIdentity
            ? findsOneWidget
            : findsNothing;
        final unitsLink = find.text('Unità di misura');
        await tester.scrollUntilVisible(unitsLink, 120);
        await tester.tap(unitsLink);
        await tester.pumpAndSettle();
        expect(find.byType(MeasurementUnitsPage), findsOneWidget);
        expect(find.text('Nuova unità'), createButtonCount);

        await tester.pageBack();
        await tester.pumpAndSettle();
        final parametersLink = find.text('Parametri agronomici');
        await tester.scrollUntilVisible(parametersLink, 120);
        await tester.tap(parametersLink);
        await tester.pumpAndSettle();
        expect(find.byType(AgronomicParametersPage), findsOneWidget);
        expect(find.text('Nuovo parametro'), createButtonCount);
      },
    );
  }

  group('AgronomicCatalogPage', () {
    testWidgets('shows loading while catalog capabilities are being fetched', (
      tester,
    ) async {
      final completer = Completer<dynamic>();

      final repository = CatalogAuthorityRepository.withInvoker((
        functionName,
        parameters,
      ) {
        expect(functionName, 'get_my_catalog_capabilities');
        expect(parameters, isEmpty);
        return completer.future;
      });

      await tester.pumpWidget(_testApp(repository: repository));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      completer.complete({
        'status': 'ok',
        'can_manage_identity': true,
        'can_ingest': true,
        'can_review': true,
        'can_publish': true,
        'row_version': 1,
      });

      await tester.pumpAndSettle();

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('Catalogo Agronomico'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
  testWidgets('shows active catalog authority capabilities', (tester) async {
    final repository = CatalogAuthorityRepository.withInvoker((
      functionName,
      parameters,
    ) async {
      expect(functionName, 'get_my_catalog_capabilities');
      expect(parameters, isEmpty);

      return {
        'status': 'ok',
        'can_manage_identity': true,
        'can_ingest': true,
        'can_review': true,
        'can_publish': true,
        'row_version': 1,
      };
    });

    await tester.pumpWidget(_testApp(repository: repository));
    await tester.pumpAndSettle();

    expect(find.text('Catalogo Agronomico'), findsOneWidget);
    expect(find.text('Authority attiva'), findsOneWidget);
    expect(find.text('Gestione identità'), findsOneWidget);
    expect(find.text('Acquisizione dati'), findsOneWidget);
    expect(find.text('Revisione'), findsOneWidget);
    expect(find.text('Pubblicazione'), findsOneWidget);

    expect(find.byIcon(Icons.check_circle_outline), findsNWidgets(4));
    expect(tester.takeException(), isNull);
  });
  testWidgets('opens botanical classification from catalog hub', (
    tester,
  ) async {
    final authorityRepository = CatalogAuthorityRepository.withInvoker((
      functionName,
      parameters,
    ) async {
      expect(functionName, 'get_my_catalog_capabilities');
      expect(parameters, isEmpty);

      return {
        'status': 'ok',
        'can_manage_identity': true,
        'can_ingest': true,
        'can_review': true,
        'can_publish': true,
        'row_version': 1,
      };
    });

    var taxonLoadCalls = 0;

    final taxonRepository = BotanicalTaxonRepository.withProviders(
      ({bool activeOnly = true}) async {
        taxonLoadCalls += 1;
        expect(activeOnly, isFalse);
        return [];
      },
      (functionName, parameters) =>
          throw StateError('Taxon write non prevista'),
    );

    await tester.pumpWidget(
      _testApp(
        repository: authorityRepository,
        taxonRepository: taxonRepository,
      ),
    );
    await tester.pumpAndSettle();

    // L'Hub non deve caricare anticipatamente la tassonomia.
    expect(taxonLoadCalls, 0);

    expect(find.text('Classificazione botanica'), findsOneWidget);

    await tester.tap(find.text('Classificazione botanica'));
    await tester.pumpAndSettle();

    // La destinazione deve essere la nuova pagina estratta.
    expect(find.byType(BotanicalClassificationPage), findsOneWidget);
    expect(find.text('Classificazione botanica'), findsOneWidget);

    // La tassonomia viene caricata solo entrando nell'area.
    expect(taxonLoadCalls, 1);

    expect(tester.takeException(), isNull);
  });
  testWidgets('opens crops and cultivars from catalog hub', (tester) async {
    final authorityRepository = CatalogAuthorityRepository.withInvoker((
      functionName,
      parameters,
    ) async {
      expect(functionName, 'get_my_catalog_capabilities');
      expect(parameters, isEmpty);

      return {
        'status': 'ok',
        'can_manage_identity': true,
        'can_ingest': true,
        'can_review': true,
        'can_publish': true,
        'row_version': 1,
      };
    });

    var cropLoadCalls = 0;

    final cropRepository = CropRepository.withLoader(({
      bool activeOnly = true,
    }) async {
      cropLoadCalls += 1;
      expect(activeOnly, isFalse);
      return [];
    });

    await tester.pumpWidget(
      _testApp(repository: authorityRepository, cropRepository: cropRepository),
    );
    await tester.pumpAndSettle();

    // L'Hub non deve caricare anticipatamente le colture.
    expect(cropLoadCalls, 0);

    expect(find.text('Colture e Cultivar'), findsOneWidget);

    await tester.tap(find.text('Colture e Cultivar'));
    await tester.pumpAndSettle();

    // La destinazione deve essere la nuova pagina estratta.
    expect(find.byType(CropsAndCultivarsPage), findsOneWidget);
    expect(find.text('Colture e Cultivar'), findsOneWidget);

    // Le colture vengono caricate solo entrando nell'area.
    expect(cropLoadCalls, 1);

    expect(tester.takeException(), isNull);
  });
  testWidgets('opens harvest purposes from catalog hub', (tester) async {
    final authorityRepository = CatalogAuthorityRepository.withInvoker((
      functionName,
      parameters,
    ) async {
      expect(functionName, 'get_my_catalog_capabilities');
      expect(parameters, isEmpty);

      return {
        'status': 'ok',
        'can_manage_identity': true,
        'can_ingest': true,
        'can_review': true,
        'can_publish': true,
        'row_version': 1,
      };
    });

    var harvestPurposeLoadCalls = 0;

    final harvestPurposeRepository = HarvestPurposeRepository.withLoader(({
      bool activeOnly = true,
    }) async {
      harvestPurposeLoadCalls += 1;
      expect(activeOnly, isFalse);
      return [];
    });

    await tester.pumpWidget(
      _testApp(
        repository: authorityRepository,
        harvestPurposeRepository: harvestPurposeRepository,
      ),
    );
    await tester.pumpAndSettle();

    expect(harvestPurposeLoadCalls, 0);
    expect(find.text('Finalità di raccolta'), findsOneWidget);

    await tester.ensureVisible(find.text('Finalità di raccolta'));
    await tester.tap(find.text('Finalità di raccolta'));
    await tester.pumpAndSettle();

    expect(find.byType(HarvestPurposePage), findsOneWidget);
    expect(harvestPurposeLoadCalls, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows catalog initialization when authority is missing', (
    tester,
  ) async {
    final repository = CatalogAuthorityRepository.withInvoker((
      functionName,
      parameters,
    ) async {
      expect(functionName, 'get_my_catalog_capabilities');
      expect(parameters, isEmpty);

      return {
        'status': 'ok',
        'can_manage_identity': false,
        'can_ingest': false,
        'can_review': false,
        'can_publish': false,
        'row_version': null,
      };
    });

    await tester.pumpWidget(_testApp(repository: repository));
    await tester.pumpAndSettle();

    expect(find.text('Catalogo non inizializzato'), findsOneWidget);
    expect(
      find.text(
        'L’autorità globale del Catalogo Agronomico non risulta inizializzata.',
      ),
      findsOneWidget,
    );
    expect(find.text('Inizializza Catalogo'), findsOneWidget);

    expect(find.text('Authority attiva'), findsNothing);
    expect(tester.takeException(), isNull);
  });
  testWidgets('requires confirmation before claiming catalog authority', (
    tester,
  ) async {
    var claimCalls = 0;

    final repository = CatalogAuthorityRepository.withInvoker((
      functionName,
      parameters,
    ) async {
      expect(parameters, isEmpty);

      if (functionName == 'get_my_catalog_capabilities') {
        return {
          'status': 'ok',
          'can_manage_identity': false,
          'can_ingest': false,
          'can_review': false,
          'can_publish': false,
          'row_version': null,
        };
      }

      if (functionName == 'claim_initial_catalog_authority') {
        claimCalls += 1;
        return {'status': 'claimed'};
      }

      throw StateError('RPC inattesa: $functionName');
    });

    await tester.pumpWidget(_testApp(repository: repository));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Inizializza Catalogo'));
    await tester.pumpAndSettle();

    expect(find.text('Inizializzare il Catalogo Agronomico?'), findsOneWidget);
    expect(find.text('Annulla'), findsOneWidget);
    expect(find.text('Conferma'), findsOneWidget);
    expect(claimCalls, 0);

    await tester.tap(find.text('Annulla'));
    await tester.pumpAndSettle();

    expect(find.text('Inizializzare il Catalogo Agronomico?'), findsNothing);
    expect(claimCalls, 0);
    expect(tester.takeException(), isNull);
  });
  testWidgets('claims authority after confirmation and reloads capabilities', (
    tester,
  ) async {
    var capabilityCalls = 0;
    var claimCalls = 0;

    final repository = CatalogAuthorityRepository.withInvoker((
      functionName,
      parameters,
    ) async {
      expect(parameters, isEmpty);

      if (functionName == 'get_my_catalog_capabilities') {
        capabilityCalls += 1;

        if (capabilityCalls == 1) {
          return {
            'status': 'ok',
            'can_manage_identity': false,
            'can_ingest': false,
            'can_review': false,
            'can_publish': false,
            'row_version': null,
          };
        }

        return {
          'status': 'ok',
          'can_manage_identity': true,
          'can_ingest': true,
          'can_review': true,
          'can_publish': true,
          'row_version': 1,
        };
      }

      if (functionName == 'claim_initial_catalog_authority') {
        claimCalls += 1;
        return {
          'status': 'claimed',
          'can_manage_identity': true,
          'can_ingest': true,
          'can_review': true,
          'can_publish': true,
          'row_version': 1,
        };
      }

      throw StateError('RPC inattesa: $functionName');
    });

    await tester.pumpWidget(_testApp(repository: repository));
    await tester.pumpAndSettle();

    expect(find.text('Catalogo non inizializzato'), findsOneWidget);
    expect(capabilityCalls, 1);
    expect(claimCalls, 0);

    await tester.tap(find.text('Inizializza Catalogo'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Conferma'));
    await tester.pumpAndSettle();

    expect(claimCalls, 1);
    expect(capabilityCalls, 2);
    expect(find.text('Authority attiva'), findsOneWidget);
    expect(find.text('Catalogo non inizializzato'), findsNothing);
    expect(find.byIcon(Icons.check_circle_outline), findsNWidgets(4));
    expect(tester.takeException(), isNull);
  });
  testWidgets('reloads capabilities when authority is already initialized', (
    tester,
  ) async {
    var capabilityCalls = 0;

    final repository = CatalogAuthorityRepository.withInvoker((
      functionName,
      parameters,
    ) async {
      expect(parameters, isEmpty);

      if (functionName == 'get_my_catalog_capabilities') {
        capabilityCalls += 1;

        if (capabilityCalls == 1) {
          return {
            'status': 'ok',
            'can_manage_identity': false,
            'can_ingest': false,
            'can_review': false,
            'can_publish': false,
            'row_version': null,
          };
        }

        return {
          'status': 'ok',
          'can_manage_identity': true,
          'can_ingest': true,
          'can_review': true,
          'can_publish': true,
          'row_version': 2,
        };
      }

      if (functionName == 'claim_initial_catalog_authority') {
        return {
          'status': 'already_initialized',
          'can_manage_identity': true,
          'can_ingest': true,
          'can_review': true,
          'can_publish': true,
          'row_version': 2,
        };
      }

      throw StateError('RPC inattesa: $functionName');
    });

    await tester.pumpWidget(_testApp(repository: repository));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Inizializza Catalogo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Conferma'));
    await tester.pumpAndSettle();

    expect(capabilityCalls, 2);
    expect(find.text('Authority attiva'), findsOneWidget);
    expect(find.text('Catalogo non inizializzato'), findsNothing);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'shows already assigned state when authority was claimed by another user',
    (tester) async {
      var capabilityCalls = 0;
      var claimCalls = 0;

      final repository = CatalogAuthorityRepository.withInvoker((
        functionName,
        parameters,
      ) async {
        expect(parameters, isEmpty);

        if (functionName == 'get_my_catalog_capabilities') {
          capabilityCalls += 1;
          return {
            'status': 'ok',
            'can_manage_identity': false,
            'can_ingest': false,
            'can_review': false,
            'can_publish': false,
            'row_version': null,
          };
        }

        if (functionName == 'claim_initial_catalog_authority') {
          claimCalls += 1;
          return {'status': 'already_claimed'};
        }

        throw StateError('RPC inattesa: $functionName');
      });

      await tester.pumpWidget(_testApp(repository: repository));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Inizializza Catalogo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Conferma'));
      await tester.pumpAndSettle();

      expect(claimCalls, 1);
      expect(capabilityCalls, 1);

      expect(find.text('Authority già assegnata'), findsOneWidget);
      expect(
        find.text(
          'L’autorità globale del Catalogo Agronomico è già stata assegnata.',
        ),
        findsOneWidget,
      );

      expect(find.text('Inizializza Catalogo'), findsNothing);
      expect(find.text('Authority attiva'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'shows forbidden state when catalog authority initialization is denied',
    (tester) async {
      var capabilityCalls = 0;
      var claimCalls = 0;

      final repository = CatalogAuthorityRepository.withInvoker((
        functionName,
        parameters,
      ) async {
        expect(parameters, isEmpty);

        if (functionName == 'get_my_catalog_capabilities') {
          capabilityCalls += 1;
          return {
            'status': 'ok',
            'can_manage_identity': false,
            'can_ingest': false,
            'can_review': false,
            'can_publish': false,
            'row_version': null,
          };
        }

        if (functionName == 'claim_initial_catalog_authority') {
          claimCalls += 1;
          return {'status': 'forbidden'};
        }

        throw StateError('RPC inattesa: $functionName');
      });

      await tester.pumpWidget(_testApp(repository: repository));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Inizializza Catalogo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Conferma'));
      await tester.pumpAndSettle();

      expect(claimCalls, 1);
      expect(capabilityCalls, 1);

      expect(find.text('Inizializzazione non autorizzata'), findsOneWidget);
      expect(
        find.text(
          'Non sei autorizzato a inizializzare l’Authority globale del Catalogo Agronomico.',
        ),
        findsOneWidget,
      );

      expect(find.text('Inizializza Catalogo'), findsNothing);
      expect(find.text('Authority attiva'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('shows technical error when catalog authority claim fails', (
    tester,
  ) async {
    var capabilityCalls = 0;
    var claimCalls = 0;

    final repository = CatalogAuthorityRepository.withInvoker((
      functionName,
      parameters,
    ) async {
      expect(parameters, isEmpty);

      if (functionName == 'get_my_catalog_capabilities') {
        capabilityCalls += 1;
        return {
          'status': 'ok',
          'can_manage_identity': false,
          'can_ingest': false,
          'can_review': false,
          'can_publish': false,
          'row_version': null,
        };
      }

      if (functionName == 'claim_initial_catalog_authority') {
        claimCalls += 1;
        throw Exception('Errore RPC simulato');
      }

      throw StateError('RPC inattesa: $functionName');
    });

    await tester.pumpWidget(_testApp(repository: repository));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Inizializza Catalogo'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Conferma'));
    await tester.pumpAndSettle();

    expect(claimCalls, 1);
    expect(capabilityCalls, 1);

    expect(
      find.text('Errore durante l’inizializzazione del Catalogo.'),
      findsOneWidget,
    );

    expect(find.text('Authority attiva'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
