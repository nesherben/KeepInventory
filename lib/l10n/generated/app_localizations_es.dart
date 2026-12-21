// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get drawerSubtitle => 'Gestión y POS';

  @override
  String get navDashboard => 'Inicio';

  @override
  String get navSales => 'Caja (TPV)';

  @override
  String get navInventory => 'Inventario';

  @override
  String get navPromotions => 'Ofertas';

  @override
  String get navPacks => 'Packs';

  @override
  String get navHistory => 'Tickets y ferias';

  @override
  String get navDataManagement => 'Copias y sincronización';

  @override
  String get themeNameDefault => 'Del fondo de pantalla';

  @override
  String get themeNameBlue => 'Azul';

  @override
  String get themeNameGreen => 'Verde azulado';

  @override
  String get themeNamePurple => 'Violeta';

  @override
  String get themeNameRed => 'Teja';

  @override
  String get themeNameOrange => 'Ámbar';

  @override
  String get updateSearching => 'Buscando actualizaciones en GitHub...';

  @override
  String get updateLatest => '¡La aplicación ya está en la última versión!';

  @override
  String get updateUnknownVersion => 'Desconocida';

  @override
  String get updateNoNotes => 'Sin notas de la versión.';

  @override
  String updateReleaseHeading(Object version) {
    return '🚀 Versión $version';
  }

  @override
  String get updateGenericReleaseNotes => 'Mejoras y correcciones generales.';

  @override
  String updateAvailableTitle(Object version) {
    return '¡Nueva versión v$version disponible!';
  }

  @override
  String get updateAvailableBody =>
      'Hay una actualización lista para instalar con mejoras y correcciones:';

  @override
  String updateDownloading(Object percent) {
    return 'Descargando... $percent%';
  }

  @override
  String get later => 'Más tarde';

  @override
  String get updateNow => 'Actualizar ahora';

  @override
  String get updateDownloadError =>
      'Error al descargar la actualización. Revisa tu conexión a internet.';

  @override
  String get updateConnectionError => 'No se pudo conectar con el servidor.';

  @override
  String get dashboardTitle => 'Inicio';

  @override
  String get privacyOff => 'Desactivar modo privacidad';

  @override
  String get privacyOn => 'Activar modo privacidad';

  @override
  String get searchUpdates => 'Buscar actualizaciones';

  @override
  String get metricInventoryCost => 'COSTE ALMACÉN';

  @override
  String get metricSalesValue => 'VALOR VENTA';

  @override
  String get metricNetProfit => 'BENEFICIO NETO REAL';

  @override
  String get chartButtonTitle => 'Balance por ferias y días';

  @override
  String get chartButtonSubtitle => 'Ver gráfico de barras y beneficio neto';

  @override
  String get cashDesk => 'CAJA GENERAL';

  @override
  String get cumulativeBalance =>
      'Balance acumulado de ferias y ventas directas';

  @override
  String get chartTotalRevenue => 'TOTAL INGRESOS';

  @override
  String get chartTotalNet => 'TOTAL NETO';

  @override
  String get chartDays => 'Días sueltos';

  @override
  String get chartFairs => 'Ferias';

  @override
  String get chartNetProfit => 'Beneficio neto';

  @override
  String chartDayTitle(Object date) {
    return 'Día: $date';
  }

  @override
  String chartFairTitle(Object fair) {
    return '🎪 Feria: $fair';
  }

  @override
  String chartRevenue(Object amount) {
    return 'Ingresos: $amount';
  }

  @override
  String chartNet(Object amount) {
    return 'Neto: $amount';
  }

  @override
  String get chartDetailsTitle => 'Balance detallado';

  @override
  String get privacyOffShort => 'Desactivar privacidad';

  @override
  String get privacyOnShort => 'Activar privacidad';

  @override
  String get chartEmpty => 'Aún no hay ventas para mostrar.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Eliminar';

  @override
  String get save => 'Guardar';

  @override
  String get update => 'Actualizar';

  @override
  String get required => 'Requerido';

  @override
  String get camera => 'Cámara';

  @override
  String get gallery => 'Galería';

  @override
  String get inventoryTitle => 'Inventario';

  @override
  String get photoUpdated => '📸 ¡Foto actualizada con éxito!';

  @override
  String get productDeleted =>
      '🗑️ Producto eliminado. Sus ventas se conservan.';

  @override
  String get deleteProductTitle => 'Eliminar producto';

  @override
  String get deleteProductConfirm =>
      '¿Seguro que quieres eliminar este producto? Desaparecerá del inventario y de la caja, pero sus ventas se conservan.';

  @override
  String editFieldTitle(Object field) {
    return 'Editar $field';
  }

  @override
  String get newValue => 'Nuevo valor';

  @override
  String get selectPromotion => 'Seleccionar promoción';

  @override
  String get appliedPromotion => 'Promoción aplicada';

  @override
  String get noPromotion => 'Sin promoción';

  @override
  String get promotionUpdated => '🏷️ Promoción actualizada.';

  @override
  String get takeNewPhoto => 'Tomar nueva foto';

  @override
  String get chooseGalleryPhoto => 'Elegir de la galería';

  @override
  String get productUpdated => '✨ ¡Producto actualizado con éxito!';

  @override
  String get productCreated => '🎉 ¡Producto creado con éxito!';

  @override
  String get searchProduct => 'Buscar producto por nombre...';

  @override
  String get inventoryEmpty => '¡Empieza añadiendo tus productos!';

  @override
  String get productsNotFound => 'No se encontraron productos con ese nombre.';

  @override
  String get tableActions => 'ACCIONES';

  @override
  String get tablePhoto => 'FOTO';

  @override
  String get tableName => 'NOMBRE';

  @override
  String get tableUnits => 'UNIDADES';

  @override
  String get tablePrice => 'PRECIO';

  @override
  String get tableCost => 'COSTE';

  @override
  String get tablePromotion => 'PROMOCIÓN';

  @override
  String get editAll => 'Editar todo';

  @override
  String get fieldName => 'Nombre';

  @override
  String get fieldUnits => 'Unidades';

  @override
  String get fieldSalePrice => 'Precio de venta';

  @override
  String get fieldAcquisitionCost => 'Coste de adquisición';

  @override
  String get nameUpdated => '✏️ Nombre actualizado.';

  @override
  String get stockUpdated => '📦 Stock actualizado.';

  @override
  String get salePriceUpdated => '💰 Precio de venta actualizado.';

  @override
  String get costUpdated => '📉 Coste actualizado.';

  @override
  String get productFormEditTitle => 'Editar producto';

  @override
  String get productFormNewTitle => 'Nuevo producto';

  @override
  String get productName => 'Nombre del producto';

  @override
  String get unitsInStock => 'Unidades en stock';

  @override
  String get salePrice => 'Precio de venta';

  @override
  String get acquisitionCost => 'Coste';

  @override
  String get promotionFormEditTitle => 'Editar promoción';

  @override
  String get promotionFormNewTitle => 'Nueva promoción';

  @override
  String get offerName => 'Nombre de la oferta';

  @override
  String get minimumQuantity => 'Cantidad mínima';

  @override
  String get validNumberRequired => 'Número válido requerido';

  @override
  String get bundleTotalPrice => 'Precio del lote';

  @override
  String get discountPercentage => 'Porcentaje de descuento';

  @override
  String get validValueRequired => 'Valor válido requerido';

  @override
  String get promotionCreated => '🎉 ¡Promoción creada con éxito!';

  @override
  String get deletePromotionTitle => 'Eliminar promoción';

  @override
  String confirmDeletePromotion(Object name) {
    return '¿Seguro que deseas eliminar la promoción \"$name\"? Los productos vinculados se quedarán sin promoción.';
  }

  @override
  String get promotionDeleted => '🗑️ Promoción eliminada correctamente.';

  @override
  String get searchPromotion => 'Buscar promoción por nombre...';

  @override
  String get promotionsEmpty =>
      'No hay promociones creadas. Crea una con el botón +';

  @override
  String get promotionsNotFound =>
      'No se encontraron promociones con ese nombre.';

  @override
  String promotionBundleSummary(Object quantity, Object price) {
    return 'Llevando $quantity unidades por $price €';
  }

  @override
  String promotionPercentSummary(Object percent, Object quantity) {
    return '$percent de descuento a partir de $quantity uds.';
  }

  @override
  String get promotionUpdatedSuccess => '✨ ¡Promoción actualizada con éxito!';

  @override
  String get packsTitle => 'Packs';

  @override
  String get searchPacks => 'Buscar pack o producto dentro de los packs...';

  @override
  String get packsEmpty => 'No hay packs creados todavía.';

  @override
  String get packsNotFound =>
      'No se encontraron packs o componentes con ese nombre.';

  @override
  String packDismantled(Object pack) {
    return '1 pack \"$pack\" deshecho: sus productos vuelven al inventario.';
  }

  @override
  String packStockMissing(Object product, Object quantity) {
    return 'Falta stock de \"$product\" (necesitas $quantity uds más en almacén).';
  }

  @override
  String packAssembled(Object pack) {
    return '1 pack \"$pack\" preparado.';
  }

  @override
  String get packNeedProducts =>
      'Primero necesitas productos activos en el inventario.';

  @override
  String get packCreated => '¡Pack creado con éxito!';

  @override
  String get packModified => '¡Pack modificado con éxito!';

  @override
  String get deletePackTitle => 'Eliminar pack';

  @override
  String confirmDeletePack(Object pack, num quantity) {
    String _temp0 = intl.Intl.pluralLogic(
      quantity,
      locale: localeName,
      other:
          'Los productos de los $quantity packs preparados volverán al inventario.',
      one: 'Los productos del pack preparado volverán al inventario.',
      zero: 'No hay packs preparados.',
    );
    return '¿Seguro que deseas eliminar \"$pack\"? $_temp0 Los tickets antiguos que lo incluyen se conservan.';
  }

  @override
  String get packDeleted =>
      'Pack eliminado: sus productos vuelven al inventario.';

  @override
  String get createPackTitle => 'Nuevo pack';

  @override
  String get editPackTitle => 'Editar pack';

  @override
  String get packComponents => 'Componentes del pack';

  @override
  String get packEmpty => 'No hay productos en este pack.';

  @override
  String get packName => 'Nombre del pack';

  @override
  String get packPrice => 'Precio del pack';

  @override
  String get packStartingStock => 'Stock inicial';

  @override
  String packStockDetails(Object available, Object required) {
    return 'Almacén: $available (Req: $required)';
  }

  @override
  String get packComponentsPerUnit => 'Cada pack lleva';

  @override
  String get productOutOfStock => 'Este producto está sin stock.';

  @override
  String get packOutOfStock => 'No quedan packs de este tipo.';

  @override
  String get noMoreProductStock =>
      'No hay más stock disponible de este producto.';

  @override
  String get noMorePackStock => 'No hay más unidades en stock de este pack.';

  @override
  String productRemovedFromCart(Object name) {
    return '$name eliminado del carrito';
  }

  @override
  String packRemovedFromCart(Object name) {
    return 'Pack $name eliminado del carrito';
  }

  @override
  String get salesTitle => 'Caja (TPV)';

  @override
  String get salesProductsTab => 'Productos';

  @override
  String get salesPacksTab => 'Packs';

  @override
  String get searchProducts => 'Buscar producto...';

  @override
  String get searchPacksOrComponents => 'Buscar pack o componente...';

  @override
  String get noPacksFound => 'No se encontraron packs.';

  @override
  String cartItemsCount(Object count) {
    return 'Artículos: $count';
  }

  @override
  String cartTotal(Object amount) {
    return 'Total: $amount €';
  }

  @override
  String get checkout => 'COBRAR';

  @override
  String get cartEmpty => 'El carrito está vacío';

  @override
  String promoAppliedName(Object name) {
    return 'Oferta aplicada: $name';
  }

  @override
  String promoAvailableName(Object name) {
    return 'Promo disponible: $name';
  }

  @override
  String pricePerUnit(Object amount) {
    return '$amount €/ud';
  }

  @override
  String pricePerPack(Object amount) {
    return '$amount €/pack';
  }

  @override
  String get outOfStock => 'Agotado';

  @override
  String unitsRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $count uds.',
      one: 'Queda 1 ud.',
    );
    return '$_temp0';
  }

  @override
  String unitCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uds.',
      one: '1 ud.',
    );
    return '$_temp0';
  }

  @override
  String get offerApplied => 'Oferta aplicada';

  @override
  String get addToCart => 'Añadir al carrito';

  @override
  String get closePreview => 'Cerrar vista previa';

  @override
  String refundTitle(Object ticket) {
    return 'Devolución del ticket #$ticket';
  }

  @override
  String get refundInstruction =>
      'Indica cuántas unidades devuelves de cada artículo:';

  @override
  String get looseProducts => 'Productos sueltos';

  @override
  String get unknown => 'Desconocido';

  @override
  String purchasedItemSummary(Object quantity, Object amount) {
    return 'Compradas: $quantity  •  Abonado: $amount €';
  }

  @override
  String get packsBundles => 'Packs';

  @override
  String packNameLabel(Object name) {
    return '$name (Pack)';
  }

  @override
  String purchasedPackSummary(Object quantity, Object amount) {
    return 'Comprados: $quantity  •  Abonado: $amount €';
  }

  @override
  String get openPackRestock => 'Pack abierto (devolver piezas)';

  @override
  String get openPackRestockSubtitle =>
      'Suma stock a los artículos individuales.';

  @override
  String get refundTotalLabel => 'Total a reembolsar al cliente';

  @override
  String get refundAutoHelp =>
      'Cálculo automático de ruptura de promoción. Editable si es necesario.';

  @override
  String get refundCannotExceed =>
      'No puedes devolver más de lo que cobró el ticket.';

  @override
  String get refundSuccess =>
      'Devolución procesada y contabilidad rebalanceada.';

  @override
  String get confirm => 'Confirmar';

  @override
  String get assignFairTitle => 'Agrupar en feria';

  @override
  String get fairUnassigned => 'Feria desasignada correctamente.';

  @override
  String salesGroupedFair(Object fair) {
    return 'Ventas agrupadas en \"$fair\" con éxito.';
  }

  @override
  String get searchHistory => 'Buscar ticket, artículo, feria...';

  @override
  String get salesHistoryEmpty => 'No hay ventas registradas aún.';

  @override
  String get historyNoResults => 'No hay resultados para tu búsqueda.';

  @override
  String ticketCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tickets registrados',
      one: '1 ticket registrado',
    );
    return '$_temp0';
  }

  @override
  String get changeFair => 'Cambiar feria';

  @override
  String get groupIntoFair => 'Agrupar en feria';

  @override
  String ticketTitle(Object ticket) {
    return 'Ticket #$ticket';
  }

  @override
  String get discountApplied => 'Dto aplicado';

  @override
  String get refund => 'Devolución';

  @override
  String get refundTitleHistory => 'Tickets y ferias';

  @override
  String get exportPrompt => 'Selecciona dónde guardar la copia...';

  @override
  String get backupSaved => '✨ ¡Copia de seguridad guardada con éxito!';

  @override
  String get exportFailed => 'Exportación cancelada u ocurrió un error.';

  @override
  String get restorePrompt =>
      'Busca el archivo de respaldo en tu dispositivo...';

  @override
  String get restoreFailed => 'Restauración cancelada u ocurrió un error.';

  @override
  String get databaseRestoredTitle => 'Copia restaurada';

  @override
  String get databaseRestoredMessage =>
      'Los datos se han restaurado. Hay que reiniciar la app para aplicar los cambios con seguridad.';

  @override
  String get restartNow => 'Reiniciar ahora';

  @override
  String get dataManagementTitle => 'Copias y sincronización';

  @override
  String get syncByQrTitle => 'Sincronización por QR (ferias)';

  @override
  String get syncByQrDescription =>
      'Copia todos los datos a otro móvil cercano escaneando un QR, sin Wi‑Fi. Los datos del móvil que recibe se sustituyen.';

  @override
  String get backupSectionTitle => 'COPIAS DE SEGURIDAD EN ARCHIVO';

  @override
  String get exportBackupTitle => 'Exportar copia de seguridad';

  @override
  String get exportBackupDescription =>
      'Guarda un archivo de respaldo de tu base de datos.';

  @override
  String get restoreBackupTitle => 'Restaurar copia de seguridad';

  @override
  String get restoreBackupDescription =>
      'Carga un archivo de respaldo previo para recuperar datos.';

  @override
  String get syncServerReady =>
      '📡 Servidor listo. Muestra el QR al dispositivo receptor.';

  @override
  String get syncServerStopped => 'Servidor de sincronización cerrado.';

  @override
  String get scannerTitle => 'Escanear QR de sincronización';

  @override
  String get syncVerifyNetwork => 'Verificando red...';

  @override
  String syncErrorPrefix(Object message) {
    return '❌ Error: $message';
  }

  @override
  String get syncSuccessTitle => '¡Sincronización completada!';

  @override
  String get syncSuccessMessage =>
      'La base de datos se ha clonado correctamente desde el otro dispositivo. Es necesario reiniciar la aplicación para aplicar los cambios de forma segura.';

  @override
  String get syncTitle => 'Sincronización de dispositivos';

  @override
  String get syncLocalTitle => 'Clonar a otro móvil';

  @override
  String get syncLocalDescription =>
      'Uno emite y el otro escanea el QR. No hace falta Wi‑Fi: la app crea su propio punto de acceso.';

  @override
  String get syncEmitData => '📤 Emitir Datos (Crear QR)';

  @override
  String get syncReceiveData => '📥 Recibir datos (escanear QR)';

  @override
  String get syncScanFromReceiver => 'Escanea este código desde el receptor:';

  @override
  String syncActiveIp(Object ip) {
    return 'IP activa: $ip';
  }

  @override
  String get syncStopBroadcast => 'Detener emisión';

  @override
  String get syncNoIp =>
      'No se pudo detectar la IP. ¿Estás conectado a un Wi-Fi o Hotspot activo?';

  @override
  String get syncLocalDbMissing => 'La base de datos local no existe.';

  @override
  String get syncStartFailed => 'Error al iniciar el servidor local.';

  @override
  String get syncNoNetwork =>
      '⚠️ No tienes red. Conéctate al Wi-Fi o Hotspot del emisor.';

  @override
  String syncDifferentNetworks(Object sender, Object receiver) {
    return '⚠️ Parece que estáis en Wi-Fis distintas (Emisor: $sender.x / Tú: $receiver.x)';
  }

  @override
  String syncSearchingConnection(Object attempt, Object maximum) {
    return 'Buscando conexión... (Intento $attempt/$maximum)';
  }

  @override
  String syncDownloadingPercent(Object percent) {
    return 'Descargando... $percent%';
  }

  @override
  String syncDownloadingMegabytes(Object amount) {
    return 'Descargando... $amount MB';
  }

  @override
  String get syncNetworkCutRetry => 'Corte de red. Reintentando...';

  @override
  String get syncUnstableDownload =>
      'Conexión inestable. No se pudo completar la descarga.';

  @override
  String get syncInstalling => 'Instalando datos de forma segura...';

  @override
  String get syncCompleted => '¡Sincronización completada con éxito!';

  @override
  String get syncApplyFailed =>
      'Error al aplicar datos. Se restauró tu BD original.';

  @override
  String get syncServerRejected => 'El servidor rechazó la conexión.';

  @override
  String syncNetworkRetry(Object attempt) {
    return 'Pérdida de red... (Reintento $attempt)';
  }

  @override
  String get syncSenderNotFound =>
      'No se encontró el emisor. Revisa el Wi-Fi/Hotspot.';

  @override
  String get packAddAtLeastOne =>
      'Añade al menos 1 producto al pack con «Añadir producto».';

  @override
  String packInsufficientStock(Object product, Object quantity) {
    return 'No hay suficiente \"$product\" para preparar $quantity packs.';
  }

  @override
  String get databaseDeleteTitle => 'Borrar toda la base de datos';

  @override
  String get databaseDeleteDescription =>
      'Eliminará productos, packs, promociones, ventas e historial.';

  @override
  String get databaseDeleteWarning =>
      'Se eliminarán permanentemente todos los datos de esta aplicación. Esta acción no se puede deshacer.';

  @override
  String get databaseDeleteContinue => 'Continuar';

  @override
  String get databaseDeleteFinalTitle => 'Confirmación final';

  @override
  String get databaseDeleteFinalWarning =>
      '¿Confirmas que quieres borrar definitivamente toda la base de datos?';

  @override
  String get databaseDeleteConfirm => 'Borrar todo';

  @override
  String get databaseDeleteFailure => 'No se pudo borrar la base de datos.';

  @override
  String get databaseDeletedTitle => 'Base de datos borrada';

  @override
  String get databaseDeletedMessage =>
      'La base de datos está vacía. Reinicia la aplicación para continuar.';

  @override
  String get unknownDeleted => 'Desconocido o eliminado';

  @override
  String get unknownPackDeleted => 'Pack desconocido o eliminado';

  @override
  String get paymentMethodTitle => 'Método de pago';

  @override
  String get paymentCash => 'Efectivo';

  @override
  String get paymentPaypal => 'PayPal';

  @override
  String get paymentBizum => 'Bizum';

  @override
  String refundViaMethod(String method) {
    return 'Se devolverá por $method (método original)';
  }

  @override
  String get revenueByPaymentMethod => 'INGRESOS POR MÉTODO DE PAGO';

  @override
  String get paymentUnspecified => 'Sin especificar';

  @override
  String get refundMethodUnknown =>
      'Venta sin método registrado: devuelve por donde se cobró';

  @override
  String get chartFilterAll => 'Todo';

  @override
  String get chartMargin => 'MARGEN';

  @override
  String get chartTapHint => 'Toca una barra para ver su detalle';

  @override
  String get chartHistory => 'HISTORIAL';

  @override
  String get chartNoDataForFilter => 'No hay datos para este filtro.';

  @override
  String get inventoryFilterAll => 'Todos';

  @override
  String get inventoryFilterLow => 'Stock bajo';

  @override
  String get inventoryFilterOut => 'Agotados';

  @override
  String get inventoryFilterPromo => 'Con promoción';

  @override
  String inventorySummary(int products, int units, int out) {
    String _temp0 = intl.Intl.pluralLogic(
      products,
      locale: localeName,
      other: '$products productos',
      one: '1 producto',
    );
    String _temp1 = intl.Intl.pluralLogic(
      units,
      locale: localeName,
      other: '$units uds.',
      one: '1 ud.',
    );
    String _temp2 = intl.Intl.pluralLogic(
      out,
      locale: localeName,
      other: '$out agotados',
      one: '1 agotado',
    );
    return '$_temp0 · $_temp1 · $_temp2';
  }

  @override
  String get inventoryMargin => 'Margen';

  @override
  String inventoryCostMargin(String cost, String margin) {
    return 'Coste $cost · $margin';
  }

  @override
  String get invalidNumber =>
      'Introduce un número válido (ej. 12,50; máx. 9.999.999,99)';

  @override
  String get trashSlideTitle => 'Último paso';

  @override
  String get trashSlideHint =>
      'Desliza la base de datos hasta la papelera para borrarlo todo';

  @override
  String get trashSlideRelease => 'Suelta para borrar';

  @override
  String get trashSlideDrag => 'Desliza →';

  @override
  String get syncEmitHotspot => 'Emitir sin Wi‑Fi';

  @override
  String get syncEmitHotspotHint =>
      'Crea un punto de acceso temporal: no hace falta ninguna red';

  @override
  String get syncEmitSameWifi => 'Emitir por la misma red Wi‑Fi';

  @override
  String get syncHotspotStarting => 'Creando punto de acceso…';

  @override
  String syncHotspotNetwork(String ssid) {
    return 'Red: $ssid';
  }

  @override
  String syncHotspotPassword(String password) {
    return 'Contraseña: $password';
  }

  @override
  String get syncConnectingToSender =>
      'Conectando a la red del emisor… acepta el aviso de Android';

  @override
  String get syncHotspotPermissionDenied =>
      'Sin el permiso de dispositivos cercanos no se puede crear el punto de acceso.';

  @override
  String get syncHotspotLocationOff =>
      'Activa la ubicación del móvil para crear el punto de acceso.';

  @override
  String get syncHotspotIncompatible =>
      'Desactiva el punto de acceso o compartir conexión del móvil e inténtalo de nuevo.';

  @override
  String get syncHotspotUnsupported =>
      'Este móvil no puede crear el punto de acceso. Usa la opción de misma red Wi‑Fi.';

  @override
  String get syncHotspotFailed => 'No se pudo crear el punto de acceso.';

  @override
  String get syncConnectFailed =>
      'No se pudo conectar a la red del emisor. ¿Aceptaste la conexión?';

  @override
  String get syncManualConnectTitle => 'Conéctate a la red del emisor';

  @override
  String get syncManualConnectBody =>
      'Este móvil no puede conectarse solo. Ve a Ajustes › Wi‑Fi, conéctate a esta red y vuelve aquí:';

  @override
  String get syncManualConnectDone => 'Ya estoy conectado';

  @override
  String get syncOpenSettings => 'Abrir ajustes';

  @override
  String get syncInvalidQr => 'Este QR no es de KeepInventory.';

  @override
  String get syncApprovalTitle => '¿Permitir copiar tus datos?';

  @override
  String syncApprovalBody(String device) {
    return '$device quiere copiar todo tu inventario, packs, promociones y ventas.';
  }

  @override
  String syncApprovalCode(String code) {
    return 'Código: $code';
  }

  @override
  String get syncApprovalCodeHint =>
      'Permite solo si el otro móvil muestra el mismo código.';

  @override
  String get syncApprovalAllow => 'Permitir';

  @override
  String get syncApprovalDeny => 'Rechazar';

  @override
  String syncWaitingApproval(String code) {
    return 'Esperando a que el emisor acepte… Código: $code';
  }

  @override
  String get syncDeniedBySender => 'El emisor ha rechazado la solicitud.';

  @override
  String get syncApprovalTimeout => 'El emisor no respondió a tiempo.';

  @override
  String get syncRequestDenied => 'Solicitud rechazada';

  @override
  String syncRequestApproved(String device) {
    return 'Envío autorizado a $device';
  }

  @override
  String get navTutorial => 'Tutorial';

  @override
  String get navTutorialSubtitle => 'Cómo usar la app';

  @override
  String get tutorialSkip => 'Saltar';

  @override
  String get tutorialNext => 'Siguiente';

  @override
  String get tutorialBack => 'Atrás';

  @override
  String get tutorialStart => 'Empezar';

  @override
  String get tutorialWelcomeTitle => 'Bienvenido a KeepInventory';

  @override
  String get tutorialWelcomeBody =>
      'Tu inventario y tu caja en el móvil, sin conexión. Todo está en el menú lateral.';

  @override
  String get tutorialInventoryTitle => '1. Da de alta tus productos';

  @override
  String get tutorialInventoryBody =>
      'En Inventario pulsa + y pon nombre, precio, coste y unidades; verás tu margen al momento. Si quieres, agrúpalos por categorías (opcional, botón 🏷️ arriba). Para retocar, toca − / + o directamente el dato. Para cambiar varios a la vez, mantén pulsado un producto y elige Editar.';

  @override
  String get tutorialOffersTitle => '2. Ofertas y packs';

  @override
  String get tutorialOffersBody =>
      'En Ofertas crea promociones (10 % de descuento, 3 por 12 €…) y combos (camiseta + gorra = 20 €, o cualquier producto de una categoría). Se aplican solas al vender. Desde el menú ⋮ de una promoción puedes ponérsela a toda una categoría. En Packs agrupa productos con su propio precio.';

  @override
  String get tutorialSalesTitle => '3. Vende en segundos';

  @override
  String get tutorialSalesBody =>
      'En Caja toca los productos para añadirlos al carrito, pulsa COBRAR y elige cómo paga el cliente. Con la etiqueta 🏷️ de cada línea haces un descuento puntual (%, € o precio final). Si falta algo para completar un combo, el carrito te avisa: toca el aviso para ir al producto o ＋ Añadir para meterlo. Si sales de la caja, el carrito se conserva.';

  @override
  String get tutorialHistoryTitle => '4. Tickets y ferias';

  @override
  String get tutorialHistoryBody =>
      'En Tickets y ferias tienes el ticket de cada venta. Agrupa los días de una feria con el botón de feria (las ferias quedan guardadas para la próxima). Desde un ticket puedes devolver unidades y el importe se recalcula con las ofertas; las líneas con descuento manual no se devuelven. Un ticket devuelto entero queda como Reembolsado.';

  @override
  String get tutorialDashboardTitle => '5. Cuadra la caja';

  @override
  String get tutorialDashboardBody =>
      'En Inicio ves ingresos, beneficio y lo cobrado por cada método de pago. Ideal para cuadrar la caja al final del día.';

  @override
  String get tutorialDataTitle => '7. Tus datos, a salvo';

  @override
  String get tutorialDataBody =>
      'En Copias y sincronización haz copias de seguridad o pasa todo a otro móvil con un QR, sin Wi‑Fi (los dos móviles deben tener la misma versión de la app). Puedes volver a ver este tutorial desde el menú, en Ayuda.';

  @override
  String get inventorySortReset => 'Tocar para volver al orden por defecto';

  @override
  String get inventorySortTitle => 'Ordenar';

  @override
  String get inventorySortDefault => 'Por defecto';

  @override
  String get inventorySortName => 'Nombre';

  @override
  String get inventorySortUnits => 'Unidades';

  @override
  String get inventorySortPrice => 'Precio';

  @override
  String get inventorySortCost => 'Coste';

  @override
  String get promotionsTab => 'Promociones';

  @override
  String get combosTab => 'Combos';

  @override
  String get comboNewTitle => 'Nuevo combo';

  @override
  String get comboEditTitle => 'Editar combo';

  @override
  String get comboNameLabel => 'Nombre del combo';

  @override
  String get comboSlotsSection => 'Productos del combo';

  @override
  String get comboSlotAdd => 'Añadir producto';

  @override
  String get comboSlotQuantity => 'Cantidad';

  @override
  String get comboSlotNoProducts => 'Toca para elegir el producto';

  @override
  String get comboPriceLabel => 'Precio del combo';

  @override
  String comboSeparateTotal(String amount) {
    return 'Por separado $amount €';
  }

  @override
  String comboSaving(String amount) {
    return 'Ahorras $amount €';
  }

  @override
  String get comboNoSavingWarning =>
      'Este combo no ahorra nada frente a comprar por separado. ¿Guardar igualmente?';

  @override
  String get comboErrorName => 'Pon un nombre al combo';

  @override
  String get comboErrorMinSlots => 'Añade al menos 2 productos';

  @override
  String get comboErrorEmptySlot => 'Elige un producto en cada hueco';

  @override
  String comboOwnPromoWarning(String products, num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$products ya tienen promoción propia.',
      one: '$products ya tiene promoción propia.',
    );
    return '$_temp0 Dentro del combo se cobra el precio del combo y las unidades sueltas mantienen su promoción. Si prefieres que no se mezclen, quita la promoción del producto en Inventario.';
  }

  @override
  String get comboOwnPromoTitle => 'Productos con promoción';

  @override
  String comboProductInOtherCombo(String name) {
    return 'Ya está en «$name»';
  }

  @override
  String get comboProductInOtherSlot => 'Ya está en este combo';

  @override
  String get comboDeleteTitle => 'Eliminar combo';

  @override
  String comboDeleteConfirm(String name) {
    return '¿Eliminar «$name»? Las ventas anteriores no cambian.';
  }

  @override
  String get comboSaved => 'Combo guardado';

  @override
  String get comboDeleted => 'Combo eliminado';

  @override
  String get combosEmpty =>
      'Sin combos. Crea uno para vender conjuntos a precio fijo sin preparar packs.';

  @override
  String get comboBadge => 'Combo';

  @override
  String comboCartTitle(String name) {
    return 'Combo · $name';
  }

  @override
  String comboRefundBreaks(String name) {
    return 'Esto rompe el combo «$name»: lo que queda se cobra a precio normal';
  }

  @override
  String get comboRefundWhole => 'Devolver combo';

  @override
  String comboCount(int count) {
    return '×$count';
  }

  @override
  String get comboNoSavingTitle => 'El combo no ahorra';

  @override
  String productFormMargin(String amount, String percent) {
    return 'Margen por unidad: $amount € ($percent)';
  }

  @override
  String productFormLoss(String amount) {
    return 'Vendes a pérdidas: $amount € por unidad';
  }

  @override
  String get promotionTypeBundle => 'Lote a precio fijo';

  @override
  String get promotionTypePercent => 'Descuento';

  @override
  String promotionPreviewBundle(int count, String price) {
    return 'Llevando $count unidades, pagan $price € en total';
  }

  @override
  String promotionPreviewPercent(int count, String percent) {
    return 'Desde $count unidades, $percent de descuento en cada una';
  }

  @override
  String promotionAutoNameBundle(int count, String price) {
    return '$count por $price €';
  }

  @override
  String promotionAutoNamePercent(int count, String percent) {
    return '−$percent desde $count uds';
  }

  @override
  String packSeparatePrice(String amount) {
    return 'Por separado $amount €';
  }

  @override
  String get packAddProductButton => 'Añadir producto';

  @override
  String get productPickerTitle => 'Elige un producto';

  @override
  String get fairSearchOrCreate => 'Busca o escribe una feria nueva';

  @override
  String fairCreate(String name) {
    return 'Crear «$name»';
  }

  @override
  String get fairRemove => 'Quitar feria';

  @override
  String get fairCurrent => 'Actual';

  @override
  String drawerMadeBy(String name) {
    return 'Hecho con ❤️ por $name';
  }

  @override
  String get drawerFreeApp =>
      'KeepInventory es gratis. Si te ayuda en tus ferias, puedes apoyar el proyecto.';

  @override
  String get drawerDonate => 'Invítame a un café';

  @override
  String get drawerSourceCode => 'Código en GitHub';

  @override
  String get linkOpenError => 'No se pudo abrir el enlace';

  @override
  String get versionMismatchTitle => 'Versiones distintas';

  @override
  String backupVersionMismatch(String backup, String app) {
    return 'Este backup es de la versión $backup y la app está en la $app. Para restaurarlo, usa la misma versión de la app. No se ha cambiado nada.';
  }

  @override
  String get backupVersionUnknownTitle => 'Backup de una versión anterior';

  @override
  String backupVersionUnknown(String app) {
    return 'Este backup se hizo con una versión anterior a la 1.14.1 y no se puede comprobar si coincide con la tuya ($app). Si lo restauras, la app intentará adaptarlo. ¿Restaurar igualmente?';
  }

  @override
  String get backupRestoreAnyway => 'Restaurar igualmente';

  @override
  String get backupNotRestored => 'No se ha restaurado el backup';

  @override
  String syncVersionMismatch(String other, String mine) {
    return 'El otro móvil tiene la versión $other y este la $mine. Actualiza los dos a la misma versión para sincronizar.';
  }

  @override
  String get syncVersionUnknown =>
      'El otro móvil tiene una versión anterior a la 1.14.1. Actualiza los dos a la misma versión para sincronizar.';

  @override
  String get understood => 'Entendido';

  @override
  String get fairDeleteTitle => 'Eliminar feria';

  @override
  String fairDeleteConfirmUsed(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '«$name» tiene $count tickets. Se quitarán de la feria (los tickets no se borran). ¿Eliminar la feria de la lista?',
      one:
          '«$name» tiene 1 ticket. Se quitará de la feria (no se borra). ¿Eliminar la feria de la lista?',
    );
    return '$_temp0';
  }

  @override
  String fairDeleteConfirmEmpty(String name) {
    return '¿Eliminar «$name» de la lista de ferias?';
  }

  @override
  String get fairDeleted => 'Feria eliminada';

  @override
  String get comboAddMissing => 'Añadir';

  @override
  String comboMissingShort(String slots) {
    return 'falta $slots';
  }

  @override
  String get productCategory => 'Categoría';

  @override
  String get categoryNone => 'Sin categoría';

  @override
  String get categoryPickTitle => 'Categoría del producto';

  @override
  String get categorySearchOrCreate => 'Busca o escribe una categoría nueva';

  @override
  String categoryCreate(String name) {
    return 'Crear «$name»';
  }

  @override
  String get categoryRemove => 'Quitar categoría';

  @override
  String get categoryDeleteTitle => 'Eliminar categoría';

  @override
  String categoryDeleteConfirmUsed(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '«$name» tiene $count productos. Se quedarán sin categoría (no se borran) y se quitará de los combos que la usen. ¿Eliminar la categoría?',
      one:
          '«$name» tiene 1 producto. Se quedará sin categoría (no se borra) y se quitará de los combos que la usen. ¿Eliminar la categoría?',
    );
    return '$_temp0';
  }

  @override
  String categoryDeleteConfirmEmpty(String name) {
    return '¿Eliminar «$name» de la lista de categorías?';
  }

  @override
  String get categoryDeleted => 'Categoría eliminada';

  @override
  String get categoryAll => 'Todas';

  @override
  String comboSlotAnyOf(String name) {
    return 'Cualquiera de «$name»';
  }

  @override
  String get comboSlotCategories => 'Categorías (cualquier producto de…)';

  @override
  String get comboSlotProducts => 'Productos';

  @override
  String get tableCategory => 'CATEGORÍA';

  @override
  String get promotionApplyToCategory => 'Aplicar a una categoría…';

  @override
  String promotionAppliedToCategory(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Promoción aplicada a $count productos de «$name»',
      one: 'Promoción aplicada a 1 producto de «$name»',
      zero: '«$name» no tiene productos',
    );
    return '$_temp0';
  }

  @override
  String packCanAssemble(int count) {
    return 'Te da para hacer $count más';
  }

  @override
  String get packCannotAssemble => 'No te da para hacer otro';

  @override
  String packComponentStock(int count) {
    return 'quedan $count';
  }

  @override
  String get comboSlotNoCategories =>
      'Aún no tienes categorías. Créalas desde el producto (Inventario → producto → Categoría) para elegir «cualquier producto de…».';

  @override
  String get comboSlotEmptyCategory => 'Sin productos todavía';

  @override
  String get categoriesTitle => 'Categorías';

  @override
  String get categoryNew => 'Nueva categoría';

  @override
  String get categoryRename => 'Renombrar categoría';

  @override
  String get categoryNameLabel => 'Nombre de la categoría';

  @override
  String get categoryNameTaken => 'Ya existe una categoría con ese nombre';

  @override
  String categoryProductsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count productos',
      one: '1 producto',
      zero: 'Sin productos',
    );
    return '$_temp0';
  }

  @override
  String get categoriesEmpty =>
      'Sin categorías. Crea una para agrupar productos (p. ej. Camisetas, Tazas). Son opcionales.';

  @override
  String categoryProductsTitle(String name) {
    return 'Productos de «$name»';
  }

  @override
  String get categoryUpdated => 'Categoría actualizada';

  @override
  String categoryInOther(String name) {
    return 'Ahora en «$name»';
  }

  @override
  String get navInventorySubtitle => 'Productos y categorías';

  @override
  String get navPromotionsSubtitle => 'Promociones y combos';

  @override
  String get navHistorySubtitle => 'Historial y devoluciones';

  @override
  String get navSectionSell => 'VENTA';

  @override
  String get navSectionCatalog => 'CATÁLOGO';

  @override
  String get navSectionData => 'DATOS';

  @override
  String get navSectionApp => 'APLICACIÓN';

  @override
  String get edit => 'Editar';

  @override
  String promotionProductsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se aplica a $count productos',
      one: 'Se aplica a 1 producto',
      zero: 'Aún no se aplica a ningún producto',
    );
    return '$_temp0';
  }

  @override
  String get promotionApplyConfirmTitle => 'Aplicar promoción';

  @override
  String promotionApplyConfirm(int count, String promo, String category) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '¿Poner «$promo» a los $count productos de «$category»? Después puedes cambiar cualquiera por separado.',
      one:
          '¿Poner «$promo» al producto de «$category»? Después puedes cambiarlo por separado.',
      zero:
          '«$category» no tiene productos todavía. ¿Aplicar «$promo» igualmente?',
    );
    return '$_temp0';
  }

  @override
  String get apply => 'Aplicar';

  @override
  String promotionRefundBreaks(String promo) {
    return 'Esta devolución deshace la oferta «$promo»: lo que se queda el cliente vuelve a precio normal, por eso se devuelve menos.';
  }

  @override
  String saleRegistered(String id, String amount, String method) {
    return 'Venta #$id registrada · $amount € · $method';
  }

  @override
  String stockLastUnit(String name) {
    return 'Última unidad de $name';
  }

  @override
  String cartStockLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $count en stock',
      one: 'Queda 1 en stock',
    );
    return '$_temp0';
  }

  @override
  String get cartStockOut => 'Se agota con esta venta';

  @override
  String promotionAssignTitle(String promo) {
    return '¿A qué productos aplicas «$promo»?';
  }

  @override
  String get promotionAssignCategory => 'A todos los de una categoría';

  @override
  String get promotionAssignProducts => 'Elegir productos…';

  @override
  String get promotionAssignLater => 'Más tarde';

  @override
  String promotionAppliedToProducts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Promoción aplicada a $count productos',
      one: 'Promoción aplicada a 1 producto',
      zero: 'La promoción ya no se aplica a ningún producto',
    );
    return '$_temp0';
  }

  @override
  String get productsPickTitle => 'Elige productos';

  @override
  String get drawerStartHint => '¡Empieza añadiendo productos!';

  @override
  String get inventoryAddFirst => 'Añadir producto';

  @override
  String ticketRefundLine(String amount, String when) {
    return 'Devuelto $amount € · $when';
  }

  @override
  String comboSavingUpTo(String amount) {
    return 'Ahorras hasta $amount €';
  }

  @override
  String get categoryChooseTitle => 'Elige una categoría';

  @override
  String get databaseExportFirst => 'Hacer una copia antes';

  @override
  String get salesAdjustTotal => 'Ajustar total';

  @override
  String get salesAgreedTotal => 'Total acordado';

  @override
  String get salesCartAdjustmentHint =>
      'El ajuste se reparte entre todos los artículos. Si cambias lo que hay en el carrito, el total acordado se quita.';

  @override
  String get salesResetTotalAdjustment => 'Quitar ajuste';

  @override
  String get salesInvalidAgreedTotal =>
      'Introduce un total válido igual o superior a cero.';

  @override
  String salesRefundOriginalUnitPrice(String amount) {
    return 'Precio original: $amount €/ud';
  }

  @override
  String inventoryInPacks(int count) {
    return '+$count en pack';
  }

  @override
  String get promotionPickTitle => 'Promoción del producto';

  @override
  String get promotionRemove => 'Quitar promoción';

  @override
  String get backupAutoSectionTitle => 'COPIA AUTOMÁTICA EN EL MÓVIL';

  @override
  String get backupAutoTitle => 'Copia diaria a las 00:00';

  @override
  String get backupAutoSubtitle =>
      'Se guarda en Documentos/KeepInventory y se conservan 7 días';

  @override
  String backupLastCopy(String date, String size) {
    return 'Última copia: $date · $size';
  }

  @override
  String get backupNoCopyYet => 'Todavía no hay copias';

  @override
  String get backupPendingChanges => 'Cambios sin copiar';

  @override
  String get backupNowTitle => 'Hacer copia de seguridad';

  @override
  String get backupNowDone => 'Copia guardada';

  @override
  String get backupNowUnchanged => 'No hay cambios desde la última copia';

  @override
  String get backupNowEmpty => 'No hay datos que copiar todavía';

  @override
  String get backupNowFailed => 'No se pudo guardar la copia';

  @override
  String backupFailuresWarning(int count) {
    return 'La copia automática ha fallado $count veces seguidas';
  }

  @override
  String get backupPermissionTitle => 'Permiso de archivos';

  @override
  String get backupPermissionExplain =>
      'Para que la copia sobreviva a una desinstalación se guarda en Documentos/KeepInventory. Solo usamos esa carpeta. En Ajustes activa «Permitir gestión de todos los archivos» y vuelve.';

  @override
  String get backupPermissionContinue => 'Continuar';

  @override
  String get backupPermissionDeniedTitle => 'Sin permiso de archivos';

  @override
  String get backupPermissionDeniedBody =>
      'Sin este permiso la copia solo se guarda dentro de la app y se borra si la desinstalas. Puedes darlo ahora en Ajustes.';

  @override
  String get backupOpenSettings => 'Abrir ajustes';

  @override
  String get backupAcceptRisk => 'Entiendo los riesgos';

  @override
  String get backupStepsWarning =>
      'La copia no sobrevivirá a una desinstalación: falta dar el permiso de archivos';

  @override
  String get backupCompleteSteps => 'Completar';

  @override
  String get backupRestoreLocalTitle => 'Restaurar copia del móvil';

  @override
  String get backupRestoreLocalSubtitle =>
      'Elige una de las copias guardadas en este móvil';

  @override
  String get backupLocalListTitle => 'Copias en este móvil';

  @override
  String get backupBeforeRestoreLabel => 'Antes de restaurar';

  @override
  String backupSummary(int products, int sales) {
    String _temp0 = intl.Intl.pluralLogic(
      products,
      locale: localeName,
      other: '$products productos',
      one: '1 producto',
    );
    String _temp1 = intl.Intl.pluralLogic(
      sales,
      locale: localeName,
      other: '$sales ventas',
      one: '1 venta',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get backupRestoreConfirmTitle => '¿Restaurar esta copia?';

  @override
  String backupRestoreConfirmBody(int products, int sales, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      products,
      locale: localeName,
      other: '$products productos',
      one: '1 producto',
    );
    String _temp1 = intl.Intl.pluralLogic(
      sales,
      locale: localeName,
      other: '$sales ventas',
      one: '1 venta',
    );
    return 'Se sustituirán los datos de este móvil por la copia del $date ($_temp0, $_temp1). Antes se guardará una copia de tus datos actuales.';
  }

  @override
  String backupRestoreOlderVersion(String version) {
    return 'Esta copia es de la versión $version: se actualizará al restaurarla.';
  }

  @override
  String get backupRestoreConfirmButton => 'Sustituir datos';

  @override
  String get backupRestoreInvalid =>
      'La copia está dañada o no es de KeepInventory';

  @override
  String get backupRestoreNewer =>
      'La copia es de una versión más nueva de la app. Actualiza KeepInventory e inténtalo de nuevo.';

  @override
  String get backupNoCopies => 'No hay copias en este móvil';

  @override
  String get driveSectionTitle => 'GOOGLE DRIVE';

  @override
  String get driveNotConfiguredTitle => 'Google Drive pendiente de configurar';

  @override
  String get driveNotConfiguredBody =>
      'Pendiente de configurar en esta versión de la app.';

  @override
  String get driveSignIn => 'Iniciar sesión con Google';

  @override
  String get driveSignOut => 'Cerrar sesión';

  @override
  String get driveUploadTitle => 'Subir copia ahora';

  @override
  String driveLastUpload(String date) {
    return 'Última subida: $date. Cada subida sobrescribe la anterior.';
  }

  @override
  String get driveNeverUploaded => 'Aún no has subido ninguna copia';

  @override
  String get driveUnsavedWarning =>
      'Hay cambios sin subir. Guarda una copia en Drive.';

  @override
  String get driveUploadDone => 'Copia subida a Drive';

  @override
  String get driveRestoreTitle => 'Restaurar desde Drive';

  @override
  String driveRestoreSubtitle(String date) {
    return 'Copia del $date';
  }

  @override
  String get driveNoBackups => 'Aún no hay copia en esta cuenta';

  @override
  String get driveErrorOffline =>
      'Sin conexión. Tus datos locales no han cambiado.';

  @override
  String get driveErrorGeneric => 'No se pudo completar la operación con Drive';

  @override
  String get driveSignInCancelled => 'Inicio de sesión cancelado';

  @override
  String get firstRunTitle => '¿Tienes una copia de este móvil?';

  @override
  String get firstRunBody =>
      'Si ya usabas KeepInventory, recupera tus datos. Si no, empieza desde cero.';

  @override
  String get firstRunSearchLocal => 'Buscar copia en este móvil';

  @override
  String get firstRunPermissionHint =>
      'Para encontrar tus copias hace falta el permiso de archivos.';

  @override
  String get firstRunNoCopies => 'No encontramos copias en este móvil.';

  @override
  String get firstRunLatestCopy => 'Copia más reciente';

  @override
  String get firstRunRestore => 'Restaurar copia';

  @override
  String get firstRunChooseFile => 'Elegir otro archivo';

  @override
  String get firstRunFromDrive => 'Restaurar desde Google Drive';

  @override
  String get firstRunStartFresh => 'Empezar desde cero';

  @override
  String get backupReminderTitle => 'Tienes cambios sin copiar';

  @override
  String get backupReminderNever =>
      'Todavía no hay ninguna copia de seguridad.';

  @override
  String backupReminderLast(String date) {
    return 'Última copia: $date.';
  }

  @override
  String get backupReminderLater => 'Más tarde';

  @override
  String get tutorialBackupTitle => 'Copias de seguridad';

  @override
  String get tutorialBackupBody =>
      'Activa la copia diaria. Si desinstalas la app se borran los datos del móvil; la copia local solo sobrevive si das permiso de archivos. Para más seguridad, sube una copia a Drive.';

  @override
  String get tutorialBackupAction => 'Activar copia diaria';

  @override
  String get databaseDeleteKeepsBackups =>
      'Las copias guardadas en el móvil y en Drive no se borran.';

  @override
  String get driveRestoreHint =>
      'Sustituye los datos de este móvil por la copia de Drive';

  @override
  String get backupStatusSafeTitle => 'Datos protegidos';

  @override
  String get backupStatusSafeBody =>
      'La última copia incluye todos tus cambios.';

  @override
  String get backupStatusPendingTitle => 'Cambios sin copiar';

  @override
  String get backupStatusPendingBody =>
      'Has hecho cambios desde la última copia.';

  @override
  String get backupStatusNoneTitle => 'Sin copias todavía';

  @override
  String get backupStatusNoneBody => 'Activa la copia diaria o haz una ahora.';

  @override
  String get backupStatusPhone => 'En el móvil';

  @override
  String get backupStatusDrive => 'En Drive';

  @override
  String get backupStatusNever => 'Nunca';

  @override
  String get backupAutoSubtitleShort =>
      'Documentos/KeepInventory · últimos 7 días';

  @override
  String backupLocalCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count copias guardadas',
      one: '1 copia guardada',
    );
    return '$_temp0';
  }

  @override
  String get driveSignInSubtitle =>
      'Guarda una copia privada en tu Google Drive';

  @override
  String get driveConnectedAs => 'Conectado como';

  @override
  String get dataMoreSection => 'Más opciones';

  @override
  String get dataDangerSection => 'Zona peligrosa';

  @override
  String get syncByQrShort => 'Pasa todo a otro móvil cercano con un QR';

  @override
  String get exportBackupShort => 'Guarda un archivo donde quieras';

  @override
  String get restoreBackupShort => 'Carga un archivo de copia';

  @override
  String get dataSyncSection => 'Pasar a otro móvil';

  @override
  String get dataBackupSection => 'Copia de seguridad';

  @override
  String get backupRestoreTitle => 'Restaurar copia';

  @override
  String get backupRestoreSources => 'Del móvil, de Drive o de un archivo';

  @override
  String get backupRestoreFromDrive => 'Desde Google Drive';

  @override
  String get backupRestoreFromDriveHint => 'La copia guardada en tu Drive';

  @override
  String get backupRestoreChooseFile => 'Elegir otro archivo…';

  @override
  String get backupRestoreChooseFileHint =>
      'Una copia que te hayan pasado o desde el PC';

  @override
  String get backupShare => 'Compartir copia';

  @override
  String get backupOperationUploading => 'Subiendo copia a Google Drive…';

  @override
  String get backupOperationDownloading => 'Descargando copia de Google Drive…';

  @override
  String get backupOperationRestoring => 'Restaurando la copia…';

  @override
  String get backupLocalManualTitle => 'Guardar copia en este móvil';

  @override
  String get backupLocalManualSubtitle =>
      'Solo es una copia local; no se sube a Google Drive.';

  @override
  String get backupLocalSectionTitle => 'Copias locales';

  @override
  String get backupRestoreChooseAction => 'Elegir copia para restaurar';

  @override
  String get backupLocalAndDriveDone =>
      'Copia guardada en el móvil y en Google Drive.';

  @override
  String get backupLocalOnlyOffline =>
      'Copia guardada en el móvil. Sin conexión; no se pudo guardar en Google Drive.';

  @override
  String get backupLocalOnlyNotConnected =>
      'Copia guardada en el móvil. Conecta Google Drive para guardar también allí.';

  @override
  String get backupLocalDriveFailed =>
      'Copia guardada en el móvil, pero no se pudo guardar en Google Drive.';

  @override
  String get backupDriveChecking => 'Comprobando copia de Drive…';

  @override
  String get backupDriveStatusUnavailable => 'No se pudo consultar Drive';

  @override
  String get backupDriveNoBackup => 'No hay ninguna copia en Drive';

  @override
  String get backupDriveNotConnected => 'Sin conectar';

  @override
  String get saleFailed =>
      'No se pudo registrar la venta. El carrito se ha conservado; inténtalo de nuevo.';

  @override
  String deleteProductConfirmNamed(String name) {
    return '¿Eliminar «$name»? Su stock pasará a 0 y dejará de aparecer en el inventario; las ventas ya hechas se conservan.';
  }

  @override
  String get salesAgreedTotalTooHigh =>
      'El total acordado no puede ser más del doble del carrito. Revisa el importe.';

  @override
  String get salesLeaveCartTitle => '¿Salir sin cobrar?';

  @override
  String get salesLeaveCartBody =>
      'Hay artículos en el carrito. Si sales, se perderán.';

  @override
  String get salesLeaveCartStay => 'Seguir aquí';

  @override
  String get salesLeaveCartExit => 'Salir';

  @override
  String get discardChangesTitle => '¿Descartar cambios?';

  @override
  String get discardChangesBody =>
      'Has escrito datos que se perderán si sales ahora.';

  @override
  String get discardChangesStay => 'Seguir editando';

  @override
  String get discardChangesLeave => 'Descartar';

  @override
  String get refundFullTicketNote =>
      'Al devolver todo el ticket queda en el historial como reembolsado, con total 0 €, y deja de contar en los totales.';

  @override
  String lineDiscountTitle(String name) {
    return 'Descuento · $name';
  }

  @override
  String get lineDiscountModePercent => '%';

  @override
  String get lineDiscountModeAmount => '€';

  @override
  String get lineDiscountModeFinal => 'Precio final';

  @override
  String get lineDiscountPercentLabel => 'Descuento';

  @override
  String get lineDiscountAmountLabel => 'Descuento';

  @override
  String get lineDiscountFinalLabel => 'Precio final de la línea';

  @override
  String lineDiscountLineInfo(int qty, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      qty,
      locale: localeName,
      other: '$qty uds.',
      one: '1 ud.',
    );
    return 'Se aplica al total de la línea ($_temp0): $total €';
  }

  @override
  String get lineDiscountBefore => 'Antes';

  @override
  String get lineDiscountAfter => 'Ahora';

  @override
  String get lineDiscountApply => 'Aplicar';

  @override
  String get lineDiscountRemove => 'Quitar descuento';

  @override
  String get lineDiscountErrorPercent =>
      'Introduce un porcentaje entre 0 y 100';

  @override
  String lineDiscountErrorAmount(String max) {
    return 'No puede superar $max €';
  }

  @override
  String lineDiscountErrorFinal(String max) {
    return 'Debe ser menor que $max €';
  }

  @override
  String get lineDiscountFreeLine => 'La línea quedará a 0 €';

  @override
  String lineDiscountTag(String value) {
    return 'Descuento $value';
  }

  @override
  String get lineDiscountBlocked =>
      'Todas las unidades de esta línea entran en una promoción activa o van en un combo: manda la oferta y no admite descuento manual.';

  @override
  String lineDiscountDroppedByPromo(String name) {
    return '$name: se ha activado una promoción o un combo y se quita el descuento manual.';
  }

  @override
  String get lineDiscountClearTitle => '¿Quitar los descuentos de línea?';

  @override
  String lineDiscountClearBody(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Se quitarán $count descuentos de línea (−$amount €) para fijar el total acordado.',
      one:
          'Se quitará 1 descuento de línea (−$amount €) para fijar el total acordado.',
    );
    return '$_temp0';
  }

  @override
  String get lineDiscountClearConfirm => 'Quitar y fijar total';

  @override
  String get agreedTotalClearTitle => '¿Quitar el total acordado?';

  @override
  String get agreedTotalClearBody =>
      'Hay un total acordado en el carrito. Si aplicas un descuento de línea, se quitará.';

  @override
  String get agreedTotalClearConfirm => 'Quitar y aplicar';

  @override
  String cartSavings(String amount) {
    return 'Ahorro −$amount €';
  }

  @override
  String saleStockChanged(String name) {
    return 'El stock de «$name» ha cambiado y ya no alcanza. Revisa el carrito.';
  }

  @override
  String get ticketFullyRefunded => 'Reembolsado';

  @override
  String get agreedTotalResetByChange =>
      'Se quitó el total acordado porque cambió el carrito.';

  @override
  String get navHistoryChanges => 'Historial de cambios';

  @override
  String get navHistoryChangesSubtitle => 'Qué cambiaste y cuándo';

  @override
  String get historyTitle => 'Historial de cambios';

  @override
  String get historyEmptyTitle => 'Aún no hay cambios';

  @override
  String get historyEmptyMessage =>
      'Aquí verás los cambios que hagas en productos, categorías, packs, promociones y combos.';

  @override
  String get changesNoResults => 'Ningún cambio coincide con los filtros';

  @override
  String get changesClearFilters => 'Quitar filtros';

  @override
  String get changesSearchHint => 'Buscar en el historial';

  @override
  String get historyEntityAll => 'Todo';

  @override
  String get historyEntityProducts => 'Productos';

  @override
  String get historyEntityCategories => 'Categorías';

  @override
  String get historyEntityPacks => 'Packs';

  @override
  String get historyEntityPromotions => 'Promociones';

  @override
  String get historyEntityCombos => 'Combos';

  @override
  String get historyKindProduct => 'Producto';

  @override
  String get historyKindCategory => 'Categoría';

  @override
  String get historyKindPack => 'Pack';

  @override
  String get historyKindPromotion => 'Promoción';

  @override
  String get historyKindCombo => 'Combo';

  @override
  String get historyActionAll => 'Todas';

  @override
  String get historyActionCreated => 'Creado';

  @override
  String get historyActionEdited => 'Editado';

  @override
  String get historyActionDeleted => 'Eliminado';

  @override
  String get historyDateAny => 'Cualquier fecha';

  @override
  String get historyDateToday => 'Hoy';

  @override
  String get historyDateYesterday => 'Ayer';

  @override
  String get historyDateWeek => 'Últimos 7 días';

  @override
  String get historyDateMonth => 'Últimos 30 días';

  @override
  String get historyFieldName => 'Nombre';

  @override
  String get historyFieldPrice => 'Precio';

  @override
  String get historyFieldCost => 'Coste';

  @override
  String get historyFieldCategory => 'Categoría';

  @override
  String get historyFieldPromotion => 'Promoción';

  @override
  String get historyFieldImage => 'Imagen';

  @override
  String get historyFieldItems => 'Componentes';

  @override
  String get historyFieldSlots => 'Huecos';

  @override
  String get historyFieldType => 'Tipo';

  @override
  String get historyFieldThreshold => 'Unidades mínimas';

  @override
  String get historyFieldDiscount => 'Descuento';

  @override
  String get historyImageYes => 'Con imagen';

  @override
  String get historyImageNo => 'Sin imagen';

  @override
  String get historyNone => 'Ninguna';

  @override
  String get historyPromoTypePercent => 'Porcentaje';

  @override
  String get historyPromoTypeBundle => 'Precio fijo por lote';

  @override
  String historyMoreChanges(int count) {
    return '+$count más';
  }

  @override
  String historyChangeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cambios',
      one: '1 cambio',
    );
    return '$_temp0';
  }

  @override
  String get historyBefore => 'Antes';

  @override
  String get historyAfter => 'Después';

  @override
  String historyOperation(int count) {
    return 'Parte de una operación con $count cambios';
  }

  @override
  String get historyUndone => 'Deshecho';

  @override
  String get close => 'Cerrar';

  @override
  String get inventorySelectTooltip => 'Seleccionar varios';

  @override
  String inventorySelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seleccionados',
      one: '1 seleccionado',
    );
    return '$_temp0';
  }

  @override
  String get inventorySelectAll => 'Seleccionar todo';

  @override
  String get inventoryBulkEdit => 'Editar seleccionados';

  @override
  String get inventoryBulkDelete => 'Eliminar seleccionados';

  @override
  String get inventoryExitSelection => 'Salir de la selección';

  @override
  String bulkEditTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Editar $count productos',
      one: 'Editar 1 producto',
    );
    return '$_temp0';
  }

  @override
  String get bulkEditApply => 'Aplicar';

  @override
  String get bulkEditHint =>
      'Solo se cambia lo que elijas; el resto queda como está. El stock no se toca.';

  @override
  String get bulkKeep => 'No cambiar';

  @override
  String get bulkSet => 'Fijar';

  @override
  String get bulkPercent => '± %';

  @override
  String get bulkAmount => '± €';

  @override
  String get bulkHelpSet => 'El mismo valor para todos.';

  @override
  String get bulkHelpPercent =>
      'Positivo sube, negativo baja (−10 baja un 10 %).';

  @override
  String get bulkHelpAmount => 'Positivo sube, negativo baja (−2 baja 2 €).';

  @override
  String bulkUpdated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count productos actualizados',
      one: '1 producto actualizado',
    );
    return '$_temp0';
  }

  @override
  String bulkDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '¿Eliminar $count productos?',
      one: '¿Eliminar 1 producto?',
    );
    return '$_temp0';
  }

  @override
  String get bulkDeleteBody =>
      'Su stock pasará a 0 y dejarán de aparecer en el inventario; las ventas ya hechas se conservan.';

  @override
  String bulkDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count productos eliminados',
      one: '1 producto eliminado',
    );
    return '$_temp0';
  }

  @override
  String get bulkKeepShort => 'Igual';

  @override
  String lineDiscountUncoveredInfo(int qty, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      qty,
      locale: localeName,
      other: 'Se aplica a las $qty unidades fuera de la promoción: $total €',
      one: 'Se aplica a la unidad fuera de la promoción: $total €',
    );
    return '$_temp0';
  }

  @override
  String get refundBlockedManualDiscount =>
      'Con descuento manual · no se pueden devolver';

  @override
  String get tutorialChangesTitle => '6. Qué has cambiado';

  @override
  String get tutorialChangesBody =>
      'En Datos → Historial de cambios ves lo que has modificado en productos, categorías, packs, promociones y combos, con su antes y después. Busca y filtra por tipo, acción o fecha. Por ahora es solo para consultar: el stock y las ventas no aparecen.';

  @override
  String get coachSkip => 'Saltar';

  @override
  String get coachNext => 'Siguiente';

  @override
  String get coachDone => 'Entendido';

  @override
  String coachStepCount(int current, int total) {
    return '$current de $total';
  }

  @override
  String get coachHelpTooltip => 'Guía de esta pantalla';

  @override
  String get coachInventoryEmptyTitle => 'Crea tu primer producto';

  @override
  String get coachInventoryEmptyText =>
      'Pulsa ＋ y añade el que más vendes, por ejemplo: nombre, precio, coste y unidades. Verás tu margen al momento.';

  @override
  String get coachInventoryAdd =>
      'Añade productos nuevos con ＋: nombre, precio, coste y unidades. Verás tu margen al momento.';

  @override
  String get coachInventoryFilters =>
      'Filtra para ver qué está bajo de stock, agotado, con promoción o de una categoría.';

  @override
  String get coachInventorySelect =>
      'Marca varios productos para cambiarles la categoría, la promoción, el precio o el coste de una vez.';

  @override
  String get coachSalesEmptyTitle => 'Aún no tienes productos';

  @override
  String get coachSalesEmptyText =>
      'Para vender, primero crea tus productos en Inventario. Empieza con uno de prueba: con nombre y precio basta.';

  @override
  String get coachSalesTabs =>
      'Aquí eliges qué vender: productos sueltos o packs. Toca uno para añadirlo al carrito.';

  @override
  String get coachSalesCatalog =>
      'Busca por nombre o filtra por categoría para encontrar rápido lo que pide el cliente.';

  @override
  String get coachSalesTotal =>
      'Aquí ves el total. En el carrito puedes ajustar el descuento de una línea o pactar un total, y pulsar Cobrar.';

  @override
  String get coachPromosEmptyTitle => 'Crea tu primera oferta';

  @override
  String get coachPromosEmptyText =>
      'Con ＋ creas una promoción (por ejemplo «3 por 15 €» o «−10 % desde 2 unidades») o un combo. Prueba con una tuya y luego aplícala a un producto.';

  @override
  String get coachPromosAdd =>
      'Con ＋ creas promociones (descuento por unidades o por porcentaje) y combos. Después las aplicas a productos o categorías desde cada oferta.';

  @override
  String get coachPacksEmptyTitle => 'Crea tu primer pack';

  @override
  String get coachPacksEmptyText =>
      'Un pack junta varios productos a un precio único. Con ＋ crea uno tuyo: elige los productos y ponle precio.';

  @override
  String get coachPacksAdd =>
      'Con ＋ creas un pack: varios productos a un precio único. Su stock se calcula solo a partir de los productos.';

  @override
  String get coachTicketsEmptyTitle => 'Aún no hay tickets';

  @override
  String get coachTicketsEmptyText =>
      'Cada venta que cobres en Caja quedará aquí. Haz una venta de prueba para verla.';

  @override
  String get coachTicketsSearch =>
      'Busca entre tus ventas. Toca un ticket para ver su detalle, devolver artículos o asignarlo a una feria.';

  @override
  String get coachHistoryFilters =>
      'Busca y filtra por tipo o fecha para encontrar un cambio concreto.';

  @override
  String get coachHistoryEntry =>
      'Aquí queda cada cambio que haces en productos, categorías, ofertas y packs. Toca uno para ver qué había antes y qué hay ahora.';

  @override
  String get coachDataSync =>
      'Pasa tus datos a otro móvil por Wi‑Fi o punto de acceso, sin cables: escanea un QR y el otro móvil lo aprueba.';

  @override
  String get coachDataBackup =>
      'Activa la copia diaria y se hará sola. Aquí ves la última copia y puedes restaurar una desde el móvil, Drive o un archivo.';

  @override
  String get tutorialGuidesTitle => 'Cada pantalla te guía';

  @override
  String get tutorialGuidesBody =>
      'La primera vez que abras cada pantalla verás una pequeña guía que ilumina lo importante. Crea tus propios productos de prueba para practicar. Puedes repetir cualquier guía con el icono ? de la barra superior.';

  @override
  String get navGuides => 'Guías de cada pantalla';

  @override
  String get navGuidesSubtitle => 'Volver a ver los mini tutoriales';

  @override
  String get navGuidesReset =>
      'Las guías volverán a salir al abrir cada pantalla.';

  @override
  String get railExpand => 'Mostrar nombres del menú';

  @override
  String get railCollapse => 'Plegar el menú a iconos';

  @override
  String get ticketSelectPrompt => 'Elige un ticket para ver su detalle';

  @override
  String get dashboardRecentTickets => 'Últimos tickets';

  @override
  String get dashboardLowStock => 'Stock bajo';

  @override
  String get dashboardNoTicketsYet => 'Aún no hay ventas';

  @override
  String get dashboardAllStocked => 'Todo el stock está bien';

  @override
  String dashboardUnitsLeft(int count) {
    return '$count uds.';
  }

  @override
  String get refundAll => 'Devolver todo';

  @override
  String deleteProductUsedIn(String names) {
    return 'Este producto está en: $names. Al borrarlo se quitará de ahí y esos packs o combos podrían quedar incompletos.';
  }

  @override
  String get coachDashMain =>
      'Tu caja general: lo cobrado en todas las ferias y ventas directas, con las devoluciones ya descontadas.';

  @override
  String get coachDashMetrics =>
      'Arriba, lo de hoy: ventas y tickets. Debajo, el coste de tu stock, lo que valdría vendiéndolo todo, tu beneficio neto real acumulado y lo que toca reponer. Toca una tarjeta para ver qué significa.';

  @override
  String get coachDashChart =>
      'Toca aquí para ver el balance por ferias y días en un gráfico de barras.';

  @override
  String get coachDashPrivacy =>
      'Con el ojo ocultas los importes por si hay clientes mirando. Vuelve a tocarlo para verlos.';

  @override
  String get coachCatEmptyTitle => 'Crea tu primera categoría';

  @override
  String get coachCatEmptyText =>
      'Las categorías agrupan tus productos (por ejemplo «Camisetas» o «Tazas») y sirven para filtrar y aplicar ofertas. Crea una tuya con este botón.';

  @override
  String get coachCatAdd => 'Con este botón creas más categorías.';

  @override
  String get coachCatCard =>
      'Toca una categoría para elegir qué productos lleva; con el lápiz la renombras y con la papelera la borras.';

  @override
  String get coachSyncSend =>
      'Móvil que envía: pulsa aquí y aparece un QR. No hacen falta cables ni una Wi‑Fi compartida.';

  @override
  String get coachSyncReceive =>
      'Móvil que recibe: escanea ese QR. El otro móvil tiene que aprobar el envío, y los datos de este se sustituyen.';

  @override
  String get coachSyncWifi =>
      'Si los dos móviles están en la misma Wi‑Fi, puedes usarla en lugar del punto de acceso.';

  @override
  String get coachChartFilter =>
      'Filtra el balance por ferias o por días sueltos, o míralo todo junto.';

  @override
  String get coachChartBars =>
      'Cada barra es una feria o un día. Toca una para ver su detalle abajo.';

  @override
  String get coachChartDetail =>
      'Aquí tienes lo vendido, lo que costó y tu beneficio de lo seleccionado, con el desglose por método de pago.';

  @override
  String get cashGiven => 'Entregado';

  @override
  String get cashChangeLabel => 'Vueltas';

  @override
  String cashMissing(String amount) {
    return 'Faltan $amount €';
  }

  @override
  String get cashExact => 'Justo';

  @override
  String get cashCalculatorTitle => 'Calcular vueltas';

  @override
  String get cashTotal => 'Total';

  @override
  String get cashBills => 'Billetes';

  @override
  String get cashCoins => 'Monedas';

  @override
  String get cashUndo => 'Deshacer';

  @override
  String get cashClear => 'Borrar';

  @override
  String get cashRemoveOne => 'Quitar uno';

  @override
  String get summaryCostInfo =>
      'Lo que te costó el stock que tienes ahora, incluidos los productos que hay dentro de packs.';

  @override
  String get summaryValueInfo =>
      'Lo que ingresarías si vendieras todo el stock actual (productos y packs) a su precio de venta.';

  @override
  String get summaryProfitInfo =>
      'Lo que ya has ganado con las ventas hechas: lo cobrado menos lo que costó lo vendido, con las devoluciones descontadas.';

  @override
  String summaryLowStockValue(int count) {
    return '$count por reponer';
  }

  @override
  String get summaryLowStockInfo =>
      'Productos con 3 unidades o menos, o agotados.';

  @override
  String get summaryLastTicket => 'Último ticket';

  @override
  String get summaryLastTicketInfo => 'Las ventas más recientes.';

  @override
  String get summaryNoTickets => 'Aún sin tickets';

  @override
  String get summaryOpenInventory => 'Ver inventario';

  @override
  String get summaryOpenTickets => 'Ver tickets';

  @override
  String get backupReminderShort => 'Cambios sin copiar';

  @override
  String get backupNowShort => 'Copiar ahora';

  @override
  String get dashTodaySection => 'Hoy';

  @override
  String get dashStockSection => 'Almacén y balance';

  @override
  String get dashSalesToday => 'Ventas hoy';

  @override
  String get dashTicketsToday => 'Tickets hoy';

  @override
  String get dashNoSalesToday => 'Sin ventas hoy';

  @override
  String get dashInventoryCost => 'Coste almacén';

  @override
  String get dashSalesValue => 'Valor de venta';

  @override
  String get dashNetProfit => 'Beneficio neto real';

  @override
  String get dashRestock => 'Por reponer';

  @override
  String dashOutCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count agotados',
      one: '1 agotado',
    );
    return '$_temp0';
  }

  @override
  String get dashAllInStock => 'Todo en stock';

  @override
  String get dashSalesTodayInfo =>
      'Lo cobrado hoy en todos los tickets, con las devoluciones ya descontadas.';

  @override
  String get dashTicketsTodayInfo =>
      'Tickets cobrados hoy, del más reciente al más antiguo.';

  @override
  String get dashNetProfitInfo =>
      'Es el total acumulado de todas las ventas, no solo de hoy: lo cobrado menos lo que costó lo vendido, con las devoluciones descontadas.';

  @override
  String get dashNoTicketsToday => 'Aún no hay tickets hoy';

  @override
  String get dashByMethodToday => 'Hoy por método de pago';

  @override
  String get backupRestoreSourcesNoDrive => 'Del móvil o de un archivo';

  @override
  String get databaseDeleteKeepsBackupsNoDrive =>
      'Las copias guardadas en el móvil no se borran.';

  @override
  String get coachDataBackupNoDrive =>
      'Activa la copia diaria y se hará sola. Aquí ves la última copia y puedes restaurar una desde el móvil o un archivo.';

  @override
  String get tutorialBackupBodyNoDrive =>
      'Activa la copia diaria para no perder tus datos. Necesita permiso de archivos.';

  @override
  String get tutorialBackupBodyPlay =>
      'Activa la copia diaria y súbela también a Drive para no perder nada si cambias de móvil.';

  @override
  String get backupAutoSubtitleShortInApp =>
      'Dentro de la app · últimos 7 días';

  @override
  String get drawerCodeShort => 'GitHub';

  @override
  String get drawerPlayShort => 'Play';

  @override
  String get drawerDonateShort => 'Café';

  @override
  String get playPromoSoonTitle => 'Próximamente en Google Play';

  @override
  String get playPromoLiveTitle => 'KeepInventory ya está en Google Play';

  @override
  String get playPromoIntro =>
      'La versión de Google Play trae ventajas exclusivas:';

  @override
  String get playPromoDrive => 'Copia de seguridad en tu Google Drive';

  @override
  String get playPromoUpdates => 'Se actualiza sola desde la tienda';

  @override
  String get playPromoNoFiles =>
      'Sin el permiso de acceso a todos los archivos';

  @override
  String get playPromoSupport => 'Con tu compra apoyas el desarrollo de la app';

  @override
  String get playPromoSoonFooter =>
      'Te avisaremos aquí cuando esté disponible.';

  @override
  String get playPromoOpen => 'Ver en Google Play';

  @override
  String get playPromoLater => 'Ahora no';

  @override
  String get playPromoGotIt => 'Entendido';

  @override
  String get navPrivacyPolicy => 'Política de privacidad';

  @override
  String get backupAutoOffSubtitle => 'Desactivada: solo copias manuales';

  @override
  String get invalidWholeNumber =>
      'Introduce un número entero (ej. 12; máx. 9.999.999)';

  @override
  String get clearSearchTooltip => 'Borrar búsqueda';

  @override
  String get refreshTooltip => 'Recargar';

  @override
  String get decreaseOneTooltip => 'Quitar uno';

  @override
  String get increaseOneTooltip => 'Añadir uno';

  @override
  String get photoAccessDenied =>
      'KeepInventory no tiene permiso para usar la cámara o las fotos. Puedes darlo en Ajustes > Aplicaciones > KeepInventory > Permisos.';

  @override
  String get photoPickFailed => 'No se pudo cargar la foto. Prueba otra vez.';

  @override
  String get drawerReportProblem => 'Informar de un problema';

  @override
  String get supportReportDescribe =>
      'Cuéntanos qué estabas haciendo y qué pasó:';

  @override
  String get supportReportTechnical =>
      'Datos técnicos (no los borres, ayudan a encontrar el fallo):';

  @override
  String get paymentCard => 'Tarjeta';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get navSettingsSubtitle => 'Tema, colores, pagos y sonido';

  @override
  String get settingsAppearanceSection => 'APARIENCIA';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsThemeSystem => 'Automático';

  @override
  String get settingsThemeLight => 'Claro';

  @override
  String get settingsThemeDark => 'Oscuro';

  @override
  String get settingsColor => 'Color de la app';

  @override
  String get settingsColorDefaultHint =>
      '«Del fondo de pantalla» usa los colores de tu fondo en Android 12 o superior';

  @override
  String get settingsPaymentSection => 'MÉTODOS DE PAGO';

  @override
  String get settingsPaymentHint =>
      'La caja solo muestra los métodos activados';

  @override
  String get settingsPaymentCashAlways => 'Siempre disponible';

  @override
  String get settingsFeedbackSection => 'SONIDO Y VIBRACIÓN';

  @override
  String get settingsSounds => 'Sonidos';

  @override
  String get settingsSoundsHint =>
      'Al tocar y al cobrar; con el móvil en silencio no suenan';

  @override
  String get settingsVibration => 'Vibración';

  @override
  String get settingsVibrationHint => 'Al tocar, en los límites y al cobrar';

  @override
  String get coachInventoryItem =>
      'Toca un producto para editarlo; la foto, la categoría y la oferta se cambian tocándolas. Con − y + ajustas el stock, y si lo mantienes pulsado seleccionas varios.';

  @override
  String get coachPacksItem =>
      'Toca un pack para ver qué lleva y toca sus productos para editarlo. Con − y + cambias cuántos tienes hechos: sus productos salen del inventario o vuelven a él.';

  @override
  String get coachPromosItem =>
      'Toca una oferta para editarla. En el menú ⋮ la aplicas a productos o a una categoría, o la borras.';

  @override
  String get coachTicketsItem =>
      'Cada día agrupa sus tickets con el total. Toca un ticket para ver el detalle, devolver artículos o asignarlo a una feria.';

  @override
  String get coachSalesItem =>
      'Toca un producto para añadirlo al carrito; si lo mantienes pulsado ves su ficha. La etiqueta de la esquina es el stock que queda.';

  @override
  String cashLastDateDelta(String amount) {
    return '+$amount € desde la última fecha';
  }

  @override
  String dashAvgTicket(String amount) {
    return 'Media $amount €';
  }

  @override
  String dashLastAgo(int minutes) {
    return 'Último hace $minutes min';
  }

  @override
  String get dashLastJustNow => 'Último ahora mismo';

  @override
  String dashLastAtTime(String time) {
    return 'Último a las $time';
  }

  @override
  String get dashLastRefunded => 'Último devuelto';

  @override
  String dashVsDay(String amount, String date, String dayAmount) {
    return '$amount € frente al $date ($dayAmount €)';
  }

  @override
  String get dashTicketRefunded => 'Devuelto';

  @override
  String dashUnitsCount(int count, String number) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$number unidades',
      one: '1 unidad',
    );
    return '$_temp0';
  }

  @override
  String dashInProducts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count productos',
      one: '1 producto',
    );
    return 'en $_temp0';
  }

  @override
  String dashMarginAmount(String amount) {
    return '$amount € de margen';
  }

  @override
  String dashMarginPercent(String percent) {
    return 'Margen $percent %';
  }

  @override
  String dashLowCount(int count) {
    return '$count con poco stock';
  }

  @override
  String dashLowShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bajos',
      one: '1 bajo',
    );
    return '$_temp0';
  }

  @override
  String get dashTopCostTitle => 'Lo que más vale en el almacén';

  @override
  String get dashCostLabel => 'Coste';

  @override
  String get dashMarginLabel => 'Margen';

  @override
  String get dashCollectedLabel => 'Cobrado';

  @override
  String get dashSoldCostLabel => 'Coste de lo vendido';

  @override
  String get dashProfitLabel => 'Beneficio';

  @override
  String dashMarginBoth(String amount, String percent) {
    return '$amount € de margen ($percent %)';
  }

  @override
  String dashMarginOver(String percent, String amount) {
    return 'Margen $percent % sobre $amount € cobrados';
  }

  @override
  String get dashFirstSalesDay => 'Primer día de ventas';

  @override
  String get dashNoTicketsShort => 'Sin tickets hoy';

  @override
  String get dashNoStockItems => 'Sin artículos en stock';

  @override
  String get appExitTitle => '¿Salir de la app?';

  @override
  String get appExitBody => 'Se cerrará KeepInventory.';

  @override
  String get themeNameSky => 'Celeste';

  @override
  String get themeNameLeaf => 'Verde';

  @override
  String get themeNameYellow => 'Amarillo';

  @override
  String get themeNameBrown => 'Marrón';

  @override
  String get themeNamePink => 'Rosa';

  @override
  String get themeNameGray => 'Gris';

  @override
  String get saveAndAddAnother => 'Guardar y otro';

  @override
  String salesPreviewPromoMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltan $count uds.',
      one: 'Falta 1 ud.',
    );
    return '$_temp0';
  }

  @override
  String get salesPreviewRemoveAll => 'Quitar todas';

  @override
  String get salesPreviewViewPhoto => 'Ver foto';

  @override
  String get dashCash => 'Caja general';

  @override
  String get dashCashInfo =>
      'Es lo cobrado en todas las ferias y ventas directas, no solo hoy, con las devoluciones descontadas.';

  @override
  String get loadErrorTitle => 'No se han podido cargar los datos';

  @override
  String get loadErrorMessage =>
      'Vuelve a intentarlo. Si sigue fallando, cierra la app y ábrela de nuevo.';

  @override
  String get loadErrorReload =>
      'No se han podido actualizar los datos de la pantalla';

  @override
  String get retry => 'Reintentar';

  @override
  String get startupErrorTitle => 'No se ha podido abrir la app';

  @override
  String get startupErrorMessage =>
      'Ha fallado la lectura de tus datos. Prueba otra vez o reinicia el móvil. No desinstales la app: perderías los datos.';

  @override
  String get photoChange => 'Cambiar foto';

  @override
  String get photoAdd => 'Añadir foto';

  @override
  String photoChangeOf(String name) {
    return 'Cambiar foto de $name';
  }

  @override
  String photoAddOf(String name) {
    return 'Añadir foto a $name';
  }

  @override
  String packShowContents(String pack) {
    return 'Ver qué lleva $pack';
  }

  @override
  String packHideContents(String pack) {
    return 'Ocultar lo que lleva $pack';
  }

  @override
  String get packShowProducts => 'Ver productos';

  @override
  String get packHideProducts => 'Ocultar';

  @override
  String get backupCheckTitle => 'Última revisión automática';

  @override
  String backupCheckToday(String time) {
    return 'Hoy a las $time';
  }

  @override
  String backupCheckYesterday(String time) {
    return 'Ayer a las $time';
  }

  @override
  String backupCheckCreated(String when) {
    return '$when · copia guardada';
  }

  @override
  String backupCheckUnchanged(String when) {
    return '$when · sin cambios que guardar';
  }

  @override
  String backupCheckFailed(String when) {
    return '$when · no se pudo guardar';
  }

  @override
  String get backupBatteryRestrictedTitle => 'El móvil frena la copia';

  @override
  String get backupBatteryOverdueTitle => 'Días sin copia nocturna';

  @override
  String get backupBatteryHelp => 'En Batería, elige «Sin restricciones»';

  @override
  String get backupBatteryAction => 'Ajustes';

  @override
  String get backupBatteryOpenFailed =>
      'No se pudieron abrir los ajustes del móvil';

  @override
  String get navDashboardSubtitle => 'Resumen y balance';

  @override
  String get navSalesSubtitle => 'Cobrar productos y packs';

  @override
  String get navPacksSubtitle => 'Varios productos en uno';

  @override
  String get navDataManagementSubtitle => 'Guardar y pasar tus datos';

  @override
  String get historyHideTicket => 'Ocultar';

  @override
  String get historyShowTicket => 'Mostrar';

  @override
  String get historyShowHidden => 'Mostrar ocultos';

  @override
  String get historyHideHidden => 'Esconder ocultos';

  @override
  String get historyHiddenLabel => 'Oculto';

  @override
  String historyGroupIncludesHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'incluye $count ocultos',
      one: 'incluye 1 oculto',
    );
    return '$_temp0';
  }

  @override
  String get historyTicketHidden => 'Ticket oculto';

  @override
  String get historyTicketShown => 'Ticket visible de nuevo';

  @override
  String get historyHideFailed => 'No se pudo cambiar el ticket';

  @override
  String get historyAllHidden => 'Todos los tickets están ocultos';

  @override
  String get exportTitle => 'Documentos';

  @override
  String get exportWhatSection => 'Qué exportar';

  @override
  String get exportSales => 'Ventas';

  @override
  String get exportSalesHint => 'Resumen, tickets y líneas vendidas';

  @override
  String get exportInventory => 'Inventario';

  @override
  String get exportInventoryHint => 'Productos con su stock y su valor';

  @override
  String get exportPickOne => 'Elige al menos uno';

  @override
  String get exportPeriodSection => 'Periodo de las ventas';

  @override
  String get exportPeriodAll => 'Todo';

  @override
  String get exportPeriodThisMonth => 'Este mes';

  @override
  String get exportPeriodLastMonth => 'Mes anterior';

  @override
  String get exportPeriodThisYear => 'Este año';

  @override
  String get exportPeriodRange => 'Rango de fechas';

  @override
  String get exportPeriodFair => 'Una feria';

  @override
  String exportPeriodDay(String date) {
    return 'Día $date';
  }

  @override
  String exportPeriodFairNamed(String name) {
    return 'Feria: $name';
  }

  @override
  String exportPeriodRangeValue(String start, String end) {
    return 'Del $start al $end';
  }

  @override
  String get exportHiddenTitle => 'Incluir tickets ocultos';

  @override
  String get exportHiddenHint => 'Entran por defecto';

  @override
  String get exportFormatSection => 'Formato';

  @override
  String get exportFormatXlsx => 'Excel (.xlsx)';

  @override
  String get exportFormatXlsxHint =>
      'Con fórmulas que se recalculan y un simulador de feria. Se abre en Excel, Google Sheets o LibreOffice.';

  @override
  String get exportRecommended => 'Recomendado';

  @override
  String get exportFormatPdf => 'PDF';

  @override
  String get exportFormatPdfHint =>
      'Balance con gráficas para leer, enviar o imprimir.';

  @override
  String get exportFormatCsv => 'CSV';

  @override
  String get exportFormatCsvHint =>
      'Texto plano, un archivo por tabla, para otros programas.';

  @override
  String get exportButton => 'Exportar';

  @override
  String get exportNoFairs => 'Aún no hay ferias';

  @override
  String get exportPickFair => 'Elige una feria';

  @override
  String get historyExportGroup => 'Documentos';

  @override
  String get dataExportSection => 'Exportar';

  @override
  String get dataExportRowHint => 'Excel, PDF o CSV para leer o imprimir';

  @override
  String get exportSheetSummary => 'Resumen';

  @override
  String get exportSheetTickets => 'Tickets';

  @override
  String get exportSheetLines => 'Líneas';

  @override
  String get exportSheetInventory => 'Inventario';

  @override
  String get exportFileSales => 'ventas';

  @override
  String get exportFileInventory => 'inventario';

  @override
  String get exportFileData => 'datos';

  @override
  String get exportFileAll => 'todo';

  @override
  String get exportColGroup => 'Feria o día';

  @override
  String get exportColDate => 'Fecha';

  @override
  String get exportColTime => 'Hora';

  @override
  String get exportColTickets => 'Tickets';

  @override
  String get exportColTotal => 'Total';

  @override
  String get exportColTicket => 'Nº ticket';

  @override
  String get exportColFair => 'Feria';

  @override
  String get exportColPayment => 'Forma de pago';

  @override
  String get exportColRefunded => 'Devuelto';

  @override
  String get exportColHidden => 'Oculto';

  @override
  String get exportColType => 'Tipo';

  @override
  String get exportColName => 'Nombre';

  @override
  String get exportColCombo => 'Combo';

  @override
  String get exportColQuantity => 'Cantidad';

  @override
  String get exportColUnitPrice => 'Precio unidad';

  @override
  String get exportColOriginalPrice => 'Precio original';

  @override
  String get exportColAmount => 'Importe';

  @override
  String get exportColCategory => 'Categoría';

  @override
  String get exportColUnits => 'Unidades';

  @override
  String get exportColCost => 'Coste';

  @override
  String get exportColPrice => 'Precio';

  @override
  String get exportColCostValue => 'Valor a coste';

  @override
  String get exportColSaleValue => 'Valor de venta';

  @override
  String get exportTypeProduct => 'Producto';

  @override
  String get exportTypePack => 'Pack';

  @override
  String get exportYes => 'Sí';

  @override
  String get exportTotalRow => 'Total';

  @override
  String get exportPdfTitle => 'Informe de KeepInventory';

  @override
  String exportPdfPeriod(String period) {
    return 'Periodo: $period';
  }

  @override
  String exportPdfCreated(String date) {
    return 'Creado el $date';
  }

  @override
  String get exportPdfTicketAvg => 'Ticket medio';

  @override
  String get exportPdfStockValue => 'Inventario a precio de venta';

  @override
  String get exportPdfNoSales => 'No hay ventas en este periodo.';

  @override
  String exportPdfPage(int page, int total) {
    return 'Página $page de $total';
  }

  @override
  String exportHiddenExcluded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tickets ocultos no incluidos',
      one: '1 ticket oculto no incluido',
    );
    return '$_temp0';
  }

  @override
  String get exportDataFailed => 'No se pudo exportar';

  @override
  String get restoreRolledBackTitle => 'Hemos recuperado tus datos';

  @override
  String get restoreRolledBackMessage =>
      'La copia restaurada no funcionaba; hemos recuperado tus datos de antes.';

  @override
  String get startupRestoreButton => 'Volver a una copia anterior';

  @override
  String get startupRestoreSheetTitle => 'Elige una copia';

  @override
  String get repairDamagedTitle => 'La copia está dañada';

  @override
  String get repairDamagedMessage =>
      'No se puede restaurar tal cual. Podemos intentar salvar lo que se pueda leer en una copia nueva; el archivo original no se toca.';

  @override
  String get repairTry => 'Intentar recuperar';

  @override
  String get repairProgress => 'Recuperando la copia…';

  @override
  String get repairResultTitle => 'Esto es lo que se ha recuperado';

  @override
  String repairSummary(
    int products,
    int expectedProducts,
    int sales,
    int expectedSales,
  ) {
    return 'Productos: $products de $expectedProducts · Ventas: $sales de $expectedSales';
  }

  @override
  String repairSummaryKnownOnly(int products, int sales) {
    return 'Productos: $products · Ventas: $sales';
  }

  @override
  String repairDiscarded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Se han descartado $count filas sueltas (por ejemplo, líneas de tickets que no se han podido leer).',
      one: 'Se ha descartado 1 fila suelta (por ejemplo, una línea de un ticket que no se ha podido leer).',
    );
    return '$_temp0';
  }

  @override
  String get repairReplaceNote =>
      'Si lo restauras, sustituirá los datos de este móvil. Antes se guardará una copia de tus datos actuales.';

  @override
  String get repairRestore => 'Restaurar lo recuperado';

  @override
  String get repairNothing => 'No se ha podido recuperar nada de esta copia.';

  @override
  String get syncByQrRowHint =>
      'A un móvil cercano con un QR, sin Wi‑Fi. Sustituye sus datos.';

  @override
  String get exportDoneTitle => 'Exportado';

  @override
  String exportDoneFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos',
      one: '1 archivo',
    );
    return '$_temp0';
  }

  @override
  String get exportSavedShared =>
      'Guardado en Documentos › KeepInventory › Exports';

  @override
  String get exportSavedPrivate =>
      'Guardado en la carpeta de la app (Exports). Se borra si desinstalas la app: compártelo para conservarlo.';

  @override
  String get exportOpen => 'Abrir';

  @override
  String get exportShare => 'Compartir';

  @override
  String get exportChooseFile => '¿Qué archivo abres?';

  @override
  String get exportNoAppToOpen =>
      'No hay ninguna app para abrir este archivo. Compártelo para abrirlo en otro sitio.';

  @override
  String get productAverageCostToggle => 'Promediar con el stock que ya tenías';

  @override
  String productAverageCostResult(
    int oldUnits,
    int added,
    String average,
    String oldCost,
    String newCost,
  ) {
    return 'Coste medio: $average € ($oldUnits a $oldCost € y $added a $newCost €)';
  }

  @override
  String get productAverageCostOff => 'El coste nuevo sustituye al anterior';

  @override
  String get exportColCode => 'Código';

  @override
  String get exportColUnitCost => 'Coste unidad';

  @override
  String get exportColProfit => 'Beneficio';

  @override
  String get exportColMargin => 'Margen';

  @override
  String get exportColPotential => 'Margen posible';

  @override
  String get exportSheetSimulator => 'Simulador';

  @override
  String get simTitle => 'Simulador de feria';

  @override
  String get simHint => 'Cambia las celdas amarillas: el resto se calcula solo';

  @override
  String get simInputs => 'Tus supuestos';

  @override
  String get simPriceChange => 'Cambio de precio';

  @override
  String get simDiscount => 'Descuento medio';

  @override
  String get simSellThrough => 'Mercancía que esperas vender';

  @override
  String get simExpenses => 'Gastos de la feria';

  @override
  String get simDays => 'Días';

  @override
  String get simCardShare => 'Cobrado con tarjeta';

  @override
  String get simCardFee => 'Comisión de la tarjeta';

  @override
  String get simStock => 'Tu inventario';

  @override
  String get simUnits => 'Unidades en el almacén';

  @override
  String get simResults => 'Resultado previsto';

  @override
  String get simSoldUnits => 'Unidades vendidas';

  @override
  String get simAvgPrice => 'Precio medio de venta';

  @override
  String get simAvgCost => 'Coste medio';

  @override
  String get simIncome => 'Ingresos';

  @override
  String get simCogs => 'Coste de lo vendido';

  @override
  String get simFees => 'Comisiones de tarjeta';

  @override
  String get simProfit => 'Beneficio previsto';

  @override
  String get simPerDay => 'Beneficio por día';

  @override
  String get simBreakEven => 'Unidades para cubrir gastos';

  @override
  String get simNotCovered => 'No se cubren';

  @override
  String get pdfNetProfit => 'Beneficio neto';

  @override
  String get pdfCash => 'Caja';

  @override
  String get pdfVsPreviousMonth => 'Frente al mes anterior';

  @override
  String get pdfVsPreviousYear => 'Frente al año anterior';

  @override
  String get pdfVsOtherFairs => 'Frente a la media de las otras ferias';

  @override
  String pdfComparison(String label, String profit, String income) {
    return '$label: $profit de beneficio y $income de caja';
  }

  @override
  String pdfNoCost(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count productos vendidos no tienen coste: su venta cuenta entera como beneficio',
      one: '1 producto vendido no tiene coste: su venta cuenta entera como beneficio',
    );
    return '$_temp0';
  }

  @override
  String pdfOutOfStock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count agotados',
      one: '1 agotado',
    );
    return '$_temp0';
  }

  @override
  String pdfLowStock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count con poco stock',
      one: '1 con poco stock',
    );
    return '$_temp0';
  }

  @override
  String get pdfStockCost => 'Inventario a coste';

  @override
  String get pdfChartGroups => 'Beneficio por feria o día';

  @override
  String get pdfChartMonths => 'Beneficio por mes';

  @override
  String get pdfChartTop => 'Productos con más beneficio';

  @override
  String get pdfOthers => 'Otros';

  @override
  String get pdfChartPayments => 'Formas de pago';

  @override
  String get pdfDetailGroups => 'Por feria o día';

  @override
  String get pdfMainPayment => 'Pago principal';

  @override
  String get pdfStockTitle => 'Estado del almacén';

  @override
  String get pdfStockState => 'Aviso';

  @override
  String get pdfStateOut => 'Agotado';

  @override
  String get pdfStateLow => 'Poco';

  @override
  String get exportTicketList => 'Incluir lista de tickets';

  @override
  String get exportTicketListHint => 'Cada ticket con lo que llevó';

  @override
  String get exportFormatPdfHintBasic => 'Resumen básico para leer o imprimir.';

  @override
  String get pdfAdvancedTitle => 'Informe avanzado';

  @override
  String get pdfAppendixTitle => 'Anexo de datos';

  @override
  String pdfHighlightHour(String from, String to, String share) {
    return 'Vendes sobre todo de $from a $to h ($share de la caja)';
  }

  @override
  String pdfHighlightDiscounts(String amount, String share) {
    return 'Has dejado en rebajas $amount ($share de lo que habrías cobrado)';
  }

  @override
  String pdfHighlightTop(String name, String amount) {
    return 'Lo que más te deja: $name ($amount)';
  }

  @override
  String get pdfAskWhen => '¿Cuándo vendes?';

  @override
  String get pdfAskGiven => '¿Qué dejas de ganar?';

  @override
  String get pdfAskEarns => '¿Qué te deja dinero?';

  @override
  String get pdfAskRestock => '¿Qué repones?';

  @override
  String pdfHourSlot(String from, String to) {
    return '$from–$to h';
  }

  @override
  String pdfHourValue(String amount, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tickets',
      one: '1 ticket',
    );
    return '$amount · $_temp0';
  }

  @override
  String get pdfDiscountPromos => 'Promociones';

  @override
  String get pdfDiscountCombos => 'Combos';

  @override
  String get pdfDiscountManual => 'A mano en una línea';

  @override
  String get pdfDiscountTotal => 'Acordadas en el total';

  @override
  String pdfRefunds(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count devoluciones',
      one: '1 devolución',
    );
    return '$_temp0 por $amount, ya restadas de la caja';
  }

  @override
  String get pdfLowMarginTitle => 'Productos con poco margen o a pérdida';

  @override
  String get pdfAllMarginOk =>
      'Todos los productos vendidos con coste dejan al menos un 20 % de margen.';

  @override
  String get pdfPacksTitle => 'Packs';

  @override
  String get pdfRestockTitle => 'Se te acaban (estimación)';

  @override
  String get pdfRestockPerDay => 'Vendes al día';

  @override
  String get pdfRestockLeft => 'Te quedan';

  @override
  String get pdfRestockDays => 'Aguanta';

  @override
  String get pdfRestockOut => 'Agotado';

  @override
  String pdfRestockFor(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
      zero: 'menos de 1 día',
    );
    return '$_temp0';
  }

  @override
  String get pdfRestockNote =>
      'Estimación según lo vendido por día con ventas. No cuenta lo que salió dentro de packs.';

  @override
  String get playPromoMoreTitle => 'Y además';

  @override
  String get playPromoReport =>
      'Informe PDF completo, con gráficas y el color de tu app';

  @override
  String get playPromoColors => 'Elige el color de la app';

  @override
  String get playPromoSounds => 'Sonidos al tocar y al cobrar';

  @override
  String get playPromoPayments => 'Elige los métodos de pago de la caja';

  @override
  String get playPromoReportProblem => 'Avísanos de un fallo desde el menú';

  @override
  String get exportTickets => 'Tickets';

  @override
  String get exportTicketsHint =>
      'Un PDF con cada ticket como recibo, para imprimir';

  @override
  String get exportPaperSection => 'Papel de los tickets';

  @override
  String get exportPaperA4 => 'A4, varios por hoja';

  @override
  String get exportPaperRoll => 'Rollo térmico';

  @override
  String get exportTicketsEmpty => 'No hay tickets en este periodo';

  @override
  String get exportFileTickets => 'tickets';

  @override
  String get exportTicketsPdfTitle => 'Tickets';

  @override
  String ticketNumber(int number) {
    return 'Ticket nº $number';
  }

  @override
  String get ticketTotal => 'Total';

  @override
  String get ticketRefunded => 'Devuelto';

  @override
  String get ticketNet => 'Cobrado neto';

  @override
  String get exportRoll58 => '58 mm · portátil';

  @override
  String get exportRoll80 => '80 mm · TPV';

  @override
  String get exportRoll112 => '112 mm · ancho';

  @override
  String exportPaperRollWidth(int mm) {
    return 'Rollo térmico · $mm mm';
  }

  @override
  String get exportModeData => 'Datos';

  @override
  String exportSummaryTickets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tickets',
      one: '1 ticket',
    );
    return '$_temp0';
  }

  @override
  String get exportSummaryCounting => 'Contando…';

  @override
  String get exportSummaryUnavailable => 'No se pudieron contar los tickets';

  @override
  String get exportSummaryData => 'Ventas e inventario';

  @override
  String get exportSummaryExcel => 'Excel';

  @override
  String exportSummaryCsv(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count CSV',
      one: '1 CSV',
    );
    return '$_temp0';
  }

  @override
  String get exportPeriodTitle => 'Periodo';

  @override
  String get exportPeriodRangeMore => 'Rango de fechas…';

  @override
  String get exportPeriodFairs => 'Ferias';

  @override
  String get exportPreview => 'Vista previa';

  @override
  String get exportPreviewHint => 'Cómo saldrá antes de exportar';

  @override
  String exportPreviewOf(int index, int count) {
    return '$index de $count';
  }

  @override
  String get exportPreviewPrev => 'Ticket anterior';

  @override
  String get exportPreviewNext => 'Ticket siguiente';

  @override
  String get exportPreviewFiles => 'Archivos que saldrán';

  @override
  String get exportPreviewEmpty => 'Sin tickets que mostrar en este periodo';

  @override
  String get exportPreviewFailed =>
      'No se pudo preparar la vista previa. Puedes exportar igual.';

  @override
  String exportPreviewPage(int page, int count) {
    return 'Página $page de $count';
  }

  @override
  String exportPreviewMorePages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'y $count páginas más',
      one: 'y 1 página más',
    );
    return '$_temp0';
  }

  @override
  String get exportPaperA4Hint =>
      'Con líneas discontinuas para recortar. Para cualquier impresora.';

  @override
  String get exportPaperRollHint =>
      'Un ticket por página, para impresoras de tickets. Toca para elegir el ancho.';

  @override
  String get coachExportMode =>
      'Elige qué sacar: tus datos (ventas e inventario) o los tickets para imprimir.';

  @override
  String get coachExportPeriod =>
      'Toca para elegir el periodo o una feria. Verás cuántos tickets entran.';

  @override
  String get coachExportFormat =>
      'El PDF es el informe para leer o enviar; Excel, para trabajar los números; CSV, para otros programas.';

  @override
  String get coachExportPaper =>
      'Elige A4 para cualquier impresora o el ancho de tu impresora de tickets.';

  @override
  String get coachExportPreview => 'Mira cómo saldrá antes de exportar.';

  @override
  String get coachExportButton =>
      'Aquí ves qué archivo saldrá. Exportar lo guarda y te deja compartirlo o abrirlo.';

  @override
  String get exportRoll58Hint => 'Impresoras portátiles por Bluetooth';

  @override
  String get exportRoll80Hint => 'Impresoras de TPV de mostrador';

  @override
  String get exportRoll112Hint => 'Impresoras de tickets anchas';

  @override
  String get historyFieldBarcode => 'Código de barras';

  @override
  String get scanCameraDenied =>
      'Para escanear hace falta permiso para usar la cámara.';

  @override
  String get scanCameraFailed => 'No se pudo abrir la cámara.';

  @override
  String get scanOpenSettings => 'Abrir ajustes';

  @override
  String get scanTitleOne => 'Escanear código';

  @override
  String get scanTitleCart => 'Escanear para cobrar';

  @override
  String get scanTorch => 'Linterna';

  @override
  String get scanHint => 'Pon el código dentro del marco';

  @override
  String get scanDone => 'Listo';

  @override
  String scanAdded(String name) {
    return '+1 $name';
  }

  @override
  String scanUnknown(String code) {
    return 'Ningún artículo con el código $code';
  }

  @override
  String scanNoStock(String name) {
    return '$name: no quedan más';
  }

  @override
  String get scanButton => 'Escanear código';

  @override
  String get barcodeField => 'Código de barras';

  @override
  String get barcodeFieldHint => 'Opcional. Escanéalo, escríbelo o genera uno';

  @override
  String get barcodeGenerate => 'Generar';

  @override
  String get barcodeScan => 'Escanear';

  @override
  String barcodeTaken(String name) {
    return 'Ese código ya lo usa «$name»';
  }

  @override
  String get exportLabelsPdfTitle => 'Pegatinas';

  @override
  String get exportFileLabels => 'pegatinas';

  @override
  String get labelsNoItems => 'No hay productos ni packs a la venta';

  @override
  String labelsInStock(int count) {
    return '$count en stock';
  }

  @override
  String get labelsNoMatch => 'Nada coincide con la búsqueda';

  @override
  String get labelsItemsTitle => 'Artículos con pegatina';

  @override
  String get labelsPacks => 'Packs';

  @override
  String get labelsOneEach => 'Una de cada';

  @override
  String get labelsByStock => 'Según stock';

  @override
  String get labelsNone => 'Ninguna';

  @override
  String labelsCount(int items, int labels) {
    String _temp0 = intl.Intl.pluralLogic(
      items,
      locale: localeName,
      other: '$items artículos',
      one: '1 artículo',
    );
    String _temp1 = intl.Intl.pluralLogic(
      labels,
      locale: localeName,
      other: '$labels pegatinas',
      one: '1 pegatina',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get exportLabels => 'Pegatinas';

  @override
  String get labelsItemsSection => 'Artículos';

  @override
  String get labelsChooseItems => 'Elegir artículos';

  @override
  String get labelsItemsHint => 'Cuántas pegatinas de cada producto o pack';

  @override
  String get labelsPickOne => 'Elige al menos un artículo';

  @override
  String get labelsCodeSection => 'Código';

  @override
  String get labelsCodeBarcode => 'Barras';

  @override
  String get labelsCodeQr => 'QR';

  @override
  String get labelsShowName => 'Nombre';

  @override
  String get labelsShowNameHint => 'El nombre del artículo encima del código';

  @override
  String get labelsShowPrice => 'Precio';

  @override
  String get labelsShowPriceHint => 'El precio de venta en grande';

  @override
  String get labelsPaperSection => 'Papel de las pegatinas';

  @override
  String get labelsPaperSheet => 'Hoja A4 de etiquetas';

  @override
  String get labelsPaperSheetHint =>
      'Hojas adhesivas para cualquier impresora. Toca para elegir el tamaño.';

  @override
  String get labelsPaperRoll => 'Rollo de etiquetas';

  @override
  String get labelsPaperRollHint =>
      'Para impresoras térmicas de etiquetas. Toca para elegir el tamaño.';

  @override
  String get labelsA4x24 => 'A4 · 24 por hoja (70×37 mm)';

  @override
  String get labelsA4x24Hint =>
      'Las más comunes: nombre, precio y código grandes';

  @override
  String get labelsA4x40 => 'A4 · 40 por hoja (52,5×29,7 mm)';

  @override
  String get labelsA4x40Hint => 'Más pegatinas por hoja y aún fáciles de leer';

  @override
  String get labelsA4x65 => 'A4 · 65 por hoja (38×21 mm)';

  @override
  String get labelsA4x65Hint => 'Pequeñas, para piezas pequeñas';

  @override
  String get labelsRoll40x30 => 'Rollo · 40×30 mm';

  @override
  String get labelsRoll40x30Hint => 'Impresoras de etiquetas pequeñas';

  @override
  String get labelsRoll50x30 => 'Rollo · 50×30 mm';

  @override
  String get labelsRoll50x30Hint => 'La más común en impresoras de etiquetas';

  @override
  String get labelsRoll58x40 => 'Rollo · 58×40 mm';

  @override
  String get labelsRoll58x40Hint =>
      'Grande; cabe en impresoras de tickets de 58 mm';

  @override
  String get labelsStart => 'Empezar en la etiqueta';

  @override
  String get labelsStartHint => 'Para aprovechar una hoja ya empezada';

  @override
  String get coachExportLabels =>
      'Elige qué artículos llevan pegatina y cuántas de cada uno. Los que no tengan código lo reciben al exportar.';

  @override
  String get coachExportLabelPaper =>
      'Elige hoja A4 de etiquetas o rollo para impresora térmica, y su tamaño.';

  @override
  String get inventoryLabels => 'Imprimir pegatinas';

  @override
  String get coachSalesScan =>
      'Escanea el código de un artículo con la cámara y se añade al carrito. También vale un lector USB o Bluetooth.';

  @override
  String get coachInventorySelectPlay =>
      'Marca varios productos para cambiarles la categoría, la promoción, el precio o el coste de una vez, o para imprimir sus pegatinas con código.';

  @override
  String get tutorialBarcodesTitle => 'Códigos y pegatinas';

  @override
  String get tutorialBarcodesBody =>
      'Pon o genera un código en la ficha de cada artículo, imprime pegatinas en Documentos y escanéalas en la Caja.';

  @override
  String get barcodeLookupLoadFailed =>
      'No se pudieron cargar los códigos. Reintenta para comprobar que sean únicos.';

  @override
  String get barcodeLookupLoading => 'Cargando códigos...';

  @override
  String get navExportSubtitle => 'Informes en PDF, Excel o CSV.';

  @override
  String get tutorialFlowTitle => 'Cómo empezar';

  @override
  String get tutorialFlowBody =>
      'Añade productos en Inventario, véndelos en Caja y saca informes en Datos → Documentos. Cada pantalla tiene su guía en el icono ?.';

  @override
  String get exportInactiveTitle => 'Incluir desactivados/eliminados';

  @override
  String get exportInactiveHint =>
      'Entran los borrados, que pudieron tener ventas';

  @override
  String get exportIncludeSection => 'Incluir';

  @override
  String get exportColStatus => 'Estado';

  @override
  String get exportStatusActive => 'Activo';

  @override
  String get exportStatusInactive => 'Desactivado';

  @override
  String get exportHiddenOff => 'Se dejan fuera';

  @override
  String get exportInactiveOff => 'Solo productos activos';

  @override
  String get exportPeriodThisWeek => 'Esta semana';

  @override
  String get updateBackgroundHint =>
      'Se descarga en segundo plano: puedes seguir usando la app.';

  @override
  String updateReady(String version) {
    return 'La versión $version está lista para instalar';
  }

  @override
  String get updateReadyToast =>
      'Actualización descargada. Instálala desde Inicio cuando quieras.';

  @override
  String get updateInstall => 'Instalar';

  @override
  String get updateFailedShort => 'No se pudo descargar la actualización';

  @override
  String get updateInstallError => 'No se pudo abrir el instalador.';

  @override
  String updateNotificationTitle(String version) {
    return 'KeepInventory $version';
  }

  @override
  String get ticketPaidWith => 'Pagado con';

  @override
  String ticketPaymentSheetTitle(String id) {
    return 'Método de pago del ticket #$id';
  }

  @override
  String get ticketPaymentSheetHint =>
      'Solo corrige el registro: la app no cobra ni devuelve dinero.';

  @override
  String get ticketPaymentChanged => 'Método de pago cambiado';

  @override
  String get ticketPaymentChangeFailed =>
      'No se pudo cambiar el método de pago';

  @override
  String get ticketPaymentChange => 'cambiar el método de pago';

  @override
  String backupRestoreReplaceBody(String date) {
    return 'Se sustituirán los datos de este móvil por la copia del $date. Antes se guardará una copia de tus datos actuales.';
  }

  @override
  String backupRestoreDownloadSize(String size) {
    return 'Se descargarán $size.';
  }

  @override
  String get backupCompareNow => 'Ahora';

  @override
  String get backupCompareCopy => 'En la copia';

  @override
  String get backupCompareLastSale => 'Última venta';

  @override
  String backupFewerSales(int sales) {
    String _temp0 = intl.Intl.pluralLogic(
      sales,
      locale: localeName,
      other: '$sales ventas',
      one: '1 venta',
    );
    return 'La copia tiene $_temp0 menos.';
  }

  @override
  String backupFewerProducts(int products) {
    String _temp0 = intl.Intl.pluralLogic(
      products,
      locale: localeName,
      other: '$products productos',
      one: '1 producto',
    );
    return 'La copia tiene $_temp0 menos.';
  }

  @override
  String backupFewerBoth(int sales, int products) {
    String _temp0 = intl.Intl.pluralLogic(
      sales,
      locale: localeName,
      other: '$sales ventas',
      one: '1 venta',
    );
    String _temp1 = intl.Intl.pluralLogic(
      products,
      locale: localeName,
      other: '$products productos',
      one: '1 producto',
    );
    return 'La copia tiene $_temp0 y $_temp1 menos.';
  }

  @override
  String get searchCombo => 'Buscar combo por nombre...';
}
