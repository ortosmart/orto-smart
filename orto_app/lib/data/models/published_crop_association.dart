enum PublishedAssociationRelationship { beneficial, neutral, incompatible }

class PublishedCropAssociation {
  final String cropId;
  final String associatedCropId;
  final PublishedAssociationRelationship relationship;
  final String rationale;

  const PublishedCropAssociation({
    required this.cropId,
    required this.associatedCropId,
    required this.relationship,
    required this.rationale,
  });

  factory PublishedCropAssociation.fromMap(Map<String, dynamic> map) {
    return PublishedCropAssociation(
      cropId: _requiredText(map, 'crop_id'),
      associatedCropId: _requiredText(map, 'associated_crop_id'),
      relationship: PublishedAssociationRelationship.values.byName(
        _requiredText(map, 'relationship'),
      ),
      rationale: _requiredText(map, 'rationale'),
    );
  }

  static String _requiredText(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value is! String || value.trim().isEmpty) {
      throw FormatException('Invalid crop association field: $key');
    }
    return value;
  }
}
