// Libellés affichés du monde de Cendrelune : le domaine ne connaît que les codes.
import '../../features/routes/domain/entities/nature_du_peril.dart';

/// Libellé français d'une nature de péril pour l'interface.
String libelleNatureDuPeril(NatureDuPeril nature) => switch (nature) {
  NatureDuPeril.bete => 'Bête',
  NatureDuPeril.faction => 'Faction',
};
