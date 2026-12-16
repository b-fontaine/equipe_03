import '../entities/passeur.dart';
import '../repositories/passeurs_repository.dart';

class ListerLesPasseurs {
  ListerLesPasseurs(this._repository);

  final PasseursRepository _repository;

  Future<List<Passeur>> call() => _repository.lister();
}
