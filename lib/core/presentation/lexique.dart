// Libellés affichés du monde de Cendrelune : le domaine ne connaît que les codes.
import '../../features/routes/domain/entities/nature_du_peril.dart';
import '../../features/traversees/domain/entities/passage.dart';

/// Libellé français d'une nature de péril pour l'interface.
String libelleNatureDuPeril(NatureDuPeril nature) => switch (nature) {
  NatureDuPeril.bete => 'Bête',
  NatureDuPeril.terrain => 'Terrain',
  NatureDuPeril.mirage => 'Mirage',
  NatureDuPeril.faction => 'Faction',
};

String libellePassage(Passage passage) => switch (passage) {
  Passage.tenue => 'Passage tenu',
  Passage.rompue => 'Passage rompu',
  Passage.tenuePleineLune => 'Passage tenu en pleine cendrelune',
  Passage.rompueLuneNoire => 'Passage rompu en lune noire',
};

String libelleVoie(String code) => switch (code) {
  'veneur' => 'Veneur',
  'pisteur' => 'Pisteur',
  'lanternier' => 'Lanternier',
  'heraut' => 'Héraut',
  _ => code,
};
