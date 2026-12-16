// Fausses pièces partagées par les tests : elles remplacent le hasard, l'heure et le repository.
import 'package:mocktail/mocktail.dart';
import 'package:projet_fil_rouge/core/domain/services/horloge.dart';
import 'package:projet_fil_rouge/features/jets/domain/repositories/jets_repository.dart';
import 'package:projet_fil_rouge/features/jets/domain/services/source_de_hasard.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/repositories/passeurs_repository.dart';
import 'package:projet_fil_rouge/features/routes/domain/repositories/routes_repository.dart';
import 'package:projet_fil_rouge/features/traversees/domain/repositories/traversees_repository.dart';

/// Source de hasard qui renvoie toujours la même valeur.
class FausseSourceDeHasard implements SourceDeHasard {
  FausseSourceDeHasard(this.valeur);

  int valeur;

  @override
  int entre(int min, int max) => valeur;
}

/// Horloge arrêtée sur un instant fixe.
class FausseHorloge implements Horloge {
  FausseHorloge(this.instant);

  DateTime instant;

  @override
  DateTime maintenant() => instant;
}

/// Repository simulé avec mocktail : on lui dicte ses réponses dans chaque test.
class MockJetsRepository extends Mock implements JetsRepository {}

/// Repository des passeurs simulé avec mocktail.
class MockPasseursRepository extends Mock implements PasseursRepository {}

/// Repository de routes simulé avec mocktail pour les tests unitaires.
class MockRoutesRepository extends Mock implements RoutesRepository {}

/// Repository de l'historique des traversées simulé avec mocktail.
class MockTraverseesRepository extends Mock implements TraverseesRepository {}
