// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get drawerSubtitle => 'Inventory and POS';

  @override
  String get navDashboard => 'Home';

  @override
  String get navSales => 'Checkout (POS)';

  @override
  String get navInventory => 'Inventory';

  @override
  String get navPromotions => 'Offers';

  @override
  String get navPacks => 'Packs';

  @override
  String get navHistory => 'Tickets and fairs';

  @override
  String get navDataManagement => 'Backups and sync';

  @override
  String get themeNameDefault => 'From your wallpaper';

  @override
  String get themeNameBlue => 'Blue';

  @override
  String get themeNameGreen => 'Teal';

  @override
  String get themeNamePurple => 'Violet';

  @override
  String get themeNameRed => 'Terracotta';

  @override
  String get themeNameOrange => 'Amber';

  @override
  String get updateSearching => 'Checking for updates on GitHub...';

  @override
  String get updateLatest => 'The app is already up to date!';

  @override
  String get updateUnknownVersion => 'Unknown';

  @override
  String get updateNoNotes => 'No release notes.';

  @override
  String updateReleaseHeading(Object version) {
    return '🚀 Version $version';
  }

  @override
  String get updateGenericReleaseNotes => 'General improvements and fixes.';

  @override
  String updateAvailableTitle(Object version) {
    return 'New version v$version is available!';
  }

  @override
  String get updateAvailableBody =>
      'An update with improvements and fixes is ready to install:';

  @override
  String updateDownloading(Object percent) {
    return 'Downloading... $percent%';
  }

  @override
  String get later => 'Later';

  @override
  String get updateNow => 'Update now';

  @override
  String get updateDownloadError =>
      'Could not download the update. Check your internet connection.';

  @override
  String get updateConnectionError => 'Could not connect to the server.';

  @override
  String get dashboardTitle => 'Home';

  @override
  String get privacyOff => 'Turn privacy mode off';

  @override
  String get privacyOn => 'Turn privacy mode on';

  @override
  String get searchUpdates => 'Check for updates';

  @override
  String get metricInventoryCost => 'INVENTORY COST';

  @override
  String get metricSalesValue => 'SALES VALUE';

  @override
  String get metricNetProfit => 'ACTUAL NET PROFIT';

  @override
  String get chartButtonTitle => 'Balance by fairs and days';

  @override
  String get chartButtonSubtitle => 'View bar chart and net profit';

  @override
  String get cashDesk => 'TOTAL REGISTER';

  @override
  String get cumulativeBalance =>
      'Accumulated balance from fairs and direct sales';

  @override
  String get chartTotalRevenue => 'TOTAL REVENUE';

  @override
  String get chartTotalNet => 'TOTAL NET';

  @override
  String get chartDays => 'Individual days';

  @override
  String get chartFairs => 'Fairs';

  @override
  String get chartNetProfit => 'Net profit';

  @override
  String chartDayTitle(Object date) {
    return 'Day: $date';
  }

  @override
  String chartFairTitle(Object fair) {
    return '🎪 Fair: $fair';
  }

  @override
  String chartRevenue(Object amount) {
    return 'Revenue: $amount';
  }

  @override
  String chartNet(Object amount) {
    return 'Net: $amount';
  }

  @override
  String get chartDetailsTitle => 'Detailed balance';

  @override
  String get privacyOffShort => 'Turn privacy off';

  @override
  String get privacyOnShort => 'Turn privacy on';

  @override
  String get chartEmpty => 'There are no sales to display yet.';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get save => 'Save';

  @override
  String get update => 'Update';

  @override
  String get required => 'Required';

  @override
  String get camera => 'Camera';

  @override
  String get gallery => 'Gallery';

  @override
  String get inventoryTitle => 'Inventory';

  @override
  String get photoUpdated => '📸 Photo updated successfully!';

  @override
  String get productDeleted => '🗑️ Product deleted. Its sales are kept.';

  @override
  String get deleteProductTitle => 'Delete product';

  @override
  String get deleteProductConfirm =>
      'Delete this product? It will disappear from the inventory and checkout, but its sales are kept.';

  @override
  String editFieldTitle(Object field) {
    return 'Edit $field';
  }

  @override
  String get newValue => 'New value';

  @override
  String get selectPromotion => 'Select promotion';

  @override
  String get appliedPromotion => 'Applied promotion';

  @override
  String get noPromotion => 'No promotion';

  @override
  String get promotionUpdated => '🏷️ Promotion updated.';

  @override
  String get takeNewPhoto => 'Take a new photo';

  @override
  String get chooseGalleryPhoto => 'Choose from gallery';

  @override
  String get productUpdated => '✨ Product updated successfully!';

  @override
  String get productCreated => '🎉 Product created successfully!';

  @override
  String get searchProduct => 'Search product by name...';

  @override
  String get inventoryEmpty => 'Start by adding your products!';

  @override
  String get productsNotFound => 'No products with that name were found.';

  @override
  String get tableActions => 'ACTIONS';

  @override
  String get tablePhoto => 'PHOTO';

  @override
  String get tableName => 'NAME';

  @override
  String get tableUnits => 'UNITS';

  @override
  String get tablePrice => 'PRICE';

  @override
  String get tableCost => 'COST';

  @override
  String get tablePromotion => 'PROMOTION';

  @override
  String get editAll => 'Edit all';

  @override
  String get fieldName => 'Name';

  @override
  String get fieldUnits => 'Units';

  @override
  String get fieldSalePrice => 'Sale price';

  @override
  String get fieldAcquisitionCost => 'Purchase cost';

  @override
  String get nameUpdated => '✏️ Name updated.';

  @override
  String get stockUpdated => '📦 Stock updated.';

  @override
  String get salePriceUpdated => '💰 Sale price updated.';

  @override
  String get costUpdated => '📉 Cost updated.';

  @override
  String get productFormEditTitle => 'Edit product';

  @override
  String get productFormNewTitle => 'New product';

  @override
  String get productName => 'Product name';

  @override
  String get unitsInStock => 'Units in stock';

  @override
  String get salePrice => 'Sale price';

  @override
  String get acquisitionCost => 'Cost';

  @override
  String get promotionFormEditTitle => 'Edit promotion';

  @override
  String get promotionFormNewTitle => 'New promotion';

  @override
  String get offerName => 'Offer name';

  @override
  String get minimumQuantity => 'Minimum quantity';

  @override
  String get validNumberRequired => 'Enter a valid number';

  @override
  String get bundleTotalPrice => 'Bundle price';

  @override
  String get discountPercentage => 'Discount percentage';

  @override
  String get validValueRequired => 'Enter a valid value';

  @override
  String get promotionCreated => '🎉 Promotion created successfully!';

  @override
  String get deletePromotionTitle => 'Delete promotion';

  @override
  String confirmDeletePromotion(Object name) {
    return 'Are you sure you want to delete the promotion \"$name\"? Linked products will no longer have a promotion.';
  }

  @override
  String get promotionDeleted => '🗑️ Promotion deleted successfully.';

  @override
  String get searchPromotion => 'Search promotion by name...';

  @override
  String get promotionsEmpty =>
      'No promotions yet. Create one with the + button';

  @override
  String get promotionsNotFound => 'No promotions with that name were found.';

  @override
  String promotionBundleSummary(Object quantity, Object price) {
    return 'Buy $quantity units for $price €';
  }

  @override
  String promotionPercentSummary(Object percent, Object quantity) {
    return '$percent off from $quantity units.';
  }

  @override
  String get promotionUpdatedSuccess => '✨ Promotion updated successfully!';

  @override
  String get packsTitle => 'Packs';

  @override
  String get searchPacks => 'Search packs or products inside packs...';

  @override
  String get packsEmpty => 'No packs have been created yet.';

  @override
  String get packsNotFound =>
      'No packs or components with that name were found.';

  @override
  String packDismantled(Object pack) {
    return '1 \"$pack\" pack taken apart: its products are back in inventory.';
  }

  @override
  String packStockMissing(Object product, Object quantity) {
    return 'Not enough stock for \"$product\" (you need $quantity more units in inventory).';
  }

  @override
  String packAssembled(Object pack) {
    return '1 \"$pack\" pack made up.';
  }

  @override
  String get packNeedProducts => 'You need active inventory products first.';

  @override
  String get packCreated => 'Pack created successfully!';

  @override
  String get packModified => 'Pack updated successfully!';

  @override
  String get deletePackTitle => 'Delete pack';

  @override
  String confirmDeletePack(Object pack, num quantity) {
    String _temp0 = intl.Intl.pluralLogic(
      quantity,
      locale: localeName,
      other: 'The products in the $quantity packs go back to inventory.',
      one: 'The products in the pack go back to inventory.',
      zero: 'There are no packs made up.',
    );
    return 'Delete \"$pack\"? $_temp0 Past tickets that include it are kept.';
  }

  @override
  String get packDeleted =>
      'Pack deleted and components returned to inventory.';

  @override
  String get createPackTitle => 'New pack';

  @override
  String get editPackTitle => 'Edit pack';

  @override
  String get packComponents => 'Pack components';

  @override
  String get packEmpty => 'There are no products in this pack.';

  @override
  String get packName => 'Pack name';

  @override
  String get packPrice => 'Pack price';

  @override
  String get packStartingStock => 'Initial stock';

  @override
  String packStockDetails(Object available, Object required) {
    return 'Inventory: $available (Needed: $required)';
  }

  @override
  String get packComponentsPerUnit => 'Each pack contains';

  @override
  String get productOutOfStock => 'This product is out of stock.';

  @override
  String get packOutOfStock => 'There are none of these packs left.';

  @override
  String get noMoreProductStock =>
      'There is no more stock available for this product.';

  @override
  String get noMorePackStock =>
      'There are no more units of this pack in stock.';

  @override
  String productRemovedFromCart(Object name) {
    return '$name removed from cart';
  }

  @override
  String packRemovedFromCart(Object name) {
    return 'Pack $name removed from cart';
  }

  @override
  String get salesTitle => 'Checkout (POS)';

  @override
  String get salesProductsTab => 'Products';

  @override
  String get salesPacksTab => 'Packs';

  @override
  String get searchProducts => 'Search products...';

  @override
  String get searchPacksOrComponents => 'Search packs or components...';

  @override
  String get noPacksFound => 'No packs were found.';

  @override
  String cartItemsCount(Object count) {
    return 'Items: $count';
  }

  @override
  String cartTotal(Object amount) {
    return 'Total: $amount €';
  }

  @override
  String get checkout => 'CHECK OUT';

  @override
  String get cartEmpty => 'The cart is empty';

  @override
  String promoAppliedName(Object name) {
    return 'Offer applied: $name';
  }

  @override
  String promoAvailableName(Object name) {
    return 'Available offer: $name';
  }

  @override
  String pricePerUnit(Object amount) {
    return '$amount €/unit';
  }

  @override
  String pricePerPack(Object amount) {
    return '$amount €/pack';
  }

  @override
  String get outOfStock => 'Out of stock';

  @override
  String unitsRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count units left',
      one: '1 unit left',
    );
    return '$_temp0';
  }

  @override
  String unitCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count units',
      one: '1 unit',
    );
    return '$_temp0';
  }

  @override
  String get offerApplied => 'Offer applied';

  @override
  String get addToCart => 'Add to cart';

  @override
  String get closePreview => 'Close preview';

  @override
  String refundTitle(Object ticket) {
    return 'Refund ticket #$ticket';
  }

  @override
  String get refundInstruction =>
      'Choose how many units of each item to return:';

  @override
  String get looseProducts => 'Individual products';

  @override
  String get unknown => 'Unknown';

  @override
  String purchasedItemSummary(Object quantity, Object amount) {
    return 'Purchased: $quantity  •  Paid: $amount €';
  }

  @override
  String get packsBundles => 'Packs';

  @override
  String packNameLabel(Object name) {
    return '$name (Pack)';
  }

  @override
  String purchasedPackSummary(Object quantity, Object amount) {
    return 'Purchased: $quantity  •  Paid: $amount €';
  }

  @override
  String get openPackRestock => 'Open pack (return components)';

  @override
  String get openPackRestockSubtitle =>
      'Add stock back to individual products.';

  @override
  String get refundTotalLabel => 'Total refund to customer';

  @override
  String get refundAutoHelp =>
      'Automatically recalculates broken promotions. You can edit the amount if needed.';

  @override
  String get refundCannotExceed =>
      'You cannot refund more than the ticket total.';

  @override
  String get refundSuccess => 'Refund processed and accounting rebalanced.';

  @override
  String get confirm => 'Confirm';

  @override
  String get assignFairTitle => 'Group into fair';

  @override
  String get fairUnassigned => 'Fair unassigned successfully.';

  @override
  String salesGroupedFair(Object fair) {
    return 'Sales grouped under \"$fair\" successfully.';
  }

  @override
  String get searchHistory => 'Search ticket, item, fair...';

  @override
  String get salesHistoryEmpty => 'No sales have been recorded yet.';

  @override
  String get historyNoResults => 'No results match your search.';

  @override
  String ticketCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tickets recorded',
      one: '1 ticket recorded',
    );
    return '$_temp0';
  }

  @override
  String get changeFair => 'Change fair';

  @override
  String get groupIntoFair => 'Group into fair';

  @override
  String ticketTitle(Object ticket) {
    return 'Ticket #$ticket';
  }

  @override
  String get discountApplied => 'Discount applied';

  @override
  String get refund => 'Refund';

  @override
  String get refundTitleHistory => 'Tickets and fairs';

  @override
  String get exportPrompt => 'Choose where to save the backup...';

  @override
  String get backupSaved => '✨ Backup saved successfully!';

  @override
  String get exportFailed => 'Export was canceled or an error occurred.';

  @override
  String get restorePrompt => 'Find the backup file on your device...';

  @override
  String get restoreFailed => 'Restore was canceled or an error occurred.';

  @override
  String get databaseRestoredTitle => 'Backup restored';

  @override
  String get databaseRestoredMessage =>
      'Your data has been restored. The app needs to restart to apply the changes safely.';

  @override
  String get restartNow => 'Restart now';

  @override
  String get dataManagementTitle => 'Backups and sync';

  @override
  String get syncByQrTitle => 'Sync by QR (fairs)';

  @override
  String get syncByQrDescription =>
      'Copies all data to a nearby phone by scanning a QR code, no Wi‑Fi needed. The receiving phone\'s data is replaced.';

  @override
  String get backupSectionTitle => 'FILE BACKUPS';

  @override
  String get exportBackupTitle => 'Export backup';

  @override
  String get exportBackupDescription => 'Save a backup file of your database.';

  @override
  String get restoreBackupTitle => 'Restore backup';

  @override
  String get restoreBackupDescription =>
      'Load a previous backup file to restore your data.';

  @override
  String get syncServerReady =>
      '📡 Server is ready. Show the QR code to the receiving device.';

  @override
  String get syncServerStopped => 'Sync server stopped.';

  @override
  String get scannerTitle => 'Scan sync QR code';

  @override
  String get syncVerifyNetwork => 'Checking network...';

  @override
  String syncErrorPrefix(Object message) {
    return '❌ Error: $message';
  }

  @override
  String get syncSuccessTitle => 'Sync successful!';

  @override
  String get syncSuccessMessage =>
      'The database was cloned successfully from the other device. The app must restart to apply the changes safely.';

  @override
  String get syncTitle => 'Device sync';

  @override
  String get syncLocalTitle => 'Clone to another phone';

  @override
  String get syncLocalDescription =>
      'One phone sends, the other scans the QR. No Wi‑Fi needed: the app creates its own hotspot.';

  @override
  String get syncEmitData => '📤 Send Data (Create QR)';

  @override
  String get syncReceiveData => '📥 Receive data (scan QR)';

  @override
  String get syncScanFromReceiver =>
      'Scan this code from the receiving device:';

  @override
  String syncActiveIp(Object ip) {
    return 'Active IP: $ip';
  }

  @override
  String get syncStopBroadcast => 'Stop broadcasting';

  @override
  String get syncNoIp =>
      'Could not detect the IP address. Are you connected to Wi-Fi or an active hotspot?';

  @override
  String get syncLocalDbMissing => 'The local database does not exist.';

  @override
  String get syncStartFailed => 'Could not start the local server.';

  @override
  String get syncNoNetwork =>
      '⚠️ You are offline. Connect to the sender\'s Wi-Fi or hotspot.';

  @override
  String syncDifferentNetworks(Object sender, Object receiver) {
    return '⚠️ The devices seem to be on different Wi-Fi networks (Sender: $sender.x / You: $receiver.x)';
  }

  @override
  String syncSearchingConnection(Object attempt, Object maximum) {
    return 'Searching for connection... (Attempt $attempt/$maximum)';
  }

  @override
  String syncDownloadingPercent(Object percent) {
    return 'Downloading... $percent%';
  }

  @override
  String syncDownloadingMegabytes(Object amount) {
    return 'Downloading... $amount MB';
  }

  @override
  String get syncNetworkCutRetry => 'Network interrupted. Retrying...';

  @override
  String get syncUnstableDownload =>
      'Unstable connection. The download could not be completed.';

  @override
  String get syncInstalling => 'Safely installing data...';

  @override
  String get syncCompleted => 'Sync completed successfully!';

  @override
  String get syncApplyFailed =>
      'Could not apply data. Your original database was restored.';

  @override
  String get syncServerRejected => 'The server rejected the connection.';

  @override
  String syncNetworkRetry(Object attempt) {
    return 'Network lost... (Retry $attempt)';
  }

  @override
  String get syncSenderNotFound => 'Sender not found. Check Wi-Fi/hotspot.';

  @override
  String get packAddAtLeastOne =>
      'Add at least one product to the pack with “Add product”.';

  @override
  String packInsufficientStock(Object product, Object quantity) {
    return 'Not enough \"$product\" to make $quantity packs.';
  }

  @override
  String get databaseDeleteTitle => 'Delete the entire database';

  @override
  String get databaseDeleteDescription =>
      'Removes products, packs, promotions, sales, and history.';

  @override
  String get databaseDeleteWarning =>
      'All data in this app will be permanently deleted. This action cannot be undone.';

  @override
  String get databaseDeleteContinue => 'Continue';

  @override
  String get databaseDeleteFinalTitle => 'Final confirmation';

  @override
  String get databaseDeleteFinalWarning =>
      'Are you sure you want to permanently delete the entire database?';

  @override
  String get databaseDeleteConfirm => 'Delete everything';

  @override
  String get databaseDeleteFailure => 'The database could not be deleted.';

  @override
  String get databaseDeletedTitle => 'Database deleted';

  @override
  String get databaseDeletedMessage =>
      'The database is empty. Restart the app to continue.';

  @override
  String get unknownDeleted => 'Unknown or deleted';

  @override
  String get unknownPackDeleted => 'Unknown or deleted pack';

  @override
  String get paymentMethodTitle => 'Payment method';

  @override
  String get paymentCash => 'Cash';

  @override
  String get paymentPaypal => 'PayPal';

  @override
  String get paymentBizum => 'Bizum';

  @override
  String refundViaMethod(String method) {
    return 'Refund via $method (original method)';
  }

  @override
  String get revenueByPaymentMethod => 'REVENUE BY PAYMENT METHOD';

  @override
  String get paymentUnspecified => 'Unspecified';

  @override
  String get refundMethodUnknown =>
      'No payment method recorded: refund the way it was paid';

  @override
  String get chartFilterAll => 'All';

  @override
  String get chartMargin => 'MARGIN';

  @override
  String get chartTapHint => 'Tap a bar to see its details';

  @override
  String get chartHistory => 'HISTORY';

  @override
  String get chartNoDataForFilter => 'No data for this filter.';

  @override
  String get inventoryFilterAll => 'All';

  @override
  String get inventoryFilterLow => 'Low stock';

  @override
  String get inventoryFilterOut => 'Out of stock';

  @override
  String get inventoryFilterPromo => 'On promotion';

  @override
  String inventorySummary(int products, int units, int out) {
    String _temp0 = intl.Intl.pluralLogic(
      products,
      locale: localeName,
      other: '$products products',
      one: '1 product',
    );
    String _temp1 = intl.Intl.pluralLogic(
      units,
      locale: localeName,
      other: '$units units',
      one: '1 unit',
    );
    return '$_temp0 · $_temp1 · $out out of stock';
  }

  @override
  String get inventoryMargin => 'Margin';

  @override
  String inventoryCostMargin(String cost, String margin) {
    return 'Cost $cost · $margin';
  }

  @override
  String get invalidNumber =>
      'Enter a valid number (e.g. 12.50; max. 9,999,999.99)';

  @override
  String get trashSlideTitle => 'Last step';

  @override
  String get trashSlideHint =>
      'Slide the database into the bin to delete everything';

  @override
  String get trashSlideRelease => 'Release to delete';

  @override
  String get trashSlideDrag => 'Slide →';

  @override
  String get syncEmitHotspot => 'Send without Wi‑Fi';

  @override
  String get syncEmitHotspotHint =>
      'Creates a temporary hotspot: no network needed';

  @override
  String get syncEmitSameWifi => 'Send over the same Wi‑Fi';

  @override
  String get syncHotspotStarting => 'Creating hotspot…';

  @override
  String syncHotspotNetwork(String ssid) {
    return 'Network: $ssid';
  }

  @override
  String syncHotspotPassword(String password) {
    return 'Password: $password';
  }

  @override
  String get syncConnectingToSender =>
      'Connecting to the sender\'s network… accept the Android prompt';

  @override
  String get syncHotspotPermissionDenied =>
      'Without the nearby devices permission the hotspot can\'t be created.';

  @override
  String get syncHotspotLocationOff =>
      'Turn on location to create the hotspot.';

  @override
  String get syncHotspotIncompatible =>
      'Turn off the phone\'s hotspot or tethering and try again.';

  @override
  String get syncHotspotUnsupported =>
      'This phone can\'t create the hotspot. Use the same Wi‑Fi option.';

  @override
  String get syncHotspotFailed => 'Couldn\'t create the hotspot.';

  @override
  String get syncConnectFailed =>
      'Couldn\'t connect to the sender\'s network. Did you accept the connection?';

  @override
  String get syncManualConnectTitle => 'Connect to the sender\'s network';

  @override
  String get syncManualConnectBody =>
      'This phone can\'t connect on its own. Go to Settings › Wi‑Fi, join this network and come back:';

  @override
  String get syncManualConnectDone => 'I\'m connected';

  @override
  String get syncOpenSettings => 'Open settings';

  @override
  String get syncInvalidQr => 'This QR code isn\'t from KeepInventory.';

  @override
  String get syncApprovalTitle => 'Allow copying your data?';

  @override
  String syncApprovalBody(String device) {
    return '$device wants to copy your whole inventory, packs, promotions and sales.';
  }

  @override
  String syncApprovalCode(String code) {
    return 'Code: $code';
  }

  @override
  String get syncApprovalCodeHint =>
      'Only allow if the other phone shows the same code.';

  @override
  String get syncApprovalAllow => 'Allow';

  @override
  String get syncApprovalDeny => 'Deny';

  @override
  String syncWaitingApproval(String code) {
    return 'Waiting for the sender to accept… Code: $code';
  }

  @override
  String get syncDeniedBySender => 'The sender denied the request.';

  @override
  String get syncApprovalTimeout => 'The sender didn\'t respond in time.';

  @override
  String get syncRequestDenied => 'Request denied';

  @override
  String syncRequestApproved(String device) {
    return 'Sending authorised to $device';
  }

  @override
  String get navTutorial => 'Tutorial';

  @override
  String get navTutorialSubtitle => 'How to use the app';

  @override
  String get tutorialSkip => 'Skip';

  @override
  String get tutorialNext => 'Next';

  @override
  String get tutorialBack => 'Back';

  @override
  String get tutorialStart => 'Get started';

  @override
  String get tutorialWelcomeTitle => 'Welcome to KeepInventory';

  @override
  String get tutorialWelcomeBody =>
      'Your inventory and till on your phone, offline. Everything is in the side menu.';

  @override
  String get tutorialInventoryTitle => '1. Add your products';

  @override
  String get tutorialInventoryBody =>
      'In Inventory tap + and enter name, price, cost and units; you\'ll see your margin right away. Optionally group products by category (🏷️ button at the top). To tweak, tap − / + or the value itself. To change several at once, long-press a product and choose Edit.';

  @override
  String get tutorialOffersTitle => '2. Offers and packs';

  @override
  String get tutorialOffersBody =>
      'In Offers create promotions (10% off, 3 for €12…) and combos (T-shirt + cap = €20, or any product of a category). They apply automatically when selling. From a promotion\'s ⋮ menu you can set it on a whole category. In Packs group products with their own price.';

  @override
  String get tutorialSalesTitle => '3. Sell in seconds';

  @override
  String get tutorialSalesBody =>
      'In Checkout tap products to add them to the cart, press CHARGE and choose how the customer pays. The 🏷️ tag on each line gives a one-off discount (%, € or final price). If something is missing to complete a combo, the cart tells you: tap the notice to go to the product or ＋ Add to put it in. If you leave the checkout, the cart is kept.';

  @override
  String get tutorialHistoryTitle => '4. Tickets and fairs';

  @override
  String get tutorialHistoryBody =>
      'In Tickets and fairs you have the ticket of every sale. Group a fair\'s days with the fair button (fairs are kept for next time). From a ticket you can refund units and the amount is recalculated with the offers; lines with a manual discount can\'t be refunded. A fully refunded ticket stays as Refunded.';

  @override
  String get tutorialDashboardTitle => '5. Balance the till';

  @override
  String get tutorialDashboardBody =>
      'Home shows revenue, profit and what was paid with each method. Perfect for balancing the till at the end of the day.';

  @override
  String get tutorialDataTitle => '7. Your data, safe';

  @override
  String get tutorialDataBody =>
      'In Backups and sync back up your data or move everything to another phone with a QR code, no Wi‑Fi needed (both phones must have the same app version). You can replay this tutorial from the menu, under Help.';

  @override
  String get inventorySortReset => 'Tap to restore the default order';

  @override
  String get inventorySortTitle => 'Sort';

  @override
  String get inventorySortDefault => 'Default';

  @override
  String get inventorySortName => 'Name';

  @override
  String get inventorySortUnits => 'Units';

  @override
  String get inventorySortPrice => 'Price';

  @override
  String get inventorySortCost => 'Cost';

  @override
  String get promotionsTab => 'Promotions';

  @override
  String get combosTab => 'Combos';

  @override
  String get comboNewTitle => 'New combo';

  @override
  String get comboEditTitle => 'Edit combo';

  @override
  String get comboNameLabel => 'Combo name';

  @override
  String get comboSlotsSection => 'Combo products';

  @override
  String get comboSlotAdd => 'Add product';

  @override
  String get comboSlotQuantity => 'Quantity';

  @override
  String get comboSlotNoProducts => 'Tap to choose the product';

  @override
  String get comboPriceLabel => 'Combo price';

  @override
  String comboSeparateTotal(String amount) {
    return 'Separately $amount €';
  }

  @override
  String comboSaving(String amount) {
    return 'You save $amount €';
  }

  @override
  String get comboNoSavingWarning =>
      'This combo saves nothing compared to buying separately. Save anyway?';

  @override
  String get comboErrorName => 'Give the combo a name';

  @override
  String get comboErrorMinSlots => 'Add at least 2 products';

  @override
  String get comboErrorEmptySlot => 'Choose a product for each slot';

  @override
  String comboOwnPromoWarning(String products, num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$products already have their own promotion.',
      one: '$products already has its own promotion.',
    );
    return '$_temp0 Inside the combo the combo price applies and loose units keep their promotion. If you\'d rather not mix them, remove the product\'s promotion in Inventory.';
  }

  @override
  String get comboOwnPromoTitle => 'Products with a promotion';

  @override
  String comboProductInOtherCombo(String name) {
    return 'Already in “$name”';
  }

  @override
  String get comboProductInOtherSlot => 'Already in this combo';

  @override
  String get comboDeleteTitle => 'Delete combo';

  @override
  String comboDeleteConfirm(String name) {
    return 'Delete “$name”? Past sales are not affected.';
  }

  @override
  String get comboSaved => 'Combo saved';

  @override
  String get comboDeleted => 'Combo deleted';

  @override
  String get combosEmpty =>
      'No combos yet. Create one to sell sets at a fixed price without making up packs.';

  @override
  String get comboBadge => 'Combo';

  @override
  String comboCartTitle(String name) {
    return 'Combo · $name';
  }

  @override
  String comboRefundBreaks(String name) {
    return 'This breaks the “$name” combo: what\'s left is charged at the normal price';
  }

  @override
  String get comboRefundWhole => 'Refund combo';

  @override
  String comboCount(int count) {
    return '×$count';
  }

  @override
  String get comboNoSavingTitle => 'This combo saves nothing';

  @override
  String productFormMargin(String amount, String percent) {
    return 'Margin per unit: $amount € ($percent)';
  }

  @override
  String productFormLoss(String amount) {
    return 'Selling at a loss: $amount € per unit';
  }

  @override
  String get promotionTypeBundle => 'Fixed-price bundle';

  @override
  String get promotionTypePercent => 'Discount';

  @override
  String promotionPreviewBundle(int count, String price) {
    return 'Buying $count units, they pay $price € in total';
  }

  @override
  String promotionPreviewPercent(int count, String percent) {
    return 'From $count units, $percent off each';
  }

  @override
  String promotionAutoNameBundle(int count, String price) {
    return '$count for $price €';
  }

  @override
  String promotionAutoNamePercent(int count, String percent) {
    return '−$percent from $count units';
  }

  @override
  String packSeparatePrice(String amount) {
    return 'Separately $amount €';
  }

  @override
  String get packAddProductButton => 'Add product';

  @override
  String get productPickerTitle => 'Choose a product';

  @override
  String get fairSearchOrCreate => 'Search or type a new fair';

  @override
  String fairCreate(String name) {
    return 'Create “$name”';
  }

  @override
  String get fairRemove => 'Remove fair';

  @override
  String get fairCurrent => 'Current';

  @override
  String drawerMadeBy(String name) {
    return 'Made with ❤️ by $name';
  }

  @override
  String get drawerFreeApp =>
      'KeepInventory is free. If it helps at your fairs, you can support the project.';

  @override
  String get drawerDonate => 'Buy me a coffee';

  @override
  String get drawerSourceCode => 'Source on GitHub';

  @override
  String get linkOpenError => 'Couldn\'t open the link';

  @override
  String get versionMismatchTitle => 'Different versions';

  @override
  String backupVersionMismatch(String backup, String app) {
    return 'This backup is from version $backup and the app is on $app. To restore it, use the same app version. Nothing has been changed.';
  }

  @override
  String get backupVersionUnknownTitle => 'Backup from an older version';

  @override
  String backupVersionUnknown(String app) {
    return 'This backup was made with a version older than 1.14.1, so it can\'t be checked against yours ($app). If you restore it, the app will try to adapt it. Restore anyway?';
  }

  @override
  String get backupRestoreAnyway => 'Restore anyway';

  @override
  String get backupNotRestored => 'The backup was not restored';

  @override
  String syncVersionMismatch(String other, String mine) {
    return 'The other phone is on version $other and this one on $mine. Update both to the same version to sync.';
  }

  @override
  String get syncVersionUnknown =>
      'The other phone has a version older than 1.14.1. Update both to the same version to sync.';

  @override
  String get understood => 'Got it';

  @override
  String get fairDeleteTitle => 'Delete fair';

  @override
  String fairDeleteConfirmUsed(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '“$name” has $count tickets. They will be removed from the fair (tickets are not deleted). Delete the fair from the list?',
      one:
          '“$name” has 1 ticket. It will be removed from the fair (not deleted). Delete the fair from the list?',
    );
    return '$_temp0';
  }

  @override
  String fairDeleteConfirmEmpty(String name) {
    return 'Delete “$name” from the fairs list?';
  }

  @override
  String get fairDeleted => 'Fair deleted';

  @override
  String get comboAddMissing => 'Add';

  @override
  String comboMissingShort(String slots) {
    return 'missing $slots';
  }

  @override
  String get productCategory => 'Category';

  @override
  String get categoryNone => 'No category';

  @override
  String get categoryPickTitle => 'Product category';

  @override
  String get categorySearchOrCreate => 'Search or type a new category';

  @override
  String categoryCreate(String name) {
    return 'Create “$name”';
  }

  @override
  String get categoryRemove => 'Remove category';

  @override
  String get categoryDeleteTitle => 'Delete category';

  @override
  String categoryDeleteConfirmUsed(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '“$name” has $count products. They will be left without a category (not deleted) and it will be removed from combos that use it. Delete the category?',
      one:
          '“$name” has 1 product. It will be left without a category (not deleted) and removed from combos that use it. Delete the category?',
    );
    return '$_temp0';
  }

  @override
  String categoryDeleteConfirmEmpty(String name) {
    return 'Delete “$name” from the categories list?';
  }

  @override
  String get categoryDeleted => 'Category deleted';

  @override
  String get categoryAll => 'All';

  @override
  String comboSlotAnyOf(String name) {
    return 'Any of “$name”';
  }

  @override
  String get comboSlotCategories => 'Categories (any product of…)';

  @override
  String get comboSlotProducts => 'Products';

  @override
  String get tableCategory => 'CATEGORY';

  @override
  String get promotionApplyToCategory => 'Apply to a category…';

  @override
  String promotionAppliedToCategory(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Promotion applied to $count products in “$name”',
      one: 'Promotion applied to 1 product in “$name”',
      zero: '“$name” has no products',
    );
    return '$_temp0';
  }

  @override
  String packCanAssemble(int count) {
    return 'You have enough to make $count more';
  }

  @override
  String get packCannotAssemble => 'Not enough stock to make another';

  @override
  String packComponentStock(int count) {
    return '$count left';
  }

  @override
  String get comboSlotNoCategories =>
      'You have no categories yet. Create them from a product (Inventory → product → Category) to pick “any product of…”.';

  @override
  String get comboSlotEmptyCategory => 'No products yet';

  @override
  String get categoriesTitle => 'Categories';

  @override
  String get categoryNew => 'New category';

  @override
  String get categoryRename => 'Rename category';

  @override
  String get categoryNameLabel => 'Category name';

  @override
  String get categoryNameTaken => 'A category with that name already exists';

  @override
  String categoryProductsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products',
      one: '1 product',
      zero: 'No products',
    );
    return '$_temp0';
  }

  @override
  String get categoriesEmpty =>
      'No categories. Create one to group products (e.g. T-shirts, Mugs). They are optional.';

  @override
  String categoryProductsTitle(String name) {
    return 'Products in “$name”';
  }

  @override
  String get categoryUpdated => 'Category updated';

  @override
  String categoryInOther(String name) {
    return 'Currently in “$name”';
  }

  @override
  String get navInventorySubtitle => 'Products and categories';

  @override
  String get navPromotionsSubtitle => 'Promotions and combos';

  @override
  String get navHistorySubtitle => 'History and refunds';

  @override
  String get navSectionSell => 'SELLING';

  @override
  String get navSectionCatalog => 'CATALOG';

  @override
  String get navSectionData => 'DATA';

  @override
  String get navSectionApp => 'APP';

  @override
  String get edit => 'Edit';

  @override
  String promotionProductsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Applies to $count products',
      one: 'Applies to 1 product',
      zero: 'Not applied to any product yet',
    );
    return '$_temp0';
  }

  @override
  String get promotionApplyConfirmTitle => 'Apply promotion';

  @override
  String promotionApplyConfirm(int count, String promo, String category) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Set “$promo” on the $count products in “$category”? You can still change any of them individually.',
      one:
          'Set “$promo” on the product in “$category”? You can still change it individually.',
      zero: '“$category” has no products yet. Apply “$promo” anyway?',
    );
    return '$_temp0';
  }

  @override
  String get apply => 'Apply';

  @override
  String promotionRefundBreaks(String promo) {
    return 'This refund undoes the “$promo” offer: what the customer keeps goes back to the normal price, so less is refunded.';
  }

  @override
  String saleRegistered(String id, String amount, String method) {
    return 'Sale #$id saved · $amount € · $method';
  }

  @override
  String stockLastUnit(String name) {
    return 'Last unit of $name';
  }

  @override
  String cartStockLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count left in stock',
      one: '1 left in stock',
    );
    return '$_temp0';
  }

  @override
  String get cartStockOut => 'Sells out with this sale';

  @override
  String promotionAssignTitle(String promo) {
    return 'Which products get “$promo”?';
  }

  @override
  String get promotionAssignCategory => 'All products in a category';

  @override
  String get promotionAssignProducts => 'Choose products…';

  @override
  String get promotionAssignLater => 'Later';

  @override
  String promotionAppliedToProducts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Promotion applied to $count products',
      one: 'Promotion applied to 1 product',
      zero: 'The promotion no longer applies to any product',
    );
    return '$_temp0';
  }

  @override
  String get productsPickTitle => 'Choose products';

  @override
  String get drawerStartHint => 'Start by adding products!';

  @override
  String get inventoryAddFirst => 'Add product';

  @override
  String ticketRefundLine(String amount, String when) {
    return 'Refunded $amount € · $when';
  }

  @override
  String comboSavingUpTo(String amount) {
    return 'Save up to $amount €';
  }

  @override
  String get categoryChooseTitle => 'Choose a category';

  @override
  String get databaseExportFirst => 'Make a copy first';

  @override
  String get salesAdjustTotal => 'Adjust total';

  @override
  String get salesAgreedTotal => 'Agreed total';

  @override
  String get salesCartAdjustmentHint =>
      'The adjustment is shared across the whole sale. If you change what is in the cart, the agreed total is removed.';

  @override
  String get salesResetTotalAdjustment => 'Remove adjustment';

  @override
  String get salesInvalidAgreedTotal => 'Enter a valid total of zero or more.';

  @override
  String salesRefundOriginalUnitPrice(String amount) {
    return 'Original price: $amount €/unit';
  }

  @override
  String inventoryInPacks(int count) {
    return '+$count in packs';
  }

  @override
  String get promotionPickTitle => 'Product promotion';

  @override
  String get promotionRemove => 'Remove promotion';

  @override
  String get backupAutoSectionTitle => 'AUTOMATIC COPY ON THIS PHONE';

  @override
  String get backupAutoTitle => 'Daily copy at 00:00';

  @override
  String get backupAutoSubtitle =>
      'Saved in Documents/KeepInventory, last 7 days are kept';

  @override
  String backupLastCopy(String date, String size) {
    return 'Last copy: $date · $size';
  }

  @override
  String get backupNoCopyYet => 'No copies yet';

  @override
  String get backupPendingChanges => 'Unsaved changes';

  @override
  String get backupNowTitle => 'Back up now';

  @override
  String get backupNowDone => 'Copy saved';

  @override
  String get backupNowUnchanged => 'No changes since the last copy';

  @override
  String get backupNowEmpty => 'There is no data to copy yet';

  @override
  String get backupNowFailed => 'The copy could not be saved';

  @override
  String backupFailuresWarning(int count) {
    return 'The automatic copy has failed $count times in a row';
  }

  @override
  String get backupPermissionTitle => 'File access permission';

  @override
  String get backupPermissionExplain =>
      'So the copy survives an uninstall, it is saved in Documents/KeepInventory. We only use that folder. In Settings enable \"Allow management of all files\" and come back.';

  @override
  String get backupPermissionContinue => 'Continue';

  @override
  String get backupPermissionDeniedTitle => 'No file access';

  @override
  String get backupPermissionDeniedBody =>
      'Without this permission the copy is only kept inside the app and is deleted if you uninstall it. You can grant it now in Settings.';

  @override
  String get backupOpenSettings => 'Open settings';

  @override
  String get backupAcceptRisk => 'I understand the risks';

  @override
  String get backupStepsWarning =>
      'The copy will not survive an uninstall: file access is missing';

  @override
  String get backupCompleteSteps => 'Complete';

  @override
  String get backupRestoreLocalTitle => 'Restore copy from this phone';

  @override
  String get backupRestoreLocalSubtitle =>
      'Choose one of the copies saved on this phone';

  @override
  String get backupLocalListTitle => 'Copies on this phone';

  @override
  String get backupBeforeRestoreLabel => 'Before restoring';

  @override
  String backupSummary(int products, int sales) {
    String _temp0 = intl.Intl.pluralLogic(
      products,
      locale: localeName,
      other: '$products products',
      one: '1 product',
    );
    String _temp1 = intl.Intl.pluralLogic(
      sales,
      locale: localeName,
      other: '$sales sales',
      one: '1 sale',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get backupRestoreConfirmTitle => 'Restore this copy?';

  @override
  String backupRestoreConfirmBody(int products, int sales, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      products,
      locale: localeName,
      other: '$products products',
      one: '1 product',
    );
    String _temp1 = intl.Intl.pluralLogic(
      sales,
      locale: localeName,
      other: '$sales sales',
      one: '1 sale',
    );
    return 'This phone\'s data will be replaced with the copy from $date ($_temp0, $_temp1). A copy of your current data is saved first.';
  }

  @override
  String backupRestoreOlderVersion(String version) {
    return 'This copy is from version $version: it will be updated when restored.';
  }

  @override
  String get backupRestoreConfirmButton => 'Replace data';

  @override
  String get backupRestoreInvalid =>
      'The copy is damaged or is not from KeepInventory';

  @override
  String get backupRestoreNewer =>
      'The copy is from a newer version of the app. Update KeepInventory and try again.';

  @override
  String get backupNoCopies => 'No copies on this phone';

  @override
  String get driveSectionTitle => 'GOOGLE DRIVE';

  @override
  String get driveNotConfiguredTitle => 'Google Drive not set up yet';

  @override
  String get driveNotConfiguredBody =>
      'Pending setup in this version of the app.';

  @override
  String get driveSignIn => 'Sign in with Google';

  @override
  String get driveSignOut => 'Sign out';

  @override
  String get driveUploadTitle => 'Upload copy now';

  @override
  String driveLastUpload(String date) {
    return 'Last upload: $date. Each upload overwrites the previous one.';
  }

  @override
  String get driveNeverUploaded => 'You have not uploaded a copy yet';

  @override
  String get driveUnsavedWarning =>
      'There are changes not uploaded. Save a copy to Drive.';

  @override
  String get driveUploadDone => 'Copy uploaded to Drive';

  @override
  String get driveRestoreTitle => 'Restore from Drive';

  @override
  String driveRestoreSubtitle(String date) {
    return 'Copy from $date';
  }

  @override
  String get driveNoBackups => 'There is no copy in this account yet';

  @override
  String get driveErrorOffline =>
      'No connection. Your local data has not changed.';

  @override
  String get driveErrorGeneric =>
      'The Google Drive operation could not be completed';

  @override
  String get driveSignInCancelled => 'Sign-in cancelled';

  @override
  String get firstRunTitle => 'Do you have a copy from this phone?';

  @override
  String get firstRunBody =>
      'If you already used KeepInventory, get your data back. Otherwise, start from scratch.';

  @override
  String get firstRunSearchLocal => 'Look for a copy on this phone';

  @override
  String get firstRunPermissionHint =>
      'File access permission is needed to find your copies.';

  @override
  String get firstRunNoCopies => 'No copies found on this phone.';

  @override
  String get firstRunLatestCopy => 'Latest copy';

  @override
  String get firstRunRestore => 'Restore copy';

  @override
  String get firstRunChooseFile => 'Choose another file';

  @override
  String get firstRunFromDrive => 'Restore from Google Drive';

  @override
  String get firstRunStartFresh => 'Start from scratch';

  @override
  String get backupReminderTitle => 'You have unsaved changes';

  @override
  String get backupReminderNever => 'There is no backup copy yet.';

  @override
  String backupReminderLast(String date) {
    return 'Last copy: $date.';
  }

  @override
  String get backupReminderLater => 'Later';

  @override
  String get tutorialBackupTitle => 'Backups';

  @override
  String get tutorialBackupBody =>
      'Turn on the daily copy. Uninstalling the app deletes the phone\'s data; the local copy survives only if you grant file access. For extra safety, upload a copy to Drive.';

  @override
  String get tutorialBackupAction => 'Turn on daily copy';

  @override
  String get databaseDeleteKeepsBackups =>
      'Copies saved on the phone and in Drive are not deleted.';

  @override
  String get driveRestoreHint =>
      'Replaces this phone\'s data with the copy from Drive';

  @override
  String get backupStatusSafeTitle => 'Your data is safe';

  @override
  String get backupStatusSafeBody =>
      'The latest copy includes all your changes.';

  @override
  String get backupStatusPendingTitle => 'Unsaved changes';

  @override
  String get backupStatusPendingBody => 'You made changes since the last copy.';

  @override
  String get backupStatusNoneTitle => 'No copies yet';

  @override
  String get backupStatusNoneBody => 'Turn on the daily copy or make one now.';

  @override
  String get backupStatusPhone => 'On this phone';

  @override
  String get backupStatusDrive => 'In Drive';

  @override
  String get backupStatusNever => 'Never';

  @override
  String get backupAutoSubtitleShort => 'Documents/KeepInventory · last 7 days';

  @override
  String backupLocalCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saved copies',
      one: '1 saved copy',
    );
    return '$_temp0';
  }

  @override
  String get driveSignInSubtitle => 'Save a private copy in your Google Drive';

  @override
  String get driveConnectedAs => 'Signed in as';

  @override
  String get dataMoreSection => 'More options';

  @override
  String get dataDangerSection => 'Danger zone';

  @override
  String get syncByQrShort => 'Send everything to a nearby phone with a QR';

  @override
  String get exportBackupShort => 'Save a file wherever you want';

  @override
  String get restoreBackupShort => 'Load a backup file';

  @override
  String get dataSyncSection => 'Send to another phone';

  @override
  String get dataBackupSection => 'Backup';

  @override
  String get backupRestoreTitle => 'Restore a copy';

  @override
  String get backupRestoreSources => 'From this phone, Drive or a file';

  @override
  String get backupRestoreFromDrive => 'From Google Drive';

  @override
  String get backupRestoreFromDriveHint => 'The copy saved in your Drive';

  @override
  String get backupRestoreChooseFile => 'Choose another file…';

  @override
  String get backupRestoreChooseFileHint =>
      'A copy someone sent you or from your computer';

  @override
  String get backupShare => 'Share copy';

  @override
  String get backupOperationUploading => 'Uploading backup to Google Drive…';

  @override
  String get backupOperationDownloading =>
      'Downloading backup from Google Drive…';

  @override
  String get backupOperationRestoring => 'Restoring backup…';

  @override
  String get backupLocalManualTitle => 'Save a copy on this phone';

  @override
  String get backupLocalManualSubtitle =>
      'This is a local copy only; it is not uploaded to Google Drive.';

  @override
  String get backupLocalSectionTitle => 'Local copies';

  @override
  String get backupRestoreChooseAction => 'Choose a backup to restore';

  @override
  String get backupLocalAndDriveDone =>
      'Backup saved on this phone and to Google Drive.';

  @override
  String get backupLocalOnlyOffline =>
      'Backup saved on this phone. No connection, so it could not be saved to Google Drive.';

  @override
  String get backupLocalOnlyNotConnected =>
      'Backup saved on this phone. Connect Google Drive to save a copy there too.';

  @override
  String get backupLocalDriveFailed =>
      'Backup saved on this phone, but it could not be saved to Google Drive.';

  @override
  String get backupDriveChecking => 'Checking Drive backup…';

  @override
  String get backupDriveStatusUnavailable => 'Could not check Drive';

  @override
  String get backupDriveNoBackup => 'No backup in Drive';

  @override
  String get backupDriveNotConnected => 'Not connected';

  @override
  String get saleFailed =>
      'The sale could not be saved. The cart was kept; please try again.';

  @override
  String deleteProductConfirmNamed(String name) {
    return 'Delete “$name”? Its stock will be set to 0 and it will disappear from the inventory; past sales are kept.';
  }

  @override
  String get salesAgreedTotalTooHigh =>
      'The agreed total can\'t be more than double the cart. Check the amount.';

  @override
  String get salesLeaveCartTitle => 'Leave without charging?';

  @override
  String get salesLeaveCartBody =>
      'There are items in the cart. If you leave, they will be lost.';

  @override
  String get salesLeaveCartStay => 'Stay here';

  @override
  String get salesLeaveCartExit => 'Leave';

  @override
  String get discardChangesTitle => 'Discard changes?';

  @override
  String get discardChangesBody =>
      'You have entered data that will be lost if you leave now.';

  @override
  String get discardChangesStay => 'Keep editing';

  @override
  String get discardChangesLeave => 'Discard';

  @override
  String get refundFullTicketNote =>
      'Refunding the whole ticket keeps it in the history as refunded, with a total of 0 €, and it stops counting in the totals.';

  @override
  String lineDiscountTitle(String name) {
    return 'Discount · $name';
  }

  @override
  String get lineDiscountModePercent => '%';

  @override
  String get lineDiscountModeAmount => '€';

  @override
  String get lineDiscountModeFinal => 'Final price';

  @override
  String get lineDiscountPercentLabel => 'Discount';

  @override
  String get lineDiscountAmountLabel => 'Discount';

  @override
  String get lineDiscountFinalLabel => 'Final line price';

  @override
  String lineDiscountLineInfo(int qty, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      qty,
      locale: localeName,
      other: '$qty units',
      one: '1 unit',
    );
    return 'Applied to the line total ($_temp0): $total €';
  }

  @override
  String get lineDiscountBefore => 'Before';

  @override
  String get lineDiscountAfter => 'Now';

  @override
  String get lineDiscountApply => 'Apply';

  @override
  String get lineDiscountRemove => 'Remove discount';

  @override
  String get lineDiscountErrorPercent => 'Enter a percentage between 0 and 100';

  @override
  String lineDiscountErrorAmount(String max) {
    return 'Can\'t exceed $max €';
  }

  @override
  String lineDiscountErrorFinal(String max) {
    return 'Must be lower than $max €';
  }

  @override
  String get lineDiscountFreeLine => 'The line will be 0 €';

  @override
  String lineDiscountTag(String value) {
    return 'Discount $value';
  }

  @override
  String get lineDiscountBlocked =>
      'All the units of this line are covered by an active promotion or are in a combo, which takes priority; manual discounts aren\'t allowed.';

  @override
  String lineDiscountDroppedByPromo(String name) {
    return '$name: a promotion or combo kicked in, so the manual discount was removed.';
  }

  @override
  String get lineDiscountClearTitle => 'Remove line discounts?';

  @override
  String lineDiscountClearBody(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count line discounts (−$amount €) will be removed to set the agreed total.',
      one:
          '1 line discount (−$amount €) will be removed to set the agreed total.',
    );
    return '$_temp0';
  }

  @override
  String get lineDiscountClearConfirm => 'Remove and set total';

  @override
  String get agreedTotalClearTitle => 'Remove the agreed total?';

  @override
  String get agreedTotalClearBody =>
      'The cart has an agreed total. Applying a line discount will remove it.';

  @override
  String get agreedTotalClearConfirm => 'Remove and apply';

  @override
  String cartSavings(String amount) {
    return 'Savings −$amount €';
  }

  @override
  String saleStockChanged(String name) {
    return 'The stock of “$name” has changed and is no longer enough. Check the cart.';
  }

  @override
  String get ticketFullyRefunded => 'Refunded';

  @override
  String get agreedTotalResetByChange =>
      'The agreed total was removed because the cart changed.';

  @override
  String get navHistoryChanges => 'Change history';

  @override
  String get navHistoryChangesSubtitle => 'What you changed and when';

  @override
  String get historyTitle => 'Change history';

  @override
  String get historyEmptyTitle => 'No changes yet';

  @override
  String get historyEmptyMessage =>
      'You\'ll see the changes you make to products, categories, packs, promotions and combos here.';

  @override
  String get changesNoResults => 'No changes match the filters';

  @override
  String get changesClearFilters => 'Clear filters';

  @override
  String get changesSearchHint => 'Search the history';

  @override
  String get historyEntityAll => 'All';

  @override
  String get historyEntityProducts => 'Products';

  @override
  String get historyEntityCategories => 'Categories';

  @override
  String get historyEntityPacks => 'Packs';

  @override
  String get historyEntityPromotions => 'Promotions';

  @override
  String get historyEntityCombos => 'Combos';

  @override
  String get historyKindProduct => 'Product';

  @override
  String get historyKindCategory => 'Category';

  @override
  String get historyKindPack => 'Pack';

  @override
  String get historyKindPromotion => 'Promotion';

  @override
  String get historyKindCombo => 'Combo';

  @override
  String get historyActionAll => 'All';

  @override
  String get historyActionCreated => 'Created';

  @override
  String get historyActionEdited => 'Edited';

  @override
  String get historyActionDeleted => 'Deleted';

  @override
  String get historyDateAny => 'Any date';

  @override
  String get historyDateToday => 'Today';

  @override
  String get historyDateYesterday => 'Yesterday';

  @override
  String get historyDateWeek => 'Last 7 days';

  @override
  String get historyDateMonth => 'Last 30 days';

  @override
  String get historyFieldName => 'Name';

  @override
  String get historyFieldPrice => 'Price';

  @override
  String get historyFieldCost => 'Cost';

  @override
  String get historyFieldCategory => 'Category';

  @override
  String get historyFieldPromotion => 'Promotion';

  @override
  String get historyFieldImage => 'Image';

  @override
  String get historyFieldItems => 'Components';

  @override
  String get historyFieldSlots => 'Slots';

  @override
  String get historyFieldType => 'Type';

  @override
  String get historyFieldThreshold => 'Minimum units';

  @override
  String get historyFieldDiscount => 'Discount';

  @override
  String get historyImageYes => 'With image';

  @override
  String get historyImageNo => 'No image';

  @override
  String get historyNone => 'None';

  @override
  String get historyPromoTypePercent => 'Percentage';

  @override
  String get historyPromoTypeBundle => 'Fixed bundle price';

  @override
  String historyMoreChanges(int count) {
    return '+$count more';
  }

  @override
  String historyChangeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes',
      one: '1 change',
    );
    return '$_temp0';
  }

  @override
  String get historyBefore => 'Before';

  @override
  String get historyAfter => 'After';

  @override
  String historyOperation(int count) {
    return 'Part of an operation with $count changes';
  }

  @override
  String get historyUndone => 'Undone';

  @override
  String get close => 'Close';

  @override
  String get inventorySelectTooltip => 'Select several';

  @override
  String inventorySelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selected',
      one: '1 selected',
    );
    return '$_temp0';
  }

  @override
  String get inventorySelectAll => 'Select all';

  @override
  String get inventoryBulkEdit => 'Edit selected';

  @override
  String get inventoryBulkDelete => 'Delete selected';

  @override
  String get inventoryExitSelection => 'Exit selection';

  @override
  String bulkEditTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Edit $count products',
      one: 'Edit 1 product',
    );
    return '$_temp0';
  }

  @override
  String get bulkEditApply => 'Apply';

  @override
  String get bulkEditHint =>
      'Only what you choose changes; everything else stays as is. Stock is not touched.';

  @override
  String get bulkKeep => 'Keep';

  @override
  String get bulkSet => 'Set';

  @override
  String get bulkPercent => '± %';

  @override
  String get bulkAmount => '± €';

  @override
  String get bulkHelpSet => 'The same value for all of them.';

  @override
  String get bulkHelpPercent =>
      'Positive raises, negative lowers (−10 lowers by 10 %).';

  @override
  String get bulkHelpAmount =>
      'Positive raises, negative lowers (−2 lowers by 2 €).';

  @override
  String bulkUpdated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products updated',
      one: '1 product updated',
    );
    return '$_temp0';
  }

  @override
  String bulkDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $count products?',
      one: 'Delete 1 product?',
    );
    return '$_temp0';
  }

  @override
  String get bulkDeleteBody =>
      'Their stock will be set to 0 and they will disappear from the inventory; past sales are kept.';

  @override
  String bulkDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products deleted',
      one: '1 product deleted',
    );
    return '$_temp0';
  }

  @override
  String get bulkKeepShort => 'Same';

  @override
  String lineDiscountUncoveredInfo(int qty, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      qty,
      locale: localeName,
      other: 'Applied to the $qty units outside the promotion: $total €',
      one: 'Applied to the unit outside the promotion: $total €',
    );
    return '$_temp0';
  }

  @override
  String get refundBlockedManualDiscount =>
      'With manual discount · can\'t be refunded';

  @override
  String get tutorialChangesTitle => '6. What you\'ve changed';

  @override
  String get tutorialChangesBody =>
      'In Data → Change history you see what you\'ve modified in products, categories, packs, promotions and combos, with their before and after. Search and filter by type, action or date. For now it\'s read-only: stock and sales don\'t appear.';

  @override
  String get coachSkip => 'Skip';

  @override
  String get coachNext => 'Next';

  @override
  String get coachDone => 'Got it';

  @override
  String coachStepCount(int current, int total) {
    return '$current of $total';
  }

  @override
  String get coachHelpTooltip => 'Guide for this screen';

  @override
  String get coachInventoryEmptyTitle => 'Create your first product';

  @override
  String get coachInventoryEmptyText =>
      'Tap ＋ and add your best seller, for example: name, price, cost and units. You\'ll see your margin right away.';

  @override
  String get coachInventoryAdd =>
      'Add new products with ＋: name, price, cost and units. You\'ll see your margin right away.';

  @override
  String get coachInventoryFilters =>
      'Filter to see what is low on stock, sold out, on promotion or in a category.';

  @override
  String get coachInventorySelect =>
      'Select several products to change their category, promotion, price or cost at once.';

  @override
  String get coachSalesEmptyTitle => 'You have no products yet';

  @override
  String get coachSalesEmptyText =>
      'To sell, first create your products in Inventory. Start with a test one: a name and a price are enough.';

  @override
  String get coachSalesTabs =>
      'Pick what to sell here: single products or packs. Tap one to add it to the cart.';

  @override
  String get coachSalesCatalog =>
      'Search by name or filter by category to quickly find what the customer asks for.';

  @override
  String get coachSalesTotal =>
      'This is the total. In the cart you can adjust a line\'s discount or agree on a total, then tap Checkout.';

  @override
  String get coachPromosEmptyTitle => 'Create your first offer';

  @override
  String get coachPromosEmptyText =>
      'Use ＋ to create a promotion (for example “3 for €15” or “10% off from 2 units”) or a combo. Try one of your own, then apply it to a product.';

  @override
  String get coachPromosAdd =>
      'Use ＋ to create promotions (by units or percentage) and combos. Then apply them to products or categories from each offer.';

  @override
  String get coachPacksEmptyTitle => 'Create your first pack';

  @override
  String get coachPacksEmptyText =>
      'A pack bundles several products at one price. Use ＋ to create your own: pick the products and set a price.';

  @override
  String get coachPacksAdd =>
      'Use ＋ to create a pack: several products at one price. Its stock is worked out from the products.';

  @override
  String get coachTicketsEmptyTitle => 'No tickets yet';

  @override
  String get coachTicketsEmptyText =>
      'Every sale you check out in the POS will show up here. Make a test sale to see it.';

  @override
  String get coachTicketsSearch =>
      'Search your sales. Tap a ticket to see its detail, refund items or assign it to a fair.';

  @override
  String get coachHistoryFilters =>
      'Search and filter by type or date to find a specific change.';

  @override
  String get coachHistoryEntry =>
      'Every change you make to products, categories, offers and packs is kept here. Tap one to see what it was before and what it is now.';

  @override
  String get coachDataSync =>
      'Move your data to another phone over Wi‑Fi or a hotspot, no cables: scan a QR and the other phone approves it.';

  @override
  String get coachDataBackup =>
      'Turn on the daily backup and it runs by itself. Here you see the latest backup and can restore one from the phone, Drive or a file.';

  @override
  String get tutorialGuidesTitle => 'Every screen guides you';

  @override
  String get tutorialGuidesBody =>
      'The first time you open each screen you\'ll see a short guide highlighting what matters. Create your own test products to practice. You can replay any guide with the ? icon in the top bar.';

  @override
  String get navGuides => 'Screen guides';

  @override
  String get navGuidesSubtitle => 'See the mini tutorials again';

  @override
  String get navGuidesReset =>
      'The guides will show again when you open each screen.';

  @override
  String get railExpand => 'Show menu names';

  @override
  String get railCollapse => 'Collapse menu to icons';

  @override
  String get ticketSelectPrompt => 'Pick a ticket to see its details';

  @override
  String get dashboardRecentTickets => 'Latest tickets';

  @override
  String get dashboardLowStock => 'Low stock';

  @override
  String get dashboardNoTicketsYet => 'No sales yet';

  @override
  String get dashboardAllStocked => 'All stock levels are fine';

  @override
  String dashboardUnitsLeft(int count) {
    return '$count units';
  }

  @override
  String get refundAll => 'Refund everything';

  @override
  String deleteProductUsedIn(String names) {
    return 'This product is part of: $names. Deleting it removes it from there, and those packs or combos may end up incomplete.';
  }

  @override
  String get coachDashMain =>
      'Your total register: everything collected at all fairs and direct sales, with refunds already deducted.';

  @override
  String get coachDashMetrics =>
      'Above, today\'s figures: sales and tickets. Below, what your stock cost, what it would be worth if you sold it all, your accumulated real net profit and what needs restocking. Tap a card to see what it means.';

  @override
  String get coachDashChart =>
      'Tap here to see the balance by fairs and days in a bar chart.';

  @override
  String get coachDashPrivacy =>
      'The eye hides the amounts in case customers are looking. Tap it again to show them.';

  @override
  String get coachCatEmptyTitle => 'Create your first category';

  @override
  String get coachCatEmptyText =>
      'Categories group your products (for example “T-shirts” or “Mugs”) and help you filter and apply offers. Create your own with this button.';

  @override
  String get coachCatAdd => 'Use this button to create more categories.';

  @override
  String get coachCatCard =>
      'Tap a category to choose which products it holds; use the pencil to rename it and the bin to delete it.';

  @override
  String get coachSyncSend =>
      'Sending phone: tap here and a QR code appears. No cables or shared Wi‑Fi needed.';

  @override
  String get coachSyncReceive =>
      'Receiving phone: scan that QR code. The other phone has to approve the transfer, and this phone\'s data is replaced.';

  @override
  String get coachSyncWifi =>
      'If both phones are on the same Wi‑Fi, you can use it instead of the hotspot.';

  @override
  String get coachChartFilter =>
      'Filter the balance by fairs or single days, or see it all together.';

  @override
  String get coachChartBars =>
      'Each bar is a fair or a day. Tap one to see its details below.';

  @override
  String get coachChartDetail =>
      'Here you see what was sold, what it cost and your profit for the selection, broken down by payment method.';

  @override
  String get cashGiven => 'Given';

  @override
  String get cashChangeLabel => 'Change';

  @override
  String cashMissing(String amount) {
    return '$amount € short';
  }

  @override
  String get cashExact => 'Exact';

  @override
  String get cashCalculatorTitle => 'Calculate change';

  @override
  String get cashTotal => 'Total';

  @override
  String get cashBills => 'Bills';

  @override
  String get cashCoins => 'Coins';

  @override
  String get cashUndo => 'Undo';

  @override
  String get cashClear => 'Clear';

  @override
  String get cashRemoveOne => 'Remove one';

  @override
  String get summaryCostInfo =>
      'What the stock you have now cost you, including the products inside packs.';

  @override
  String get summaryValueInfo =>
      'What you would take in if you sold all the current stock (products and packs) at its selling price.';

  @override
  String get summaryProfitInfo =>
      'What you have already earned from the sales made: what you charged minus the cost of what was sold, with refunds deducted.';

  @override
  String summaryLowStockValue(int count) {
    return '$count to restock';
  }

  @override
  String get summaryLowStockInfo =>
      'Products with 3 units or fewer, or out of stock.';

  @override
  String get summaryLastTicket => 'Last ticket';

  @override
  String get summaryLastTicketInfo => 'The most recent sales.';

  @override
  String get summaryNoTickets => 'No tickets yet';

  @override
  String get summaryOpenInventory => 'Open inventory';

  @override
  String get summaryOpenTickets => 'Open tickets';

  @override
  String get backupReminderShort => 'Unsaved changes';

  @override
  String get backupNowShort => 'Back up';

  @override
  String get dashTodaySection => 'Today';

  @override
  String get dashStockSection => 'Stock and balance';

  @override
  String get dashSalesToday => 'Sales today';

  @override
  String get dashTicketsToday => 'Tickets today';

  @override
  String get dashNoSalesToday => 'No sales today';

  @override
  String get dashInventoryCost => 'Stock cost';

  @override
  String get dashSalesValue => 'Sales value';

  @override
  String get dashNetProfit => 'Real net profit';

  @override
  String get dashRestock => 'To restock';

  @override
  String dashOutCount(int count) {
    return '$count out of stock';
  }

  @override
  String get dashAllInStock => 'All in stock';

  @override
  String get dashSalesTodayInfo =>
      'What you took today across all tickets, with refunds already deducted.';

  @override
  String get dashTicketsTodayInfo => 'Tickets sold today, newest first.';

  @override
  String get dashNetProfitInfo =>
      'It is the running total of all sales, not just today: what you took minus the cost of what you sold, with refunds deducted.';

  @override
  String get dashNoTicketsToday => 'No tickets yet today';

  @override
  String get dashByMethodToday => 'Today by payment method';

  @override
  String get backupRestoreSourcesNoDrive => 'From this phone or a file';

  @override
  String get databaseDeleteKeepsBackupsNoDrive =>
      'Copies saved on the phone are not deleted.';

  @override
  String get coachDataBackupNoDrive =>
      'Turn on the daily backup and it runs by itself. Here you see the latest backup and can restore one from the phone or a file.';

  @override
  String get tutorialBackupBodyNoDrive =>
      'Turn on the daily backup so you don\'t lose your data. It needs file access.';

  @override
  String get tutorialBackupBodyPlay =>
      'Turn on the daily backup and also upload it to Drive so nothing is lost if you change phones.';

  @override
  String get backupAutoSubtitleShortInApp => 'Inside the app · last 7 days';

  @override
  String get drawerCodeShort => 'GitHub';

  @override
  String get drawerPlayShort => 'Play';

  @override
  String get drawerDonateShort => 'Coffee';

  @override
  String get playPromoSoonTitle => 'Coming soon to Google Play';

  @override
  String get playPromoLiveTitle => 'KeepInventory is now on Google Play';

  @override
  String get playPromoIntro =>
      'The Google Play version comes with exclusive perks:';

  @override
  String get playPromoDrive => 'Backups in your Google Drive';

  @override
  String get playPromoUpdates => 'Updates itself from the store';

  @override
  String get playPromoNoFiles => 'No all-files access permission needed';

  @override
  String get playPromoSupport =>
      'Your purchase supports the app\'s development';

  @override
  String get playPromoSoonFooter =>
      'We\'ll let you know here when it\'s available.';

  @override
  String get playPromoOpen => 'See on Google Play';

  @override
  String get playPromoLater => 'Not now';

  @override
  String get playPromoGotIt => 'Got it';

  @override
  String get navPrivacyPolicy => 'Privacy policy';

  @override
  String get backupAutoOffSubtitle => 'Off: manual backups only';

  @override
  String get invalidWholeNumber =>
      'Enter a whole number (e.g. 12; max. 9,999,999)';

  @override
  String get clearSearchTooltip => 'Clear search';

  @override
  String get refreshTooltip => 'Reload';

  @override
  String get decreaseOneTooltip => 'One less';

  @override
  String get increaseOneTooltip => 'One more';

  @override
  String get photoAccessDenied =>
      'KeepInventory isn\'t allowed to use the camera or photos. You can allow it in Settings > Apps > KeepInventory > Permissions.';

  @override
  String get photoPickFailed =>
      'The photo couldn\'t be loaded. Please try again.';

  @override
  String get drawerReportProblem => 'Report a problem';

  @override
  String get supportReportDescribe =>
      'Tell us what you were doing and what happened:';

  @override
  String get supportReportTechnical =>
      'Technical details (please keep them, they help find the problem):';

  @override
  String get paymentCard => 'Card';

  @override
  String get navSettings => 'Settings';

  @override
  String get navSettingsSubtitle => 'Theme, colours, payments and sound';

  @override
  String get settingsAppearanceSection => 'APPEARANCE';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeSystem => 'Automatic';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsColor => 'App colour';

  @override
  String get settingsColorDefaultHint =>
      '“From your wallpaper” uses your wallpaper colours on Android 12 or later';

  @override
  String get settingsPaymentSection => 'PAYMENT METHODS';

  @override
  String get settingsPaymentHint => 'Checkout only shows the methods turned on';

  @override
  String get settingsPaymentCashAlways => 'Always available';

  @override
  String get settingsFeedbackSection => 'SOUND AND VIBRATION';

  @override
  String get settingsSounds => 'Sounds';

  @override
  String get settingsSoundsHint =>
      'When tapping and selling; silent mode mutes them';

  @override
  String get settingsVibration => 'Vibration';

  @override
  String get settingsVibrationHint =>
      'When tapping, at limits and when selling';

  @override
  String get coachInventoryItem =>
      'Tap a product to edit it; tap its photo, category or offer to change them. Use − and + to adjust stock, and long-press to select several.';

  @override
  String get coachPacksItem =>
      'Tap a pack to see what is in it, and tap its products to edit it. Use − and + to change how many you have made: their products leave your inventory or go back to it.';

  @override
  String get coachPromosItem =>
      'Tap an offer to edit it. From the ⋮ menu you can apply it to products or a category, or delete it.';

  @override
  String get coachTicketsItem =>
      'Each day groups its tickets with the total. Tap a ticket to see its detail, refund items or assign it to a fair.';

  @override
  String get coachSalesItem =>
      'Tap a product to add it to the cart; long-press it to see its details. The corner badge shows the stock left.';

  @override
  String cashLastDateDelta(String amount) {
    return '+$amount € since the last date';
  }

  @override
  String dashAvgTicket(String amount) {
    return 'Average $amount €';
  }

  @override
  String dashLastAgo(int minutes) {
    return 'Last $minutes min ago';
  }

  @override
  String get dashLastJustNow => 'Last just now';

  @override
  String dashLastAtTime(String time) {
    return 'Last at $time';
  }

  @override
  String get dashLastRefunded => 'Last one refunded';

  @override
  String dashVsDay(String amount, String date, String dayAmount) {
    return '$amount € vs $date ($dayAmount €)';
  }

  @override
  String get dashTicketRefunded => 'Refunded';

  @override
  String dashUnitsCount(int count, String number) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$number units',
      one: '1 unit',
    );
    return '$_temp0';
  }

  @override
  String dashInProducts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products',
      one: '1 product',
    );
    return 'in $_temp0';
  }

  @override
  String dashMarginAmount(String amount) {
    return '$amount € margin';
  }

  @override
  String dashMarginPercent(String percent) {
    return 'Margin $percent%';
  }

  @override
  String dashLowCount(int count) {
    return '$count low on stock';
  }

  @override
  String dashLowShort(int count) {
    return '$count low';
  }

  @override
  String get dashTopCostTitle => 'Most valuable stock';

  @override
  String get dashCostLabel => 'Cost';

  @override
  String get dashMarginLabel => 'Margin';

  @override
  String get dashCollectedLabel => 'Collected';

  @override
  String get dashSoldCostLabel => 'Cost of goods sold';

  @override
  String get dashProfitLabel => 'Profit';

  @override
  String dashMarginBoth(String amount, String percent) {
    return '$amount € margin ($percent%)';
  }

  @override
  String dashMarginOver(String percent, String amount) {
    return '$percent% margin on $amount € collected';
  }

  @override
  String get dashFirstSalesDay => 'First day of sales';

  @override
  String get dashNoTicketsShort => 'No tickets today';

  @override
  String get dashNoStockItems => 'No items in stock';

  @override
  String get appExitTitle => 'Exit the app?';

  @override
  String get appExitBody => 'KeepInventory will close.';

  @override
  String get themeNameSky => 'Sky';

  @override
  String get themeNameLeaf => 'Green';

  @override
  String get themeNameYellow => 'Yellow';

  @override
  String get themeNameBrown => 'Brown';

  @override
  String get themeNamePink => 'Pink';

  @override
  String get themeNameGray => 'Gray';

  @override
  String get saveAndAddAnother => 'Save & add more';

  @override
  String salesPreviewPromoMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more units',
      one: '1 more unit',
    );
    return '$_temp0';
  }

  @override
  String get salesPreviewRemoveAll => 'Remove all';

  @override
  String get salesPreviewViewPhoto => 'View photo';

  @override
  String get dashCash => 'Total register';

  @override
  String get dashCashInfo =>
      'It is everything collected at all fairs and direct sales, not just today, with refunds deducted.';

  @override
  String get loadErrorTitle => 'The data could not be loaded';

  @override
  String get loadErrorMessage =>
      'Try again. If it keeps failing, close the app and open it again.';

  @override
  String get loadErrorReload => 'The data on this screen could not be updated';

  @override
  String get retry => 'Retry';

  @override
  String get startupErrorTitle => 'The app couldn\'t be opened';

  @override
  String get startupErrorMessage =>
      'Your data couldn\'t be read. Try again or restart your phone. Don\'t uninstall the app: you would lose your data.';

  @override
  String get photoChange => 'Change photo';

  @override
  String get photoAdd => 'Add photo';

  @override
  String photoChangeOf(String name) {
    return 'Change photo of $name';
  }

  @override
  String photoAddOf(String name) {
    return 'Add a photo to $name';
  }

  @override
  String packShowContents(String pack) {
    return 'Show what is in $pack';
  }

  @override
  String packHideContents(String pack) {
    return 'Hide what is in $pack';
  }

  @override
  String get packShowProducts => 'See products';

  @override
  String get packHideProducts => 'Hide';

  @override
  String get backupCheckTitle => 'Last automatic check';

  @override
  String backupCheckToday(String time) {
    return 'Today at $time';
  }

  @override
  String backupCheckYesterday(String time) {
    return 'Yesterday at $time';
  }

  @override
  String backupCheckCreated(String when) {
    return '$when · copy saved';
  }

  @override
  String backupCheckUnchanged(String when) {
    return '$when · nothing new to save';
  }

  @override
  String backupCheckFailed(String when) {
    return '$when · could not be saved';
  }

  @override
  String get backupBatteryRestrictedTitle => 'Your phone blocks the copy';

  @override
  String get backupBatteryOverdueTitle => 'No nightly copy for days';

  @override
  String get backupBatteryHelp => 'Under Battery, choose \"Unrestricted\"';

  @override
  String get backupBatteryAction => 'Settings';

  @override
  String get backupBatteryOpenFailed => 'Couldn\'t open the phone\'s settings';

  @override
  String get navDashboardSubtitle => 'Summary and balance';

  @override
  String get navSalesSubtitle => 'Sell products and packs';

  @override
  String get navPacksSubtitle => 'Several products in one';

  @override
  String get navDataManagementSubtitle => 'Save and move your data';

  @override
  String get historyHideTicket => 'Hide';

  @override
  String get historyShowTicket => 'Show';

  @override
  String get historyShowHidden => 'Show hidden';

  @override
  String get historyHideHidden => 'Hide hidden';

  @override
  String get historyHiddenLabel => 'Hidden';

  @override
  String historyGroupIncludesHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'includes $count hidden',
      one: 'includes 1 hidden',
    );
    return '$_temp0';
  }

  @override
  String get historyTicketHidden => 'Ticket hidden';

  @override
  String get historyTicketShown => 'Ticket visible again';

  @override
  String get historyHideFailed => 'Couldn\'t update the ticket';

  @override
  String get historyAllHidden => 'All tickets are hidden';

  @override
  String get exportTitle => 'Documents';

  @override
  String get exportWhatSection => 'What to export';

  @override
  String get exportSales => 'Sales';

  @override
  String get exportSalesHint => 'Summary, tickets and sold lines';

  @override
  String get exportInventory => 'Inventory';

  @override
  String get exportInventoryHint => 'Products with their stock and value';

  @override
  String get exportPickOne => 'Choose at least one';

  @override
  String get exportPeriodSection => 'Sales period';

  @override
  String get exportPeriodAll => 'All time';

  @override
  String get exportPeriodThisMonth => 'This month';

  @override
  String get exportPeriodLastMonth => 'Last month';

  @override
  String get exportPeriodThisYear => 'This year';

  @override
  String get exportPeriodRange => 'Date range';

  @override
  String get exportPeriodFair => 'A fair';

  @override
  String exportPeriodDay(String date) {
    return 'Day $date';
  }

  @override
  String exportPeriodFairNamed(String name) {
    return 'Fair: $name';
  }

  @override
  String exportPeriodRangeValue(String start, String end) {
    return 'From $start to $end';
  }

  @override
  String get exportHiddenTitle => 'Include hidden tickets';

  @override
  String get exportHiddenHint => 'Included by default';

  @override
  String get exportFormatSection => 'Format';

  @override
  String get exportFormatXlsx => 'Excel (.xlsx)';

  @override
  String get exportFormatXlsxHint =>
      'With live formulas and a fair simulator. Opens in Excel, Google Sheets or LibreOffice.';

  @override
  String get exportRecommended => 'Recommended';

  @override
  String get exportFormatPdf => 'PDF';

  @override
  String get exportFormatPdfHint =>
      'A balance with charts to read, send or print.';

  @override
  String get exportFormatCsv => 'CSV';

  @override
  String get exportFormatCsvHint =>
      'Plain text, one file per table, for other programs.';

  @override
  String get exportButton => 'Export';

  @override
  String get exportNoFairs => 'No fairs yet';

  @override
  String get exportPickFair => 'Choose a fair';

  @override
  String get historyExportGroup => 'Documents';

  @override
  String get dataExportSection => 'Export';

  @override
  String get dataExportRowHint => 'Excel, PDF or CSV to read or print';

  @override
  String get exportSheetSummary => 'Summary';

  @override
  String get exportSheetTickets => 'Tickets';

  @override
  String get exportSheetLines => 'Lines';

  @override
  String get exportSheetInventory => 'Inventory';

  @override
  String get exportFileSales => 'sales';

  @override
  String get exportFileInventory => 'inventory';

  @override
  String get exportFileData => 'data';

  @override
  String get exportFileAll => 'all';

  @override
  String get exportColGroup => 'Fair or day';

  @override
  String get exportColDate => 'Date';

  @override
  String get exportColTime => 'Time';

  @override
  String get exportColTickets => 'Tickets';

  @override
  String get exportColTotal => 'Total';

  @override
  String get exportColTicket => 'Ticket no.';

  @override
  String get exportColFair => 'Fair';

  @override
  String get exportColPayment => 'Payment method';

  @override
  String get exportColRefunded => 'Refunded';

  @override
  String get exportColHidden => 'Hidden';

  @override
  String get exportColType => 'Type';

  @override
  String get exportColName => 'Name';

  @override
  String get exportColCombo => 'Combo';

  @override
  String get exportColQuantity => 'Quantity';

  @override
  String get exportColUnitPrice => 'Unit price';

  @override
  String get exportColOriginalPrice => 'Original price';

  @override
  String get exportColAmount => 'Amount';

  @override
  String get exportColCategory => 'Category';

  @override
  String get exportColUnits => 'Units';

  @override
  String get exportColCost => 'Cost';

  @override
  String get exportColPrice => 'Price';

  @override
  String get exportColCostValue => 'Value at cost';

  @override
  String get exportColSaleValue => 'Sale value';

  @override
  String get exportTypeProduct => 'Product';

  @override
  String get exportTypePack => 'Pack';

  @override
  String get exportYes => 'Yes';

  @override
  String get exportTotalRow => 'Total';

  @override
  String get exportPdfTitle => 'KeepInventory report';

  @override
  String exportPdfPeriod(String period) {
    return 'Period: $period';
  }

  @override
  String exportPdfCreated(String date) {
    return 'Created on $date';
  }

  @override
  String get exportPdfTicketAvg => 'Average ticket';

  @override
  String get exportPdfStockValue => 'Inventory at sale price';

  @override
  String get exportPdfNoSales => 'No sales in this period.';

  @override
  String exportPdfPage(int page, int total) {
    return 'Page $page of $total';
  }

  @override
  String exportHiddenExcluded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hidden tickets not included',
      one: '1 hidden ticket not included',
    );
    return '$_temp0';
  }

  @override
  String get exportDataFailed => 'Couldn\'t export';

  @override
  String get restoreRolledBackTitle => 'Your data has been recovered';

  @override
  String get restoreRolledBackMessage =>
      'The restored backup didn\'t work, so we\'ve brought back your previous data.';

  @override
  String get startupRestoreButton => 'Go back to an earlier backup';

  @override
  String get startupRestoreSheetTitle => 'Choose a backup';

  @override
  String get repairDamagedTitle => 'The backup is damaged';

  @override
  String get repairDamagedMessage =>
      'It can\'t be restored as it is. We can try to save whatever can still be read into a new copy; the original file isn\'t touched.';

  @override
  String get repairTry => 'Try to recover';

  @override
  String get repairProgress => 'Recovering the backup…';

  @override
  String get repairResultTitle => 'Here\'s what was recovered';

  @override
  String repairSummary(
    int products,
    int expectedProducts,
    int sales,
    int expectedSales,
  ) {
    return 'Products: $products of $expectedProducts · Sales: $sales of $expectedSales';
  }

  @override
  String repairSummaryKnownOnly(int products, int sales) {
    return 'Products: $products · Sales: $sales';
  }

  @override
  String repairDiscarded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count loose rows were discarded (for example, lines from tickets that couldn\'t be read).',
      one: '1 loose row was discarded (for example, a line from a ticket that couldn\'t be read).',
    );
    return '$_temp0';
  }

  @override
  String get repairReplaceNote =>
      'If you restore it, it will replace the data on this phone. A copy of your current data will be saved first.';

  @override
  String get repairRestore => 'Restore what was recovered';

  @override
  String get repairNothing => 'Nothing could be recovered from this backup.';

  @override
  String get syncByQrRowHint =>
      'To a nearby phone with a QR code, no Wi‑Fi. Replaces its data.';

  @override
  String get exportDoneTitle => 'Exported';

  @override
  String exportDoneFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '1 file',
    );
    return '$_temp0';
  }

  @override
  String get exportSavedShared =>
      'Saved in Documents › KeepInventory › Exports';

  @override
  String get exportSavedPrivate =>
      'Saved in the app\'s folder (Exports). It\'s deleted if you uninstall the app: share it to keep it.';

  @override
  String get exportOpen => 'Open';

  @override
  String get exportShare => 'Share';

  @override
  String get exportChooseFile => 'Which file do you want to open?';

  @override
  String get exportNoAppToOpen =>
      'No app can open this file. Share it to open it somewhere else.';

  @override
  String get productAverageCostToggle =>
      'Average with the stock you already had';

  @override
  String productAverageCostResult(
    int oldUnits,
    int added,
    String average,
    String oldCost,
    String newCost,
  ) {
    return 'Average cost: $average € ($oldUnits at $oldCost € and $added at $newCost €)';
  }

  @override
  String get productAverageCostOff => 'The new cost replaces the old one';

  @override
  String get exportColCode => 'Code';

  @override
  String get exportColUnitCost => 'Unit cost';

  @override
  String get exportColProfit => 'Profit';

  @override
  String get exportColMargin => 'Margin';

  @override
  String get exportColPotential => 'Potential margin';

  @override
  String get exportSheetSimulator => 'Simulator';

  @override
  String get simTitle => 'Fair simulator';

  @override
  String get simHint =>
      'Change the yellow cells: everything else is calculated';

  @override
  String get simInputs => 'Your assumptions';

  @override
  String get simPriceChange => 'Price change';

  @override
  String get simDiscount => 'Average discount';

  @override
  String get simSellThrough => 'Stock you expect to sell';

  @override
  String get simExpenses => 'Fair expenses';

  @override
  String get simDays => 'Days';

  @override
  String get simCardShare => 'Paid by card';

  @override
  String get simCardFee => 'Card fee';

  @override
  String get simStock => 'Your stock';

  @override
  String get simUnits => 'Units in stock';

  @override
  String get simResults => 'Expected result';

  @override
  String get simSoldUnits => 'Units sold';

  @override
  String get simAvgPrice => 'Average sale price';

  @override
  String get simAvgCost => 'Average cost';

  @override
  String get simIncome => 'Income';

  @override
  String get simCogs => 'Cost of goods sold';

  @override
  String get simFees => 'Card fees';

  @override
  String get simProfit => 'Expected profit';

  @override
  String get simPerDay => 'Profit per day';

  @override
  String get simBreakEven => 'Units to cover expenses';

  @override
  String get simNotCovered => 'Not covered';

  @override
  String get pdfNetProfit => 'Net profit';

  @override
  String get pdfCash => 'Takings';

  @override
  String get pdfVsPreviousMonth => 'Compared with the previous month';

  @override
  String get pdfVsPreviousYear => 'Compared with the previous year';

  @override
  String get pdfVsOtherFairs => 'Compared with your other fairs on average';

  @override
  String pdfComparison(String label, String profit, String income) {
    return '$label: $profit profit and $income takings';
  }

  @override
  String pdfNoCost(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count products sold have no cost: their whole sales count as profit',
      one: '1 product sold has no cost: its whole sale counts as profit',
    );
    return '$_temp0';
  }

  @override
  String pdfOutOfStock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count out of stock',
      one: '1 out of stock',
    );
    return '$_temp0';
  }

  @override
  String pdfLowStock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count low on stock',
      one: '1 low on stock',
    );
    return '$_temp0';
  }

  @override
  String get pdfStockCost => 'Stock at cost';

  @override
  String get pdfChartGroups => 'Profit by fair or day';

  @override
  String get pdfChartMonths => 'Profit by month';

  @override
  String get pdfChartTop => 'Most profitable products';

  @override
  String get pdfOthers => 'Others';

  @override
  String get pdfChartPayments => 'Payment methods';

  @override
  String get pdfDetailGroups => 'By fair or day';

  @override
  String get pdfMainPayment => 'Main payment';

  @override
  String get pdfStockTitle => 'Stock status';

  @override
  String get pdfStockState => 'Alert';

  @override
  String get pdfStateOut => 'Out';

  @override
  String get pdfStateLow => 'Low';

  @override
  String get exportTicketList => 'Include ticket list';

  @override
  String get exportTicketListHint => 'Each ticket with its items';

  @override
  String get exportFormatPdfHintBasic => 'A basic summary to read or print.';

  @override
  String get pdfAdvancedTitle => 'Advanced report';

  @override
  String get pdfAppendixTitle => 'Data appendix';

  @override
  String pdfHighlightHour(String from, String to, String share) {
    return 'You sell most from $from:00 to $to:00 ($share of takings)';
  }

  @override
  String pdfHighlightDiscounts(String amount, String share) {
    return 'You gave away $amount in discounts ($share of what you would have taken)';
  }

  @override
  String pdfHighlightTop(String name, String amount) {
    return 'Your best earner: $name ($amount)';
  }

  @override
  String get pdfAskWhen => 'When do you sell?';

  @override
  String get pdfAskGiven => 'What are you giving away?';

  @override
  String get pdfAskEarns => 'What earns you money?';

  @override
  String get pdfAskRestock => 'What should you restock?';

  @override
  String pdfHourSlot(String from, String to) {
    return '$from:00–$to:00';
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
  String get pdfDiscountPromos => 'Promotions';

  @override
  String get pdfDiscountCombos => 'Combos';

  @override
  String get pdfDiscountManual => 'By hand on a line';

  @override
  String get pdfDiscountTotal => 'Agreed on the total';

  @override
  String pdfRefunds(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count refunds',
      one: '1 refund',
    );
    return '$_temp0 for $amount, already taken off takings';
  }

  @override
  String get pdfLowMarginTitle => 'Products with a low margin or a loss';

  @override
  String get pdfAllMarginOk =>
      'Every product sold with a known cost keeps at least a 20 % margin.';

  @override
  String get pdfPacksTitle => 'Packs';

  @override
  String get pdfRestockTitle => 'Running out (estimate)';

  @override
  String get pdfRestockPerDay => 'Sold per day';

  @override
  String get pdfRestockLeft => 'Left';

  @override
  String get pdfRestockDays => 'Lasts';

  @override
  String get pdfRestockOut => 'Sold out';

  @override
  String pdfRestockFor(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
      zero: 'under 1 day',
    );
    return '$_temp0';
  }

  @override
  String get pdfRestockNote =>
      'Estimated from what you sold per selling day. Does not count what left inside packs.';

  @override
  String get playPromoMoreTitle => 'And also';

  @override
  String get playPromoReport =>
      'Full PDF report, with charts and your app colour';

  @override
  String get playPromoColors => 'Pick the app colour';

  @override
  String get playPromoSounds => 'Sounds when you tap and charge';

  @override
  String get playPromoPayments => 'Choose the payment methods at checkout';

  @override
  String get playPromoReportProblem => 'Report a problem from the menu';

  @override
  String get exportTickets => 'Tickets';

  @override
  String get exportTicketsHint =>
      'A PDF with each ticket as a receipt, ready to print';

  @override
  String get exportPaperSection => 'Ticket paper';

  @override
  String get exportPaperA4 => 'A4, several per sheet';

  @override
  String get exportPaperRoll => 'Thermal roll';

  @override
  String get exportTicketsEmpty => 'There are no tickets in this period';

  @override
  String get exportFileTickets => 'tickets';

  @override
  String get exportTicketsPdfTitle => 'Tickets';

  @override
  String ticketNumber(int number) {
    return 'Ticket no. $number';
  }

  @override
  String get ticketTotal => 'Total';

  @override
  String get ticketRefunded => 'Refunded';

  @override
  String get ticketNet => 'Net charged';

  @override
  String get exportRoll58 => '58 mm · portable';

  @override
  String get exportRoll80 => '80 mm · POS';

  @override
  String get exportRoll112 => '112 mm · wide';

  @override
  String exportPaperRollWidth(int mm) {
    return 'Thermal roll · $mm mm';
  }

  @override
  String get exportModeData => 'Data';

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
  String get exportSummaryCounting => 'Counting…';

  @override
  String get exportSummaryUnavailable => 'Couldn\'t count the tickets';

  @override
  String get exportSummaryData => 'Sales and inventory';

  @override
  String get exportSummaryExcel => 'Excel';

  @override
  String exportSummaryCsv(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count CSVs',
      one: '1 CSV',
    );
    return '$_temp0';
  }

  @override
  String get exportPeriodTitle => 'Period';

  @override
  String get exportPeriodRangeMore => 'Date range…';

  @override
  String get exportPeriodFairs => 'Fairs';

  @override
  String get exportPreview => 'Preview';

  @override
  String get exportPreviewHint => 'How it will look before exporting';

  @override
  String exportPreviewOf(int index, int count) {
    return '$index of $count';
  }

  @override
  String get exportPreviewPrev => 'Previous ticket';

  @override
  String get exportPreviewNext => 'Next ticket';

  @override
  String get exportPreviewFiles => 'Files to be created';

  @override
  String get exportPreviewEmpty => 'No tickets to show in this period';

  @override
  String get exportPreviewFailed =>
      'Couldn\'t prepare the preview. You can still export.';

  @override
  String exportPreviewPage(int page, int count) {
    return 'Page $page of $count';
  }

  @override
  String exportPreviewMorePages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'and $count more pages',
      one: 'and 1 more page',
    );
    return '$_temp0';
  }

  @override
  String get exportPaperA4Hint =>
      'With dashed lines to cut along. For any printer.';

  @override
  String get exportPaperRollHint =>
      'One ticket per page, for receipt printers. Tap to choose the width.';

  @override
  String get coachExportMode =>
      'Choose what to export: your data (sales and inventory) or the tickets to print.';

  @override
  String get coachExportPeriod =>
      'Tap to choose the period or a fair. You\'ll see how many tickets it has.';

  @override
  String get coachExportFormat =>
      'PDF is the report to read or send; Excel, to work with the numbers; CSV, for other programs.';

  @override
  String get coachExportPaper =>
      'Choose A4 for any printer or the width of your receipt printer.';

  @override
  String get coachExportPreview => 'See how it will look before exporting.';

  @override
  String get coachExportButton =>
      'Here you see which file will come out. Export saves it and lets you share or open it.';

  @override
  String get exportRoll58Hint => 'Portable Bluetooth printers';

  @override
  String get exportRoll80Hint => 'Countertop POS printers';

  @override
  String get exportRoll112Hint => 'Wide receipt printers';

  @override
  String get historyFieldBarcode => 'Barcode';

  @override
  String get scanCameraDenied => 'Camera permission is needed to scan.';

  @override
  String get scanCameraFailed => 'The camera couldn\'t be opened.';

  @override
  String get scanOpenSettings => 'Open settings';

  @override
  String get scanTitleOne => 'Scan code';

  @override
  String get scanTitleCart => 'Scan to checkout';

  @override
  String get scanTorch => 'Flashlight';

  @override
  String get scanHint => 'Place the code inside the frame';

  @override
  String get scanDone => 'Done';

  @override
  String scanAdded(String name) {
    return '+1 $name';
  }

  @override
  String scanUnknown(String code) {
    return 'No item with code $code';
  }

  @override
  String scanNoStock(String name) {
    return '$name: no more in stock';
  }

  @override
  String get scanButton => 'Scan code';

  @override
  String get barcodeField => 'Barcode';

  @override
  String get barcodeFieldHint => 'Optional. Scan it, type it or generate one';

  @override
  String get barcodeGenerate => 'Generate';

  @override
  String get barcodeScan => 'Scan';

  @override
  String barcodeTaken(String name) {
    return 'That code is already used by “$name”';
  }

  @override
  String get exportLabelsPdfTitle => 'Labels';

  @override
  String get exportFileLabels => 'labels';

  @override
  String get labelsNoItems => 'No products or packs for sale';

  @override
  String labelsInStock(int count) {
    return '$count in stock';
  }

  @override
  String get labelsNoMatch => 'Nothing matches the search';

  @override
  String get labelsItemsTitle => 'Items to label';

  @override
  String get labelsPacks => 'Packs';

  @override
  String get labelsOneEach => 'One of each';

  @override
  String get labelsByStock => 'By stock';

  @override
  String get labelsNone => 'None';

  @override
  String labelsCount(int items, int labels) {
    String _temp0 = intl.Intl.pluralLogic(
      items,
      locale: localeName,
      other: '$items items',
      one: '1 item',
    );
    String _temp1 = intl.Intl.pluralLogic(
      labels,
      locale: localeName,
      other: '$labels labels',
      one: '1 label',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get exportLabels => 'Labels';

  @override
  String get labelsItemsSection => 'Items';

  @override
  String get labelsChooseItems => 'Choose items';

  @override
  String get labelsItemsHint => 'How many labels for each product or pack';

  @override
  String get labelsPickOne => 'Choose at least one item';

  @override
  String get labelsCodeSection => 'Code';

  @override
  String get labelsCodeBarcode => 'Barcode';

  @override
  String get labelsCodeQr => 'QR';

  @override
  String get labelsShowName => 'Name';

  @override
  String get labelsShowNameHint => 'The item name above the code';

  @override
  String get labelsShowPrice => 'Price';

  @override
  String get labelsShowPriceHint => 'The sale price, large';

  @override
  String get labelsPaperSection => 'Label paper';

  @override
  String get labelsPaperSheet => 'A4 label sheet';

  @override
  String get labelsPaperSheetHint =>
      'Adhesive sheets for any printer. Tap to choose the size.';

  @override
  String get labelsPaperRoll => 'Label roll';

  @override
  String get labelsPaperRollHint =>
      'For thermal label printers. Tap to choose the size.';

  @override
  String get labelsA4x24 => 'A4 · 24 per sheet (70×37 mm)';

  @override
  String get labelsA4x24Hint => 'The most common: large name, price and code';

  @override
  String get labelsA4x40 => 'A4 · 40 per sheet (52.5×29.7 mm)';

  @override
  String get labelsA4x40Hint => 'More labels per sheet, still easy to read';

  @override
  String get labelsA4x65 => 'A4 · 65 per sheet (38×21 mm)';

  @override
  String get labelsA4x65Hint => 'Small, for small items';

  @override
  String get labelsRoll40x30 => 'Roll · 40×30 mm';

  @override
  String get labelsRoll40x30Hint => 'Small label printers';

  @override
  String get labelsRoll50x30 => 'Roll · 50×30 mm';

  @override
  String get labelsRoll50x30Hint => 'The most common on label printers';

  @override
  String get labelsRoll58x40 => 'Roll · 58×40 mm';

  @override
  String get labelsRoll58x40Hint => 'Large; fits 58 mm receipt printers';

  @override
  String get labelsStart => 'Start at label';

  @override
  String get labelsStartHint => 'To reuse a sheet you\'ve already started';

  @override
  String get coachExportLabels =>
      'Choose which items get a label and how many. Items without a code get one when you export.';

  @override
  String get coachExportLabelPaper =>
      'Choose an A4 label sheet or a thermal printer roll, and its size.';

  @override
  String get inventoryLabels => 'Print labels';

  @override
  String get coachSalesScan =>
      'Scan an item\'s code with the camera and it goes into the cart. A USB or Bluetooth scanner works too.';

  @override
  String get coachInventorySelectPlay =>
      'Select several products to change their category, promotion, price or cost at once, or to print their code labels.';

  @override
  String get tutorialBarcodesTitle => 'Codes and labels';

  @override
  String get tutorialBarcodesBody =>
      'Add or generate a code on each item, print stickers in Documents and scan them at Checkout.';

  @override
  String get barcodeLookupLoadFailed =>
      'Couldn\'t load barcodes. Retry to check that they\'re unique.';

  @override
  String get barcodeLookupLoading => 'Loading barcodes...';

  @override
  String get navExportSubtitle => 'PDF, Excel, or CSV reports.';

  @override
  String get tutorialFlowTitle => 'How to start';

  @override
  String get tutorialFlowBody =>
      'Add products in Inventory, sell them at Checkout and get reports in Data → Documents. Every screen has its own guide under the ? icon.';

  @override
  String get exportInactiveTitle => 'Include deactivated/deleted';

  @override
  String get exportInactiveHint => 'Deleted ones are in; they may have sales';

  @override
  String get exportIncludeSection => 'Include';

  @override
  String get exportColStatus => 'Status';

  @override
  String get exportStatusActive => 'Active';

  @override
  String get exportStatusInactive => 'Deactivated';

  @override
  String get exportHiddenOff => 'Left out';

  @override
  String get exportInactiveOff => 'Active products only';

  @override
  String get exportPeriodThisWeek => 'This week';

  @override
  String get updateBackgroundHint =>
      'It downloads in the background: you can keep using the app.';

  @override
  String updateReady(String version) {
    return 'Version $version is ready to install';
  }

  @override
  String get updateReadyToast =>
      'Update downloaded. Install it from Home whenever you like.';

  @override
  String get updateInstall => 'Install';

  @override
  String get updateFailedShort => 'The update could not be downloaded';

  @override
  String get updateInstallError => 'Could not open the installer.';

  @override
  String updateNotificationTitle(String version) {
    return 'KeepInventory $version';
  }

  @override
  String get ticketPaidWith => 'Paid with';

  @override
  String ticketPaymentSheetTitle(String id) {
    return 'Payment method of ticket #$id';
  }

  @override
  String get ticketPaymentSheetHint =>
      'It only corrects the record: the app does not charge or refund money.';

  @override
  String get ticketPaymentChanged => 'Payment method changed';

  @override
  String get ticketPaymentChangeFailed =>
      'The payment method could not be changed';

  @override
  String get ticketPaymentChange => 'change the payment method';

  @override
  String backupRestoreReplaceBody(String date) {
    return 'This phone\'s data will be replaced with the backup from $date. A copy of your current data will be saved first.';
  }

  @override
  String backupRestoreDownloadSize(String size) {
    return '$size will be downloaded.';
  }

  @override
  String get backupCompareNow => 'Now';

  @override
  String get backupCompareCopy => 'In the backup';

  @override
  String get backupCompareLastSale => 'Last sale';

  @override
  String backupFewerSales(int sales) {
    String _temp0 = intl.Intl.pluralLogic(
      sales,
      locale: localeName,
      other: '$sales sales',
      one: '1 sale',
    );
    return 'The backup has $_temp0 fewer.';
  }

  @override
  String backupFewerProducts(int products) {
    String _temp0 = intl.Intl.pluralLogic(
      products,
      locale: localeName,
      other: '$products products',
      one: '1 product',
    );
    return 'The backup has $_temp0 fewer.';
  }

  @override
  String backupFewerBoth(int sales, int products) {
    String _temp0 = intl.Intl.pluralLogic(
      sales,
      locale: localeName,
      other: '$sales sales',
      one: '1 sale',
    );
    String _temp1 = intl.Intl.pluralLogic(
      products,
      locale: localeName,
      other: '$products products',
      one: '1 product',
    );
    return 'The backup has $_temp0 and $_temp1 fewer.';
  }

  @override
  String get searchCombo => 'Search combo by name...';
}
