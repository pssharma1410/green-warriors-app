enum PlantCategory {
  all('', 'All'),
  palms('PALMS', 'Palms'),
  trees('TREES', 'Trees'),
  shrubs('SHRUBS', 'Shrubs'),
  indoor('INDOOR', 'Indoor'),
  succulents('SUCCULENTS', 'Succulents'),
  grass('GRASS', 'Grass'),
  groundCover('GROUND_COVER', 'Ground cover'),
  specimenTree('SPECIMEN_TREE', 'Specimen Tree'),
  specimenShrubs('SPECIMEN_SHRUBS', 'Specimen Shrubs'),
  specimenPalm('SPECIMEN_PALM', 'Specimen Palm');

  const PlantCategory(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static List<PlantCategory> get selectable => const <PlantCategory>[
    palms,
    trees,
    shrubs,
    indoor,
    succulents,
    grass,
    groundCover,
    specimenTree,
    specimenShrubs,
    specimenPalm,
  ];

  static List<PlantCategory> get browseChips => const <PlantCategory>[
    all,
    palms,
    trees,
    shrubs,
    indoor,
  ];

  static PlantCategory parse(String value) {
    final normalized = value
        .trim()
        .replaceAll('-', '_')
        .replaceAll(' ', '_')
        .toUpperCase();
    return switch (normalized) {
      '' => PlantCategory.all,
      'PALM' || 'PALMS' => PlantCategory.palms,
      'TREE' || 'TREES' => PlantCategory.trees,
      'SHRUB' ||
      'SHRUBS' ||
      'ORNAMENTAL_SHRUBS' ||
      'FLOWERING' => PlantCategory.shrubs,
      'INDOOR' || 'INDOOR_PLANTS' => PlantCategory.indoor,
      'SUCCULENT' ||
      'SUCCULENTS' ||
      'SUCCULENTS_CACTUS' ||
      'SUCCULENT_CACTUS' => PlantCategory.succulents,
      'GRASS' || 'GRASS_GROUND_COVER' => PlantCategory.grass,
      'GROUNDCOVER' || 'GROUND_COVER' => PlantCategory.groundCover,
      'SPECIMEN_TREE' || 'SPECIMEN_TREES' => PlantCategory.specimenTree,
      'SPECIMEN_SHRUB' || 'SPECIMEN_SHRUBS' => PlantCategory.specimenShrubs,
      'SPECIMEN_PALM' || 'SPECIMEN_PALMS' => PlantCategory.specimenPalm,
      _ => PlantCategory.shrubs,
    };
  }
}
