import '../pack.dart';

/// Packs montados: su stock sale del de sus componentes.
abstract class PackRepository {
  Future<List<Pack>> getPacks();
  Future<void> createPack(Pack pack);
  Future<void> updatePack(Pack oldPack, Pack newPack);

  /// Monta o desmonta una unidad; false si no se puede (nada cambia).
  Future<bool> adjustPackUnits(int packId, {required bool assemble});
  Future<void> deletePack(Pack pack);
}
