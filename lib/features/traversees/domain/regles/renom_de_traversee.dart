import '../entities/passage.dart';

int renomDeTraversee(Passage passage, int renomPromis) => switch (passage) {
  Passage.tenue => renomPromis,
  Passage.tenuePleineLune => renomPromis + renomPromis ~/ 2,
  Passage.rompue || Passage.rompueLuneNoire => renomPromis ~/ 4,
};
