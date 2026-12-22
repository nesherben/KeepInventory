/// El ticket cambió en la BD desde que se abrió la devolución: sus líneas ya
/// no existen o tienen menos unidades. No se devuelve nada.
class StaleSaleException implements Exception {
  const StaleSaleException();

  @override
  String toString() => 'StaleSaleException';
}
