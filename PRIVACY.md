# Política de privacidad de KeepInventory

*Última actualización: 3 de diciembre de 2026*

KeepInventory es una app de inventario y caja (TPV) que funciona **sin conexión y sin cuentas**. Esta política explica qué datos maneja y adónde van. En resumen: **tus datos se quedan en tu móvil** y el desarrollador no recibe ni guarda ninguno.

## Qué datos guarda la app

Lo que tú introduces: productos, categorías, precios, stock, fotos de productos, packs, promociones, ventas, tickets, devoluciones y ajustes de la app. Todo se guarda en una base de datos **dentro de tu móvil**.

La app **no** tiene anuncios, analíticas ni rastreadores, **no** crea cuentas de usuario y **no** envía tus datos al desarrollador ni a terceros para ningún fin.

## Cuándo salen datos del móvil

Solo en estos casos, y siempre porque tú lo pides o lo activas:

- **Sincronización por QR:** los datos se copian directamente de tu móvil al otro móvil que escanea el código, por la red local o por un punto de acceso Wi‑Fi creado para ello. No pasan por internet ni por ningún servidor, y el móvil que envía tiene que aprobar cada envío.
- **Compartir una copia o exportar la base de datos:** el archivo va a la app que elijas (correo, mensajería, almacenamiento…), y desde ahí se rige por la política de esa app.
- **Google Drive (versión de Google Play):** si conectas tu cuenta de Google, la app guarda una copia de la base de datos en una **carpeta oculta y privada de la app dentro de tu propio Google Drive**. Solo pide el permiso `drive.appdata`, que no da acceso al resto de tu Drive. La app usa el correo de tu cuenta solo para mostrar qué cuenta está conectada. El desarrollador no tiene acceso a esa copia.
- **Copia de seguridad de Android (versión de Google Play):** si tienes activada la copia de seguridad de Google en tu móvil, Android puede guardar la base de datos y los ajustes de la app en tu cuenta de Google y recuperarlos al reinstalar la app. Lo gestionan Android y Google según la configuración de tu móvil.
- **Buscar actualizaciones (versión de GitHub):** la app consulta la lista pública de versiones en GitHub para avisarte de las nuevas. No envía datos tuyos; GitHub puede registrar la dirección IP de la consulta, como con cualquier visita a una web.

## Permisos

- **Cámara:** para hacer fotos de productos y escanear el código QR de sincronización. Las fotos se guardan dentro de la app.
- **Wi‑Fi y dispositivos cercanos:** para la sincronización por QR entre móviles. En Android 12 o anterior, Android exige el permiso de **ubicación** para crear el punto de acceso Wi‑Fi; la app no usa ni guarda tu ubicación.
- **Acceso a todos los archivos (solo versión de GitHub):** para guardar la copia diaria en la carpeta `Documentos/KeepInventory`, de modo que no se pierda si desinstalas la app. La app solo usa esa carpeta.
- **Internet:** para Google Drive o para buscar actualizaciones, según la versión.

## Cuánto tiempo se guardan y cómo borrarlos

- Los datos de la app están en tu móvil hasta que los borres: en la app (**Copias y sincronización → Zona peligrosa → Borrar toda la base de datos**), borrando los datos de la app desde los ajustes de Android o desinstalándola.
- Las copias automáticas del móvil se conservan 7 días y se borran solas; las de `Documentos/KeepInventory` puedes borrarlas desde cualquier gestor de archivos.
- La copia de Google Drive se sustituye en cada subida. Para borrarla, en Google Drive en la web ve a **Configuración → Administrar aplicaciones → KeepInventory → Eliminar datos ocultos de la aplicación**. Para quitar el acceso de la app a tu cuenta, entra en <https://myaccount.google.com/permissions>.

## Menores

La app es una herramienta de gestión para vendedores y no está dirigida a menores de 13 años.

## Cambios

Si esta política cambia, se publicará aquí la nueva versión con su fecha.

## Contacto

Para cualquier duda sobre privacidad, abre una incidencia en <https://github.com/nesherben/KeepInventory/issues>.

---

# KeepInventory privacy policy (English)

*Last updated: 3 December 2026*

KeepInventory is an inventory and point-of-sale app that works **offline and without accounts**. In short: **your data stays on your phone** and the developer does not receive or store any of it.

- **What it stores:** the products, categories, prices, stock, product photos, packs, promotions, sales, tickets, refunds and settings you enter, in a database **on your phone**. No ads, analytics or trackers; no user accounts; nothing is sent to the developer or third parties.
- **When data leaves the phone (only when you ask for it):** QR sync copies the data directly to the other phone over the local network or a Wi‑Fi hotspot created for it, with approval on the sending phone, never through an internet server. Shared or exported backups go to the app you choose. **Google Drive (Google Play version):** if you connect your Google account, a backup is stored in a **hidden, app-private folder in your own Google Drive** (`drive.appdata` scope only, no access to the rest of your Drive); your account e-mail is only used to show which account is connected; the developer has no access to it. **Android backup (Google Play version):** if Google backup is enabled on your phone, Android may store the app's database and settings in your Google account and restore them on reinstall. **Update check (GitHub version):** the app reads the public release list on GitHub; no personal data is sent.
- **Permissions:** camera (product photos and scanning the sync QR code); Wi‑Fi and nearby devices for QR sync (on Android 12 and older, Android requires the location permission to create the hotspot; the app does not use or store your location); all-files access in the GitHub version only, to keep the daily backup in `Documents/KeepInventory`; internet for Google Drive or update checks.
- **Retention and deletion:** data stays on your phone until you delete it in the app (**Backups and sync → Danger zone → Delete the entire database**), clear the app's data or uninstall it. Automatic phone backups are kept for 7 days. To delete the Drive backup, open Google Drive on the web → **Settings → Manage apps → KeepInventory → Delete hidden app data**; to revoke access, visit <https://myaccount.google.com/permissions>.
- **Children:** the app is a business tool and is not directed to children under 13.
- **Contact:** open an issue at <https://github.com/nesherben/KeepInventory/issues>.
