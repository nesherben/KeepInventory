import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @drawerSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Gestión y POS'**
  String get drawerSubtitle;

  /// No description provided for @navDashboard.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get navDashboard;

  /// No description provided for @navSales.
  ///
  /// In es, this message translates to:
  /// **'Caja (TPV)'**
  String get navSales;

  /// No description provided for @navInventory.
  ///
  /// In es, this message translates to:
  /// **'Inventario'**
  String get navInventory;

  /// No description provided for @navPromotions.
  ///
  /// In es, this message translates to:
  /// **'Ofertas'**
  String get navPromotions;

  /// No description provided for @navPacks.
  ///
  /// In es, this message translates to:
  /// **'Packs'**
  String get navPacks;

  /// No description provided for @navHistory.
  ///
  /// In es, this message translates to:
  /// **'Tickets y ferias'**
  String get navHistory;

  /// No description provided for @navDataManagement.
  ///
  /// In es, this message translates to:
  /// **'Copias y sincronización'**
  String get navDataManagement;

  /// No description provided for @themeNameDefault.
  ///
  /// In es, this message translates to:
  /// **'Del fondo de pantalla'**
  String get themeNameDefault;

  /// No description provided for @themeNameBlue.
  ///
  /// In es, this message translates to:
  /// **'Azul'**
  String get themeNameBlue;

  /// No description provided for @themeNameGreen.
  ///
  /// In es, this message translates to:
  /// **'Verde azulado'**
  String get themeNameGreen;

  /// No description provided for @themeNamePurple.
  ///
  /// In es, this message translates to:
  /// **'Violeta'**
  String get themeNamePurple;

  /// No description provided for @themeNameRed.
  ///
  /// In es, this message translates to:
  /// **'Teja'**
  String get themeNameRed;

  /// No description provided for @themeNameOrange.
  ///
  /// In es, this message translates to:
  /// **'Ámbar'**
  String get themeNameOrange;

  /// No description provided for @updateSearching.
  ///
  /// In es, this message translates to:
  /// **'Buscando actualizaciones en GitHub...'**
  String get updateSearching;

  /// No description provided for @updateLatest.
  ///
  /// In es, this message translates to:
  /// **'¡La aplicación ya está en la última versión!'**
  String get updateLatest;

  /// No description provided for @updateUnknownVersion.
  ///
  /// In es, this message translates to:
  /// **'Desconocida'**
  String get updateUnknownVersion;

  /// No description provided for @updateNoNotes.
  ///
  /// In es, this message translates to:
  /// **'Sin notas de la versión.'**
  String get updateNoNotes;

  /// No description provided for @updateReleaseHeading.
  ///
  /// In es, this message translates to:
  /// **'🚀 Versión {version}'**
  String updateReleaseHeading(Object version);

  /// No description provided for @updateGenericReleaseNotes.
  ///
  /// In es, this message translates to:
  /// **'Mejoras y correcciones generales.'**
  String get updateGenericReleaseNotes;

  /// No description provided for @updateAvailableTitle.
  ///
  /// In es, this message translates to:
  /// **'¡Nueva versión v{version} disponible!'**
  String updateAvailableTitle(Object version);

  /// No description provided for @updateAvailableBody.
  ///
  /// In es, this message translates to:
  /// **'Hay una actualización lista para instalar con mejoras y correcciones:'**
  String get updateAvailableBody;

  /// No description provided for @updateDownloading.
  ///
  /// In es, this message translates to:
  /// **'Descargando... {percent}%'**
  String updateDownloading(Object percent);

  /// No description provided for @later.
  ///
  /// In es, this message translates to:
  /// **'Más tarde'**
  String get later;

  /// No description provided for @updateNow.
  ///
  /// In es, this message translates to:
  /// **'Actualizar ahora'**
  String get updateNow;

  /// No description provided for @updateDownloadError.
  ///
  /// In es, this message translates to:
  /// **'Error al descargar la actualización. Revisa tu conexión a internet.'**
  String get updateDownloadError;

  /// No description provided for @updateConnectionError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo conectar con el servidor.'**
  String get updateConnectionError;

  /// No description provided for @dashboardTitle.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get dashboardTitle;

  /// No description provided for @privacyOff.
  ///
  /// In es, this message translates to:
  /// **'Desactivar modo privacidad'**
  String get privacyOff;

  /// No description provided for @privacyOn.
  ///
  /// In es, this message translates to:
  /// **'Activar modo privacidad'**
  String get privacyOn;

  /// No description provided for @searchUpdates.
  ///
  /// In es, this message translates to:
  /// **'Buscar actualizaciones'**
  String get searchUpdates;

  /// No description provided for @metricInventoryCost.
  ///
  /// In es, this message translates to:
  /// **'COSTE ALMACÉN'**
  String get metricInventoryCost;

  /// No description provided for @metricSalesValue.
  ///
  /// In es, this message translates to:
  /// **'VALOR VENTA'**
  String get metricSalesValue;

  /// No description provided for @metricNetProfit.
  ///
  /// In es, this message translates to:
  /// **'BENEFICIO NETO REAL'**
  String get metricNetProfit;

  /// No description provided for @chartButtonTitle.
  ///
  /// In es, this message translates to:
  /// **'Balance por ferias y días'**
  String get chartButtonTitle;

  /// No description provided for @chartButtonSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Ver gráfico de barras y beneficio neto'**
  String get chartButtonSubtitle;

  /// No description provided for @cashDesk.
  ///
  /// In es, this message translates to:
  /// **'CAJA GENERAL'**
  String get cashDesk;

  /// No description provided for @cumulativeBalance.
  ///
  /// In es, this message translates to:
  /// **'Balance acumulado de ferias y ventas directas'**
  String get cumulativeBalance;

  /// No description provided for @chartTotalRevenue.
  ///
  /// In es, this message translates to:
  /// **'TOTAL INGRESOS'**
  String get chartTotalRevenue;

  /// No description provided for @chartTotalNet.
  ///
  /// In es, this message translates to:
  /// **'TOTAL NETO'**
  String get chartTotalNet;

  /// No description provided for @chartDays.
  ///
  /// In es, this message translates to:
  /// **'Días sueltos'**
  String get chartDays;

  /// No description provided for @chartFairs.
  ///
  /// In es, this message translates to:
  /// **'Ferias'**
  String get chartFairs;

  /// No description provided for @chartNetProfit.
  ///
  /// In es, this message translates to:
  /// **'Beneficio neto'**
  String get chartNetProfit;

  /// No description provided for @chartDayTitle.
  ///
  /// In es, this message translates to:
  /// **'Día: {date}'**
  String chartDayTitle(Object date);

  /// No description provided for @chartFairTitle.
  ///
  /// In es, this message translates to:
  /// **'🎪 Feria: {fair}'**
  String chartFairTitle(Object fair);

  /// No description provided for @chartRevenue.
  ///
  /// In es, this message translates to:
  /// **'Ingresos: {amount}'**
  String chartRevenue(Object amount);

  /// No description provided for @chartNet.
  ///
  /// In es, this message translates to:
  /// **'Neto: {amount}'**
  String chartNet(Object amount);

  /// No description provided for @chartDetailsTitle.
  ///
  /// In es, this message translates to:
  /// **'Balance detallado'**
  String get chartDetailsTitle;

  /// No description provided for @privacyOffShort.
  ///
  /// In es, this message translates to:
  /// **'Desactivar privacidad'**
  String get privacyOffShort;

  /// No description provided for @privacyOnShort.
  ///
  /// In es, this message translates to:
  /// **'Activar privacidad'**
  String get privacyOnShort;

  /// No description provided for @chartEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay ventas para mostrar.'**
  String get chartEmpty;

  /// No description provided for @cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In es, this message translates to:
  /// **'Eliminar'**
  String get delete;

  /// No description provided for @save.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get save;

  /// No description provided for @update.
  ///
  /// In es, this message translates to:
  /// **'Actualizar'**
  String get update;

  /// No description provided for @required.
  ///
  /// In es, this message translates to:
  /// **'Requerido'**
  String get required;

  /// No description provided for @camera.
  ///
  /// In es, this message translates to:
  /// **'Cámara'**
  String get camera;

  /// No description provided for @gallery.
  ///
  /// In es, this message translates to:
  /// **'Galería'**
  String get gallery;

  /// No description provided for @inventoryTitle.
  ///
  /// In es, this message translates to:
  /// **'Inventario'**
  String get inventoryTitle;

  /// No description provided for @photoUpdated.
  ///
  /// In es, this message translates to:
  /// **'📸 ¡Foto actualizada con éxito!'**
  String get photoUpdated;

  /// No description provided for @productDeleted.
  ///
  /// In es, this message translates to:
  /// **'🗑️ Producto eliminado. Sus ventas se conservan.'**
  String get productDeleted;

  /// No description provided for @deleteProductTitle.
  ///
  /// In es, this message translates to:
  /// **'Eliminar producto'**
  String get deleteProductTitle;

  /// No description provided for @deleteProductConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Seguro que quieres eliminar este producto? Desaparecerá del inventario y de la caja, pero sus ventas se conservan.'**
  String get deleteProductConfirm;

  /// No description provided for @editFieldTitle.
  ///
  /// In es, this message translates to:
  /// **'Editar {field}'**
  String editFieldTitle(Object field);

  /// No description provided for @newValue.
  ///
  /// In es, this message translates to:
  /// **'Nuevo valor'**
  String get newValue;

  /// No description provided for @selectPromotion.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar promoción'**
  String get selectPromotion;

  /// No description provided for @appliedPromotion.
  ///
  /// In es, this message translates to:
  /// **'Promoción aplicada'**
  String get appliedPromotion;

  /// No description provided for @noPromotion.
  ///
  /// In es, this message translates to:
  /// **'Sin promoción'**
  String get noPromotion;

  /// No description provided for @promotionUpdated.
  ///
  /// In es, this message translates to:
  /// **'🏷️ Promoción actualizada.'**
  String get promotionUpdated;

  /// No description provided for @takeNewPhoto.
  ///
  /// In es, this message translates to:
  /// **'Tomar nueva foto'**
  String get takeNewPhoto;

  /// No description provided for @chooseGalleryPhoto.
  ///
  /// In es, this message translates to:
  /// **'Elegir de la galería'**
  String get chooseGalleryPhoto;

  /// No description provided for @productUpdated.
  ///
  /// In es, this message translates to:
  /// **'✨ ¡Producto actualizado con éxito!'**
  String get productUpdated;

  /// No description provided for @productCreated.
  ///
  /// In es, this message translates to:
  /// **'🎉 ¡Producto creado con éxito!'**
  String get productCreated;

  /// No description provided for @searchProduct.
  ///
  /// In es, this message translates to:
  /// **'Buscar producto por nombre...'**
  String get searchProduct;

  /// No description provided for @inventoryEmpty.
  ///
  /// In es, this message translates to:
  /// **'¡Empieza añadiendo tus productos!'**
  String get inventoryEmpty;

  /// No description provided for @productsNotFound.
  ///
  /// In es, this message translates to:
  /// **'No se encontraron productos con ese nombre.'**
  String get productsNotFound;

  /// No description provided for @tableActions.
  ///
  /// In es, this message translates to:
  /// **'ACCIONES'**
  String get tableActions;

  /// No description provided for @tablePhoto.
  ///
  /// In es, this message translates to:
  /// **'FOTO'**
  String get tablePhoto;

  /// No description provided for @tableName.
  ///
  /// In es, this message translates to:
  /// **'NOMBRE'**
  String get tableName;

  /// No description provided for @tableUnits.
  ///
  /// In es, this message translates to:
  /// **'UNIDADES'**
  String get tableUnits;

  /// No description provided for @tablePrice.
  ///
  /// In es, this message translates to:
  /// **'PRECIO'**
  String get tablePrice;

  /// No description provided for @tableCost.
  ///
  /// In es, this message translates to:
  /// **'COSTE'**
  String get tableCost;

  /// No description provided for @tablePromotion.
  ///
  /// In es, this message translates to:
  /// **'PROMOCIÓN'**
  String get tablePromotion;

  /// No description provided for @editAll.
  ///
  /// In es, this message translates to:
  /// **'Editar todo'**
  String get editAll;

  /// No description provided for @fieldName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get fieldName;

  /// No description provided for @fieldUnits.
  ///
  /// In es, this message translates to:
  /// **'Unidades'**
  String get fieldUnits;

  /// No description provided for @fieldSalePrice.
  ///
  /// In es, this message translates to:
  /// **'Precio de venta'**
  String get fieldSalePrice;

  /// No description provided for @fieldAcquisitionCost.
  ///
  /// In es, this message translates to:
  /// **'Coste de adquisición'**
  String get fieldAcquisitionCost;

  /// No description provided for @nameUpdated.
  ///
  /// In es, this message translates to:
  /// **'✏️ Nombre actualizado.'**
  String get nameUpdated;

  /// No description provided for @stockUpdated.
  ///
  /// In es, this message translates to:
  /// **'📦 Stock actualizado.'**
  String get stockUpdated;

  /// No description provided for @salePriceUpdated.
  ///
  /// In es, this message translates to:
  /// **'💰 Precio de venta actualizado.'**
  String get salePriceUpdated;

  /// No description provided for @costUpdated.
  ///
  /// In es, this message translates to:
  /// **'📉 Coste actualizado.'**
  String get costUpdated;

  /// No description provided for @productFormEditTitle.
  ///
  /// In es, this message translates to:
  /// **'Editar producto'**
  String get productFormEditTitle;

  /// No description provided for @productFormNewTitle.
  ///
  /// In es, this message translates to:
  /// **'Nuevo producto'**
  String get productFormNewTitle;

  /// No description provided for @productName.
  ///
  /// In es, this message translates to:
  /// **'Nombre del producto'**
  String get productName;

  /// No description provided for @unitsInStock.
  ///
  /// In es, this message translates to:
  /// **'Unidades en stock'**
  String get unitsInStock;

  /// No description provided for @salePrice.
  ///
  /// In es, this message translates to:
  /// **'Precio de venta'**
  String get salePrice;

  /// No description provided for @acquisitionCost.
  ///
  /// In es, this message translates to:
  /// **'Coste'**
  String get acquisitionCost;

  /// No description provided for @promotionFormEditTitle.
  ///
  /// In es, this message translates to:
  /// **'Editar promoción'**
  String get promotionFormEditTitle;

  /// No description provided for @promotionFormNewTitle.
  ///
  /// In es, this message translates to:
  /// **'Nueva promoción'**
  String get promotionFormNewTitle;

  /// No description provided for @offerName.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la oferta'**
  String get offerName;

  /// No description provided for @minimumQuantity.
  ///
  /// In es, this message translates to:
  /// **'Cantidad mínima'**
  String get minimumQuantity;

  /// No description provided for @validNumberRequired.
  ///
  /// In es, this message translates to:
  /// **'Número válido requerido'**
  String get validNumberRequired;

  /// No description provided for @bundleTotalPrice.
  ///
  /// In es, this message translates to:
  /// **'Precio del lote'**
  String get bundleTotalPrice;

  /// No description provided for @discountPercentage.
  ///
  /// In es, this message translates to:
  /// **'Porcentaje de descuento'**
  String get discountPercentage;

  /// No description provided for @validValueRequired.
  ///
  /// In es, this message translates to:
  /// **'Valor válido requerido'**
  String get validValueRequired;

  /// No description provided for @promotionCreated.
  ///
  /// In es, this message translates to:
  /// **'🎉 ¡Promoción creada con éxito!'**
  String get promotionCreated;

  /// No description provided for @deletePromotionTitle.
  ///
  /// In es, this message translates to:
  /// **'Eliminar promoción'**
  String get deletePromotionTitle;

  /// No description provided for @confirmDeletePromotion.
  ///
  /// In es, this message translates to:
  /// **'¿Seguro que deseas eliminar la promoción \"{name}\"? Los productos vinculados se quedarán sin promoción.'**
  String confirmDeletePromotion(Object name);

  /// No description provided for @promotionDeleted.
  ///
  /// In es, this message translates to:
  /// **'🗑️ Promoción eliminada correctamente.'**
  String get promotionDeleted;

  /// No description provided for @searchPromotion.
  ///
  /// In es, this message translates to:
  /// **'Buscar promoción por nombre...'**
  String get searchPromotion;

  /// No description provided for @promotionsEmpty.
  ///
  /// In es, this message translates to:
  /// **'No hay promociones creadas. Crea una con el botón +'**
  String get promotionsEmpty;

  /// No description provided for @promotionsNotFound.
  ///
  /// In es, this message translates to:
  /// **'No se encontraron promociones con ese nombre.'**
  String get promotionsNotFound;

  /// No description provided for @promotionBundleSummary.
  ///
  /// In es, this message translates to:
  /// **'Llevando {quantity} unidades por {price} €'**
  String promotionBundleSummary(Object quantity, Object price);

  /// No description provided for @promotionPercentSummary.
  ///
  /// In es, this message translates to:
  /// **'{percent} de descuento a partir de {quantity} uds.'**
  String promotionPercentSummary(Object percent, Object quantity);

  /// No description provided for @promotionUpdatedSuccess.
  ///
  /// In es, this message translates to:
  /// **'✨ ¡Promoción actualizada con éxito!'**
  String get promotionUpdatedSuccess;

  /// No description provided for @packsTitle.
  ///
  /// In es, this message translates to:
  /// **'Packs'**
  String get packsTitle;

  /// No description provided for @searchPacks.
  ///
  /// In es, this message translates to:
  /// **'Buscar pack o producto dentro de los packs...'**
  String get searchPacks;

  /// No description provided for @packsEmpty.
  ///
  /// In es, this message translates to:
  /// **'No hay packs creados todavía.'**
  String get packsEmpty;

  /// No description provided for @packsNotFound.
  ///
  /// In es, this message translates to:
  /// **'No se encontraron packs o componentes con ese nombre.'**
  String get packsNotFound;

  /// No description provided for @packDismantled.
  ///
  /// In es, this message translates to:
  /// **'1 pack \"{pack}\" deshecho: sus productos vuelven al inventario.'**
  String packDismantled(Object pack);

  /// No description provided for @packStockMissing.
  ///
  /// In es, this message translates to:
  /// **'Falta stock de \"{product}\" (necesitas {quantity} uds más en almacén).'**
  String packStockMissing(Object product, Object quantity);

  /// No description provided for @packAssembled.
  ///
  /// In es, this message translates to:
  /// **'1 pack \"{pack}\" preparado.'**
  String packAssembled(Object pack);

  /// No description provided for @packNeedProducts.
  ///
  /// In es, this message translates to:
  /// **'Primero necesitas productos activos en el inventario.'**
  String get packNeedProducts;

  /// No description provided for @packCreated.
  ///
  /// In es, this message translates to:
  /// **'¡Pack creado con éxito!'**
  String get packCreated;

  /// No description provided for @packModified.
  ///
  /// In es, this message translates to:
  /// **'¡Pack modificado con éxito!'**
  String get packModified;

  /// No description provided for @deletePackTitle.
  ///
  /// In es, this message translates to:
  /// **'Eliminar pack'**
  String get deletePackTitle;

  /// No description provided for @confirmDeletePack.
  ///
  /// In es, this message translates to:
  /// **'¿Seguro que deseas eliminar \"{pack}\"? {quantity, plural, =0{No hay packs preparados.} =1{Los productos del pack preparado volverán al inventario.} other{Los productos de los {quantity} packs preparados volverán al inventario.}} Los tickets antiguos que lo incluyen se conservan.'**
  String confirmDeletePack(Object pack, num quantity);

  /// No description provided for @packDeleted.
  ///
  /// In es, this message translates to:
  /// **'Pack eliminado: sus productos vuelven al inventario.'**
  String get packDeleted;

  /// No description provided for @createPackTitle.
  ///
  /// In es, this message translates to:
  /// **'Nuevo pack'**
  String get createPackTitle;

  /// No description provided for @editPackTitle.
  ///
  /// In es, this message translates to:
  /// **'Editar pack'**
  String get editPackTitle;

  /// No description provided for @packComponents.
  ///
  /// In es, this message translates to:
  /// **'Componentes del pack'**
  String get packComponents;

  /// No description provided for @packEmpty.
  ///
  /// In es, this message translates to:
  /// **'No hay productos en este pack.'**
  String get packEmpty;

  /// No description provided for @packName.
  ///
  /// In es, this message translates to:
  /// **'Nombre del pack'**
  String get packName;

  /// No description provided for @packPrice.
  ///
  /// In es, this message translates to:
  /// **'Precio del pack'**
  String get packPrice;

  /// No description provided for @packStartingStock.
  ///
  /// In es, this message translates to:
  /// **'Stock inicial'**
  String get packStartingStock;

  /// No description provided for @packStockDetails.
  ///
  /// In es, this message translates to:
  /// **'Almacén: {available} (Req: {required})'**
  String packStockDetails(Object available, Object required);

  /// No description provided for @packComponentsPerUnit.
  ///
  /// In es, this message translates to:
  /// **'Cada pack lleva'**
  String get packComponentsPerUnit;

  /// No description provided for @productOutOfStock.
  ///
  /// In es, this message translates to:
  /// **'Este producto está sin stock.'**
  String get productOutOfStock;

  /// No description provided for @packOutOfStock.
  ///
  /// In es, this message translates to:
  /// **'No quedan packs de este tipo.'**
  String get packOutOfStock;

  /// No description provided for @noMoreProductStock.
  ///
  /// In es, this message translates to:
  /// **'No hay más stock disponible de este producto.'**
  String get noMoreProductStock;

  /// No description provided for @noMorePackStock.
  ///
  /// In es, this message translates to:
  /// **'No hay más unidades en stock de este pack.'**
  String get noMorePackStock;

  /// No description provided for @productRemovedFromCart.
  ///
  /// In es, this message translates to:
  /// **'{name} eliminado del carrito'**
  String productRemovedFromCart(Object name);

  /// No description provided for @packRemovedFromCart.
  ///
  /// In es, this message translates to:
  /// **'Pack {name} eliminado del carrito'**
  String packRemovedFromCart(Object name);

  /// No description provided for @salesTitle.
  ///
  /// In es, this message translates to:
  /// **'Caja (TPV)'**
  String get salesTitle;

  /// No description provided for @salesProductsTab.
  ///
  /// In es, this message translates to:
  /// **'Productos'**
  String get salesProductsTab;

  /// No description provided for @salesPacksTab.
  ///
  /// In es, this message translates to:
  /// **'Packs'**
  String get salesPacksTab;

  /// No description provided for @searchProducts.
  ///
  /// In es, this message translates to:
  /// **'Buscar producto...'**
  String get searchProducts;

  /// No description provided for @searchPacksOrComponents.
  ///
  /// In es, this message translates to:
  /// **'Buscar pack o componente...'**
  String get searchPacksOrComponents;

  /// No description provided for @noPacksFound.
  ///
  /// In es, this message translates to:
  /// **'No se encontraron packs.'**
  String get noPacksFound;

  /// No description provided for @cartItemsCount.
  ///
  /// In es, this message translates to:
  /// **'Artículos: {count}'**
  String cartItemsCount(Object count);

  /// No description provided for @cartTotal.
  ///
  /// In es, this message translates to:
  /// **'Total: {amount} €'**
  String cartTotal(Object amount);

  /// No description provided for @checkout.
  ///
  /// In es, this message translates to:
  /// **'COBRAR'**
  String get checkout;

  /// No description provided for @cartEmpty.
  ///
  /// In es, this message translates to:
  /// **'El carrito está vacío'**
  String get cartEmpty;

  /// No description provided for @promoAppliedName.
  ///
  /// In es, this message translates to:
  /// **'Oferta aplicada: {name}'**
  String promoAppliedName(Object name);

  /// No description provided for @promoAvailableName.
  ///
  /// In es, this message translates to:
  /// **'Promo disponible: {name}'**
  String promoAvailableName(Object name);

  /// No description provided for @pricePerUnit.
  ///
  /// In es, this message translates to:
  /// **'{amount} €/ud'**
  String pricePerUnit(Object amount);

  /// No description provided for @pricePerPack.
  ///
  /// In es, this message translates to:
  /// **'{amount} €/pack'**
  String pricePerPack(Object amount);

  /// No description provided for @outOfStock.
  ///
  /// In es, this message translates to:
  /// **'Agotado'**
  String get outOfStock;

  /// No description provided for @unitsRemaining.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Queda 1 ud.} other{Quedan {count} uds.}}'**
  String unitsRemaining(int count);

  /// No description provided for @unitCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 ud.} other{{count} uds.}}'**
  String unitCount(int count);

  /// No description provided for @offerApplied.
  ///
  /// In es, this message translates to:
  /// **'Oferta aplicada'**
  String get offerApplied;

  /// No description provided for @addToCart.
  ///
  /// In es, this message translates to:
  /// **'Añadir al carrito'**
  String get addToCart;

  /// No description provided for @closePreview.
  ///
  /// In es, this message translates to:
  /// **'Cerrar vista previa'**
  String get closePreview;

  /// No description provided for @refundTitle.
  ///
  /// In es, this message translates to:
  /// **'Devolución del ticket #{ticket}'**
  String refundTitle(Object ticket);

  /// No description provided for @refundInstruction.
  ///
  /// In es, this message translates to:
  /// **'Indica cuántas unidades devuelves de cada artículo:'**
  String get refundInstruction;

  /// No description provided for @looseProducts.
  ///
  /// In es, this message translates to:
  /// **'Productos sueltos'**
  String get looseProducts;

  /// No description provided for @unknown.
  ///
  /// In es, this message translates to:
  /// **'Desconocido'**
  String get unknown;

  /// No description provided for @purchasedItemSummary.
  ///
  /// In es, this message translates to:
  /// **'Compradas: {quantity}  •  Abonado: {amount} €'**
  String purchasedItemSummary(Object quantity, Object amount);

  /// No description provided for @packsBundles.
  ///
  /// In es, this message translates to:
  /// **'Packs'**
  String get packsBundles;

  /// No description provided for @packNameLabel.
  ///
  /// In es, this message translates to:
  /// **'{name} (Pack)'**
  String packNameLabel(Object name);

  /// No description provided for @purchasedPackSummary.
  ///
  /// In es, this message translates to:
  /// **'Comprados: {quantity}  •  Abonado: {amount} €'**
  String purchasedPackSummary(Object quantity, Object amount);

  /// No description provided for @openPackRestock.
  ///
  /// In es, this message translates to:
  /// **'Pack abierto (devolver piezas)'**
  String get openPackRestock;

  /// No description provided for @openPackRestockSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Suma stock a los artículos individuales.'**
  String get openPackRestockSubtitle;

  /// No description provided for @refundTotalLabel.
  ///
  /// In es, this message translates to:
  /// **'Total a reembolsar al cliente'**
  String get refundTotalLabel;

  /// No description provided for @refundAutoHelp.
  ///
  /// In es, this message translates to:
  /// **'Cálculo automático de ruptura de promoción. Editable si es necesario.'**
  String get refundAutoHelp;

  /// No description provided for @refundCannotExceed.
  ///
  /// In es, this message translates to:
  /// **'No puedes devolver más de lo que cobró el ticket.'**
  String get refundCannotExceed;

  /// No description provided for @refundSuccess.
  ///
  /// In es, this message translates to:
  /// **'Devolución procesada y contabilidad rebalanceada.'**
  String get refundSuccess;

  /// No description provided for @confirm.
  ///
  /// In es, this message translates to:
  /// **'Confirmar'**
  String get confirm;

  /// No description provided for @assignFairTitle.
  ///
  /// In es, this message translates to:
  /// **'Agrupar en feria'**
  String get assignFairTitle;

  /// No description provided for @fairUnassigned.
  ///
  /// In es, this message translates to:
  /// **'Feria desasignada correctamente.'**
  String get fairUnassigned;

  /// No description provided for @salesGroupedFair.
  ///
  /// In es, this message translates to:
  /// **'Ventas agrupadas en \"{fair}\" con éxito.'**
  String salesGroupedFair(Object fair);

  /// No description provided for @searchHistory.
  ///
  /// In es, this message translates to:
  /// **'Buscar ticket, artículo, feria...'**
  String get searchHistory;

  /// No description provided for @salesHistoryEmpty.
  ///
  /// In es, this message translates to:
  /// **'No hay ventas registradas aún.'**
  String get salesHistoryEmpty;

  /// No description provided for @historyNoResults.
  ///
  /// In es, this message translates to:
  /// **'No hay resultados para tu búsqueda.'**
  String get historyNoResults;

  /// No description provided for @ticketCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 ticket registrado} other{{count} tickets registrados}}'**
  String ticketCount(int count);

  /// No description provided for @changeFair.
  ///
  /// In es, this message translates to:
  /// **'Cambiar feria'**
  String get changeFair;

  /// No description provided for @groupIntoFair.
  ///
  /// In es, this message translates to:
  /// **'Agrupar en feria'**
  String get groupIntoFair;

  /// No description provided for @ticketTitle.
  ///
  /// In es, this message translates to:
  /// **'Ticket #{ticket}'**
  String ticketTitle(Object ticket);

  /// No description provided for @discountApplied.
  ///
  /// In es, this message translates to:
  /// **'Dto aplicado'**
  String get discountApplied;

  /// No description provided for @refund.
  ///
  /// In es, this message translates to:
  /// **'Devolución'**
  String get refund;

  /// No description provided for @refundTitleHistory.
  ///
  /// In es, this message translates to:
  /// **'Tickets y ferias'**
  String get refundTitleHistory;

  /// No description provided for @exportPrompt.
  ///
  /// In es, this message translates to:
  /// **'Selecciona dónde guardar la copia...'**
  String get exportPrompt;

  /// No description provided for @backupSaved.
  ///
  /// In es, this message translates to:
  /// **'✨ ¡Copia de seguridad guardada con éxito!'**
  String get backupSaved;

  /// No description provided for @exportFailed.
  ///
  /// In es, this message translates to:
  /// **'Exportación cancelada u ocurrió un error.'**
  String get exportFailed;

  /// No description provided for @restorePrompt.
  ///
  /// In es, this message translates to:
  /// **'Busca el archivo de respaldo en tu dispositivo...'**
  String get restorePrompt;

  /// No description provided for @restoreFailed.
  ///
  /// In es, this message translates to:
  /// **'Restauración cancelada u ocurrió un error.'**
  String get restoreFailed;

  /// No description provided for @databaseRestoredTitle.
  ///
  /// In es, this message translates to:
  /// **'Copia restaurada'**
  String get databaseRestoredTitle;

  /// No description provided for @databaseRestoredMessage.
  ///
  /// In es, this message translates to:
  /// **'Los datos se han restaurado. Hay que reiniciar la app para aplicar los cambios con seguridad.'**
  String get databaseRestoredMessage;

  /// No description provided for @restartNow.
  ///
  /// In es, this message translates to:
  /// **'Reiniciar ahora'**
  String get restartNow;

  /// No description provided for @dataManagementTitle.
  ///
  /// In es, this message translates to:
  /// **'Copias y sincronización'**
  String get dataManagementTitle;

  /// No description provided for @syncByQrTitle.
  ///
  /// In es, this message translates to:
  /// **'Sincronización por QR (ferias)'**
  String get syncByQrTitle;

  /// No description provided for @syncByQrDescription.
  ///
  /// In es, this message translates to:
  /// **'Copia todos los datos a otro móvil cercano escaneando un QR, sin Wi‑Fi. Los datos del móvil que recibe se sustituyen.'**
  String get syncByQrDescription;

  /// No description provided for @backupSectionTitle.
  ///
  /// In es, this message translates to:
  /// **'COPIAS DE SEGURIDAD EN ARCHIVO'**
  String get backupSectionTitle;

  /// No description provided for @exportBackupTitle.
  ///
  /// In es, this message translates to:
  /// **'Exportar copia de seguridad'**
  String get exportBackupTitle;

  /// No description provided for @exportBackupDescription.
  ///
  /// In es, this message translates to:
  /// **'Guarda un archivo de respaldo de tu base de datos.'**
  String get exportBackupDescription;

  /// No description provided for @restoreBackupTitle.
  ///
  /// In es, this message translates to:
  /// **'Restaurar copia de seguridad'**
  String get restoreBackupTitle;

  /// No description provided for @restoreBackupDescription.
  ///
  /// In es, this message translates to:
  /// **'Carga un archivo de respaldo previo para recuperar datos.'**
  String get restoreBackupDescription;

  /// No description provided for @syncServerReady.
  ///
  /// In es, this message translates to:
  /// **'📡 Servidor listo. Muestra el QR al dispositivo receptor.'**
  String get syncServerReady;

  /// No description provided for @syncServerStopped.
  ///
  /// In es, this message translates to:
  /// **'Servidor de sincronización cerrado.'**
  String get syncServerStopped;

  /// No description provided for @scannerTitle.
  ///
  /// In es, this message translates to:
  /// **'Escanear QR de sincronización'**
  String get scannerTitle;

  /// No description provided for @syncVerifyNetwork.
  ///
  /// In es, this message translates to:
  /// **'Verificando red...'**
  String get syncVerifyNetwork;

  /// No description provided for @syncErrorPrefix.
  ///
  /// In es, this message translates to:
  /// **'❌ Error: {message}'**
  String syncErrorPrefix(Object message);

  /// No description provided for @syncSuccessTitle.
  ///
  /// In es, this message translates to:
  /// **'¡Sincronización completada!'**
  String get syncSuccessTitle;

  /// No description provided for @syncSuccessMessage.
  ///
  /// In es, this message translates to:
  /// **'La base de datos se ha clonado correctamente desde el otro dispositivo. Es necesario reiniciar la aplicación para aplicar los cambios de forma segura.'**
  String get syncSuccessMessage;

  /// No description provided for @syncTitle.
  ///
  /// In es, this message translates to:
  /// **'Sincronización de dispositivos'**
  String get syncTitle;

  /// No description provided for @syncLocalTitle.
  ///
  /// In es, this message translates to:
  /// **'Clonar a otro móvil'**
  String get syncLocalTitle;

  /// No description provided for @syncLocalDescription.
  ///
  /// In es, this message translates to:
  /// **'Uno emite y el otro escanea el QR. No hace falta Wi‑Fi: la app crea su propio punto de acceso.'**
  String get syncLocalDescription;

  /// No description provided for @syncEmitData.
  ///
  /// In es, this message translates to:
  /// **'📤 Emitir Datos (Crear QR)'**
  String get syncEmitData;

  /// No description provided for @syncReceiveData.
  ///
  /// In es, this message translates to:
  /// **'📥 Recibir datos (escanear QR)'**
  String get syncReceiveData;

  /// No description provided for @syncScanFromReceiver.
  ///
  /// In es, this message translates to:
  /// **'Escanea este código desde el receptor:'**
  String get syncScanFromReceiver;

  /// No description provided for @syncActiveIp.
  ///
  /// In es, this message translates to:
  /// **'IP activa: {ip}'**
  String syncActiveIp(Object ip);

  /// No description provided for @syncStopBroadcast.
  ///
  /// In es, this message translates to:
  /// **'Detener emisión'**
  String get syncStopBroadcast;

  /// No description provided for @syncNoIp.
  ///
  /// In es, this message translates to:
  /// **'No se pudo detectar la IP. ¿Estás conectado a un Wi-Fi o Hotspot activo?'**
  String get syncNoIp;

  /// No description provided for @syncLocalDbMissing.
  ///
  /// In es, this message translates to:
  /// **'La base de datos local no existe.'**
  String get syncLocalDbMissing;

  /// No description provided for @syncStartFailed.
  ///
  /// In es, this message translates to:
  /// **'Error al iniciar el servidor local.'**
  String get syncStartFailed;

  /// No description provided for @syncNoNetwork.
  ///
  /// In es, this message translates to:
  /// **'⚠️ No tienes red. Conéctate al Wi-Fi o Hotspot del emisor.'**
  String get syncNoNetwork;

  /// No description provided for @syncDifferentNetworks.
  ///
  /// In es, this message translates to:
  /// **'⚠️ Parece que estáis en Wi-Fis distintas (Emisor: {sender}.x / Tú: {receiver}.x)'**
  String syncDifferentNetworks(Object sender, Object receiver);

  /// No description provided for @syncSearchingConnection.
  ///
  /// In es, this message translates to:
  /// **'Buscando conexión... (Intento {attempt}/{maximum})'**
  String syncSearchingConnection(Object attempt, Object maximum);

  /// No description provided for @syncDownloadingPercent.
  ///
  /// In es, this message translates to:
  /// **'Descargando... {percent}%'**
  String syncDownloadingPercent(Object percent);

  /// No description provided for @syncDownloadingMegabytes.
  ///
  /// In es, this message translates to:
  /// **'Descargando... {amount} MB'**
  String syncDownloadingMegabytes(Object amount);

  /// No description provided for @syncNetworkCutRetry.
  ///
  /// In es, this message translates to:
  /// **'Corte de red. Reintentando...'**
  String get syncNetworkCutRetry;

  /// No description provided for @syncUnstableDownload.
  ///
  /// In es, this message translates to:
  /// **'Conexión inestable. No se pudo completar la descarga.'**
  String get syncUnstableDownload;

  /// No description provided for @syncInstalling.
  ///
  /// In es, this message translates to:
  /// **'Instalando datos de forma segura...'**
  String get syncInstalling;

  /// No description provided for @syncCompleted.
  ///
  /// In es, this message translates to:
  /// **'¡Sincronización completada con éxito!'**
  String get syncCompleted;

  /// No description provided for @syncApplyFailed.
  ///
  /// In es, this message translates to:
  /// **'Error al aplicar datos. Se restauró tu BD original.'**
  String get syncApplyFailed;

  /// No description provided for @syncServerRejected.
  ///
  /// In es, this message translates to:
  /// **'El servidor rechazó la conexión.'**
  String get syncServerRejected;

  /// No description provided for @syncNetworkRetry.
  ///
  /// In es, this message translates to:
  /// **'Pérdida de red... (Reintento {attempt})'**
  String syncNetworkRetry(Object attempt);

  /// No description provided for @syncSenderNotFound.
  ///
  /// In es, this message translates to:
  /// **'No se encontró el emisor. Revisa el Wi-Fi/Hotspot.'**
  String get syncSenderNotFound;

  /// No description provided for @packAddAtLeastOne.
  ///
  /// In es, this message translates to:
  /// **'Añade al menos 1 producto al pack con «Añadir producto».'**
  String get packAddAtLeastOne;

  /// No description provided for @packInsufficientStock.
  ///
  /// In es, this message translates to:
  /// **'No hay suficiente \"{product}\" para preparar {quantity} packs.'**
  String packInsufficientStock(Object product, Object quantity);

  /// No description provided for @databaseDeleteTitle.
  ///
  /// In es, this message translates to:
  /// **'Borrar toda la base de datos'**
  String get databaseDeleteTitle;

  /// No description provided for @databaseDeleteDescription.
  ///
  /// In es, this message translates to:
  /// **'Eliminará productos, packs, promociones, ventas e historial.'**
  String get databaseDeleteDescription;

  /// No description provided for @databaseDeleteWarning.
  ///
  /// In es, this message translates to:
  /// **'Se eliminarán permanentemente todos los datos de esta aplicación. Esta acción no se puede deshacer.'**
  String get databaseDeleteWarning;

  /// No description provided for @databaseDeleteContinue.
  ///
  /// In es, this message translates to:
  /// **'Continuar'**
  String get databaseDeleteContinue;

  /// No description provided for @databaseDeleteFinalTitle.
  ///
  /// In es, this message translates to:
  /// **'Confirmación final'**
  String get databaseDeleteFinalTitle;

  /// No description provided for @databaseDeleteFinalWarning.
  ///
  /// In es, this message translates to:
  /// **'¿Confirmas que quieres borrar definitivamente toda la base de datos?'**
  String get databaseDeleteFinalWarning;

  /// No description provided for @databaseDeleteConfirm.
  ///
  /// In es, this message translates to:
  /// **'Borrar todo'**
  String get databaseDeleteConfirm;

  /// No description provided for @databaseDeleteFailure.
  ///
  /// In es, this message translates to:
  /// **'No se pudo borrar la base de datos.'**
  String get databaseDeleteFailure;

  /// No description provided for @databaseDeletedTitle.
  ///
  /// In es, this message translates to:
  /// **'Base de datos borrada'**
  String get databaseDeletedTitle;

  /// No description provided for @databaseDeletedMessage.
  ///
  /// In es, this message translates to:
  /// **'La base de datos está vacía. Reinicia la aplicación para continuar.'**
  String get databaseDeletedMessage;

  /// No description provided for @unknownDeleted.
  ///
  /// In es, this message translates to:
  /// **'Desconocido o eliminado'**
  String get unknownDeleted;

  /// No description provided for @unknownPackDeleted.
  ///
  /// In es, this message translates to:
  /// **'Pack desconocido o eliminado'**
  String get unknownPackDeleted;

  /// No description provided for @paymentMethodTitle.
  ///
  /// In es, this message translates to:
  /// **'Método de pago'**
  String get paymentMethodTitle;

  /// No description provided for @paymentCash.
  ///
  /// In es, this message translates to:
  /// **'Efectivo'**
  String get paymentCash;

  /// No description provided for @paymentPaypal.
  ///
  /// In es, this message translates to:
  /// **'PayPal'**
  String get paymentPaypal;

  /// No description provided for @paymentBizum.
  ///
  /// In es, this message translates to:
  /// **'Bizum'**
  String get paymentBizum;

  /// No description provided for @refundViaMethod.
  ///
  /// In es, this message translates to:
  /// **'Se devolverá por {method} (método original)'**
  String refundViaMethod(String method);

  /// No description provided for @revenueByPaymentMethod.
  ///
  /// In es, this message translates to:
  /// **'INGRESOS POR MÉTODO DE PAGO'**
  String get revenueByPaymentMethod;

  /// No description provided for @paymentUnspecified.
  ///
  /// In es, this message translates to:
  /// **'Sin especificar'**
  String get paymentUnspecified;

  /// No description provided for @refundMethodUnknown.
  ///
  /// In es, this message translates to:
  /// **'Venta sin método registrado: devuelve por donde se cobró'**
  String get refundMethodUnknown;

  /// No description provided for @chartFilterAll.
  ///
  /// In es, this message translates to:
  /// **'Todo'**
  String get chartFilterAll;

  /// No description provided for @chartMargin.
  ///
  /// In es, this message translates to:
  /// **'MARGEN'**
  String get chartMargin;

  /// No description provided for @chartTapHint.
  ///
  /// In es, this message translates to:
  /// **'Toca una barra para ver su detalle'**
  String get chartTapHint;

  /// No description provided for @chartHistory.
  ///
  /// In es, this message translates to:
  /// **'HISTORIAL'**
  String get chartHistory;

  /// No description provided for @chartNoDataForFilter.
  ///
  /// In es, this message translates to:
  /// **'No hay datos para este filtro.'**
  String get chartNoDataForFilter;

  /// No description provided for @inventoryFilterAll.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get inventoryFilterAll;

  /// No description provided for @inventoryFilterLow.
  ///
  /// In es, this message translates to:
  /// **'Stock bajo'**
  String get inventoryFilterLow;

  /// No description provided for @inventoryFilterOut.
  ///
  /// In es, this message translates to:
  /// **'Agotados'**
  String get inventoryFilterOut;

  /// No description provided for @inventoryFilterPromo.
  ///
  /// In es, this message translates to:
  /// **'Con promoción'**
  String get inventoryFilterPromo;

  /// No description provided for @inventorySummary.
  ///
  /// In es, this message translates to:
  /// **'{products, plural, =1{1 producto} other{{products} productos}} · {units, plural, =1{1 ud.} other{{units} uds.}} · {out, plural, =1{1 agotado} other{{out} agotados}}'**
  String inventorySummary(int products, int units, int out);

  /// No description provided for @inventoryMargin.
  ///
  /// In es, this message translates to:
  /// **'Margen'**
  String get inventoryMargin;

  /// No description provided for @inventoryCostMargin.
  ///
  /// In es, this message translates to:
  /// **'Coste {cost} · {margin}'**
  String inventoryCostMargin(String cost, String margin);

  /// No description provided for @invalidNumber.
  ///
  /// In es, this message translates to:
  /// **'Introduce un número válido (ej. 12,50; máx. 9.999.999,99)'**
  String get invalidNumber;

  /// No description provided for @trashSlideTitle.
  ///
  /// In es, this message translates to:
  /// **'Último paso'**
  String get trashSlideTitle;

  /// No description provided for @trashSlideHint.
  ///
  /// In es, this message translates to:
  /// **'Desliza la base de datos hasta la papelera para borrarlo todo'**
  String get trashSlideHint;

  /// No description provided for @trashSlideRelease.
  ///
  /// In es, this message translates to:
  /// **'Suelta para borrar'**
  String get trashSlideRelease;

  /// No description provided for @trashSlideDrag.
  ///
  /// In es, this message translates to:
  /// **'Desliza →'**
  String get trashSlideDrag;

  /// No description provided for @syncEmitHotspot.
  ///
  /// In es, this message translates to:
  /// **'Emitir sin Wi‑Fi'**
  String get syncEmitHotspot;

  /// No description provided for @syncEmitHotspotHint.
  ///
  /// In es, this message translates to:
  /// **'Crea un punto de acceso temporal: no hace falta ninguna red'**
  String get syncEmitHotspotHint;

  /// No description provided for @syncEmitSameWifi.
  ///
  /// In es, this message translates to:
  /// **'Emitir por la misma red Wi‑Fi'**
  String get syncEmitSameWifi;

  /// No description provided for @syncHotspotStarting.
  ///
  /// In es, this message translates to:
  /// **'Creando punto de acceso…'**
  String get syncHotspotStarting;

  /// No description provided for @syncHotspotNetwork.
  ///
  /// In es, this message translates to:
  /// **'Red: {ssid}'**
  String syncHotspotNetwork(String ssid);

  /// No description provided for @syncHotspotPassword.
  ///
  /// In es, this message translates to:
  /// **'Contraseña: {password}'**
  String syncHotspotPassword(String password);

  /// No description provided for @syncConnectingToSender.
  ///
  /// In es, this message translates to:
  /// **'Conectando a la red del emisor… acepta el aviso de Android'**
  String get syncConnectingToSender;

  /// No description provided for @syncHotspotPermissionDenied.
  ///
  /// In es, this message translates to:
  /// **'Sin el permiso de dispositivos cercanos no se puede crear el punto de acceso.'**
  String get syncHotspotPermissionDenied;

  /// No description provided for @syncHotspotLocationOff.
  ///
  /// In es, this message translates to:
  /// **'Activa la ubicación del móvil para crear el punto de acceso.'**
  String get syncHotspotLocationOff;

  /// No description provided for @syncHotspotIncompatible.
  ///
  /// In es, this message translates to:
  /// **'Desactiva el punto de acceso o compartir conexión del móvil e inténtalo de nuevo.'**
  String get syncHotspotIncompatible;

  /// No description provided for @syncHotspotUnsupported.
  ///
  /// In es, this message translates to:
  /// **'Este móvil no puede crear el punto de acceso. Usa la opción de misma red Wi‑Fi.'**
  String get syncHotspotUnsupported;

  /// No description provided for @syncHotspotFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo crear el punto de acceso.'**
  String get syncHotspotFailed;

  /// No description provided for @syncConnectFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo conectar a la red del emisor. ¿Aceptaste la conexión?'**
  String get syncConnectFailed;

  /// No description provided for @syncManualConnectTitle.
  ///
  /// In es, this message translates to:
  /// **'Conéctate a la red del emisor'**
  String get syncManualConnectTitle;

  /// No description provided for @syncManualConnectBody.
  ///
  /// In es, this message translates to:
  /// **'Este móvil no puede conectarse solo. Ve a Ajustes › Wi‑Fi, conéctate a esta red y vuelve aquí:'**
  String get syncManualConnectBody;

  /// No description provided for @syncManualConnectDone.
  ///
  /// In es, this message translates to:
  /// **'Ya estoy conectado'**
  String get syncManualConnectDone;

  /// No description provided for @syncOpenSettings.
  ///
  /// In es, this message translates to:
  /// **'Abrir ajustes'**
  String get syncOpenSettings;

  /// No description provided for @syncInvalidQr.
  ///
  /// In es, this message translates to:
  /// **'Este QR no es de KeepInventory.'**
  String get syncInvalidQr;

  /// No description provided for @syncApprovalTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Permitir copiar tus datos?'**
  String get syncApprovalTitle;

  /// No description provided for @syncApprovalBody.
  ///
  /// In es, this message translates to:
  /// **'{device} quiere copiar todo tu inventario, packs, promociones y ventas.'**
  String syncApprovalBody(String device);

  /// No description provided for @syncApprovalCode.
  ///
  /// In es, this message translates to:
  /// **'Código: {code}'**
  String syncApprovalCode(String code);

  /// No description provided for @syncApprovalCodeHint.
  ///
  /// In es, this message translates to:
  /// **'Permite solo si el otro móvil muestra el mismo código.'**
  String get syncApprovalCodeHint;

  /// No description provided for @syncApprovalAllow.
  ///
  /// In es, this message translates to:
  /// **'Permitir'**
  String get syncApprovalAllow;

  /// No description provided for @syncApprovalDeny.
  ///
  /// In es, this message translates to:
  /// **'Rechazar'**
  String get syncApprovalDeny;

  /// No description provided for @syncWaitingApproval.
  ///
  /// In es, this message translates to:
  /// **'Esperando a que el emisor acepte… Código: {code}'**
  String syncWaitingApproval(String code);

  /// No description provided for @syncDeniedBySender.
  ///
  /// In es, this message translates to:
  /// **'El emisor ha rechazado la solicitud.'**
  String get syncDeniedBySender;

  /// No description provided for @syncApprovalTimeout.
  ///
  /// In es, this message translates to:
  /// **'El emisor no respondió a tiempo.'**
  String get syncApprovalTimeout;

  /// No description provided for @syncRequestDenied.
  ///
  /// In es, this message translates to:
  /// **'Solicitud rechazada'**
  String get syncRequestDenied;

  /// No description provided for @syncRequestApproved.
  ///
  /// In es, this message translates to:
  /// **'Envío autorizado a {device}'**
  String syncRequestApproved(String device);

  /// No description provided for @navTutorial.
  ///
  /// In es, this message translates to:
  /// **'Tutorial'**
  String get navTutorial;

  /// No description provided for @navTutorialSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Cómo usar la app'**
  String get navTutorialSubtitle;

  /// No description provided for @tutorialSkip.
  ///
  /// In es, this message translates to:
  /// **'Saltar'**
  String get tutorialSkip;

  /// No description provided for @tutorialNext.
  ///
  /// In es, this message translates to:
  /// **'Siguiente'**
  String get tutorialNext;

  /// No description provided for @tutorialBack.
  ///
  /// In es, this message translates to:
  /// **'Atrás'**
  String get tutorialBack;

  /// No description provided for @tutorialStart.
  ///
  /// In es, this message translates to:
  /// **'Empezar'**
  String get tutorialStart;

  /// No description provided for @tutorialWelcomeTitle.
  ///
  /// In es, this message translates to:
  /// **'Bienvenido a KeepInventory'**
  String get tutorialWelcomeTitle;

  /// No description provided for @tutorialWelcomeBody.
  ///
  /// In es, this message translates to:
  /// **'Tu inventario y tu caja en el móvil, sin conexión. Todo está en el menú lateral.'**
  String get tutorialWelcomeBody;

  /// No description provided for @tutorialInventoryTitle.
  ///
  /// In es, this message translates to:
  /// **'1. Da de alta tus productos'**
  String get tutorialInventoryTitle;

  /// No description provided for @tutorialInventoryBody.
  ///
  /// In es, this message translates to:
  /// **'En Inventario pulsa + y pon nombre, precio, coste y unidades; verás tu margen al momento. Si quieres, agrúpalos por categorías (opcional, botón 🏷️ arriba). Para retocar, toca − / + o directamente el dato. Para cambiar varios a la vez, mantén pulsado un producto y elige Editar.'**
  String get tutorialInventoryBody;

  /// No description provided for @tutorialOffersTitle.
  ///
  /// In es, this message translates to:
  /// **'2. Ofertas y packs'**
  String get tutorialOffersTitle;

  /// No description provided for @tutorialOffersBody.
  ///
  /// In es, this message translates to:
  /// **'En Ofertas crea promociones (10 % de descuento, 3 por 12 €…) y combos (camiseta + gorra = 20 €, o cualquier producto de una categoría). Se aplican solas al vender. Desde el menú ⋮ de una promoción puedes ponérsela a toda una categoría. En Packs agrupa productos con su propio precio.'**
  String get tutorialOffersBody;

  /// No description provided for @tutorialSalesTitle.
  ///
  /// In es, this message translates to:
  /// **'3. Vende en segundos'**
  String get tutorialSalesTitle;

  /// No description provided for @tutorialSalesBody.
  ///
  /// In es, this message translates to:
  /// **'En Caja toca los productos para añadirlos al carrito, pulsa COBRAR y elige cómo paga el cliente. Con la etiqueta 🏷️ de cada línea haces un descuento puntual (%, € o precio final). Si falta algo para completar un combo, el carrito te avisa: toca el aviso para ir al producto o ＋ Añadir para meterlo. Si sales de la caja, el carrito se conserva.'**
  String get tutorialSalesBody;

  /// No description provided for @tutorialHistoryTitle.
  ///
  /// In es, this message translates to:
  /// **'4. Tickets y ferias'**
  String get tutorialHistoryTitle;

  /// No description provided for @tutorialHistoryBody.
  ///
  /// In es, this message translates to:
  /// **'En Tickets y ferias tienes el ticket de cada venta. Agrupa los días de una feria con el botón de feria (las ferias quedan guardadas para la próxima). Desde un ticket puedes devolver unidades y el importe se recalcula con las ofertas; las líneas con descuento manual no se devuelven. Un ticket devuelto entero queda como Reembolsado.'**
  String get tutorialHistoryBody;

  /// No description provided for @tutorialDashboardTitle.
  ///
  /// In es, this message translates to:
  /// **'5. Cuadra la caja'**
  String get tutorialDashboardTitle;

  /// No description provided for @tutorialDashboardBody.
  ///
  /// In es, this message translates to:
  /// **'En Inicio ves ingresos, beneficio y lo cobrado por cada método de pago. Ideal para cuadrar la caja al final del día.'**
  String get tutorialDashboardBody;

  /// No description provided for @tutorialDataTitle.
  ///
  /// In es, this message translates to:
  /// **'7. Tus datos, a salvo'**
  String get tutorialDataTitle;

  /// No description provided for @tutorialDataBody.
  ///
  /// In es, this message translates to:
  /// **'En Copias y sincronización haz copias de seguridad o pasa todo a otro móvil con un QR, sin Wi‑Fi (los dos móviles deben tener la misma versión de la app). Puedes volver a ver este tutorial desde el menú, en Ayuda.'**
  String get tutorialDataBody;

  /// No description provided for @inventorySortReset.
  ///
  /// In es, this message translates to:
  /// **'Tocar para volver al orden por defecto'**
  String get inventorySortReset;

  /// No description provided for @inventorySortTitle.
  ///
  /// In es, this message translates to:
  /// **'Ordenar'**
  String get inventorySortTitle;

  /// No description provided for @inventorySortDefault.
  ///
  /// In es, this message translates to:
  /// **'Por defecto'**
  String get inventorySortDefault;

  /// No description provided for @inventorySortName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get inventorySortName;

  /// No description provided for @inventorySortUnits.
  ///
  /// In es, this message translates to:
  /// **'Unidades'**
  String get inventorySortUnits;

  /// No description provided for @inventorySortPrice.
  ///
  /// In es, this message translates to:
  /// **'Precio'**
  String get inventorySortPrice;

  /// No description provided for @inventorySortCost.
  ///
  /// In es, this message translates to:
  /// **'Coste'**
  String get inventorySortCost;

  /// No description provided for @promotionsTab.
  ///
  /// In es, this message translates to:
  /// **'Promociones'**
  String get promotionsTab;

  /// No description provided for @combosTab.
  ///
  /// In es, this message translates to:
  /// **'Combos'**
  String get combosTab;

  /// No description provided for @comboNewTitle.
  ///
  /// In es, this message translates to:
  /// **'Nuevo combo'**
  String get comboNewTitle;

  /// No description provided for @comboEditTitle.
  ///
  /// In es, this message translates to:
  /// **'Editar combo'**
  String get comboEditTitle;

  /// No description provided for @comboNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre del combo'**
  String get comboNameLabel;

  /// No description provided for @comboSlotsSection.
  ///
  /// In es, this message translates to:
  /// **'Productos del combo'**
  String get comboSlotsSection;

  /// No description provided for @comboSlotAdd.
  ///
  /// In es, this message translates to:
  /// **'Añadir producto'**
  String get comboSlotAdd;

  /// No description provided for @comboSlotQuantity.
  ///
  /// In es, this message translates to:
  /// **'Cantidad'**
  String get comboSlotQuantity;

  /// No description provided for @comboSlotNoProducts.
  ///
  /// In es, this message translates to:
  /// **'Toca para elegir el producto'**
  String get comboSlotNoProducts;

  /// No description provided for @comboPriceLabel.
  ///
  /// In es, this message translates to:
  /// **'Precio del combo'**
  String get comboPriceLabel;

  /// No description provided for @comboSeparateTotal.
  ///
  /// In es, this message translates to:
  /// **'Por separado {amount} €'**
  String comboSeparateTotal(String amount);

  /// No description provided for @comboSaving.
  ///
  /// In es, this message translates to:
  /// **'Ahorras {amount} €'**
  String comboSaving(String amount);

  /// No description provided for @comboNoSavingWarning.
  ///
  /// In es, this message translates to:
  /// **'Este combo no ahorra nada frente a comprar por separado. ¿Guardar igualmente?'**
  String get comboNoSavingWarning;

  /// No description provided for @comboErrorName.
  ///
  /// In es, this message translates to:
  /// **'Pon un nombre al combo'**
  String get comboErrorName;

  /// No description provided for @comboErrorMinSlots.
  ///
  /// In es, this message translates to:
  /// **'Añade al menos 2 productos'**
  String get comboErrorMinSlots;

  /// No description provided for @comboErrorEmptySlot.
  ///
  /// In es, this message translates to:
  /// **'Elige un producto en cada hueco'**
  String get comboErrorEmptySlot;

  /// No description provided for @comboOwnPromoWarning.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{{products} ya tiene promoción propia.} other{{products} ya tienen promoción propia.}} Dentro del combo se cobra el precio del combo y las unidades sueltas mantienen su promoción. Si prefieres que no se mezclen, quita la promoción del producto en Inventario.'**
  String comboOwnPromoWarning(String products, num count);

  /// No description provided for @comboOwnPromoTitle.
  ///
  /// In es, this message translates to:
  /// **'Productos con promoción'**
  String get comboOwnPromoTitle;

  /// No description provided for @comboProductInOtherCombo.
  ///
  /// In es, this message translates to:
  /// **'Ya está en «{name}»'**
  String comboProductInOtherCombo(String name);

  /// No description provided for @comboProductInOtherSlot.
  ///
  /// In es, this message translates to:
  /// **'Ya está en este combo'**
  String get comboProductInOtherSlot;

  /// No description provided for @comboDeleteTitle.
  ///
  /// In es, this message translates to:
  /// **'Eliminar combo'**
  String get comboDeleteTitle;

  /// No description provided for @comboDeleteConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar «{name}»? Las ventas anteriores no cambian.'**
  String comboDeleteConfirm(String name);

  /// No description provided for @comboSaved.
  ///
  /// In es, this message translates to:
  /// **'Combo guardado'**
  String get comboSaved;

  /// No description provided for @comboDeleted.
  ///
  /// In es, this message translates to:
  /// **'Combo eliminado'**
  String get comboDeleted;

  /// No description provided for @combosEmpty.
  ///
  /// In es, this message translates to:
  /// **'Sin combos. Crea uno para vender conjuntos a precio fijo sin preparar packs.'**
  String get combosEmpty;

  /// No description provided for @comboBadge.
  ///
  /// In es, this message translates to:
  /// **'Combo'**
  String get comboBadge;

  /// No description provided for @comboCartTitle.
  ///
  /// In es, this message translates to:
  /// **'Combo · {name}'**
  String comboCartTitle(String name);

  /// No description provided for @comboRefundBreaks.
  ///
  /// In es, this message translates to:
  /// **'Esto rompe el combo «{name}»: lo que queda se cobra a precio normal'**
  String comboRefundBreaks(String name);

  /// No description provided for @comboRefundWhole.
  ///
  /// In es, this message translates to:
  /// **'Devolver combo'**
  String get comboRefundWhole;

  /// No description provided for @comboCount.
  ///
  /// In es, this message translates to:
  /// **'×{count}'**
  String comboCount(int count);

  /// No description provided for @comboNoSavingTitle.
  ///
  /// In es, this message translates to:
  /// **'El combo no ahorra'**
  String get comboNoSavingTitle;

  /// No description provided for @productFormMargin.
  ///
  /// In es, this message translates to:
  /// **'Margen por unidad: {amount} € ({percent})'**
  String productFormMargin(String amount, String percent);

  /// No description provided for @productFormLoss.
  ///
  /// In es, this message translates to:
  /// **'Vendes a pérdidas: {amount} € por unidad'**
  String productFormLoss(String amount);

  /// No description provided for @promotionTypeBundle.
  ///
  /// In es, this message translates to:
  /// **'Lote a precio fijo'**
  String get promotionTypeBundle;

  /// No description provided for @promotionTypePercent.
  ///
  /// In es, this message translates to:
  /// **'Descuento'**
  String get promotionTypePercent;

  /// No description provided for @promotionPreviewBundle.
  ///
  /// In es, this message translates to:
  /// **'Llevando {count} unidades, pagan {price} € en total'**
  String promotionPreviewBundle(int count, String price);

  /// No description provided for @promotionPreviewPercent.
  ///
  /// In es, this message translates to:
  /// **'Desde {count} unidades, {percent} de descuento en cada una'**
  String promotionPreviewPercent(int count, String percent);

  /// No description provided for @promotionAutoNameBundle.
  ///
  /// In es, this message translates to:
  /// **'{count} por {price} €'**
  String promotionAutoNameBundle(int count, String price);

  /// No description provided for @promotionAutoNamePercent.
  ///
  /// In es, this message translates to:
  /// **'−{percent} desde {count} uds'**
  String promotionAutoNamePercent(int count, String percent);

  /// No description provided for @packSeparatePrice.
  ///
  /// In es, this message translates to:
  /// **'Por separado {amount} €'**
  String packSeparatePrice(String amount);

  /// No description provided for @packAddProductButton.
  ///
  /// In es, this message translates to:
  /// **'Añadir producto'**
  String get packAddProductButton;

  /// No description provided for @productPickerTitle.
  ///
  /// In es, this message translates to:
  /// **'Elige un producto'**
  String get productPickerTitle;

  /// No description provided for @fairSearchOrCreate.
  ///
  /// In es, this message translates to:
  /// **'Busca o escribe una feria nueva'**
  String get fairSearchOrCreate;

  /// No description provided for @fairCreate.
  ///
  /// In es, this message translates to:
  /// **'Crear «{name}»'**
  String fairCreate(String name);

  /// No description provided for @fairRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar feria'**
  String get fairRemove;

  /// No description provided for @fairCurrent.
  ///
  /// In es, this message translates to:
  /// **'Actual'**
  String get fairCurrent;

  /// No description provided for @drawerMadeBy.
  ///
  /// In es, this message translates to:
  /// **'Hecho con ❤️ por {name}'**
  String drawerMadeBy(String name);

  /// No description provided for @drawerFreeApp.
  ///
  /// In es, this message translates to:
  /// **'KeepInventory es gratis. Si te ayuda en tus ferias, puedes apoyar el proyecto.'**
  String get drawerFreeApp;

  /// No description provided for @drawerDonate.
  ///
  /// In es, this message translates to:
  /// **'Invítame a un café'**
  String get drawerDonate;

  /// No description provided for @drawerSourceCode.
  ///
  /// In es, this message translates to:
  /// **'Código en GitHub'**
  String get drawerSourceCode;

  /// No description provided for @linkOpenError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir el enlace'**
  String get linkOpenError;

  /// No description provided for @versionMismatchTitle.
  ///
  /// In es, this message translates to:
  /// **'Versiones distintas'**
  String get versionMismatchTitle;

  /// No description provided for @backupVersionMismatch.
  ///
  /// In es, this message translates to:
  /// **'Este backup es de la versión {backup} y la app está en la {app}. Para restaurarlo, usa la misma versión de la app. No se ha cambiado nada.'**
  String backupVersionMismatch(String backup, String app);

  /// No description provided for @backupVersionUnknownTitle.
  ///
  /// In es, this message translates to:
  /// **'Backup de una versión anterior'**
  String get backupVersionUnknownTitle;

  /// No description provided for @backupVersionUnknown.
  ///
  /// In es, this message translates to:
  /// **'Este backup se hizo con una versión anterior a la 1.14.1 y no se puede comprobar si coincide con la tuya ({app}). Si lo restauras, la app intentará adaptarlo. ¿Restaurar igualmente?'**
  String backupVersionUnknown(String app);

  /// No description provided for @backupRestoreAnyway.
  ///
  /// In es, this message translates to:
  /// **'Restaurar igualmente'**
  String get backupRestoreAnyway;

  /// No description provided for @backupNotRestored.
  ///
  /// In es, this message translates to:
  /// **'No se ha restaurado el backup'**
  String get backupNotRestored;

  /// No description provided for @syncVersionMismatch.
  ///
  /// In es, this message translates to:
  /// **'El otro móvil tiene la versión {other} y este la {mine}. Actualiza los dos a la misma versión para sincronizar.'**
  String syncVersionMismatch(String other, String mine);

  /// No description provided for @syncVersionUnknown.
  ///
  /// In es, this message translates to:
  /// **'El otro móvil tiene una versión anterior a la 1.14.1. Actualiza los dos a la misma versión para sincronizar.'**
  String get syncVersionUnknown;

  /// No description provided for @understood.
  ///
  /// In es, this message translates to:
  /// **'Entendido'**
  String get understood;

  /// No description provided for @fairDeleteTitle.
  ///
  /// In es, this message translates to:
  /// **'Eliminar feria'**
  String get fairDeleteTitle;

  /// No description provided for @fairDeleteConfirmUsed.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{«{name}» tiene 1 ticket. Se quitará de la feria (no se borra). ¿Eliminar la feria de la lista?} other{«{name}» tiene {count} tickets. Se quitarán de la feria (los tickets no se borran). ¿Eliminar la feria de la lista?}}'**
  String fairDeleteConfirmUsed(int count, String name);

  /// No description provided for @fairDeleteConfirmEmpty.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar «{name}» de la lista de ferias?'**
  String fairDeleteConfirmEmpty(String name);

  /// No description provided for @fairDeleted.
  ///
  /// In es, this message translates to:
  /// **'Feria eliminada'**
  String get fairDeleted;

  /// No description provided for @comboAddMissing.
  ///
  /// In es, this message translates to:
  /// **'Añadir'**
  String get comboAddMissing;

  /// No description provided for @comboMissingShort.
  ///
  /// In es, this message translates to:
  /// **'falta {slots}'**
  String comboMissingShort(String slots);

  /// No description provided for @productCategory.
  ///
  /// In es, this message translates to:
  /// **'Categoría'**
  String get productCategory;

  /// No description provided for @categoryNone.
  ///
  /// In es, this message translates to:
  /// **'Sin categoría'**
  String get categoryNone;

  /// No description provided for @categoryPickTitle.
  ///
  /// In es, this message translates to:
  /// **'Categoría del producto'**
  String get categoryPickTitle;

  /// No description provided for @categorySearchOrCreate.
  ///
  /// In es, this message translates to:
  /// **'Busca o escribe una categoría nueva'**
  String get categorySearchOrCreate;

  /// No description provided for @categoryCreate.
  ///
  /// In es, this message translates to:
  /// **'Crear «{name}»'**
  String categoryCreate(String name);

  /// No description provided for @categoryRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar categoría'**
  String get categoryRemove;

  /// No description provided for @categoryDeleteTitle.
  ///
  /// In es, this message translates to:
  /// **'Eliminar categoría'**
  String get categoryDeleteTitle;

  /// No description provided for @categoryDeleteConfirmUsed.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{«{name}» tiene 1 producto. Se quedará sin categoría (no se borra) y se quitará de los combos que la usen. ¿Eliminar la categoría?} other{«{name}» tiene {count} productos. Se quedarán sin categoría (no se borran) y se quitará de los combos que la usen. ¿Eliminar la categoría?}}'**
  String categoryDeleteConfirmUsed(int count, String name);

  /// No description provided for @categoryDeleteConfirmEmpty.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar «{name}» de la lista de categorías?'**
  String categoryDeleteConfirmEmpty(String name);

  /// No description provided for @categoryDeleted.
  ///
  /// In es, this message translates to:
  /// **'Categoría eliminada'**
  String get categoryDeleted;

  /// No description provided for @categoryAll.
  ///
  /// In es, this message translates to:
  /// **'Todas'**
  String get categoryAll;

  /// No description provided for @comboSlotAnyOf.
  ///
  /// In es, this message translates to:
  /// **'Cualquiera de «{name}»'**
  String comboSlotAnyOf(String name);

  /// No description provided for @comboSlotCategories.
  ///
  /// In es, this message translates to:
  /// **'Categorías (cualquier producto de…)'**
  String get comboSlotCategories;

  /// No description provided for @comboSlotProducts.
  ///
  /// In es, this message translates to:
  /// **'Productos'**
  String get comboSlotProducts;

  /// No description provided for @tableCategory.
  ///
  /// In es, this message translates to:
  /// **'CATEGORÍA'**
  String get tableCategory;

  /// No description provided for @promotionApplyToCategory.
  ///
  /// In es, this message translates to:
  /// **'Aplicar a una categoría…'**
  String get promotionApplyToCategory;

  /// No description provided for @promotionAppliedToCategory.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{«{name}» no tiene productos} =1{Promoción aplicada a 1 producto de «{name}»} other{Promoción aplicada a {count} productos de «{name}»}}'**
  String promotionAppliedToCategory(int count, String name);

  /// No description provided for @packCanAssemble.
  ///
  /// In es, this message translates to:
  /// **'Te da para hacer {count} más'**
  String packCanAssemble(int count);

  /// No description provided for @packCannotAssemble.
  ///
  /// In es, this message translates to:
  /// **'No te da para hacer otro'**
  String get packCannotAssemble;

  /// No description provided for @packComponentStock.
  ///
  /// In es, this message translates to:
  /// **'quedan {count}'**
  String packComponentStock(int count);

  /// No description provided for @comboSlotNoCategories.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes categorías. Créalas desde el producto (Inventario → producto → Categoría) para elegir «cualquier producto de…».'**
  String get comboSlotNoCategories;

  /// No description provided for @comboSlotEmptyCategory.
  ///
  /// In es, this message translates to:
  /// **'Sin productos todavía'**
  String get comboSlotEmptyCategory;

  /// No description provided for @categoriesTitle.
  ///
  /// In es, this message translates to:
  /// **'Categorías'**
  String get categoriesTitle;

  /// No description provided for @categoryNew.
  ///
  /// In es, this message translates to:
  /// **'Nueva categoría'**
  String get categoryNew;

  /// No description provided for @categoryRename.
  ///
  /// In es, this message translates to:
  /// **'Renombrar categoría'**
  String get categoryRename;

  /// No description provided for @categoryNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la categoría'**
  String get categoryNameLabel;

  /// No description provided for @categoryNameTaken.
  ///
  /// In es, this message translates to:
  /// **'Ya existe una categoría con ese nombre'**
  String get categoryNameTaken;

  /// No description provided for @categoryProductsCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin productos} =1{1 producto} other{{count} productos}}'**
  String categoryProductsCount(int count);

  /// No description provided for @categoriesEmpty.
  ///
  /// In es, this message translates to:
  /// **'Sin categorías. Crea una para agrupar productos (p. ej. Camisetas, Tazas). Son opcionales.'**
  String get categoriesEmpty;

  /// No description provided for @categoryProductsTitle.
  ///
  /// In es, this message translates to:
  /// **'Productos de «{name}»'**
  String categoryProductsTitle(String name);

  /// No description provided for @categoryUpdated.
  ///
  /// In es, this message translates to:
  /// **'Categoría actualizada'**
  String get categoryUpdated;

  /// No description provided for @categoryInOther.
  ///
  /// In es, this message translates to:
  /// **'Ahora en «{name}»'**
  String categoryInOther(String name);

  /// No description provided for @navInventorySubtitle.
  ///
  /// In es, this message translates to:
  /// **'Productos y categorías'**
  String get navInventorySubtitle;

  /// No description provided for @navPromotionsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Promociones y combos'**
  String get navPromotionsSubtitle;

  /// No description provided for @navHistorySubtitle.
  ///
  /// In es, this message translates to:
  /// **'Historial y devoluciones'**
  String get navHistorySubtitle;

  /// No description provided for @navSectionSell.
  ///
  /// In es, this message translates to:
  /// **'VENTA'**
  String get navSectionSell;

  /// No description provided for @navSectionCatalog.
  ///
  /// In es, this message translates to:
  /// **'CATÁLOGO'**
  String get navSectionCatalog;

  /// No description provided for @navSectionData.
  ///
  /// In es, this message translates to:
  /// **'DATOS'**
  String get navSectionData;

  /// No description provided for @navSectionApp.
  ///
  /// In es, this message translates to:
  /// **'APLICACIÓN'**
  String get navSectionApp;

  /// No description provided for @edit.
  ///
  /// In es, this message translates to:
  /// **'Editar'**
  String get edit;

  /// No description provided for @promotionProductsCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Aún no se aplica a ningún producto} =1{Se aplica a 1 producto} other{Se aplica a {count} productos}}'**
  String promotionProductsCount(int count);

  /// No description provided for @promotionApplyConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'Aplicar promoción'**
  String get promotionApplyConfirmTitle;

  /// No description provided for @promotionApplyConfirm.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{«{category}» no tiene productos todavía. ¿Aplicar «{promo}» igualmente?} =1{¿Poner «{promo}» al producto de «{category}»? Después puedes cambiarlo por separado.} other{¿Poner «{promo}» a los {count} productos de «{category}»? Después puedes cambiar cualquiera por separado.}}'**
  String promotionApplyConfirm(int count, String promo, String category);

  /// No description provided for @apply.
  ///
  /// In es, this message translates to:
  /// **'Aplicar'**
  String get apply;

  /// No description provided for @promotionRefundBreaks.
  ///
  /// In es, this message translates to:
  /// **'Esta devolución deshace la oferta «{promo}»: lo que se queda el cliente vuelve a precio normal, por eso se devuelve menos.'**
  String promotionRefundBreaks(String promo);

  /// No description provided for @saleRegistered.
  ///
  /// In es, this message translates to:
  /// **'Venta #{id} registrada · {amount} € · {method}'**
  String saleRegistered(String id, String amount, String method);

  /// No description provided for @stockLastUnit.
  ///
  /// In es, this message translates to:
  /// **'Última unidad de {name}'**
  String stockLastUnit(String name);

  /// No description provided for @cartStockLeft.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Queda 1 en stock} other{Quedan {count} en stock}}'**
  String cartStockLeft(int count);

  /// No description provided for @cartStockOut.
  ///
  /// In es, this message translates to:
  /// **'Se agota con esta venta'**
  String get cartStockOut;

  /// No description provided for @promotionAssignTitle.
  ///
  /// In es, this message translates to:
  /// **'¿A qué productos aplicas «{promo}»?'**
  String promotionAssignTitle(String promo);

  /// No description provided for @promotionAssignCategory.
  ///
  /// In es, this message translates to:
  /// **'A todos los de una categoría'**
  String get promotionAssignCategory;

  /// No description provided for @promotionAssignProducts.
  ///
  /// In es, this message translates to:
  /// **'Elegir productos…'**
  String get promotionAssignProducts;

  /// No description provided for @promotionAssignLater.
  ///
  /// In es, this message translates to:
  /// **'Más tarde'**
  String get promotionAssignLater;

  /// No description provided for @promotionAppliedToProducts.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{La promoción ya no se aplica a ningún producto} =1{Promoción aplicada a 1 producto} other{Promoción aplicada a {count} productos}}'**
  String promotionAppliedToProducts(int count);

  /// No description provided for @productsPickTitle.
  ///
  /// In es, this message translates to:
  /// **'Elige productos'**
  String get productsPickTitle;

  /// No description provided for @drawerStartHint.
  ///
  /// In es, this message translates to:
  /// **'¡Empieza añadiendo productos!'**
  String get drawerStartHint;

  /// No description provided for @inventoryAddFirst.
  ///
  /// In es, this message translates to:
  /// **'Añadir producto'**
  String get inventoryAddFirst;

  /// No description provided for @ticketRefundLine.
  ///
  /// In es, this message translates to:
  /// **'Devuelto {amount} € · {when}'**
  String ticketRefundLine(String amount, String when);

  /// No description provided for @comboSavingUpTo.
  ///
  /// In es, this message translates to:
  /// **'Ahorras hasta {amount} €'**
  String comboSavingUpTo(String amount);

  /// No description provided for @categoryChooseTitle.
  ///
  /// In es, this message translates to:
  /// **'Elige una categoría'**
  String get categoryChooseTitle;

  /// No description provided for @databaseExportFirst.
  ///
  /// In es, this message translates to:
  /// **'Hacer una copia antes'**
  String get databaseExportFirst;

  /// No description provided for @salesAdjustTotal.
  ///
  /// In es, this message translates to:
  /// **'Ajustar total'**
  String get salesAdjustTotal;

  /// No description provided for @salesAgreedTotal.
  ///
  /// In es, this message translates to:
  /// **'Total acordado'**
  String get salesAgreedTotal;

  /// No description provided for @salesCartAdjustmentHint.
  ///
  /// In es, this message translates to:
  /// **'El ajuste se reparte entre todos los artículos. Si cambias lo que hay en el carrito, el total acordado se quita.'**
  String get salesCartAdjustmentHint;

  /// No description provided for @salesResetTotalAdjustment.
  ///
  /// In es, this message translates to:
  /// **'Quitar ajuste'**
  String get salesResetTotalAdjustment;

  /// No description provided for @salesInvalidAgreedTotal.
  ///
  /// In es, this message translates to:
  /// **'Introduce un total válido igual o superior a cero.'**
  String get salesInvalidAgreedTotal;

  /// No description provided for @salesRefundOriginalUnitPrice.
  ///
  /// In es, this message translates to:
  /// **'Precio original: {amount} €/ud'**
  String salesRefundOriginalUnitPrice(String amount);

  /// No description provided for @inventoryInPacks.
  ///
  /// In es, this message translates to:
  /// **'+{count} en pack'**
  String inventoryInPacks(int count);

  /// No description provided for @promotionPickTitle.
  ///
  /// In es, this message translates to:
  /// **'Promoción del producto'**
  String get promotionPickTitle;

  /// No description provided for @promotionRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar promoción'**
  String get promotionRemove;

  /// No description provided for @backupAutoSectionTitle.
  ///
  /// In es, this message translates to:
  /// **'COPIA AUTOMÁTICA EN EL MÓVIL'**
  String get backupAutoSectionTitle;

  /// No description provided for @backupAutoTitle.
  ///
  /// In es, this message translates to:
  /// **'Copia diaria a las 00:00'**
  String get backupAutoTitle;

  /// No description provided for @backupAutoSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Se guarda en Documentos/KeepInventory y se conservan 7 días'**
  String get backupAutoSubtitle;

  /// No description provided for @backupLastCopy.
  ///
  /// In es, this message translates to:
  /// **'Última copia: {date} · {size}'**
  String backupLastCopy(String date, String size);

  /// No description provided for @backupNoCopyYet.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay copias'**
  String get backupNoCopyYet;

  /// No description provided for @backupPendingChanges.
  ///
  /// In es, this message translates to:
  /// **'Cambios sin copiar'**
  String get backupPendingChanges;

  /// No description provided for @backupNowTitle.
  ///
  /// In es, this message translates to:
  /// **'Hacer copia de seguridad'**
  String get backupNowTitle;

  /// No description provided for @backupNowDone.
  ///
  /// In es, this message translates to:
  /// **'Copia guardada'**
  String get backupNowDone;

  /// No description provided for @backupNowUnchanged.
  ///
  /// In es, this message translates to:
  /// **'No hay cambios desde la última copia'**
  String get backupNowUnchanged;

  /// No description provided for @backupNowEmpty.
  ///
  /// In es, this message translates to:
  /// **'No hay datos que copiar todavía'**
  String get backupNowEmpty;

  /// No description provided for @backupNowFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar la copia'**
  String get backupNowFailed;

  /// No description provided for @backupFailuresWarning.
  ///
  /// In es, this message translates to:
  /// **'La copia automática ha fallado {count} veces seguidas'**
  String backupFailuresWarning(int count);

  /// No description provided for @backupPermissionTitle.
  ///
  /// In es, this message translates to:
  /// **'Permiso de archivos'**
  String get backupPermissionTitle;

  /// No description provided for @backupPermissionExplain.
  ///
  /// In es, this message translates to:
  /// **'Para que la copia sobreviva a una desinstalación se guarda en Documentos/KeepInventory. Solo usamos esa carpeta. En Ajustes activa «Permitir gestión de todos los archivos» y vuelve.'**
  String get backupPermissionExplain;

  /// No description provided for @backupPermissionContinue.
  ///
  /// In es, this message translates to:
  /// **'Continuar'**
  String get backupPermissionContinue;

  /// No description provided for @backupPermissionDeniedTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin permiso de archivos'**
  String get backupPermissionDeniedTitle;

  /// No description provided for @backupPermissionDeniedBody.
  ///
  /// In es, this message translates to:
  /// **'Sin este permiso la copia solo se guarda dentro de la app y se borra si la desinstalas. Puedes darlo ahora en Ajustes.'**
  String get backupPermissionDeniedBody;

  /// No description provided for @backupOpenSettings.
  ///
  /// In es, this message translates to:
  /// **'Abrir ajustes'**
  String get backupOpenSettings;

  /// No description provided for @backupAcceptRisk.
  ///
  /// In es, this message translates to:
  /// **'Entiendo los riesgos'**
  String get backupAcceptRisk;

  /// No description provided for @backupStepsWarning.
  ///
  /// In es, this message translates to:
  /// **'La copia no sobrevivirá a una desinstalación: falta dar el permiso de archivos'**
  String get backupStepsWarning;

  /// No description provided for @backupCompleteSteps.
  ///
  /// In es, this message translates to:
  /// **'Completar'**
  String get backupCompleteSteps;

  /// No description provided for @backupRestoreLocalTitle.
  ///
  /// In es, this message translates to:
  /// **'Restaurar copia del móvil'**
  String get backupRestoreLocalTitle;

  /// No description provided for @backupRestoreLocalSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Elige una de las copias guardadas en este móvil'**
  String get backupRestoreLocalSubtitle;

  /// No description provided for @backupLocalListTitle.
  ///
  /// In es, this message translates to:
  /// **'Copias en este móvil'**
  String get backupLocalListTitle;

  /// No description provided for @backupBeforeRestoreLabel.
  ///
  /// In es, this message translates to:
  /// **'Antes de restaurar'**
  String get backupBeforeRestoreLabel;

  /// No description provided for @backupSummary.
  ///
  /// In es, this message translates to:
  /// **'{products, plural, =1{1 producto} other{{products} productos}} · {sales, plural, =1{1 venta} other{{sales} ventas}}'**
  String backupSummary(int products, int sales);

  /// No description provided for @backupRestoreConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Restaurar esta copia?'**
  String get backupRestoreConfirmTitle;

  /// No description provided for @backupRestoreConfirmBody.
  ///
  /// In es, this message translates to:
  /// **'Se sustituirán los datos de este móvil por la copia del {date} ({products, plural, =1{1 producto} other{{products} productos}}, {sales, plural, =1{1 venta} other{{sales} ventas}}). Antes se guardará una copia de tus datos actuales.'**
  String backupRestoreConfirmBody(int products, int sales, String date);

  /// No description provided for @backupRestoreOlderVersion.
  ///
  /// In es, this message translates to:
  /// **'Esta copia es de la versión {version}: se actualizará al restaurarla.'**
  String backupRestoreOlderVersion(String version);

  /// No description provided for @backupRestoreConfirmButton.
  ///
  /// In es, this message translates to:
  /// **'Sustituir datos'**
  String get backupRestoreConfirmButton;

  /// No description provided for @backupRestoreInvalid.
  ///
  /// In es, this message translates to:
  /// **'La copia está dañada o no es de KeepInventory'**
  String get backupRestoreInvalid;

  /// No description provided for @backupRestoreNewer.
  ///
  /// In es, this message translates to:
  /// **'La copia es de una versión más nueva de la app. Actualiza KeepInventory e inténtalo de nuevo.'**
  String get backupRestoreNewer;

  /// No description provided for @backupNoCopies.
  ///
  /// In es, this message translates to:
  /// **'No hay copias en este móvil'**
  String get backupNoCopies;

  /// No description provided for @driveSectionTitle.
  ///
  /// In es, this message translates to:
  /// **'GOOGLE DRIVE'**
  String get driveSectionTitle;

  /// No description provided for @driveNotConfiguredTitle.
  ///
  /// In es, this message translates to:
  /// **'Google Drive pendiente de configurar'**
  String get driveNotConfiguredTitle;

  /// No description provided for @driveNotConfiguredBody.
  ///
  /// In es, this message translates to:
  /// **'Pendiente de configurar en esta versión de la app.'**
  String get driveNotConfiguredBody;

  /// No description provided for @driveSignIn.
  ///
  /// In es, this message translates to:
  /// **'Iniciar sesión con Google'**
  String get driveSignIn;

  /// No description provided for @driveSignOut.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get driveSignOut;

  /// No description provided for @driveUploadTitle.
  ///
  /// In es, this message translates to:
  /// **'Subir copia ahora'**
  String get driveUploadTitle;

  /// No description provided for @driveLastUpload.
  ///
  /// In es, this message translates to:
  /// **'Última subida: {date}. Cada subida sobrescribe la anterior.'**
  String driveLastUpload(String date);

  /// No description provided for @driveNeverUploaded.
  ///
  /// In es, this message translates to:
  /// **'Aún no has subido ninguna copia'**
  String get driveNeverUploaded;

  /// No description provided for @driveUnsavedWarning.
  ///
  /// In es, this message translates to:
  /// **'Hay cambios sin subir. Guarda una copia en Drive.'**
  String get driveUnsavedWarning;

  /// No description provided for @driveUploadDone.
  ///
  /// In es, this message translates to:
  /// **'Copia subida a Drive'**
  String get driveUploadDone;

  /// No description provided for @driveRestoreTitle.
  ///
  /// In es, this message translates to:
  /// **'Restaurar desde Drive'**
  String get driveRestoreTitle;

  /// No description provided for @driveRestoreSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Copia del {date}'**
  String driveRestoreSubtitle(String date);

  /// No description provided for @driveNoBackups.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay copia en esta cuenta'**
  String get driveNoBackups;

  /// No description provided for @driveErrorOffline.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión. Tus datos locales no han cambiado.'**
  String get driveErrorOffline;

  /// No description provided for @driveErrorGeneric.
  ///
  /// In es, this message translates to:
  /// **'No se pudo completar la operación con Drive'**
  String get driveErrorGeneric;

  /// No description provided for @driveSignInCancelled.
  ///
  /// In es, this message translates to:
  /// **'Inicio de sesión cancelado'**
  String get driveSignInCancelled;

  /// No description provided for @firstRunTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Tienes una copia de este móvil?'**
  String get firstRunTitle;

  /// No description provided for @firstRunBody.
  ///
  /// In es, this message translates to:
  /// **'Si ya usabas KeepInventory, recupera tus datos. Si no, empieza desde cero.'**
  String get firstRunBody;

  /// No description provided for @firstRunSearchLocal.
  ///
  /// In es, this message translates to:
  /// **'Buscar copia en este móvil'**
  String get firstRunSearchLocal;

  /// No description provided for @firstRunPermissionHint.
  ///
  /// In es, this message translates to:
  /// **'Para encontrar tus copias hace falta el permiso de archivos.'**
  String get firstRunPermissionHint;

  /// No description provided for @firstRunNoCopies.
  ///
  /// In es, this message translates to:
  /// **'No encontramos copias en este móvil.'**
  String get firstRunNoCopies;

  /// No description provided for @firstRunLatestCopy.
  ///
  /// In es, this message translates to:
  /// **'Copia más reciente'**
  String get firstRunLatestCopy;

  /// No description provided for @firstRunRestore.
  ///
  /// In es, this message translates to:
  /// **'Restaurar copia'**
  String get firstRunRestore;

  /// No description provided for @firstRunChooseFile.
  ///
  /// In es, this message translates to:
  /// **'Elegir otro archivo'**
  String get firstRunChooseFile;

  /// No description provided for @firstRunFromDrive.
  ///
  /// In es, this message translates to:
  /// **'Restaurar desde Google Drive'**
  String get firstRunFromDrive;

  /// No description provided for @firstRunStartFresh.
  ///
  /// In es, this message translates to:
  /// **'Empezar desde cero'**
  String get firstRunStartFresh;

  /// No description provided for @backupReminderTitle.
  ///
  /// In es, this message translates to:
  /// **'Tienes cambios sin copiar'**
  String get backupReminderTitle;

  /// No description provided for @backupReminderNever.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay ninguna copia de seguridad.'**
  String get backupReminderNever;

  /// No description provided for @backupReminderLast.
  ///
  /// In es, this message translates to:
  /// **'Última copia: {date}.'**
  String backupReminderLast(String date);

  /// No description provided for @backupReminderLater.
  ///
  /// In es, this message translates to:
  /// **'Más tarde'**
  String get backupReminderLater;

  /// No description provided for @tutorialBackupTitle.
  ///
  /// In es, this message translates to:
  /// **'Copias de seguridad'**
  String get tutorialBackupTitle;

  /// No description provided for @tutorialBackupBody.
  ///
  /// In es, this message translates to:
  /// **'Activa la copia diaria. Si desinstalas la app se borran los datos del móvil; la copia local solo sobrevive si das permiso de archivos. Para más seguridad, sube una copia a Drive.'**
  String get tutorialBackupBody;

  /// No description provided for @tutorialBackupAction.
  ///
  /// In es, this message translates to:
  /// **'Activar copia diaria'**
  String get tutorialBackupAction;

  /// No description provided for @databaseDeleteKeepsBackups.
  ///
  /// In es, this message translates to:
  /// **'Las copias guardadas en el móvil y en Drive no se borran.'**
  String get databaseDeleteKeepsBackups;

  /// No description provided for @driveRestoreHint.
  ///
  /// In es, this message translates to:
  /// **'Sustituye los datos de este móvil por la copia de Drive'**
  String get driveRestoreHint;

  /// No description provided for @backupStatusSafeTitle.
  ///
  /// In es, this message translates to:
  /// **'Datos protegidos'**
  String get backupStatusSafeTitle;

  /// No description provided for @backupStatusSafeBody.
  ///
  /// In es, this message translates to:
  /// **'La última copia incluye todos tus cambios.'**
  String get backupStatusSafeBody;

  /// No description provided for @backupStatusPendingTitle.
  ///
  /// In es, this message translates to:
  /// **'Cambios sin copiar'**
  String get backupStatusPendingTitle;

  /// No description provided for @backupStatusPendingBody.
  ///
  /// In es, this message translates to:
  /// **'Has hecho cambios desde la última copia.'**
  String get backupStatusPendingBody;

  /// No description provided for @backupStatusNoneTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin copias todavía'**
  String get backupStatusNoneTitle;

  /// No description provided for @backupStatusNoneBody.
  ///
  /// In es, this message translates to:
  /// **'Activa la copia diaria o haz una ahora.'**
  String get backupStatusNoneBody;

  /// No description provided for @backupStatusPhone.
  ///
  /// In es, this message translates to:
  /// **'En el móvil'**
  String get backupStatusPhone;

  /// No description provided for @backupStatusDrive.
  ///
  /// In es, this message translates to:
  /// **'En Drive'**
  String get backupStatusDrive;

  /// No description provided for @backupStatusNever.
  ///
  /// In es, this message translates to:
  /// **'Nunca'**
  String get backupStatusNever;

  /// No description provided for @backupAutoSubtitleShort.
  ///
  /// In es, this message translates to:
  /// **'Documentos/KeepInventory · últimos 7 días'**
  String get backupAutoSubtitleShort;

  /// No description provided for @backupLocalCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 copia guardada} other{{count} copias guardadas}}'**
  String backupLocalCount(int count);

  /// No description provided for @driveSignInSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Guarda una copia privada en tu Google Drive'**
  String get driveSignInSubtitle;

  /// No description provided for @driveConnectedAs.
  ///
  /// In es, this message translates to:
  /// **'Conectado como'**
  String get driveConnectedAs;

  /// No description provided for @dataMoreSection.
  ///
  /// In es, this message translates to:
  /// **'Más opciones'**
  String get dataMoreSection;

  /// No description provided for @dataDangerSection.
  ///
  /// In es, this message translates to:
  /// **'Zona peligrosa'**
  String get dataDangerSection;

  /// No description provided for @syncByQrShort.
  ///
  /// In es, this message translates to:
  /// **'Pasa todo a otro móvil cercano con un QR'**
  String get syncByQrShort;

  /// No description provided for @exportBackupShort.
  ///
  /// In es, this message translates to:
  /// **'Guarda un archivo donde quieras'**
  String get exportBackupShort;

  /// No description provided for @restoreBackupShort.
  ///
  /// In es, this message translates to:
  /// **'Carga un archivo de copia'**
  String get restoreBackupShort;

  /// No description provided for @dataSyncSection.
  ///
  /// In es, this message translates to:
  /// **'Pasar a otro móvil'**
  String get dataSyncSection;

  /// No description provided for @dataBackupSection.
  ///
  /// In es, this message translates to:
  /// **'Copia de seguridad'**
  String get dataBackupSection;

  /// No description provided for @backupRestoreTitle.
  ///
  /// In es, this message translates to:
  /// **'Restaurar copia'**
  String get backupRestoreTitle;

  /// No description provided for @backupRestoreSources.
  ///
  /// In es, this message translates to:
  /// **'Del móvil, de Drive o de un archivo'**
  String get backupRestoreSources;

  /// No description provided for @backupRestoreFromDrive.
  ///
  /// In es, this message translates to:
  /// **'Desde Google Drive'**
  String get backupRestoreFromDrive;

  /// No description provided for @backupRestoreFromDriveHint.
  ///
  /// In es, this message translates to:
  /// **'La copia guardada en tu Drive'**
  String get backupRestoreFromDriveHint;

  /// No description provided for @backupRestoreChooseFile.
  ///
  /// In es, this message translates to:
  /// **'Elegir otro archivo…'**
  String get backupRestoreChooseFile;

  /// No description provided for @backupRestoreChooseFileHint.
  ///
  /// In es, this message translates to:
  /// **'Una copia que te hayan pasado o desde el PC'**
  String get backupRestoreChooseFileHint;

  /// No description provided for @backupShare.
  ///
  /// In es, this message translates to:
  /// **'Compartir copia'**
  String get backupShare;

  /// No description provided for @backupOperationUploading.
  ///
  /// In es, this message translates to:
  /// **'Subiendo copia a Google Drive…'**
  String get backupOperationUploading;

  /// No description provided for @backupOperationDownloading.
  ///
  /// In es, this message translates to:
  /// **'Descargando copia de Google Drive…'**
  String get backupOperationDownloading;

  /// No description provided for @backupOperationRestoring.
  ///
  /// In es, this message translates to:
  /// **'Restaurando la copia…'**
  String get backupOperationRestoring;

  /// No description provided for @backupLocalManualTitle.
  ///
  /// In es, this message translates to:
  /// **'Guardar copia en este móvil'**
  String get backupLocalManualTitle;

  /// No description provided for @backupLocalManualSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Solo es una copia local; no se sube a Google Drive.'**
  String get backupLocalManualSubtitle;

  /// No description provided for @backupLocalSectionTitle.
  ///
  /// In es, this message translates to:
  /// **'Copias locales'**
  String get backupLocalSectionTitle;

  /// No description provided for @backupRestoreChooseAction.
  ///
  /// In es, this message translates to:
  /// **'Elegir copia para restaurar'**
  String get backupRestoreChooseAction;

  /// No description provided for @backupLocalAndDriveDone.
  ///
  /// In es, this message translates to:
  /// **'Copia guardada en el móvil y en Google Drive.'**
  String get backupLocalAndDriveDone;

  /// No description provided for @backupLocalOnlyOffline.
  ///
  /// In es, this message translates to:
  /// **'Copia guardada en el móvil. Sin conexión; no se pudo guardar en Google Drive.'**
  String get backupLocalOnlyOffline;

  /// No description provided for @backupLocalOnlyNotConnected.
  ///
  /// In es, this message translates to:
  /// **'Copia guardada en el móvil. Conecta Google Drive para guardar también allí.'**
  String get backupLocalOnlyNotConnected;

  /// No description provided for @backupLocalDriveFailed.
  ///
  /// In es, this message translates to:
  /// **'Copia guardada en el móvil, pero no se pudo guardar en Google Drive.'**
  String get backupLocalDriveFailed;

  /// No description provided for @backupDriveChecking.
  ///
  /// In es, this message translates to:
  /// **'Comprobando copia de Drive…'**
  String get backupDriveChecking;

  /// No description provided for @backupDriveStatusUnavailable.
  ///
  /// In es, this message translates to:
  /// **'No se pudo consultar Drive'**
  String get backupDriveStatusUnavailable;

  /// No description provided for @backupDriveNoBackup.
  ///
  /// In es, this message translates to:
  /// **'No hay ninguna copia en Drive'**
  String get backupDriveNoBackup;

  /// No description provided for @backupDriveNotConnected.
  ///
  /// In es, this message translates to:
  /// **'Sin conectar'**
  String get backupDriveNotConnected;

  /// No description provided for @saleFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo registrar la venta. El carrito se ha conservado; inténtalo de nuevo.'**
  String get saleFailed;

  /// No description provided for @deleteProductConfirmNamed.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar «{name}»? Su stock pasará a 0 y dejará de aparecer en el inventario; las ventas ya hechas se conservan.'**
  String deleteProductConfirmNamed(String name);

  /// No description provided for @salesAgreedTotalTooHigh.
  ///
  /// In es, this message translates to:
  /// **'El total acordado no puede ser más del doble del carrito. Revisa el importe.'**
  String get salesAgreedTotalTooHigh;

  /// No description provided for @salesLeaveCartTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Salir sin cobrar?'**
  String get salesLeaveCartTitle;

  /// No description provided for @salesLeaveCartBody.
  ///
  /// In es, this message translates to:
  /// **'Hay artículos en el carrito. Si sales, se perderán.'**
  String get salesLeaveCartBody;

  /// No description provided for @salesLeaveCartStay.
  ///
  /// In es, this message translates to:
  /// **'Seguir aquí'**
  String get salesLeaveCartStay;

  /// No description provided for @salesLeaveCartExit.
  ///
  /// In es, this message translates to:
  /// **'Salir'**
  String get salesLeaveCartExit;

  /// No description provided for @discardChangesTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Descartar cambios?'**
  String get discardChangesTitle;

  /// No description provided for @discardChangesBody.
  ///
  /// In es, this message translates to:
  /// **'Has escrito datos que se perderán si sales ahora.'**
  String get discardChangesBody;

  /// No description provided for @discardChangesStay.
  ///
  /// In es, this message translates to:
  /// **'Seguir editando'**
  String get discardChangesStay;

  /// No description provided for @discardChangesLeave.
  ///
  /// In es, this message translates to:
  /// **'Descartar'**
  String get discardChangesLeave;

  /// No description provided for @refundFullTicketNote.
  ///
  /// In es, this message translates to:
  /// **'Al devolver todo el ticket queda en el historial como reembolsado, con total 0 €, y deja de contar en los totales.'**
  String get refundFullTicketNote;

  /// No description provided for @lineDiscountTitle.
  ///
  /// In es, this message translates to:
  /// **'Descuento · {name}'**
  String lineDiscountTitle(String name);

  /// No description provided for @lineDiscountModePercent.
  ///
  /// In es, this message translates to:
  /// **'%'**
  String get lineDiscountModePercent;

  /// No description provided for @lineDiscountModeAmount.
  ///
  /// In es, this message translates to:
  /// **'€'**
  String get lineDiscountModeAmount;

  /// No description provided for @lineDiscountModeFinal.
  ///
  /// In es, this message translates to:
  /// **'Precio final'**
  String get lineDiscountModeFinal;

  /// No description provided for @lineDiscountPercentLabel.
  ///
  /// In es, this message translates to:
  /// **'Descuento'**
  String get lineDiscountPercentLabel;

  /// No description provided for @lineDiscountAmountLabel.
  ///
  /// In es, this message translates to:
  /// **'Descuento'**
  String get lineDiscountAmountLabel;

  /// No description provided for @lineDiscountFinalLabel.
  ///
  /// In es, this message translates to:
  /// **'Precio final de la línea'**
  String get lineDiscountFinalLabel;

  /// No description provided for @lineDiscountLineInfo.
  ///
  /// In es, this message translates to:
  /// **'Se aplica al total de la línea ({qty, plural, =1{1 ud.} other{{qty} uds.}}): {total} €'**
  String lineDiscountLineInfo(int qty, String total);

  /// No description provided for @lineDiscountBefore.
  ///
  /// In es, this message translates to:
  /// **'Antes'**
  String get lineDiscountBefore;

  /// No description provided for @lineDiscountAfter.
  ///
  /// In es, this message translates to:
  /// **'Ahora'**
  String get lineDiscountAfter;

  /// No description provided for @lineDiscountApply.
  ///
  /// In es, this message translates to:
  /// **'Aplicar'**
  String get lineDiscountApply;

  /// No description provided for @lineDiscountRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar descuento'**
  String get lineDiscountRemove;

  /// No description provided for @lineDiscountErrorPercent.
  ///
  /// In es, this message translates to:
  /// **'Introduce un porcentaje entre 0 y 100'**
  String get lineDiscountErrorPercent;

  /// No description provided for @lineDiscountErrorAmount.
  ///
  /// In es, this message translates to:
  /// **'No puede superar {max} €'**
  String lineDiscountErrorAmount(String max);

  /// No description provided for @lineDiscountErrorFinal.
  ///
  /// In es, this message translates to:
  /// **'Debe ser menor que {max} €'**
  String lineDiscountErrorFinal(String max);

  /// No description provided for @lineDiscountFreeLine.
  ///
  /// In es, this message translates to:
  /// **'La línea quedará a 0 €'**
  String get lineDiscountFreeLine;

  /// No description provided for @lineDiscountTag.
  ///
  /// In es, this message translates to:
  /// **'Descuento {value}'**
  String lineDiscountTag(String value);

  /// No description provided for @lineDiscountBlocked.
  ///
  /// In es, this message translates to:
  /// **'Todas las unidades de esta línea entran en una promoción activa o van en un combo: manda la oferta y no admite descuento manual.'**
  String get lineDiscountBlocked;

  /// No description provided for @lineDiscountDroppedByPromo.
  ///
  /// In es, this message translates to:
  /// **'{name}: se ha activado una promoción o un combo y se quita el descuento manual.'**
  String lineDiscountDroppedByPromo(String name);

  /// No description provided for @lineDiscountClearTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Quitar los descuentos de línea?'**
  String get lineDiscountClearTitle;

  /// No description provided for @lineDiscountClearBody.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Se quitará 1 descuento de línea (−{amount} €) para fijar el total acordado.} other{Se quitarán {count} descuentos de línea (−{amount} €) para fijar el total acordado.}}'**
  String lineDiscountClearBody(int count, String amount);

  /// No description provided for @lineDiscountClearConfirm.
  ///
  /// In es, this message translates to:
  /// **'Quitar y fijar total'**
  String get lineDiscountClearConfirm;

  /// No description provided for @agreedTotalClearTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Quitar el total acordado?'**
  String get agreedTotalClearTitle;

  /// No description provided for @agreedTotalClearBody.
  ///
  /// In es, this message translates to:
  /// **'Hay un total acordado en el carrito. Si aplicas un descuento de línea, se quitará.'**
  String get agreedTotalClearBody;

  /// No description provided for @agreedTotalClearConfirm.
  ///
  /// In es, this message translates to:
  /// **'Quitar y aplicar'**
  String get agreedTotalClearConfirm;

  /// No description provided for @cartSavings.
  ///
  /// In es, this message translates to:
  /// **'Ahorro −{amount} €'**
  String cartSavings(String amount);

  /// No description provided for @saleStockChanged.
  ///
  /// In es, this message translates to:
  /// **'El stock de «{name}» ha cambiado y ya no alcanza. Revisa el carrito.'**
  String saleStockChanged(String name);

  /// No description provided for @ticketFullyRefunded.
  ///
  /// In es, this message translates to:
  /// **'Reembolsado'**
  String get ticketFullyRefunded;

  /// No description provided for @agreedTotalResetByChange.
  ///
  /// In es, this message translates to:
  /// **'Se quitó el total acordado porque cambió el carrito.'**
  String get agreedTotalResetByChange;

  /// No description provided for @navHistoryChanges.
  ///
  /// In es, this message translates to:
  /// **'Historial de cambios'**
  String get navHistoryChanges;

  /// No description provided for @navHistoryChangesSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Qué cambiaste y cuándo'**
  String get navHistoryChangesSubtitle;

  /// No description provided for @historyTitle.
  ///
  /// In es, this message translates to:
  /// **'Historial de cambios'**
  String get historyTitle;

  /// No description provided for @historyEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay cambios'**
  String get historyEmptyTitle;

  /// No description provided for @historyEmptyMessage.
  ///
  /// In es, this message translates to:
  /// **'Aquí verás los cambios que hagas en productos, categorías, packs, promociones y combos.'**
  String get historyEmptyMessage;

  /// No description provided for @changesNoResults.
  ///
  /// In es, this message translates to:
  /// **'Ningún cambio coincide con los filtros'**
  String get changesNoResults;

  /// No description provided for @changesClearFilters.
  ///
  /// In es, this message translates to:
  /// **'Quitar filtros'**
  String get changesClearFilters;

  /// No description provided for @changesSearchHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar en el historial'**
  String get changesSearchHint;

  /// No description provided for @historyEntityAll.
  ///
  /// In es, this message translates to:
  /// **'Todo'**
  String get historyEntityAll;

  /// No description provided for @historyEntityProducts.
  ///
  /// In es, this message translates to:
  /// **'Productos'**
  String get historyEntityProducts;

  /// No description provided for @historyEntityCategories.
  ///
  /// In es, this message translates to:
  /// **'Categorías'**
  String get historyEntityCategories;

  /// No description provided for @historyEntityPacks.
  ///
  /// In es, this message translates to:
  /// **'Packs'**
  String get historyEntityPacks;

  /// No description provided for @historyEntityPromotions.
  ///
  /// In es, this message translates to:
  /// **'Promociones'**
  String get historyEntityPromotions;

  /// No description provided for @historyEntityCombos.
  ///
  /// In es, this message translates to:
  /// **'Combos'**
  String get historyEntityCombos;

  /// No description provided for @historyKindProduct.
  ///
  /// In es, this message translates to:
  /// **'Producto'**
  String get historyKindProduct;

  /// No description provided for @historyKindCategory.
  ///
  /// In es, this message translates to:
  /// **'Categoría'**
  String get historyKindCategory;

  /// No description provided for @historyKindPack.
  ///
  /// In es, this message translates to:
  /// **'Pack'**
  String get historyKindPack;

  /// No description provided for @historyKindPromotion.
  ///
  /// In es, this message translates to:
  /// **'Promoción'**
  String get historyKindPromotion;

  /// No description provided for @historyKindCombo.
  ///
  /// In es, this message translates to:
  /// **'Combo'**
  String get historyKindCombo;

  /// No description provided for @historyActionAll.
  ///
  /// In es, this message translates to:
  /// **'Todas'**
  String get historyActionAll;

  /// No description provided for @historyActionCreated.
  ///
  /// In es, this message translates to:
  /// **'Creado'**
  String get historyActionCreated;

  /// No description provided for @historyActionEdited.
  ///
  /// In es, this message translates to:
  /// **'Editado'**
  String get historyActionEdited;

  /// No description provided for @historyActionDeleted.
  ///
  /// In es, this message translates to:
  /// **'Eliminado'**
  String get historyActionDeleted;

  /// No description provided for @historyDateAny.
  ///
  /// In es, this message translates to:
  /// **'Cualquier fecha'**
  String get historyDateAny;

  /// No description provided for @historyDateToday.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get historyDateToday;

  /// No description provided for @historyDateYesterday.
  ///
  /// In es, this message translates to:
  /// **'Ayer'**
  String get historyDateYesterday;

  /// No description provided for @historyDateWeek.
  ///
  /// In es, this message translates to:
  /// **'Últimos 7 días'**
  String get historyDateWeek;

  /// No description provided for @historyDateMonth.
  ///
  /// In es, this message translates to:
  /// **'Últimos 30 días'**
  String get historyDateMonth;

  /// No description provided for @historyFieldName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get historyFieldName;

  /// No description provided for @historyFieldPrice.
  ///
  /// In es, this message translates to:
  /// **'Precio'**
  String get historyFieldPrice;

  /// No description provided for @historyFieldCost.
  ///
  /// In es, this message translates to:
  /// **'Coste'**
  String get historyFieldCost;

  /// No description provided for @historyFieldCategory.
  ///
  /// In es, this message translates to:
  /// **'Categoría'**
  String get historyFieldCategory;

  /// No description provided for @historyFieldPromotion.
  ///
  /// In es, this message translates to:
  /// **'Promoción'**
  String get historyFieldPromotion;

  /// No description provided for @historyFieldImage.
  ///
  /// In es, this message translates to:
  /// **'Imagen'**
  String get historyFieldImage;

  /// No description provided for @historyFieldItems.
  ///
  /// In es, this message translates to:
  /// **'Componentes'**
  String get historyFieldItems;

  /// No description provided for @historyFieldSlots.
  ///
  /// In es, this message translates to:
  /// **'Huecos'**
  String get historyFieldSlots;

  /// No description provided for @historyFieldType.
  ///
  /// In es, this message translates to:
  /// **'Tipo'**
  String get historyFieldType;

  /// No description provided for @historyFieldThreshold.
  ///
  /// In es, this message translates to:
  /// **'Unidades mínimas'**
  String get historyFieldThreshold;

  /// No description provided for @historyFieldDiscount.
  ///
  /// In es, this message translates to:
  /// **'Descuento'**
  String get historyFieldDiscount;

  /// No description provided for @historyImageYes.
  ///
  /// In es, this message translates to:
  /// **'Con imagen'**
  String get historyImageYes;

  /// No description provided for @historyImageNo.
  ///
  /// In es, this message translates to:
  /// **'Sin imagen'**
  String get historyImageNo;

  /// No description provided for @historyNone.
  ///
  /// In es, this message translates to:
  /// **'Ninguna'**
  String get historyNone;

  /// No description provided for @historyPromoTypePercent.
  ///
  /// In es, this message translates to:
  /// **'Porcentaje'**
  String get historyPromoTypePercent;

  /// No description provided for @historyPromoTypeBundle.
  ///
  /// In es, this message translates to:
  /// **'Precio fijo por lote'**
  String get historyPromoTypeBundle;

  /// No description provided for @historyMoreChanges.
  ///
  /// In es, this message translates to:
  /// **'+{count} más'**
  String historyMoreChanges(int count);

  /// No description provided for @historyChangeCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 cambio} other{{count} cambios}}'**
  String historyChangeCount(int count);

  /// No description provided for @historyBefore.
  ///
  /// In es, this message translates to:
  /// **'Antes'**
  String get historyBefore;

  /// No description provided for @historyAfter.
  ///
  /// In es, this message translates to:
  /// **'Después'**
  String get historyAfter;

  /// No description provided for @historyOperation.
  ///
  /// In es, this message translates to:
  /// **'Parte de una operación con {count} cambios'**
  String historyOperation(int count);

  /// No description provided for @historyUndone.
  ///
  /// In es, this message translates to:
  /// **'Deshecho'**
  String get historyUndone;

  /// No description provided for @close.
  ///
  /// In es, this message translates to:
  /// **'Cerrar'**
  String get close;

  /// No description provided for @inventorySelectTooltip.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar varios'**
  String get inventorySelectTooltip;

  /// No description provided for @inventorySelectedCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 seleccionado} other{{count} seleccionados}}'**
  String inventorySelectedCount(int count);

  /// No description provided for @inventorySelectAll.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar todo'**
  String get inventorySelectAll;

  /// No description provided for @inventoryBulkEdit.
  ///
  /// In es, this message translates to:
  /// **'Editar seleccionados'**
  String get inventoryBulkEdit;

  /// No description provided for @inventoryBulkDelete.
  ///
  /// In es, this message translates to:
  /// **'Eliminar seleccionados'**
  String get inventoryBulkDelete;

  /// No description provided for @inventoryExitSelection.
  ///
  /// In es, this message translates to:
  /// **'Salir de la selección'**
  String get inventoryExitSelection;

  /// No description provided for @bulkEditTitle.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Editar 1 producto} other{Editar {count} productos}}'**
  String bulkEditTitle(int count);

  /// No description provided for @bulkEditApply.
  ///
  /// In es, this message translates to:
  /// **'Aplicar'**
  String get bulkEditApply;

  /// No description provided for @bulkEditHint.
  ///
  /// In es, this message translates to:
  /// **'Solo se cambia lo que elijas; el resto queda como está. El stock no se toca.'**
  String get bulkEditHint;

  /// No description provided for @bulkKeep.
  ///
  /// In es, this message translates to:
  /// **'No cambiar'**
  String get bulkKeep;

  /// No description provided for @bulkSet.
  ///
  /// In es, this message translates to:
  /// **'Fijar'**
  String get bulkSet;

  /// No description provided for @bulkPercent.
  ///
  /// In es, this message translates to:
  /// **'± %'**
  String get bulkPercent;

  /// No description provided for @bulkAmount.
  ///
  /// In es, this message translates to:
  /// **'± €'**
  String get bulkAmount;

  /// No description provided for @bulkHelpSet.
  ///
  /// In es, this message translates to:
  /// **'El mismo valor para todos.'**
  String get bulkHelpSet;

  /// No description provided for @bulkHelpPercent.
  ///
  /// In es, this message translates to:
  /// **'Positivo sube, negativo baja (−10 baja un 10 %).'**
  String get bulkHelpPercent;

  /// No description provided for @bulkHelpAmount.
  ///
  /// In es, this message translates to:
  /// **'Positivo sube, negativo baja (−2 baja 2 €).'**
  String get bulkHelpAmount;

  /// No description provided for @bulkUpdated.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 producto actualizado} other{{count} productos actualizados}}'**
  String bulkUpdated(int count);

  /// No description provided for @bulkDeleteTitle.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{¿Eliminar 1 producto?} other{¿Eliminar {count} productos?}}'**
  String bulkDeleteTitle(int count);

  /// No description provided for @bulkDeleteBody.
  ///
  /// In es, this message translates to:
  /// **'Su stock pasará a 0 y dejarán de aparecer en el inventario; las ventas ya hechas se conservan.'**
  String get bulkDeleteBody;

  /// No description provided for @bulkDeleted.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 producto eliminado} other{{count} productos eliminados}}'**
  String bulkDeleted(int count);

  /// No description provided for @bulkKeepShort.
  ///
  /// In es, this message translates to:
  /// **'Igual'**
  String get bulkKeepShort;

  /// No description provided for @lineDiscountUncoveredInfo.
  ///
  /// In es, this message translates to:
  /// **'{qty, plural, =1{Se aplica a la unidad fuera de la promoción: {total} €} other{Se aplica a las {qty} unidades fuera de la promoción: {total} €}}'**
  String lineDiscountUncoveredInfo(int qty, String total);

  /// No description provided for @refundBlockedManualDiscount.
  ///
  /// In es, this message translates to:
  /// **'Con descuento manual · no se pueden devolver'**
  String get refundBlockedManualDiscount;

  /// No description provided for @tutorialChangesTitle.
  ///
  /// In es, this message translates to:
  /// **'6. Qué has cambiado'**
  String get tutorialChangesTitle;

  /// No description provided for @tutorialChangesBody.
  ///
  /// In es, this message translates to:
  /// **'En Datos → Historial de cambios ves lo que has modificado en productos, categorías, packs, promociones y combos, con su antes y después. Busca y filtra por tipo, acción o fecha. Por ahora es solo para consultar: el stock y las ventas no aparecen.'**
  String get tutorialChangesBody;

  /// No description provided for @coachSkip.
  ///
  /// In es, this message translates to:
  /// **'Saltar'**
  String get coachSkip;

  /// No description provided for @coachNext.
  ///
  /// In es, this message translates to:
  /// **'Siguiente'**
  String get coachNext;

  /// No description provided for @coachDone.
  ///
  /// In es, this message translates to:
  /// **'Entendido'**
  String get coachDone;

  /// No description provided for @coachStepCount.
  ///
  /// In es, this message translates to:
  /// **'{current} de {total}'**
  String coachStepCount(int current, int total);

  /// No description provided for @coachHelpTooltip.
  ///
  /// In es, this message translates to:
  /// **'Guía de esta pantalla'**
  String get coachHelpTooltip;

  /// No description provided for @coachInventoryEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Crea tu primer producto'**
  String get coachInventoryEmptyTitle;

  /// No description provided for @coachInventoryEmptyText.
  ///
  /// In es, this message translates to:
  /// **'Pulsa ＋ y añade el que más vendes, por ejemplo: nombre, precio, coste y unidades. Verás tu margen al momento.'**
  String get coachInventoryEmptyText;

  /// No description provided for @coachInventoryAdd.
  ///
  /// In es, this message translates to:
  /// **'Añade productos nuevos con ＋: nombre, precio, coste y unidades. Verás tu margen al momento.'**
  String get coachInventoryAdd;

  /// No description provided for @coachInventoryFilters.
  ///
  /// In es, this message translates to:
  /// **'Filtra para ver qué está bajo de stock, agotado, con promoción o de una categoría.'**
  String get coachInventoryFilters;

  /// No description provided for @coachInventorySelect.
  ///
  /// In es, this message translates to:
  /// **'Marca varios productos para cambiarles la categoría, la promoción, el precio o el coste de una vez.'**
  String get coachInventorySelect;

  /// No description provided for @coachSalesEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes productos'**
  String get coachSalesEmptyTitle;

  /// No description provided for @coachSalesEmptyText.
  ///
  /// In es, this message translates to:
  /// **'Para vender, primero crea tus productos en Inventario. Empieza con uno de prueba: con nombre y precio basta.'**
  String get coachSalesEmptyText;

  /// No description provided for @coachSalesTabs.
  ///
  /// In es, this message translates to:
  /// **'Aquí eliges qué vender: productos sueltos o packs. Toca uno para añadirlo al carrito.'**
  String get coachSalesTabs;

  /// No description provided for @coachSalesCatalog.
  ///
  /// In es, this message translates to:
  /// **'Busca por nombre o filtra por categoría para encontrar rápido lo que pide el cliente.'**
  String get coachSalesCatalog;

  /// No description provided for @coachSalesTotal.
  ///
  /// In es, this message translates to:
  /// **'Aquí ves el total. En el carrito puedes ajustar el descuento de una línea o pactar un total, y pulsar Cobrar.'**
  String get coachSalesTotal;

  /// No description provided for @coachPromosEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Crea tu primera oferta'**
  String get coachPromosEmptyTitle;

  /// No description provided for @coachPromosEmptyText.
  ///
  /// In es, this message translates to:
  /// **'Con ＋ creas una promoción (por ejemplo «3 por 15 €» o «−10 % desde 2 unidades») o un combo. Prueba con una tuya y luego aplícala a un producto.'**
  String get coachPromosEmptyText;

  /// No description provided for @coachPromosAdd.
  ///
  /// In es, this message translates to:
  /// **'Con ＋ creas promociones (descuento por unidades o por porcentaje) y combos. Después las aplicas a productos o categorías desde cada oferta.'**
  String get coachPromosAdd;

  /// No description provided for @coachPacksEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Crea tu primer pack'**
  String get coachPacksEmptyTitle;

  /// No description provided for @coachPacksEmptyText.
  ///
  /// In es, this message translates to:
  /// **'Un pack junta varios productos a un precio único. Con ＋ crea uno tuyo: elige los productos y ponle precio.'**
  String get coachPacksEmptyText;

  /// No description provided for @coachPacksAdd.
  ///
  /// In es, this message translates to:
  /// **'Con ＋ creas un pack: varios productos a un precio único. Su stock se calcula solo a partir de los productos.'**
  String get coachPacksAdd;

  /// No description provided for @coachTicketsEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay tickets'**
  String get coachTicketsEmptyTitle;

  /// No description provided for @coachTicketsEmptyText.
  ///
  /// In es, this message translates to:
  /// **'Cada venta que cobres en Caja quedará aquí. Haz una venta de prueba para verla.'**
  String get coachTicketsEmptyText;

  /// No description provided for @coachTicketsSearch.
  ///
  /// In es, this message translates to:
  /// **'Busca entre tus ventas. Toca un ticket para ver su detalle, devolver artículos o asignarlo a una feria.'**
  String get coachTicketsSearch;

  /// No description provided for @coachHistoryFilters.
  ///
  /// In es, this message translates to:
  /// **'Busca y filtra por tipo o fecha para encontrar un cambio concreto.'**
  String get coachHistoryFilters;

  /// No description provided for @coachHistoryEntry.
  ///
  /// In es, this message translates to:
  /// **'Aquí queda cada cambio que haces en productos, categorías, ofertas y packs. Toca uno para ver qué había antes y qué hay ahora.'**
  String get coachHistoryEntry;

  /// No description provided for @coachDataSync.
  ///
  /// In es, this message translates to:
  /// **'Pasa tus datos a otro móvil por Wi‑Fi o punto de acceso, sin cables: escanea un QR y el otro móvil lo aprueba.'**
  String get coachDataSync;

  /// No description provided for @coachDataBackup.
  ///
  /// In es, this message translates to:
  /// **'Activa la copia diaria y se hará sola. Aquí ves la última copia y puedes restaurar una desde el móvil, Drive o un archivo.'**
  String get coachDataBackup;

  /// No description provided for @tutorialGuidesTitle.
  ///
  /// In es, this message translates to:
  /// **'Cada pantalla te guía'**
  String get tutorialGuidesTitle;

  /// No description provided for @tutorialGuidesBody.
  ///
  /// In es, this message translates to:
  /// **'La primera vez que abras cada pantalla verás una pequeña guía que ilumina lo importante. Crea tus propios productos de prueba para practicar. Puedes repetir cualquier guía con el icono ? de la barra superior.'**
  String get tutorialGuidesBody;

  /// No description provided for @navGuides.
  ///
  /// In es, this message translates to:
  /// **'Guías de cada pantalla'**
  String get navGuides;

  /// No description provided for @navGuidesSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Volver a ver los mini tutoriales'**
  String get navGuidesSubtitle;

  /// No description provided for @navGuidesReset.
  ///
  /// In es, this message translates to:
  /// **'Las guías volverán a salir al abrir cada pantalla.'**
  String get navGuidesReset;

  /// No description provided for @railExpand.
  ///
  /// In es, this message translates to:
  /// **'Mostrar nombres del menú'**
  String get railExpand;

  /// No description provided for @railCollapse.
  ///
  /// In es, this message translates to:
  /// **'Plegar el menú a iconos'**
  String get railCollapse;

  /// No description provided for @ticketSelectPrompt.
  ///
  /// In es, this message translates to:
  /// **'Elige un ticket para ver su detalle'**
  String get ticketSelectPrompt;

  /// No description provided for @dashboardRecentTickets.
  ///
  /// In es, this message translates to:
  /// **'Últimos tickets'**
  String get dashboardRecentTickets;

  /// No description provided for @dashboardLowStock.
  ///
  /// In es, this message translates to:
  /// **'Stock bajo'**
  String get dashboardLowStock;

  /// No description provided for @dashboardNoTicketsYet.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay ventas'**
  String get dashboardNoTicketsYet;

  /// No description provided for @dashboardAllStocked.
  ///
  /// In es, this message translates to:
  /// **'Todo el stock está bien'**
  String get dashboardAllStocked;

  /// No description provided for @dashboardUnitsLeft.
  ///
  /// In es, this message translates to:
  /// **'{count} uds.'**
  String dashboardUnitsLeft(int count);

  /// No description provided for @refundAll.
  ///
  /// In es, this message translates to:
  /// **'Devolver todo'**
  String get refundAll;

  /// No description provided for @deleteProductUsedIn.
  ///
  /// In es, this message translates to:
  /// **'Este producto está en: {names}. Al borrarlo se quitará de ahí y esos packs o combos podrían quedar incompletos.'**
  String deleteProductUsedIn(String names);

  /// No description provided for @coachDashMain.
  ///
  /// In es, this message translates to:
  /// **'Tu caja general: lo cobrado en todas las ferias y ventas directas, con las devoluciones ya descontadas.'**
  String get coachDashMain;

  /// No description provided for @coachDashMetrics.
  ///
  /// In es, this message translates to:
  /// **'Arriba, lo de hoy: ventas y tickets. Debajo, el coste de tu stock, lo que valdría vendiéndolo todo, tu beneficio neto real acumulado y lo que toca reponer. Toca una tarjeta para ver qué significa.'**
  String get coachDashMetrics;

  /// No description provided for @coachDashChart.
  ///
  /// In es, this message translates to:
  /// **'Toca aquí para ver el balance por ferias y días en un gráfico de barras.'**
  String get coachDashChart;

  /// No description provided for @coachDashPrivacy.
  ///
  /// In es, this message translates to:
  /// **'Con el ojo ocultas los importes por si hay clientes mirando. Vuelve a tocarlo para verlos.'**
  String get coachDashPrivacy;

  /// No description provided for @coachCatEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Crea tu primera categoría'**
  String get coachCatEmptyTitle;

  /// No description provided for @coachCatEmptyText.
  ///
  /// In es, this message translates to:
  /// **'Las categorías agrupan tus productos (por ejemplo «Camisetas» o «Tazas») y sirven para filtrar y aplicar ofertas. Crea una tuya con este botón.'**
  String get coachCatEmptyText;

  /// No description provided for @coachCatAdd.
  ///
  /// In es, this message translates to:
  /// **'Con este botón creas más categorías.'**
  String get coachCatAdd;

  /// No description provided for @coachCatCard.
  ///
  /// In es, this message translates to:
  /// **'Toca una categoría para elegir qué productos lleva; con el lápiz la renombras y con la papelera la borras.'**
  String get coachCatCard;

  /// No description provided for @coachSyncSend.
  ///
  /// In es, this message translates to:
  /// **'Móvil que envía: pulsa aquí y aparece un QR. No hacen falta cables ni una Wi‑Fi compartida.'**
  String get coachSyncSend;

  /// No description provided for @coachSyncReceive.
  ///
  /// In es, this message translates to:
  /// **'Móvil que recibe: escanea ese QR. El otro móvil tiene que aprobar el envío, y los datos de este se sustituyen.'**
  String get coachSyncReceive;

  /// No description provided for @coachSyncWifi.
  ///
  /// In es, this message translates to:
  /// **'Si los dos móviles están en la misma Wi‑Fi, puedes usarla en lugar del punto de acceso.'**
  String get coachSyncWifi;

  /// No description provided for @coachChartFilter.
  ///
  /// In es, this message translates to:
  /// **'Filtra el balance por ferias o por días sueltos, o míralo todo junto.'**
  String get coachChartFilter;

  /// No description provided for @coachChartBars.
  ///
  /// In es, this message translates to:
  /// **'Cada barra es una feria o un día. Toca una para ver su detalle abajo.'**
  String get coachChartBars;

  /// No description provided for @coachChartDetail.
  ///
  /// In es, this message translates to:
  /// **'Aquí tienes lo vendido, lo que costó y tu beneficio de lo seleccionado, con el desglose por método de pago.'**
  String get coachChartDetail;

  /// No description provided for @cashGiven.
  ///
  /// In es, this message translates to:
  /// **'Entregado'**
  String get cashGiven;

  /// No description provided for @cashChangeLabel.
  ///
  /// In es, this message translates to:
  /// **'Vueltas'**
  String get cashChangeLabel;

  /// No description provided for @cashMissing.
  ///
  /// In es, this message translates to:
  /// **'Faltan {amount} €'**
  String cashMissing(String amount);

  /// No description provided for @cashExact.
  ///
  /// In es, this message translates to:
  /// **'Justo'**
  String get cashExact;

  /// No description provided for @cashCalculatorTitle.
  ///
  /// In es, this message translates to:
  /// **'Calcular vueltas'**
  String get cashCalculatorTitle;

  /// No description provided for @cashTotal.
  ///
  /// In es, this message translates to:
  /// **'Total'**
  String get cashTotal;

  /// No description provided for @cashBills.
  ///
  /// In es, this message translates to:
  /// **'Billetes'**
  String get cashBills;

  /// No description provided for @cashCoins.
  ///
  /// In es, this message translates to:
  /// **'Monedas'**
  String get cashCoins;

  /// No description provided for @cashUndo.
  ///
  /// In es, this message translates to:
  /// **'Deshacer'**
  String get cashUndo;

  /// No description provided for @cashClear.
  ///
  /// In es, this message translates to:
  /// **'Borrar'**
  String get cashClear;

  /// No description provided for @cashRemoveOne.
  ///
  /// In es, this message translates to:
  /// **'Quitar uno'**
  String get cashRemoveOne;

  /// No description provided for @summaryCostInfo.
  ///
  /// In es, this message translates to:
  /// **'Lo que te costó el stock que tienes ahora, incluidos los productos que hay dentro de packs.'**
  String get summaryCostInfo;

  /// No description provided for @summaryValueInfo.
  ///
  /// In es, this message translates to:
  /// **'Lo que ingresarías si vendieras todo el stock actual (productos y packs) a su precio de venta.'**
  String get summaryValueInfo;

  /// No description provided for @summaryProfitInfo.
  ///
  /// In es, this message translates to:
  /// **'Lo que ya has ganado con las ventas hechas: lo cobrado menos lo que costó lo vendido, con las devoluciones descontadas.'**
  String get summaryProfitInfo;

  /// No description provided for @summaryLowStockValue.
  ///
  /// In es, this message translates to:
  /// **'{count} por reponer'**
  String summaryLowStockValue(int count);

  /// No description provided for @summaryLowStockInfo.
  ///
  /// In es, this message translates to:
  /// **'Productos con 3 unidades o menos, o agotados.'**
  String get summaryLowStockInfo;

  /// No description provided for @summaryLastTicket.
  ///
  /// In es, this message translates to:
  /// **'Último ticket'**
  String get summaryLastTicket;

  /// No description provided for @summaryLastTicketInfo.
  ///
  /// In es, this message translates to:
  /// **'Las ventas más recientes.'**
  String get summaryLastTicketInfo;

  /// No description provided for @summaryNoTickets.
  ///
  /// In es, this message translates to:
  /// **'Aún sin tickets'**
  String get summaryNoTickets;

  /// No description provided for @summaryOpenInventory.
  ///
  /// In es, this message translates to:
  /// **'Ver inventario'**
  String get summaryOpenInventory;

  /// No description provided for @summaryOpenTickets.
  ///
  /// In es, this message translates to:
  /// **'Ver tickets'**
  String get summaryOpenTickets;

  /// No description provided for @backupReminderShort.
  ///
  /// In es, this message translates to:
  /// **'Cambios sin copiar'**
  String get backupReminderShort;

  /// No description provided for @backupNowShort.
  ///
  /// In es, this message translates to:
  /// **'Copiar ahora'**
  String get backupNowShort;

  /// No description provided for @dashTodaySection.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get dashTodaySection;

  /// No description provided for @dashStockSection.
  ///
  /// In es, this message translates to:
  /// **'Almacén y balance'**
  String get dashStockSection;

  /// No description provided for @dashSalesToday.
  ///
  /// In es, this message translates to:
  /// **'Ventas hoy'**
  String get dashSalesToday;

  /// No description provided for @dashTicketsToday.
  ///
  /// In es, this message translates to:
  /// **'Tickets hoy'**
  String get dashTicketsToday;

  /// No description provided for @dashNoSalesToday.
  ///
  /// In es, this message translates to:
  /// **'Sin ventas hoy'**
  String get dashNoSalesToday;

  /// No description provided for @dashInventoryCost.
  ///
  /// In es, this message translates to:
  /// **'Coste almacén'**
  String get dashInventoryCost;

  /// No description provided for @dashSalesValue.
  ///
  /// In es, this message translates to:
  /// **'Valor de venta'**
  String get dashSalesValue;

  /// No description provided for @dashNetProfit.
  ///
  /// In es, this message translates to:
  /// **'Beneficio neto real'**
  String get dashNetProfit;

  /// No description provided for @dashRestock.
  ///
  /// In es, this message translates to:
  /// **'Por reponer'**
  String get dashRestock;

  /// No description provided for @dashOutCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 agotado} other{{count} agotados}}'**
  String dashOutCount(int count);

  /// No description provided for @dashAllInStock.
  ///
  /// In es, this message translates to:
  /// **'Todo en stock'**
  String get dashAllInStock;

  /// No description provided for @dashSalesTodayInfo.
  ///
  /// In es, this message translates to:
  /// **'Lo cobrado hoy en todos los tickets, con las devoluciones ya descontadas.'**
  String get dashSalesTodayInfo;

  /// No description provided for @dashTicketsTodayInfo.
  ///
  /// In es, this message translates to:
  /// **'Tickets cobrados hoy, del más reciente al más antiguo.'**
  String get dashTicketsTodayInfo;

  /// No description provided for @dashNetProfitInfo.
  ///
  /// In es, this message translates to:
  /// **'Es el total acumulado de todas las ventas, no solo de hoy: lo cobrado menos lo que costó lo vendido, con las devoluciones descontadas.'**
  String get dashNetProfitInfo;

  /// No description provided for @dashNoTicketsToday.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay tickets hoy'**
  String get dashNoTicketsToday;

  /// No description provided for @dashByMethodToday.
  ///
  /// In es, this message translates to:
  /// **'Hoy por método de pago'**
  String get dashByMethodToday;

  /// No description provided for @backupRestoreSourcesNoDrive.
  ///
  /// In es, this message translates to:
  /// **'Del móvil o de un archivo'**
  String get backupRestoreSourcesNoDrive;

  /// No description provided for @databaseDeleteKeepsBackupsNoDrive.
  ///
  /// In es, this message translates to:
  /// **'Las copias guardadas en el móvil no se borran.'**
  String get databaseDeleteKeepsBackupsNoDrive;

  /// No description provided for @coachDataBackupNoDrive.
  ///
  /// In es, this message translates to:
  /// **'Activa la copia diaria y se hará sola. Aquí ves la última copia y puedes restaurar una desde el móvil o un archivo.'**
  String get coachDataBackupNoDrive;

  /// No description provided for @tutorialBackupBodyNoDrive.
  ///
  /// In es, this message translates to:
  /// **'Activa la copia diaria para no perder tus datos. Necesita permiso de archivos.'**
  String get tutorialBackupBodyNoDrive;

  /// No description provided for @tutorialBackupBodyPlay.
  ///
  /// In es, this message translates to:
  /// **'Activa la copia diaria y súbela también a Drive para no perder nada si cambias de móvil.'**
  String get tutorialBackupBodyPlay;

  /// No description provided for @backupAutoSubtitleShortInApp.
  ///
  /// In es, this message translates to:
  /// **'Dentro de la app · últimos 7 días'**
  String get backupAutoSubtitleShortInApp;

  /// No description provided for @drawerCodeShort.
  ///
  /// In es, this message translates to:
  /// **'GitHub'**
  String get drawerCodeShort;

  /// No description provided for @drawerPlayShort.
  ///
  /// In es, this message translates to:
  /// **'Play'**
  String get drawerPlayShort;

  /// No description provided for @drawerDonateShort.
  ///
  /// In es, this message translates to:
  /// **'Café'**
  String get drawerDonateShort;

  /// No description provided for @playPromoSoonTitle.
  ///
  /// In es, this message translates to:
  /// **'Próximamente en Google Play'**
  String get playPromoSoonTitle;

  /// No description provided for @playPromoLiveTitle.
  ///
  /// In es, this message translates to:
  /// **'KeepInventory ya está en Google Play'**
  String get playPromoLiveTitle;

  /// No description provided for @playPromoIntro.
  ///
  /// In es, this message translates to:
  /// **'La versión de Google Play trae ventajas exclusivas:'**
  String get playPromoIntro;

  /// No description provided for @playPromoDrive.
  ///
  /// In es, this message translates to:
  /// **'Copia de seguridad en tu Google Drive'**
  String get playPromoDrive;

  /// No description provided for @playPromoUpdates.
  ///
  /// In es, this message translates to:
  /// **'Se actualiza sola desde la tienda'**
  String get playPromoUpdates;

  /// No description provided for @playPromoNoFiles.
  ///
  /// In es, this message translates to:
  /// **'Sin el permiso de acceso a todos los archivos'**
  String get playPromoNoFiles;

  /// No description provided for @playPromoSupport.
  ///
  /// In es, this message translates to:
  /// **'Con tu compra apoyas el desarrollo de la app'**
  String get playPromoSupport;

  /// No description provided for @playPromoSoonFooter.
  ///
  /// In es, this message translates to:
  /// **'Te avisaremos aquí cuando esté disponible.'**
  String get playPromoSoonFooter;

  /// No description provided for @playPromoOpen.
  ///
  /// In es, this message translates to:
  /// **'Ver en Google Play'**
  String get playPromoOpen;

  /// No description provided for @playPromoLater.
  ///
  /// In es, this message translates to:
  /// **'Ahora no'**
  String get playPromoLater;

  /// No description provided for @playPromoGotIt.
  ///
  /// In es, this message translates to:
  /// **'Entendido'**
  String get playPromoGotIt;

  /// No description provided for @navPrivacyPolicy.
  ///
  /// In es, this message translates to:
  /// **'Política de privacidad'**
  String get navPrivacyPolicy;

  /// No description provided for @backupAutoOffSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Desactivada: solo copias manuales'**
  String get backupAutoOffSubtitle;

  /// No description provided for @invalidWholeNumber.
  ///
  /// In es, this message translates to:
  /// **'Introduce un número entero (ej. 12; máx. 9.999.999)'**
  String get invalidWholeNumber;

  /// No description provided for @clearSearchTooltip.
  ///
  /// In es, this message translates to:
  /// **'Borrar búsqueda'**
  String get clearSearchTooltip;

  /// No description provided for @refreshTooltip.
  ///
  /// In es, this message translates to:
  /// **'Recargar'**
  String get refreshTooltip;

  /// No description provided for @decreaseOneTooltip.
  ///
  /// In es, this message translates to:
  /// **'Quitar uno'**
  String get decreaseOneTooltip;

  /// No description provided for @increaseOneTooltip.
  ///
  /// In es, this message translates to:
  /// **'Añadir uno'**
  String get increaseOneTooltip;

  /// No description provided for @photoAccessDenied.
  ///
  /// In es, this message translates to:
  /// **'KeepInventory no tiene permiso para usar la cámara o las fotos. Puedes darlo en Ajustes > Aplicaciones > KeepInventory > Permisos.'**
  String get photoAccessDenied;

  /// No description provided for @photoPickFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar la foto. Prueba otra vez.'**
  String get photoPickFailed;

  /// No description provided for @drawerReportProblem.
  ///
  /// In es, this message translates to:
  /// **'Informar de un problema'**
  String get drawerReportProblem;

  /// No description provided for @supportReportDescribe.
  ///
  /// In es, this message translates to:
  /// **'Cuéntanos qué estabas haciendo y qué pasó:'**
  String get supportReportDescribe;

  /// No description provided for @supportReportTechnical.
  ///
  /// In es, this message translates to:
  /// **'Datos técnicos (no los borres, ayudan a encontrar el fallo):'**
  String get supportReportTechnical;

  /// No description provided for @paymentCard.
  ///
  /// In es, this message translates to:
  /// **'Tarjeta'**
  String get paymentCard;

  /// No description provided for @navSettings.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get navSettings;

  /// No description provided for @navSettingsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Tema, colores, pagos y sonido'**
  String get navSettingsSubtitle;

  /// No description provided for @settingsAppearanceSection.
  ///
  /// In es, this message translates to:
  /// **'APARIENCIA'**
  String get settingsAppearanceSection;

  /// No description provided for @settingsTheme.
  ///
  /// In es, this message translates to:
  /// **'Tema'**
  String get settingsTheme;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In es, this message translates to:
  /// **'Automático'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In es, this message translates to:
  /// **'Claro'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get settingsThemeDark;

  /// No description provided for @settingsColor.
  ///
  /// In es, this message translates to:
  /// **'Color de la app'**
  String get settingsColor;

  /// No description provided for @settingsColorDefaultHint.
  ///
  /// In es, this message translates to:
  /// **'«Del fondo de pantalla» usa los colores de tu fondo en Android 12 o superior'**
  String get settingsColorDefaultHint;

  /// No description provided for @settingsPaymentSection.
  ///
  /// In es, this message translates to:
  /// **'MÉTODOS DE PAGO'**
  String get settingsPaymentSection;

  /// No description provided for @settingsPaymentHint.
  ///
  /// In es, this message translates to:
  /// **'La caja solo muestra los métodos activados'**
  String get settingsPaymentHint;

  /// No description provided for @settingsPaymentCashAlways.
  ///
  /// In es, this message translates to:
  /// **'Siempre disponible'**
  String get settingsPaymentCashAlways;

  /// No description provided for @settingsFeedbackSection.
  ///
  /// In es, this message translates to:
  /// **'SONIDO Y VIBRACIÓN'**
  String get settingsFeedbackSection;

  /// No description provided for @settingsSounds.
  ///
  /// In es, this message translates to:
  /// **'Sonidos'**
  String get settingsSounds;

  /// No description provided for @settingsSoundsHint.
  ///
  /// In es, this message translates to:
  /// **'Al tocar y al cobrar; con el móvil en silencio no suenan'**
  String get settingsSoundsHint;

  /// No description provided for @settingsVibration.
  ///
  /// In es, this message translates to:
  /// **'Vibración'**
  String get settingsVibration;

  /// No description provided for @settingsVibrationHint.
  ///
  /// In es, this message translates to:
  /// **'Al tocar, en los límites y al cobrar'**
  String get settingsVibrationHint;

  /// No description provided for @coachInventoryItem.
  ///
  /// In es, this message translates to:
  /// **'Toca un producto para editarlo; la foto, la categoría y la oferta se cambian tocándolas. Con − y + ajustas el stock, y si lo mantienes pulsado seleccionas varios.'**
  String get coachInventoryItem;

  /// No description provided for @coachPacksItem.
  ///
  /// In es, this message translates to:
  /// **'Toca un pack para ver qué lleva y toca sus productos para editarlo. Con − y + cambias cuántos tienes hechos: sus productos salen del inventario o vuelven a él.'**
  String get coachPacksItem;

  /// No description provided for @coachPromosItem.
  ///
  /// In es, this message translates to:
  /// **'Toca una oferta para editarla. En el menú ⋮ la aplicas a productos o a una categoría, o la borras.'**
  String get coachPromosItem;

  /// No description provided for @coachTicketsItem.
  ///
  /// In es, this message translates to:
  /// **'Cada día agrupa sus tickets con el total. Toca un ticket para ver el detalle, devolver artículos o asignarlo a una feria.'**
  String get coachTicketsItem;

  /// No description provided for @coachSalesItem.
  ///
  /// In es, this message translates to:
  /// **'Toca un producto para añadirlo al carrito; si lo mantienes pulsado ves su ficha. La etiqueta de la esquina es el stock que queda.'**
  String get coachSalesItem;

  /// No description provided for @cashLastDateDelta.
  ///
  /// In es, this message translates to:
  /// **'+{amount} € desde la última fecha'**
  String cashLastDateDelta(String amount);

  /// No description provided for @dashAvgTicket.
  ///
  /// In es, this message translates to:
  /// **'Media {amount} €'**
  String dashAvgTicket(String amount);

  /// No description provided for @dashLastAgo.
  ///
  /// In es, this message translates to:
  /// **'Último hace {minutes} min'**
  String dashLastAgo(int minutes);

  /// No description provided for @dashLastJustNow.
  ///
  /// In es, this message translates to:
  /// **'Último ahora mismo'**
  String get dashLastJustNow;

  /// No description provided for @dashLastAtTime.
  ///
  /// In es, this message translates to:
  /// **'Último a las {time}'**
  String dashLastAtTime(String time);

  /// No description provided for @dashLastRefunded.
  ///
  /// In es, this message translates to:
  /// **'Último devuelto'**
  String get dashLastRefunded;

  /// No description provided for @dashVsDay.
  ///
  /// In es, this message translates to:
  /// **'{amount} € frente al {date} ({dayAmount} €)'**
  String dashVsDay(String amount, String date, String dayAmount);

  /// No description provided for @dashTicketRefunded.
  ///
  /// In es, this message translates to:
  /// **'Devuelto'**
  String get dashTicketRefunded;

  /// No description provided for @dashUnitsCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 unidad} other{{number} unidades}}'**
  String dashUnitsCount(int count, String number);

  /// No description provided for @dashInProducts.
  ///
  /// In es, this message translates to:
  /// **'en {count, plural, =1{1 producto} other{{count} productos}}'**
  String dashInProducts(int count);

  /// No description provided for @dashMarginAmount.
  ///
  /// In es, this message translates to:
  /// **'{amount} € de margen'**
  String dashMarginAmount(String amount);

  /// No description provided for @dashMarginPercent.
  ///
  /// In es, this message translates to:
  /// **'Margen {percent} %'**
  String dashMarginPercent(String percent);

  /// No description provided for @dashLowCount.
  ///
  /// In es, this message translates to:
  /// **'{count} con poco stock'**
  String dashLowCount(int count);

  /// No description provided for @dashLowShort.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 bajo} other{{count} bajos}}'**
  String dashLowShort(int count);

  /// No description provided for @dashTopCostTitle.
  ///
  /// In es, this message translates to:
  /// **'Lo que más vale en el almacén'**
  String get dashTopCostTitle;

  /// No description provided for @dashCostLabel.
  ///
  /// In es, this message translates to:
  /// **'Coste'**
  String get dashCostLabel;

  /// No description provided for @dashMarginLabel.
  ///
  /// In es, this message translates to:
  /// **'Margen'**
  String get dashMarginLabel;

  /// No description provided for @dashCollectedLabel.
  ///
  /// In es, this message translates to:
  /// **'Cobrado'**
  String get dashCollectedLabel;

  /// No description provided for @dashSoldCostLabel.
  ///
  /// In es, this message translates to:
  /// **'Coste de lo vendido'**
  String get dashSoldCostLabel;

  /// No description provided for @dashProfitLabel.
  ///
  /// In es, this message translates to:
  /// **'Beneficio'**
  String get dashProfitLabel;

  /// No description provided for @dashMarginBoth.
  ///
  /// In es, this message translates to:
  /// **'{amount} € de margen ({percent} %)'**
  String dashMarginBoth(String amount, String percent);

  /// No description provided for @dashMarginOver.
  ///
  /// In es, this message translates to:
  /// **'Margen {percent} % sobre {amount} € cobrados'**
  String dashMarginOver(String percent, String amount);

  /// No description provided for @dashFirstSalesDay.
  ///
  /// In es, this message translates to:
  /// **'Primer día de ventas'**
  String get dashFirstSalesDay;

  /// No description provided for @dashNoTicketsShort.
  ///
  /// In es, this message translates to:
  /// **'Sin tickets hoy'**
  String get dashNoTicketsShort;

  /// No description provided for @dashNoStockItems.
  ///
  /// In es, this message translates to:
  /// **'Sin artículos en stock'**
  String get dashNoStockItems;

  /// No description provided for @appExitTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Salir de la app?'**
  String get appExitTitle;

  /// No description provided for @appExitBody.
  ///
  /// In es, this message translates to:
  /// **'Se cerrará KeepInventory.'**
  String get appExitBody;

  /// No description provided for @themeNameSky.
  ///
  /// In es, this message translates to:
  /// **'Celeste'**
  String get themeNameSky;

  /// No description provided for @themeNameLeaf.
  ///
  /// In es, this message translates to:
  /// **'Verde'**
  String get themeNameLeaf;

  /// No description provided for @themeNameYellow.
  ///
  /// In es, this message translates to:
  /// **'Amarillo'**
  String get themeNameYellow;

  /// No description provided for @themeNameBrown.
  ///
  /// In es, this message translates to:
  /// **'Marrón'**
  String get themeNameBrown;

  /// No description provided for @themeNamePink.
  ///
  /// In es, this message translates to:
  /// **'Rosa'**
  String get themeNamePink;

  /// No description provided for @themeNameGray.
  ///
  /// In es, this message translates to:
  /// **'Gris'**
  String get themeNameGray;

  /// No description provided for @saveAndAddAnother.
  ///
  /// In es, this message translates to:
  /// **'Guardar y otro'**
  String get saveAndAddAnother;

  /// No description provided for @salesPreviewPromoMissing.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Falta 1 ud.} other{Faltan {count} uds.}}'**
  String salesPreviewPromoMissing(int count);

  /// No description provided for @salesPreviewRemoveAll.
  ///
  /// In es, this message translates to:
  /// **'Quitar todas'**
  String get salesPreviewRemoveAll;

  /// No description provided for @salesPreviewViewPhoto.
  ///
  /// In es, this message translates to:
  /// **'Ver foto'**
  String get salesPreviewViewPhoto;

  /// No description provided for @dashCash.
  ///
  /// In es, this message translates to:
  /// **'Caja general'**
  String get dashCash;

  /// No description provided for @dashCashInfo.
  ///
  /// In es, this message translates to:
  /// **'Es lo cobrado en todas las ferias y ventas directas, no solo hoy, con las devoluciones descontadas.'**
  String get dashCashInfo;

  /// No description provided for @loadErrorTitle.
  ///
  /// In es, this message translates to:
  /// **'No se han podido cargar los datos'**
  String get loadErrorTitle;

  /// No description provided for @loadErrorMessage.
  ///
  /// In es, this message translates to:
  /// **'Vuelve a intentarlo. Si sigue fallando, cierra la app y ábrela de nuevo.'**
  String get loadErrorMessage;

  /// No description provided for @loadErrorReload.
  ///
  /// In es, this message translates to:
  /// **'No se han podido actualizar los datos de la pantalla'**
  String get loadErrorReload;

  /// No description provided for @retry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get retry;

  /// No description provided for @startupErrorTitle.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido abrir la app'**
  String get startupErrorTitle;

  /// No description provided for @startupErrorMessage.
  ///
  /// In es, this message translates to:
  /// **'Ha fallado la lectura de tus datos. Prueba otra vez o reinicia el móvil. No desinstales la app: perderías los datos.'**
  String get startupErrorMessage;

  /// No description provided for @photoChange.
  ///
  /// In es, this message translates to:
  /// **'Cambiar foto'**
  String get photoChange;

  /// No description provided for @photoAdd.
  ///
  /// In es, this message translates to:
  /// **'Añadir foto'**
  String get photoAdd;

  /// No description provided for @photoChangeOf.
  ///
  /// In es, this message translates to:
  /// **'Cambiar foto de {name}'**
  String photoChangeOf(String name);

  /// No description provided for @photoAddOf.
  ///
  /// In es, this message translates to:
  /// **'Añadir foto a {name}'**
  String photoAddOf(String name);

  /// No description provided for @packShowContents.
  ///
  /// In es, this message translates to:
  /// **'Ver qué lleva {pack}'**
  String packShowContents(String pack);

  /// No description provided for @packHideContents.
  ///
  /// In es, this message translates to:
  /// **'Ocultar lo que lleva {pack}'**
  String packHideContents(String pack);

  /// No description provided for @packShowProducts.
  ///
  /// In es, this message translates to:
  /// **'Ver productos'**
  String get packShowProducts;

  /// No description provided for @packHideProducts.
  ///
  /// In es, this message translates to:
  /// **'Ocultar'**
  String get packHideProducts;

  /// No description provided for @backupCheckTitle.
  ///
  /// In es, this message translates to:
  /// **'Última revisión automática'**
  String get backupCheckTitle;

  /// No description provided for @backupCheckToday.
  ///
  /// In es, this message translates to:
  /// **'Hoy a las {time}'**
  String backupCheckToday(String time);

  /// No description provided for @backupCheckYesterday.
  ///
  /// In es, this message translates to:
  /// **'Ayer a las {time}'**
  String backupCheckYesterday(String time);

  /// No description provided for @backupCheckCreated.
  ///
  /// In es, this message translates to:
  /// **'{when} · copia guardada'**
  String backupCheckCreated(String when);

  /// No description provided for @backupCheckUnchanged.
  ///
  /// In es, this message translates to:
  /// **'{when} · sin cambios que guardar'**
  String backupCheckUnchanged(String when);

  /// No description provided for @backupCheckFailed.
  ///
  /// In es, this message translates to:
  /// **'{when} · no se pudo guardar'**
  String backupCheckFailed(String when);

  /// No description provided for @backupBatteryRestrictedTitle.
  ///
  /// In es, this message translates to:
  /// **'El móvil frena la copia'**
  String get backupBatteryRestrictedTitle;

  /// No description provided for @backupBatteryOverdueTitle.
  ///
  /// In es, this message translates to:
  /// **'Días sin copia nocturna'**
  String get backupBatteryOverdueTitle;

  /// No description provided for @backupBatteryHelp.
  ///
  /// In es, this message translates to:
  /// **'En Batería, elige «Sin restricciones»'**
  String get backupBatteryHelp;

  /// No description provided for @backupBatteryAction.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get backupBatteryAction;

  /// No description provided for @backupBatteryOpenFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron abrir los ajustes del móvil'**
  String get backupBatteryOpenFailed;

  /// No description provided for @navDashboardSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Resumen y balance'**
  String get navDashboardSubtitle;

  /// No description provided for @navSalesSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Cobrar productos y packs'**
  String get navSalesSubtitle;

  /// No description provided for @navPacksSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Varios productos en uno'**
  String get navPacksSubtitle;

  /// No description provided for @navDataManagementSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Guardar y pasar tus datos'**
  String get navDataManagementSubtitle;

  /// No description provided for @historyHideTicket.
  ///
  /// In es, this message translates to:
  /// **'Ocultar'**
  String get historyHideTicket;

  /// No description provided for @historyShowTicket.
  ///
  /// In es, this message translates to:
  /// **'Mostrar'**
  String get historyShowTicket;

  /// No description provided for @historyShowHidden.
  ///
  /// In es, this message translates to:
  /// **'Mostrar ocultos'**
  String get historyShowHidden;

  /// No description provided for @historyHideHidden.
  ///
  /// In es, this message translates to:
  /// **'Esconder ocultos'**
  String get historyHideHidden;

  /// No description provided for @historyHiddenLabel.
  ///
  /// In es, this message translates to:
  /// **'Oculto'**
  String get historyHiddenLabel;

  /// No description provided for @historyGroupIncludesHidden.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{incluye 1 oculto} other{incluye {count} ocultos}}'**
  String historyGroupIncludesHidden(int count);

  /// No description provided for @historyTicketHidden.
  ///
  /// In es, this message translates to:
  /// **'Ticket oculto'**
  String get historyTicketHidden;

  /// No description provided for @historyTicketShown.
  ///
  /// In es, this message translates to:
  /// **'Ticket visible de nuevo'**
  String get historyTicketShown;

  /// No description provided for @historyHideFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cambiar el ticket'**
  String get historyHideFailed;

  /// No description provided for @historyAllHidden.
  ///
  /// In es, this message translates to:
  /// **'Todos los tickets están ocultos'**
  String get historyAllHidden;

  /// No description provided for @exportTitle.
  ///
  /// In es, this message translates to:
  /// **'Documentos'**
  String get exportTitle;

  /// No description provided for @exportWhatSection.
  ///
  /// In es, this message translates to:
  /// **'Qué exportar'**
  String get exportWhatSection;

  /// No description provided for @exportSales.
  ///
  /// In es, this message translates to:
  /// **'Ventas'**
  String get exportSales;

  /// No description provided for @exportSalesHint.
  ///
  /// In es, this message translates to:
  /// **'Resumen, tickets y líneas vendidas'**
  String get exportSalesHint;

  /// No description provided for @exportInventory.
  ///
  /// In es, this message translates to:
  /// **'Inventario'**
  String get exportInventory;

  /// No description provided for @exportInventoryHint.
  ///
  /// In es, this message translates to:
  /// **'Productos con su stock y su valor'**
  String get exportInventoryHint;

  /// No description provided for @exportPickOne.
  ///
  /// In es, this message translates to:
  /// **'Elige al menos uno'**
  String get exportPickOne;

  /// No description provided for @exportPeriodSection.
  ///
  /// In es, this message translates to:
  /// **'Periodo de las ventas'**
  String get exportPeriodSection;

  /// No description provided for @exportPeriodAll.
  ///
  /// In es, this message translates to:
  /// **'Todo'**
  String get exportPeriodAll;

  /// No description provided for @exportPeriodThisMonth.
  ///
  /// In es, this message translates to:
  /// **'Este mes'**
  String get exportPeriodThisMonth;

  /// No description provided for @exportPeriodLastMonth.
  ///
  /// In es, this message translates to:
  /// **'Mes anterior'**
  String get exportPeriodLastMonth;

  /// No description provided for @exportPeriodThisYear.
  ///
  /// In es, this message translates to:
  /// **'Este año'**
  String get exportPeriodThisYear;

  /// No description provided for @exportPeriodRange.
  ///
  /// In es, this message translates to:
  /// **'Rango de fechas'**
  String get exportPeriodRange;

  /// No description provided for @exportPeriodFair.
  ///
  /// In es, this message translates to:
  /// **'Una feria'**
  String get exportPeriodFair;

  /// No description provided for @exportPeriodDay.
  ///
  /// In es, this message translates to:
  /// **'Día {date}'**
  String exportPeriodDay(String date);

  /// No description provided for @exportPeriodFairNamed.
  ///
  /// In es, this message translates to:
  /// **'Feria: {name}'**
  String exportPeriodFairNamed(String name);

  /// No description provided for @exportPeriodRangeValue.
  ///
  /// In es, this message translates to:
  /// **'Del {start} al {end}'**
  String exportPeriodRangeValue(String start, String end);

  /// No description provided for @exportHiddenTitle.
  ///
  /// In es, this message translates to:
  /// **'Incluir tickets ocultos'**
  String get exportHiddenTitle;

  /// No description provided for @exportHiddenHint.
  ///
  /// In es, this message translates to:
  /// **'Entran por defecto'**
  String get exportHiddenHint;

  /// No description provided for @exportFormatSection.
  ///
  /// In es, this message translates to:
  /// **'Formato'**
  String get exportFormatSection;

  /// No description provided for @exportFormatXlsx.
  ///
  /// In es, this message translates to:
  /// **'Excel (.xlsx)'**
  String get exportFormatXlsx;

  /// No description provided for @exportFormatXlsxHint.
  ///
  /// In es, this message translates to:
  /// **'Con fórmulas que se recalculan y un simulador de feria. Se abre en Excel, Google Sheets o LibreOffice.'**
  String get exportFormatXlsxHint;

  /// No description provided for @exportRecommended.
  ///
  /// In es, this message translates to:
  /// **'Recomendado'**
  String get exportRecommended;

  /// No description provided for @exportFormatPdf.
  ///
  /// In es, this message translates to:
  /// **'PDF'**
  String get exportFormatPdf;

  /// No description provided for @exportFormatPdfHint.
  ///
  /// In es, this message translates to:
  /// **'Balance con gráficas para leer, enviar o imprimir.'**
  String get exportFormatPdfHint;

  /// No description provided for @exportFormatCsv.
  ///
  /// In es, this message translates to:
  /// **'CSV'**
  String get exportFormatCsv;

  /// No description provided for @exportFormatCsvHint.
  ///
  /// In es, this message translates to:
  /// **'Texto plano, un archivo por tabla, para otros programas.'**
  String get exportFormatCsvHint;

  /// No description provided for @exportButton.
  ///
  /// In es, this message translates to:
  /// **'Exportar'**
  String get exportButton;

  /// No description provided for @exportNoFairs.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay ferias'**
  String get exportNoFairs;

  /// No description provided for @exportPickFair.
  ///
  /// In es, this message translates to:
  /// **'Elige una feria'**
  String get exportPickFair;

  /// No description provided for @historyExportGroup.
  ///
  /// In es, this message translates to:
  /// **'Documentos'**
  String get historyExportGroup;

  /// No description provided for @dataExportSection.
  ///
  /// In es, this message translates to:
  /// **'Exportar'**
  String get dataExportSection;

  /// No description provided for @dataExportRowHint.
  ///
  /// In es, this message translates to:
  /// **'Excel, PDF o CSV para leer o imprimir'**
  String get dataExportRowHint;

  /// No description provided for @exportSheetSummary.
  ///
  /// In es, this message translates to:
  /// **'Resumen'**
  String get exportSheetSummary;

  /// No description provided for @exportSheetTickets.
  ///
  /// In es, this message translates to:
  /// **'Tickets'**
  String get exportSheetTickets;

  /// No description provided for @exportSheetLines.
  ///
  /// In es, this message translates to:
  /// **'Líneas'**
  String get exportSheetLines;

  /// No description provided for @exportSheetInventory.
  ///
  /// In es, this message translates to:
  /// **'Inventario'**
  String get exportSheetInventory;

  /// No description provided for @exportFileSales.
  ///
  /// In es, this message translates to:
  /// **'ventas'**
  String get exportFileSales;

  /// No description provided for @exportFileInventory.
  ///
  /// In es, this message translates to:
  /// **'inventario'**
  String get exportFileInventory;

  /// No description provided for @exportFileData.
  ///
  /// In es, this message translates to:
  /// **'datos'**
  String get exportFileData;

  /// No description provided for @exportFileAll.
  ///
  /// In es, this message translates to:
  /// **'todo'**
  String get exportFileAll;

  /// No description provided for @exportColGroup.
  ///
  /// In es, this message translates to:
  /// **'Feria o día'**
  String get exportColGroup;

  /// No description provided for @exportColDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get exportColDate;

  /// No description provided for @exportColTime.
  ///
  /// In es, this message translates to:
  /// **'Hora'**
  String get exportColTime;

  /// No description provided for @exportColTickets.
  ///
  /// In es, this message translates to:
  /// **'Tickets'**
  String get exportColTickets;

  /// No description provided for @exportColTotal.
  ///
  /// In es, this message translates to:
  /// **'Total'**
  String get exportColTotal;

  /// No description provided for @exportColTicket.
  ///
  /// In es, this message translates to:
  /// **'Nº ticket'**
  String get exportColTicket;

  /// No description provided for @exportColFair.
  ///
  /// In es, this message translates to:
  /// **'Feria'**
  String get exportColFair;

  /// No description provided for @exportColPayment.
  ///
  /// In es, this message translates to:
  /// **'Forma de pago'**
  String get exportColPayment;

  /// No description provided for @exportColRefunded.
  ///
  /// In es, this message translates to:
  /// **'Devuelto'**
  String get exportColRefunded;

  /// No description provided for @exportColHidden.
  ///
  /// In es, this message translates to:
  /// **'Oculto'**
  String get exportColHidden;

  /// No description provided for @exportColType.
  ///
  /// In es, this message translates to:
  /// **'Tipo'**
  String get exportColType;

  /// No description provided for @exportColName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get exportColName;

  /// No description provided for @exportColCombo.
  ///
  /// In es, this message translates to:
  /// **'Combo'**
  String get exportColCombo;

  /// No description provided for @exportColQuantity.
  ///
  /// In es, this message translates to:
  /// **'Cantidad'**
  String get exportColQuantity;

  /// No description provided for @exportColUnitPrice.
  ///
  /// In es, this message translates to:
  /// **'Precio unidad'**
  String get exportColUnitPrice;

  /// No description provided for @exportColOriginalPrice.
  ///
  /// In es, this message translates to:
  /// **'Precio original'**
  String get exportColOriginalPrice;

  /// No description provided for @exportColAmount.
  ///
  /// In es, this message translates to:
  /// **'Importe'**
  String get exportColAmount;

  /// No description provided for @exportColCategory.
  ///
  /// In es, this message translates to:
  /// **'Categoría'**
  String get exportColCategory;

  /// No description provided for @exportColUnits.
  ///
  /// In es, this message translates to:
  /// **'Unidades'**
  String get exportColUnits;

  /// No description provided for @exportColCost.
  ///
  /// In es, this message translates to:
  /// **'Coste'**
  String get exportColCost;

  /// No description provided for @exportColPrice.
  ///
  /// In es, this message translates to:
  /// **'Precio'**
  String get exportColPrice;

  /// No description provided for @exportColCostValue.
  ///
  /// In es, this message translates to:
  /// **'Valor a coste'**
  String get exportColCostValue;

  /// No description provided for @exportColSaleValue.
  ///
  /// In es, this message translates to:
  /// **'Valor de venta'**
  String get exportColSaleValue;

  /// No description provided for @exportTypeProduct.
  ///
  /// In es, this message translates to:
  /// **'Producto'**
  String get exportTypeProduct;

  /// No description provided for @exportTypePack.
  ///
  /// In es, this message translates to:
  /// **'Pack'**
  String get exportTypePack;

  /// No description provided for @exportYes.
  ///
  /// In es, this message translates to:
  /// **'Sí'**
  String get exportYes;

  /// No description provided for @exportTotalRow.
  ///
  /// In es, this message translates to:
  /// **'Total'**
  String get exportTotalRow;

  /// No description provided for @exportPdfTitle.
  ///
  /// In es, this message translates to:
  /// **'Informe de KeepInventory'**
  String get exportPdfTitle;

  /// No description provided for @exportPdfPeriod.
  ///
  /// In es, this message translates to:
  /// **'Periodo: {period}'**
  String exportPdfPeriod(String period);

  /// No description provided for @exportPdfCreated.
  ///
  /// In es, this message translates to:
  /// **'Creado el {date}'**
  String exportPdfCreated(String date);

  /// No description provided for @exportPdfTicketAvg.
  ///
  /// In es, this message translates to:
  /// **'Ticket medio'**
  String get exportPdfTicketAvg;

  /// No description provided for @exportPdfStockValue.
  ///
  /// In es, this message translates to:
  /// **'Inventario a precio de venta'**
  String get exportPdfStockValue;

  /// No description provided for @exportPdfNoSales.
  ///
  /// In es, this message translates to:
  /// **'No hay ventas en este periodo.'**
  String get exportPdfNoSales;

  /// No description provided for @exportPdfPage.
  ///
  /// In es, this message translates to:
  /// **'Página {page} de {total}'**
  String exportPdfPage(int page, int total);

  /// No description provided for @exportHiddenExcluded.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 ticket oculto no incluido} other{{count} tickets ocultos no incluidos}}'**
  String exportHiddenExcluded(int count);

  /// No description provided for @exportDataFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo exportar'**
  String get exportDataFailed;

  /// No description provided for @restoreRolledBackTitle.
  ///
  /// In es, this message translates to:
  /// **'Hemos recuperado tus datos'**
  String get restoreRolledBackTitle;

  /// No description provided for @restoreRolledBackMessage.
  ///
  /// In es, this message translates to:
  /// **'La copia restaurada no funcionaba; hemos recuperado tus datos de antes.'**
  String get restoreRolledBackMessage;

  /// No description provided for @startupRestoreButton.
  ///
  /// In es, this message translates to:
  /// **'Volver a una copia anterior'**
  String get startupRestoreButton;

  /// No description provided for @startupRestoreSheetTitle.
  ///
  /// In es, this message translates to:
  /// **'Elige una copia'**
  String get startupRestoreSheetTitle;

  /// No description provided for @repairDamagedTitle.
  ///
  /// In es, this message translates to:
  /// **'La copia está dañada'**
  String get repairDamagedTitle;

  /// No description provided for @repairDamagedMessage.
  ///
  /// In es, this message translates to:
  /// **'No se puede restaurar tal cual. Podemos intentar salvar lo que se pueda leer en una copia nueva; el archivo original no se toca.'**
  String get repairDamagedMessage;

  /// No description provided for @repairTry.
  ///
  /// In es, this message translates to:
  /// **'Intentar recuperar'**
  String get repairTry;

  /// No description provided for @repairProgress.
  ///
  /// In es, this message translates to:
  /// **'Recuperando la copia…'**
  String get repairProgress;

  /// No description provided for @repairResultTitle.
  ///
  /// In es, this message translates to:
  /// **'Esto es lo que se ha recuperado'**
  String get repairResultTitle;

  /// No description provided for @repairSummary.
  ///
  /// In es, this message translates to:
  /// **'Productos: {products} de {expectedProducts} · Ventas: {sales} de {expectedSales}'**
  String repairSummary(
    int products,
    int expectedProducts,
    int sales,
    int expectedSales,
  );

  /// No description provided for @repairSummaryKnownOnly.
  ///
  /// In es, this message translates to:
  /// **'Productos: {products} · Ventas: {sales}'**
  String repairSummaryKnownOnly(int products, int sales);

  /// No description provided for @repairDiscarded.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Se ha descartado 1 fila suelta (por ejemplo, una línea de un ticket que no se ha podido leer).} other{Se han descartado {count} filas sueltas (por ejemplo, líneas de tickets que no se han podido leer).}}'**
  String repairDiscarded(int count);

  /// No description provided for @repairReplaceNote.
  ///
  /// In es, this message translates to:
  /// **'Si lo restauras, sustituirá los datos de este móvil. Antes se guardará una copia de tus datos actuales.'**
  String get repairReplaceNote;

  /// No description provided for @repairRestore.
  ///
  /// In es, this message translates to:
  /// **'Restaurar lo recuperado'**
  String get repairRestore;

  /// No description provided for @repairNothing.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido recuperar nada de esta copia.'**
  String get repairNothing;

  /// No description provided for @syncByQrRowHint.
  ///
  /// In es, this message translates to:
  /// **'A un móvil cercano con un QR, sin Wi‑Fi. Sustituye sus datos.'**
  String get syncByQrRowHint;

  /// No description provided for @exportDoneTitle.
  ///
  /// In es, this message translates to:
  /// **'Exportado'**
  String get exportDoneTitle;

  /// No description provided for @exportDoneFiles.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 archivo} other{{count} archivos}}'**
  String exportDoneFiles(int count);

  /// No description provided for @exportSavedShared.
  ///
  /// In es, this message translates to:
  /// **'Guardado en Documentos › KeepInventory › Exports'**
  String get exportSavedShared;

  /// No description provided for @exportSavedPrivate.
  ///
  /// In es, this message translates to:
  /// **'Guardado en la carpeta de la app (Exports). Se borra si desinstalas la app: compártelo para conservarlo.'**
  String get exportSavedPrivate;

  /// No description provided for @exportOpen.
  ///
  /// In es, this message translates to:
  /// **'Abrir'**
  String get exportOpen;

  /// No description provided for @exportShare.
  ///
  /// In es, this message translates to:
  /// **'Compartir'**
  String get exportShare;

  /// No description provided for @exportChooseFile.
  ///
  /// In es, this message translates to:
  /// **'¿Qué archivo abres?'**
  String get exportChooseFile;

  /// No description provided for @exportNoAppToOpen.
  ///
  /// In es, this message translates to:
  /// **'No hay ninguna app para abrir este archivo. Compártelo para abrirlo en otro sitio.'**
  String get exportNoAppToOpen;

  /// No description provided for @productAverageCostToggle.
  ///
  /// In es, this message translates to:
  /// **'Promediar con el stock que ya tenías'**
  String get productAverageCostToggle;

  /// No description provided for @productAverageCostResult.
  ///
  /// In es, this message translates to:
  /// **'Coste medio: {average} € ({oldUnits} a {oldCost} € y {added} a {newCost} €)'**
  String productAverageCostResult(
    int oldUnits,
    int added,
    String average,
    String oldCost,
    String newCost,
  );

  /// No description provided for @productAverageCostOff.
  ///
  /// In es, this message translates to:
  /// **'El coste nuevo sustituye al anterior'**
  String get productAverageCostOff;

  /// No description provided for @exportColCode.
  ///
  /// In es, this message translates to:
  /// **'Código'**
  String get exportColCode;

  /// No description provided for @exportColUnitCost.
  ///
  /// In es, this message translates to:
  /// **'Coste unidad'**
  String get exportColUnitCost;

  /// No description provided for @exportColProfit.
  ///
  /// In es, this message translates to:
  /// **'Beneficio'**
  String get exportColProfit;

  /// No description provided for @exportColMargin.
  ///
  /// In es, this message translates to:
  /// **'Margen'**
  String get exportColMargin;

  /// No description provided for @exportColPotential.
  ///
  /// In es, this message translates to:
  /// **'Margen posible'**
  String get exportColPotential;

  /// No description provided for @exportSheetSimulator.
  ///
  /// In es, this message translates to:
  /// **'Simulador'**
  String get exportSheetSimulator;

  /// No description provided for @simTitle.
  ///
  /// In es, this message translates to:
  /// **'Simulador de feria'**
  String get simTitle;

  /// No description provided for @simHint.
  ///
  /// In es, this message translates to:
  /// **'Cambia las celdas amarillas: el resto se calcula solo'**
  String get simHint;

  /// No description provided for @simInputs.
  ///
  /// In es, this message translates to:
  /// **'Tus supuestos'**
  String get simInputs;

  /// No description provided for @simPriceChange.
  ///
  /// In es, this message translates to:
  /// **'Cambio de precio'**
  String get simPriceChange;

  /// No description provided for @simDiscount.
  ///
  /// In es, this message translates to:
  /// **'Descuento medio'**
  String get simDiscount;

  /// No description provided for @simSellThrough.
  ///
  /// In es, this message translates to:
  /// **'Mercancía que esperas vender'**
  String get simSellThrough;

  /// No description provided for @simExpenses.
  ///
  /// In es, this message translates to:
  /// **'Gastos de la feria'**
  String get simExpenses;

  /// No description provided for @simDays.
  ///
  /// In es, this message translates to:
  /// **'Días'**
  String get simDays;

  /// No description provided for @simCardShare.
  ///
  /// In es, this message translates to:
  /// **'Cobrado con tarjeta'**
  String get simCardShare;

  /// No description provided for @simCardFee.
  ///
  /// In es, this message translates to:
  /// **'Comisión de la tarjeta'**
  String get simCardFee;

  /// No description provided for @simStock.
  ///
  /// In es, this message translates to:
  /// **'Tu inventario'**
  String get simStock;

  /// No description provided for @simUnits.
  ///
  /// In es, this message translates to:
  /// **'Unidades en el almacén'**
  String get simUnits;

  /// No description provided for @simResults.
  ///
  /// In es, this message translates to:
  /// **'Resultado previsto'**
  String get simResults;

  /// No description provided for @simSoldUnits.
  ///
  /// In es, this message translates to:
  /// **'Unidades vendidas'**
  String get simSoldUnits;

  /// No description provided for @simAvgPrice.
  ///
  /// In es, this message translates to:
  /// **'Precio medio de venta'**
  String get simAvgPrice;

  /// No description provided for @simAvgCost.
  ///
  /// In es, this message translates to:
  /// **'Coste medio'**
  String get simAvgCost;

  /// No description provided for @simIncome.
  ///
  /// In es, this message translates to:
  /// **'Ingresos'**
  String get simIncome;

  /// No description provided for @simCogs.
  ///
  /// In es, this message translates to:
  /// **'Coste de lo vendido'**
  String get simCogs;

  /// No description provided for @simFees.
  ///
  /// In es, this message translates to:
  /// **'Comisiones de tarjeta'**
  String get simFees;

  /// No description provided for @simProfit.
  ///
  /// In es, this message translates to:
  /// **'Beneficio previsto'**
  String get simProfit;

  /// No description provided for @simPerDay.
  ///
  /// In es, this message translates to:
  /// **'Beneficio por día'**
  String get simPerDay;

  /// No description provided for @simBreakEven.
  ///
  /// In es, this message translates to:
  /// **'Unidades para cubrir gastos'**
  String get simBreakEven;

  /// No description provided for @simNotCovered.
  ///
  /// In es, this message translates to:
  /// **'No se cubren'**
  String get simNotCovered;

  /// No description provided for @pdfNetProfit.
  ///
  /// In es, this message translates to:
  /// **'Beneficio neto'**
  String get pdfNetProfit;

  /// No description provided for @pdfCash.
  ///
  /// In es, this message translates to:
  /// **'Caja'**
  String get pdfCash;

  /// No description provided for @pdfVsPreviousMonth.
  ///
  /// In es, this message translates to:
  /// **'Frente al mes anterior'**
  String get pdfVsPreviousMonth;

  /// No description provided for @pdfVsPreviousYear.
  ///
  /// In es, this message translates to:
  /// **'Frente al año anterior'**
  String get pdfVsPreviousYear;

  /// No description provided for @pdfVsOtherFairs.
  ///
  /// In es, this message translates to:
  /// **'Frente a la media de las otras ferias'**
  String get pdfVsOtherFairs;

  /// No description provided for @pdfComparison.
  ///
  /// In es, this message translates to:
  /// **'{label}: {profit} de beneficio y {income} de caja'**
  String pdfComparison(String label, String profit, String income);

  /// No description provided for @pdfNoCost.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 producto vendido no tiene coste: su venta cuenta entera como beneficio} other{{count} productos vendidos no tienen coste: su venta cuenta entera como beneficio}}'**
  String pdfNoCost(int count);

  /// No description provided for @pdfOutOfStock.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 agotado} other{{count} agotados}}'**
  String pdfOutOfStock(int count);

  /// No description provided for @pdfLowStock.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 con poco stock} other{{count} con poco stock}}'**
  String pdfLowStock(int count);

  /// No description provided for @pdfStockCost.
  ///
  /// In es, this message translates to:
  /// **'Inventario a coste'**
  String get pdfStockCost;

  /// No description provided for @pdfChartGroups.
  ///
  /// In es, this message translates to:
  /// **'Beneficio por feria o día'**
  String get pdfChartGroups;

  /// No description provided for @pdfChartMonths.
  ///
  /// In es, this message translates to:
  /// **'Beneficio por mes'**
  String get pdfChartMonths;

  /// No description provided for @pdfChartTop.
  ///
  /// In es, this message translates to:
  /// **'Productos con más beneficio'**
  String get pdfChartTop;

  /// No description provided for @pdfOthers.
  ///
  /// In es, this message translates to:
  /// **'Otros'**
  String get pdfOthers;

  /// No description provided for @pdfChartPayments.
  ///
  /// In es, this message translates to:
  /// **'Formas de pago'**
  String get pdfChartPayments;

  /// No description provided for @pdfDetailGroups.
  ///
  /// In es, this message translates to:
  /// **'Por feria o día'**
  String get pdfDetailGroups;

  /// No description provided for @pdfMainPayment.
  ///
  /// In es, this message translates to:
  /// **'Pago principal'**
  String get pdfMainPayment;

  /// No description provided for @pdfStockTitle.
  ///
  /// In es, this message translates to:
  /// **'Estado del almacén'**
  String get pdfStockTitle;

  /// No description provided for @pdfStockState.
  ///
  /// In es, this message translates to:
  /// **'Aviso'**
  String get pdfStockState;

  /// No description provided for @pdfStateOut.
  ///
  /// In es, this message translates to:
  /// **'Agotado'**
  String get pdfStateOut;

  /// No description provided for @pdfStateLow.
  ///
  /// In es, this message translates to:
  /// **'Poco'**
  String get pdfStateLow;

  /// No description provided for @exportTicketList.
  ///
  /// In es, this message translates to:
  /// **'Incluir lista de tickets'**
  String get exportTicketList;

  /// No description provided for @exportTicketListHint.
  ///
  /// In es, this message translates to:
  /// **'Cada ticket con lo que llevó'**
  String get exportTicketListHint;

  /// No description provided for @exportFormatPdfHintBasic.
  ///
  /// In es, this message translates to:
  /// **'Resumen básico para leer o imprimir.'**
  String get exportFormatPdfHintBasic;

  /// No description provided for @pdfAdvancedTitle.
  ///
  /// In es, this message translates to:
  /// **'Informe avanzado'**
  String get pdfAdvancedTitle;

  /// No description provided for @pdfAppendixTitle.
  ///
  /// In es, this message translates to:
  /// **'Anexo de datos'**
  String get pdfAppendixTitle;

  /// No description provided for @pdfHighlightHour.
  ///
  /// In es, this message translates to:
  /// **'Vendes sobre todo de {from} a {to} h ({share} de la caja)'**
  String pdfHighlightHour(String from, String to, String share);

  /// No description provided for @pdfHighlightDiscounts.
  ///
  /// In es, this message translates to:
  /// **'Has dejado en rebajas {amount} ({share} de lo que habrías cobrado)'**
  String pdfHighlightDiscounts(String amount, String share);

  /// No description provided for @pdfHighlightTop.
  ///
  /// In es, this message translates to:
  /// **'Lo que más te deja: {name} ({amount})'**
  String pdfHighlightTop(String name, String amount);

  /// No description provided for @pdfAskWhen.
  ///
  /// In es, this message translates to:
  /// **'¿Cuándo vendes?'**
  String get pdfAskWhen;

  /// No description provided for @pdfAskGiven.
  ///
  /// In es, this message translates to:
  /// **'¿Qué dejas de ganar?'**
  String get pdfAskGiven;

  /// No description provided for @pdfAskEarns.
  ///
  /// In es, this message translates to:
  /// **'¿Qué te deja dinero?'**
  String get pdfAskEarns;

  /// No description provided for @pdfAskRestock.
  ///
  /// In es, this message translates to:
  /// **'¿Qué repones?'**
  String get pdfAskRestock;

  /// No description provided for @pdfHourSlot.
  ///
  /// In es, this message translates to:
  /// **'{from}–{to} h'**
  String pdfHourSlot(String from, String to);

  /// No description provided for @pdfHourValue.
  ///
  /// In es, this message translates to:
  /// **'{amount} · {count, plural, =1{1 ticket} other{{count} tickets}}'**
  String pdfHourValue(String amount, int count);

  /// No description provided for @pdfDiscountPromos.
  ///
  /// In es, this message translates to:
  /// **'Promociones'**
  String get pdfDiscountPromos;

  /// No description provided for @pdfDiscountCombos.
  ///
  /// In es, this message translates to:
  /// **'Combos'**
  String get pdfDiscountCombos;

  /// No description provided for @pdfDiscountManual.
  ///
  /// In es, this message translates to:
  /// **'A mano en una línea'**
  String get pdfDiscountManual;

  /// No description provided for @pdfDiscountTotal.
  ///
  /// In es, this message translates to:
  /// **'Acordadas en el total'**
  String get pdfDiscountTotal;

  /// No description provided for @pdfRefunds.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 devolución} other{{count} devoluciones}} por {amount}, ya restadas de la caja'**
  String pdfRefunds(int count, String amount);

  /// No description provided for @pdfLowMarginTitle.
  ///
  /// In es, this message translates to:
  /// **'Productos con poco margen o a pérdida'**
  String get pdfLowMarginTitle;

  /// No description provided for @pdfAllMarginOk.
  ///
  /// In es, this message translates to:
  /// **'Todos los productos vendidos con coste dejan al menos un 20 % de margen.'**
  String get pdfAllMarginOk;

  /// No description provided for @pdfPacksTitle.
  ///
  /// In es, this message translates to:
  /// **'Packs'**
  String get pdfPacksTitle;

  /// No description provided for @pdfRestockTitle.
  ///
  /// In es, this message translates to:
  /// **'Se te acaban (estimación)'**
  String get pdfRestockTitle;

  /// No description provided for @pdfRestockPerDay.
  ///
  /// In es, this message translates to:
  /// **'Vendes al día'**
  String get pdfRestockPerDay;

  /// No description provided for @pdfRestockLeft.
  ///
  /// In es, this message translates to:
  /// **'Te quedan'**
  String get pdfRestockLeft;

  /// No description provided for @pdfRestockDays.
  ///
  /// In es, this message translates to:
  /// **'Aguanta'**
  String get pdfRestockDays;

  /// No description provided for @pdfRestockOut.
  ///
  /// In es, this message translates to:
  /// **'Agotado'**
  String get pdfRestockOut;

  /// No description provided for @pdfRestockFor.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{menos de 1 día} =1{1 día} other{{count} días}}'**
  String pdfRestockFor(int count);

  /// No description provided for @pdfRestockNote.
  ///
  /// In es, this message translates to:
  /// **'Estimación según lo vendido por día con ventas. No cuenta lo que salió dentro de packs.'**
  String get pdfRestockNote;

  /// No description provided for @playPromoMoreTitle.
  ///
  /// In es, this message translates to:
  /// **'Y además'**
  String get playPromoMoreTitle;

  /// No description provided for @playPromoReport.
  ///
  /// In es, this message translates to:
  /// **'Informe PDF completo, con gráficas y el color de tu app'**
  String get playPromoReport;

  /// No description provided for @playPromoColors.
  ///
  /// In es, this message translates to:
  /// **'Elige el color de la app'**
  String get playPromoColors;

  /// No description provided for @playPromoSounds.
  ///
  /// In es, this message translates to:
  /// **'Sonidos al tocar y al cobrar'**
  String get playPromoSounds;

  /// No description provided for @playPromoPayments.
  ///
  /// In es, this message translates to:
  /// **'Elige los métodos de pago de la caja'**
  String get playPromoPayments;

  /// No description provided for @playPromoReportProblem.
  ///
  /// In es, this message translates to:
  /// **'Avísanos de un fallo desde el menú'**
  String get playPromoReportProblem;

  /// No description provided for @exportTickets.
  ///
  /// In es, this message translates to:
  /// **'Tickets'**
  String get exportTickets;

  /// No description provided for @exportTicketsHint.
  ///
  /// In es, this message translates to:
  /// **'Un PDF con cada ticket como recibo, para imprimir'**
  String get exportTicketsHint;

  /// No description provided for @exportPaperSection.
  ///
  /// In es, this message translates to:
  /// **'Papel de los tickets'**
  String get exportPaperSection;

  /// No description provided for @exportPaperA4.
  ///
  /// In es, this message translates to:
  /// **'A4, varios por hoja'**
  String get exportPaperA4;

  /// No description provided for @exportPaperRoll.
  ///
  /// In es, this message translates to:
  /// **'Rollo térmico'**
  String get exportPaperRoll;

  /// No description provided for @exportTicketsEmpty.
  ///
  /// In es, this message translates to:
  /// **'No hay tickets en este periodo'**
  String get exportTicketsEmpty;

  /// No description provided for @exportFileTickets.
  ///
  /// In es, this message translates to:
  /// **'tickets'**
  String get exportFileTickets;

  /// No description provided for @exportTicketsPdfTitle.
  ///
  /// In es, this message translates to:
  /// **'Tickets'**
  String get exportTicketsPdfTitle;

  /// No description provided for @ticketNumber.
  ///
  /// In es, this message translates to:
  /// **'Ticket nº {number}'**
  String ticketNumber(int number);

  /// No description provided for @ticketTotal.
  ///
  /// In es, this message translates to:
  /// **'Total'**
  String get ticketTotal;

  /// No description provided for @ticketRefunded.
  ///
  /// In es, this message translates to:
  /// **'Devuelto'**
  String get ticketRefunded;

  /// No description provided for @ticketNet.
  ///
  /// In es, this message translates to:
  /// **'Cobrado neto'**
  String get ticketNet;

  /// No description provided for @exportRoll58.
  ///
  /// In es, this message translates to:
  /// **'58 mm · portátil'**
  String get exportRoll58;

  /// No description provided for @exportRoll80.
  ///
  /// In es, this message translates to:
  /// **'80 mm · TPV'**
  String get exportRoll80;

  /// No description provided for @exportRoll112.
  ///
  /// In es, this message translates to:
  /// **'112 mm · ancho'**
  String get exportRoll112;

  /// No description provided for @exportPaperRollWidth.
  ///
  /// In es, this message translates to:
  /// **'Rollo térmico · {mm} mm'**
  String exportPaperRollWidth(int mm);

  /// No description provided for @exportModeData.
  ///
  /// In es, this message translates to:
  /// **'Datos'**
  String get exportModeData;

  /// No description provided for @exportSummaryTickets.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 ticket} other{{count} tickets}}'**
  String exportSummaryTickets(int count);

  /// No description provided for @exportSummaryCounting.
  ///
  /// In es, this message translates to:
  /// **'Contando…'**
  String get exportSummaryCounting;

  /// No description provided for @exportSummaryUnavailable.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron contar los tickets'**
  String get exportSummaryUnavailable;

  /// No description provided for @exportSummaryData.
  ///
  /// In es, this message translates to:
  /// **'Ventas e inventario'**
  String get exportSummaryData;

  /// No description provided for @exportSummaryExcel.
  ///
  /// In es, this message translates to:
  /// **'Excel'**
  String get exportSummaryExcel;

  /// No description provided for @exportSummaryCsv.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 CSV} other{{count} CSV}}'**
  String exportSummaryCsv(int count);

  /// No description provided for @exportPeriodTitle.
  ///
  /// In es, this message translates to:
  /// **'Periodo'**
  String get exportPeriodTitle;

  /// No description provided for @exportPeriodRangeMore.
  ///
  /// In es, this message translates to:
  /// **'Rango de fechas…'**
  String get exportPeriodRangeMore;

  /// No description provided for @exportPeriodFairs.
  ///
  /// In es, this message translates to:
  /// **'Ferias'**
  String get exportPeriodFairs;

  /// No description provided for @exportPreview.
  ///
  /// In es, this message translates to:
  /// **'Vista previa'**
  String get exportPreview;

  /// No description provided for @exportPreviewHint.
  ///
  /// In es, this message translates to:
  /// **'Cómo saldrá antes de exportar'**
  String get exportPreviewHint;

  /// No description provided for @exportPreviewOf.
  ///
  /// In es, this message translates to:
  /// **'{index} de {count}'**
  String exportPreviewOf(int index, int count);

  /// No description provided for @exportPreviewPrev.
  ///
  /// In es, this message translates to:
  /// **'Ticket anterior'**
  String get exportPreviewPrev;

  /// No description provided for @exportPreviewNext.
  ///
  /// In es, this message translates to:
  /// **'Ticket siguiente'**
  String get exportPreviewNext;

  /// No description provided for @exportPreviewFiles.
  ///
  /// In es, this message translates to:
  /// **'Archivos que saldrán'**
  String get exportPreviewFiles;

  /// No description provided for @exportPreviewEmpty.
  ///
  /// In es, this message translates to:
  /// **'Sin tickets que mostrar en este periodo'**
  String get exportPreviewEmpty;

  /// No description provided for @exportPreviewFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo preparar la vista previa. Puedes exportar igual.'**
  String get exportPreviewFailed;

  /// No description provided for @exportPreviewPage.
  ///
  /// In es, this message translates to:
  /// **'Página {page} de {count}'**
  String exportPreviewPage(int page, int count);

  /// No description provided for @exportPreviewMorePages.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{y 1 página más} other{y {count} páginas más}}'**
  String exportPreviewMorePages(int count);

  /// No description provided for @exportPaperA4Hint.
  ///
  /// In es, this message translates to:
  /// **'Con líneas discontinuas para recortar. Para cualquier impresora.'**
  String get exportPaperA4Hint;

  /// No description provided for @exportPaperRollHint.
  ///
  /// In es, this message translates to:
  /// **'Un ticket por página, para impresoras de tickets. Toca para elegir el ancho.'**
  String get exportPaperRollHint;

  /// No description provided for @coachExportMode.
  ///
  /// In es, this message translates to:
  /// **'Elige qué sacar: tus datos (ventas e inventario) o los tickets para imprimir.'**
  String get coachExportMode;

  /// No description provided for @coachExportPeriod.
  ///
  /// In es, this message translates to:
  /// **'Toca para elegir el periodo o una feria. Verás cuántos tickets entran.'**
  String get coachExportPeriod;

  /// No description provided for @coachExportFormat.
  ///
  /// In es, this message translates to:
  /// **'El PDF es el informe para leer o enviar; Excel, para trabajar los números; CSV, para otros programas.'**
  String get coachExportFormat;

  /// No description provided for @coachExportPaper.
  ///
  /// In es, this message translates to:
  /// **'Elige A4 para cualquier impresora o el ancho de tu impresora de tickets.'**
  String get coachExportPaper;

  /// No description provided for @coachExportPreview.
  ///
  /// In es, this message translates to:
  /// **'Mira cómo saldrá antes de exportar.'**
  String get coachExportPreview;

  /// No description provided for @coachExportButton.
  ///
  /// In es, this message translates to:
  /// **'Aquí ves qué archivo saldrá. Exportar lo guarda y te deja compartirlo o abrirlo.'**
  String get coachExportButton;

  /// No description provided for @exportRoll58Hint.
  ///
  /// In es, this message translates to:
  /// **'Impresoras portátiles por Bluetooth'**
  String get exportRoll58Hint;

  /// No description provided for @exportRoll80Hint.
  ///
  /// In es, this message translates to:
  /// **'Impresoras de TPV de mostrador'**
  String get exportRoll80Hint;

  /// No description provided for @exportRoll112Hint.
  ///
  /// In es, this message translates to:
  /// **'Impresoras de tickets anchas'**
  String get exportRoll112Hint;

  /// No description provided for @historyFieldBarcode.
  ///
  /// In es, this message translates to:
  /// **'Código de barras'**
  String get historyFieldBarcode;

  /// No description provided for @scanCameraDenied.
  ///
  /// In es, this message translates to:
  /// **'Para escanear hace falta permiso para usar la cámara.'**
  String get scanCameraDenied;

  /// No description provided for @scanCameraFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir la cámara.'**
  String get scanCameraFailed;

  /// No description provided for @scanOpenSettings.
  ///
  /// In es, this message translates to:
  /// **'Abrir ajustes'**
  String get scanOpenSettings;

  /// No description provided for @scanTitleOne.
  ///
  /// In es, this message translates to:
  /// **'Escanear código'**
  String get scanTitleOne;

  /// No description provided for @scanTitleCart.
  ///
  /// In es, this message translates to:
  /// **'Escanear para cobrar'**
  String get scanTitleCart;

  /// No description provided for @scanTorch.
  ///
  /// In es, this message translates to:
  /// **'Linterna'**
  String get scanTorch;

  /// No description provided for @scanHint.
  ///
  /// In es, this message translates to:
  /// **'Pon el código dentro del marco'**
  String get scanHint;

  /// No description provided for @scanDone.
  ///
  /// In es, this message translates to:
  /// **'Listo'**
  String get scanDone;

  /// No description provided for @scanAdded.
  ///
  /// In es, this message translates to:
  /// **'+1 {name}'**
  String scanAdded(String name);

  /// No description provided for @scanUnknown.
  ///
  /// In es, this message translates to:
  /// **'Ningún artículo con el código {code}'**
  String scanUnknown(String code);

  /// No description provided for @scanNoStock.
  ///
  /// In es, this message translates to:
  /// **'{name}: no quedan más'**
  String scanNoStock(String name);

  /// No description provided for @scanButton.
  ///
  /// In es, this message translates to:
  /// **'Escanear código'**
  String get scanButton;

  /// No description provided for @barcodeField.
  ///
  /// In es, this message translates to:
  /// **'Código de barras'**
  String get barcodeField;

  /// No description provided for @barcodeFieldHint.
  ///
  /// In es, this message translates to:
  /// **'Opcional. Escanéalo, escríbelo o genera uno'**
  String get barcodeFieldHint;

  /// No description provided for @barcodeGenerate.
  ///
  /// In es, this message translates to:
  /// **'Generar'**
  String get barcodeGenerate;

  /// No description provided for @barcodeScan.
  ///
  /// In es, this message translates to:
  /// **'Escanear'**
  String get barcodeScan;

  /// No description provided for @barcodeTaken.
  ///
  /// In es, this message translates to:
  /// **'Ese código ya lo usa «{name}»'**
  String barcodeTaken(String name);

  /// No description provided for @exportLabelsPdfTitle.
  ///
  /// In es, this message translates to:
  /// **'Pegatinas'**
  String get exportLabelsPdfTitle;

  /// No description provided for @exportFileLabels.
  ///
  /// In es, this message translates to:
  /// **'pegatinas'**
  String get exportFileLabels;

  /// No description provided for @labelsNoItems.
  ///
  /// In es, this message translates to:
  /// **'No hay productos ni packs a la venta'**
  String get labelsNoItems;

  /// No description provided for @labelsInStock.
  ///
  /// In es, this message translates to:
  /// **'{count} en stock'**
  String labelsInStock(int count);

  /// No description provided for @labelsNoMatch.
  ///
  /// In es, this message translates to:
  /// **'Nada coincide con la búsqueda'**
  String get labelsNoMatch;

  /// No description provided for @labelsItemsTitle.
  ///
  /// In es, this message translates to:
  /// **'Artículos con pegatina'**
  String get labelsItemsTitle;

  /// No description provided for @labelsPacks.
  ///
  /// In es, this message translates to:
  /// **'Packs'**
  String get labelsPacks;

  /// No description provided for @labelsOneEach.
  ///
  /// In es, this message translates to:
  /// **'Una de cada'**
  String get labelsOneEach;

  /// No description provided for @labelsByStock.
  ///
  /// In es, this message translates to:
  /// **'Según stock'**
  String get labelsByStock;

  /// No description provided for @labelsNone.
  ///
  /// In es, this message translates to:
  /// **'Ninguna'**
  String get labelsNone;

  /// No description provided for @labelsCount.
  ///
  /// In es, this message translates to:
  /// **'{items, plural, =1{1 artículo} other{{items} artículos}} · {labels, plural, =1{1 pegatina} other{{labels} pegatinas}}'**
  String labelsCount(int items, int labels);

  /// No description provided for @exportLabels.
  ///
  /// In es, this message translates to:
  /// **'Pegatinas'**
  String get exportLabels;

  /// No description provided for @labelsItemsSection.
  ///
  /// In es, this message translates to:
  /// **'Artículos'**
  String get labelsItemsSection;

  /// No description provided for @labelsChooseItems.
  ///
  /// In es, this message translates to:
  /// **'Elegir artículos'**
  String get labelsChooseItems;

  /// No description provided for @labelsItemsHint.
  ///
  /// In es, this message translates to:
  /// **'Cuántas pegatinas de cada producto o pack'**
  String get labelsItemsHint;

  /// No description provided for @labelsPickOne.
  ///
  /// In es, this message translates to:
  /// **'Elige al menos un artículo'**
  String get labelsPickOne;

  /// No description provided for @labelsCodeSection.
  ///
  /// In es, this message translates to:
  /// **'Código'**
  String get labelsCodeSection;

  /// No description provided for @labelsCodeBarcode.
  ///
  /// In es, this message translates to:
  /// **'Barras'**
  String get labelsCodeBarcode;

  /// No description provided for @labelsCodeQr.
  ///
  /// In es, this message translates to:
  /// **'QR'**
  String get labelsCodeQr;

  /// No description provided for @labelsShowName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get labelsShowName;

  /// No description provided for @labelsShowNameHint.
  ///
  /// In es, this message translates to:
  /// **'El nombre del artículo encima del código'**
  String get labelsShowNameHint;

  /// No description provided for @labelsShowPrice.
  ///
  /// In es, this message translates to:
  /// **'Precio'**
  String get labelsShowPrice;

  /// No description provided for @labelsShowPriceHint.
  ///
  /// In es, this message translates to:
  /// **'El precio de venta en grande'**
  String get labelsShowPriceHint;

  /// No description provided for @labelsPaperSection.
  ///
  /// In es, this message translates to:
  /// **'Papel de las pegatinas'**
  String get labelsPaperSection;

  /// No description provided for @labelsPaperSheet.
  ///
  /// In es, this message translates to:
  /// **'Hoja A4 de etiquetas'**
  String get labelsPaperSheet;

  /// No description provided for @labelsPaperSheetHint.
  ///
  /// In es, this message translates to:
  /// **'Hojas adhesivas para cualquier impresora. Toca para elegir el tamaño.'**
  String get labelsPaperSheetHint;

  /// No description provided for @labelsPaperRoll.
  ///
  /// In es, this message translates to:
  /// **'Rollo de etiquetas'**
  String get labelsPaperRoll;

  /// No description provided for @labelsPaperRollHint.
  ///
  /// In es, this message translates to:
  /// **'Para impresoras térmicas de etiquetas. Toca para elegir el tamaño.'**
  String get labelsPaperRollHint;

  /// No description provided for @labelsA4x24.
  ///
  /// In es, this message translates to:
  /// **'A4 · 24 por hoja (70×37 mm)'**
  String get labelsA4x24;

  /// No description provided for @labelsA4x24Hint.
  ///
  /// In es, this message translates to:
  /// **'Las más comunes: nombre, precio y código grandes'**
  String get labelsA4x24Hint;

  /// No description provided for @labelsA4x40.
  ///
  /// In es, this message translates to:
  /// **'A4 · 40 por hoja (52,5×29,7 mm)'**
  String get labelsA4x40;

  /// No description provided for @labelsA4x40Hint.
  ///
  /// In es, this message translates to:
  /// **'Más pegatinas por hoja y aún fáciles de leer'**
  String get labelsA4x40Hint;

  /// No description provided for @labelsA4x65.
  ///
  /// In es, this message translates to:
  /// **'A4 · 65 por hoja (38×21 mm)'**
  String get labelsA4x65;

  /// No description provided for @labelsA4x65Hint.
  ///
  /// In es, this message translates to:
  /// **'Pequeñas, para piezas pequeñas'**
  String get labelsA4x65Hint;

  /// No description provided for @labelsRoll40x30.
  ///
  /// In es, this message translates to:
  /// **'Rollo · 40×30 mm'**
  String get labelsRoll40x30;

  /// No description provided for @labelsRoll40x30Hint.
  ///
  /// In es, this message translates to:
  /// **'Impresoras de etiquetas pequeñas'**
  String get labelsRoll40x30Hint;

  /// No description provided for @labelsRoll50x30.
  ///
  /// In es, this message translates to:
  /// **'Rollo · 50×30 mm'**
  String get labelsRoll50x30;

  /// No description provided for @labelsRoll50x30Hint.
  ///
  /// In es, this message translates to:
  /// **'La más común en impresoras de etiquetas'**
  String get labelsRoll50x30Hint;

  /// No description provided for @labelsRoll58x40.
  ///
  /// In es, this message translates to:
  /// **'Rollo · 58×40 mm'**
  String get labelsRoll58x40;

  /// No description provided for @labelsRoll58x40Hint.
  ///
  /// In es, this message translates to:
  /// **'Grande; cabe en impresoras de tickets de 58 mm'**
  String get labelsRoll58x40Hint;

  /// No description provided for @labelsStart.
  ///
  /// In es, this message translates to:
  /// **'Empezar en la etiqueta'**
  String get labelsStart;

  /// No description provided for @labelsStartHint.
  ///
  /// In es, this message translates to:
  /// **'Para aprovechar una hoja ya empezada'**
  String get labelsStartHint;

  /// No description provided for @coachExportLabels.
  ///
  /// In es, this message translates to:
  /// **'Elige qué artículos llevan pegatina y cuántas de cada uno. Los que no tengan código lo reciben al exportar.'**
  String get coachExportLabels;

  /// No description provided for @coachExportLabelPaper.
  ///
  /// In es, this message translates to:
  /// **'Elige hoja A4 de etiquetas o rollo para impresora térmica, y su tamaño.'**
  String get coachExportLabelPaper;

  /// No description provided for @inventoryLabels.
  ///
  /// In es, this message translates to:
  /// **'Imprimir pegatinas'**
  String get inventoryLabels;

  /// No description provided for @coachSalesScan.
  ///
  /// In es, this message translates to:
  /// **'Escanea el código de un artículo con la cámara y se añade al carrito. También vale un lector USB o Bluetooth.'**
  String get coachSalesScan;

  /// No description provided for @coachInventorySelectPlay.
  ///
  /// In es, this message translates to:
  /// **'Marca varios productos para cambiarles la categoría, la promoción, el precio o el coste de una vez, o para imprimir sus pegatinas con código.'**
  String get coachInventorySelectPlay;

  /// No description provided for @tutorialBarcodesTitle.
  ///
  /// In es, this message translates to:
  /// **'Códigos y pegatinas'**
  String get tutorialBarcodesTitle;

  /// No description provided for @tutorialBarcodesBody.
  ///
  /// In es, this message translates to:
  /// **'Pon o genera un código en la ficha de cada artículo, imprime pegatinas en Documentos y escanéalas en la Caja.'**
  String get tutorialBarcodesBody;

  /// No description provided for @barcodeLookupLoadFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron cargar los códigos. Reintenta para comprobar que sean únicos.'**
  String get barcodeLookupLoadFailed;

  /// No description provided for @barcodeLookupLoading.
  ///
  /// In es, this message translates to:
  /// **'Cargando códigos...'**
  String get barcodeLookupLoading;

  /// No description provided for @navExportSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Informes en PDF, Excel o CSV.'**
  String get navExportSubtitle;

  /// No description provided for @tutorialFlowTitle.
  ///
  /// In es, this message translates to:
  /// **'Cómo empezar'**
  String get tutorialFlowTitle;

  /// No description provided for @tutorialFlowBody.
  ///
  /// In es, this message translates to:
  /// **'Añade productos en Inventario, véndelos en Caja y saca informes en Datos → Documentos. Cada pantalla tiene su guía en el icono ?.'**
  String get tutorialFlowBody;

  /// No description provided for @exportInactiveTitle.
  ///
  /// In es, this message translates to:
  /// **'Incluir desactivados/eliminados'**
  String get exportInactiveTitle;

  /// No description provided for @exportInactiveHint.
  ///
  /// In es, this message translates to:
  /// **'Entran los borrados, que pudieron tener ventas'**
  String get exportInactiveHint;

  /// No description provided for @exportIncludeSection.
  ///
  /// In es, this message translates to:
  /// **'Incluir'**
  String get exportIncludeSection;

  /// No description provided for @exportColStatus.
  ///
  /// In es, this message translates to:
  /// **'Estado'**
  String get exportColStatus;

  /// No description provided for @exportStatusActive.
  ///
  /// In es, this message translates to:
  /// **'Activo'**
  String get exportStatusActive;

  /// No description provided for @exportStatusInactive.
  ///
  /// In es, this message translates to:
  /// **'Desactivado'**
  String get exportStatusInactive;

  /// No description provided for @exportHiddenOff.
  ///
  /// In es, this message translates to:
  /// **'Se dejan fuera'**
  String get exportHiddenOff;

  /// No description provided for @exportInactiveOff.
  ///
  /// In es, this message translates to:
  /// **'Solo productos activos'**
  String get exportInactiveOff;

  /// No description provided for @exportPeriodThisWeek.
  ///
  /// In es, this message translates to:
  /// **'Esta semana'**
  String get exportPeriodThisWeek;

  /// No description provided for @updateBackgroundHint.
  ///
  /// In es, this message translates to:
  /// **'Se descarga en segundo plano: puedes seguir usando la app.'**
  String get updateBackgroundHint;

  /// No description provided for @updateReady.
  ///
  /// In es, this message translates to:
  /// **'La versión {version} está lista para instalar'**
  String updateReady(String version);

  /// No description provided for @updateReadyToast.
  ///
  /// In es, this message translates to:
  /// **'Actualización descargada. Instálala desde Inicio cuando quieras.'**
  String get updateReadyToast;

  /// No description provided for @updateInstall.
  ///
  /// In es, this message translates to:
  /// **'Instalar'**
  String get updateInstall;

  /// No description provided for @updateFailedShort.
  ///
  /// In es, this message translates to:
  /// **'No se pudo descargar la actualización'**
  String get updateFailedShort;

  /// No description provided for @updateInstallError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir el instalador.'**
  String get updateInstallError;

  /// No description provided for @updateNotificationTitle.
  ///
  /// In es, this message translates to:
  /// **'KeepInventory {version}'**
  String updateNotificationTitle(String version);

  /// No description provided for @ticketPaidWith.
  ///
  /// In es, this message translates to:
  /// **'Pagado con'**
  String get ticketPaidWith;

  /// No description provided for @ticketPaymentSheetTitle.
  ///
  /// In es, this message translates to:
  /// **'Método de pago del ticket #{id}'**
  String ticketPaymentSheetTitle(String id);

  /// No description provided for @ticketPaymentSheetHint.
  ///
  /// In es, this message translates to:
  /// **'Solo corrige el registro: la app no cobra ni devuelve dinero.'**
  String get ticketPaymentSheetHint;

  /// No description provided for @ticketPaymentChanged.
  ///
  /// In es, this message translates to:
  /// **'Método de pago cambiado'**
  String get ticketPaymentChanged;

  /// No description provided for @ticketPaymentChangeFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cambiar el método de pago'**
  String get ticketPaymentChangeFailed;

  /// No description provided for @ticketPaymentChange.
  ///
  /// In es, this message translates to:
  /// **'cambiar el método de pago'**
  String get ticketPaymentChange;

  /// No description provided for @backupRestoreReplaceBody.
  ///
  /// In es, this message translates to:
  /// **'Se sustituirán los datos de este móvil por la copia del {date}. Antes se guardará una copia de tus datos actuales.'**
  String backupRestoreReplaceBody(String date);

  /// No description provided for @backupRestoreDownloadSize.
  ///
  /// In es, this message translates to:
  /// **'Se descargarán {size}.'**
  String backupRestoreDownloadSize(String size);

  /// No description provided for @backupCompareNow.
  ///
  /// In es, this message translates to:
  /// **'Ahora'**
  String get backupCompareNow;

  /// No description provided for @backupCompareCopy.
  ///
  /// In es, this message translates to:
  /// **'En la copia'**
  String get backupCompareCopy;

  /// No description provided for @backupCompareLastSale.
  ///
  /// In es, this message translates to:
  /// **'Última venta'**
  String get backupCompareLastSale;

  /// No description provided for @backupFewerSales.
  ///
  /// In es, this message translates to:
  /// **'La copia tiene {sales, plural, =1{1 venta} other{{sales} ventas}} menos.'**
  String backupFewerSales(int sales);

  /// No description provided for @backupFewerProducts.
  ///
  /// In es, this message translates to:
  /// **'La copia tiene {products, plural, =1{1 producto} other{{products} productos}} menos.'**
  String backupFewerProducts(int products);

  /// No description provided for @backupFewerBoth.
  ///
  /// In es, this message translates to:
  /// **'La copia tiene {sales, plural, =1{1 venta} other{{sales} ventas}} y {products, plural, =1{1 producto} other{{products} productos}} menos.'**
  String backupFewerBoth(int sales, int products);

  /// No description provided for @searchCombo.
  ///
  /// In es, this message translates to:
  /// **'Buscar combo por nombre...'**
  String get searchCombo;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
