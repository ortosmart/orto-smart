import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/crop_association.dart';
import '../models/published_crop_association.dart';

class CropAssociationRepository {
  final SupabaseClient? _supabase;

  const CropAssociationRepository({SupabaseClient? supabase})
    : _supabase = supabase;

  Future<List<PublishedCropAssociation>> getPublishedAssociations() async {
    final client = _supabase ?? Supabase.instance.client;
    const pageSize = 1000;
    final associations = <PublishedCropAssociation>[];
    while (true) {
      final page = await client
          .from('crop_associations_read')
          .select('crop_id,associated_crop_id,relationship,rationale')
          .order('crop_id')
          .order('associated_crop_id')
          .range(associations.length, associations.length + pageSize - 1);
      associations.addAll(page.map(PublishedCropAssociation.fromMap));
      if (page.length < pageSize) {
        return associations;
      }
    }
  }

  // Il motore a punteggio resta in attesa della mappatura degli esiti pubblicati.
  Future<List<CropAssociation>> getAssociationsForCrop(String cropId) async {
    return const [];
  }

  Future<List<CropAssociation>> getAssociationsBetweenCrops(
    String cropId,
    Iterable<String> associatedCropIds,
  ) async {
    return const [];
  }

  Future<List<CropAssociation>> getAllAssociations() async {
    return const [];
  }
}
