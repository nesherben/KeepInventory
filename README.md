<div align="center">

<img src="assets/icon/app_icon.png" alt="KeepInventory" width="120" />

# keepinventory

**Gestor de ventas e inventario personalizable, hecho con Flutter e IA.**

Inventario + punto de venta (TPV) para Android, pensado para ferias, mercadillos y pequeños negocios.
Funciona 100 % sin conexión: tus datos viven en tu móvil.

[![Google Play](https://img.shields.io/badge/Google%20Play-KeepInventory-01875F?logo=googleplay&logoColor=white)](https://play.google.com/store/apps/details?id=io.github.nesherben.keepinventory)
[![Release](https://img.shields.io/github/v/release/nesherben/KeepInventory?label=descargar%20APK&logo=android&color=3DDC84)](https://github.com/nesherben/KeepInventory/releases/latest)
[![Build](https://img.shields.io/github/actions/workflow/status/nesherben/KeepInventory/build.yml?branch=main&label=build)](https://github.com/nesherben/KeepInventory/actions/workflows/build.yml)
![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Platform](https://img.shields.io/badge/plataforma-Android-3DDC84?logo=android&logoColor=white)
[![Licencia personalizada](https://img.shields.io/badge/licencia-personalizada-orange.svg)](LICENSE)
[![PayPal](https://img.shields.io/badge/donar-PayPal-00457C?logo=paypal&logoColor=white)](https://www.paypal.me/nestor8299)

</div>

---

## 📑 Índice

- [Funcionalidades](#-funcionalidades)
- [Instalación](#-instalación)
- [Guía de uso](#-guía-de-uso)
- [Sincronizar entre móviles](#-sincronizar-entre-móviles)
- [Copias de seguridad](#-copias-de-seguridad)
- [Desarrollo](#-desarrollo)
- [Idiomas](#-idiomas)
- [Donaciones](#-donaciones)

---

## ✨ Funcionalidades

| | |
|---|---|
| 📦 **Inventario** | Productos con foto, unidades, precio de venta y coste. Margen calculado (también en vivo al crear el producto), alertas de stock bajo / agotado, filtros y ordenación (nombre, unidades, precio, coste, margen). Vista en tarjetas en el móvil (con botón **Ordenar**) y tabla en pantallas grandes con la cabecera siempre visible al hacer scroll. Junto a las unidades, el icono 🎁 con un número indica cuántas unidades del producto están dentro de packs montados (no cuentan como stock disponible). Edición rápida de stock con − / + y de cada campo tocándolo. |
| 🛠️ **Servicios** | Lo que cobras sin gastar existencias (un grabado, envolver, pintacaras): al crear el artículo elige *Servicio* en vez de *Producto*. No lleva unidades, se vende sin límite, nunca sale como agotado y lleva la marca **Servicio** en el inventario, la caja y los tickets. En ventas y beneficio cuenta como un producto más, y también vale para packs, promociones y combos. |
| 🗂️ **Categorías** | Opcionales (p. ej. *Camisetas*, *Tazas*): se eligen o se crean desde el producto, sirven para filtrar en Inventario y Ventas, para aplicar una promoción a todos sus productos de golpe y para combos del tipo *"cualquier camiseta + cualquier taza"*. Los productos que ya son un grupo en sí (p. ej. *Llaveros variados*, todos al mismo precio) no necesitan categoría. |
| 🎁 **Packs** | Agrupa varios productos en un pack con su propio precio y su propio stock. **Ver productos** enseña qué productos lleva, cuánto ahorra el cliente y para cuántos más te da el stock. |
| 🏷️ **Promociones** | Descuento por porcentaje (p. ej. 10 % a partir de 2 uds.) o precio fijo por lote (p. ej. *3 por 12 €*), con soporte Mix & Match entre productos de la misma promoción. Al crearla, una frase explica la regla y se sugiere el nombre. |
| 🧩 **Combos** | Precio fijo por un conjunto de productos distintos (p. ej. *camiseta + gorra = 20 €*) o de categorías (*cualquier camiseta + cualquier taza = 20 €*). Se detectan solos en el carrito, sin stock propio: cada producto descuenta el suyo. |
| 🧾 **Caja (TPV)** | Catálogo con buscador, carrito con promociones y combos aplicados automáticamente, descuento manual por línea (%, importe o precio final), ajuste manual del total para acordar un precio global y cobro indicando el método de pago (efectivo, tarjeta —cobrada con tu datáfono—, PayPal o Bizum). |
| 🕘 **Tickets y ferias** | Historial de ventas agrupado por día o por feria, ticket de cada venta y devoluciones parciales o totales (los packs pueden devolverse enteros o por componentes) calculadas correctamente aunque hubiera promociones o combos. Si te equivocaste al cobrar, puedes **cambiar el método de pago** de un ticket, y también **pasarlo a otra feria** o sacarlo de la suya. Los tickets se pueden **ocultar** (sin borrarlos: siguen contando en los totales). |
| 🕓 **Historial de cambios** | Registro de los cambios de configuración (precios, nombres, categorías, promociones, packs y combos) con su antes y después, agrupado por día, con búsqueda y filtros por tipo, acción y fecha. No guarda stock ni ventas. |
| 🏠 **Inicio** | Ingresos, beneficio y desglose por método de pago, con gráfica de ventas a pantalla completa. |
| 🔄 **Sincronización** | Pasa toda la base de datos a otro móvil con un QR. **No hace falta Wi‑Fi compartida**: la app crea su propio punto de acceso. |
| 💾 **Backups** | Copia automática diaria (a las 00:00) en el móvil, copia manual en el móvil (y en Google Drive en la versión de Google Play), restauración unificada y exportación / importación de la base de datos. |
| 📤 **Documentos** | Página propia en **Datos** del menú lateral (también con el botón **Documentos** de cada día o feria del historial). Ventas e inventario en **Excel** (con fórmulas y un simulador de feria), **PDF** (resumen para imprimir) o **CSV**, por periodo o por feria, para compartir, guardar o enviar a la gestoría. En Google Play, además, un **PDF de tickets** como recibos para imprimir y **pegatinas con código de barras o QR** para tus productos, que la caja lee con la cámara o un lector. |
| 🎨 **Personalización** | Tema claro / oscuro (color fijo; los colores dinámicos de Material You son de la versión de Google Play), español e inglés (idioma del móvil; inglés si no está traducido). La app responde a cada toque: los botones y tarjetas se hunden al pulsarlos, el producto vuela al carrito, los totales y cantidades ruedan al cambiar, vibración breve al añadir y en ＋ / −, sacudida cuando no se puede ir más allá y check animado al cobrar. Las listas entran en cascada (lo borrado sale deslizándose), los diálogos aparecen creciendo, el botón ＋ se convierte en el formulario y los tres puntos ⋮ en los iconos del menú, los avisos bajan desde arriba con una barra del tiempo que les queda (tócalos o deslízalos para quitarlos; mantén el dedo para pausarlos), el gráfico de balance hace crecer sus barras, el ojo de privacidad cierra el párpado y funde los importes, y las guías deslizan su foco de un elemento al siguiente. Los precios y cantidades admiten hasta 9.999.999,99. En los móviles compatibles, cada acción tiene su propia vibración (un tic suave, un golpe en el límite, un clic al cobrar). |
| ⬆️ **Actualizaciones** | La app avisa cuando hay una nueva versión publicada en GitHub Releases y la descarga **en segundo plano**: puedes seguir vendiendo o cerrar la app, e instalarla desde Inicio cuando quieras. |

---

## 📲 Instalación

### Desde Google Play

**[KeepInventory en Google Play](https://play.google.com/store/apps/details?id=io.github.nesherben.keepinventory)**. Se actualiza sola desde la tienda y trae ventajas propias, como la copia en Google Drive.

> Si el enlace dice que no se ha encontrado, es que todavía está en pruebas con un grupo cerrado: mientras tanto, usa el APK.
> Es una app aparte de la del APK: pueden convivir en el mismo móvil, cada una con sus datos.

### Con el APK, desde GitHub

1. Ve a [**Releases**](https://github.com/nesherben/KeepInventory/releases/latest) y descarga el `.apk` más reciente.
2. Ábrelo en tu móvil Android. Si te lo pide, permite *instalar apps de origen desconocido* para tu navegador / gestor de archivos.
3. ¡Listo! Las siguientes versiones te las ofrecerá la propia app desde el aviso de actualización.

> Los APK de Releases están firmados siempre con la misma clave, así que puedes actualizar encima sin perder datos.
> Los APK que genera CI en cada push son solo para pruebas.

---

## 🧭 Guía de uso

El menú lateral (desliza desde el borde izquierdo o pulsa ☰) da acceso a todas las secciones: **Inicio**; **Venta** (Caja y Tickets y ferias); **Catálogo** (Inventario, Ofertas y Packs); **Datos** (Documentos, Copias y sincronización e Historial de cambios) y **Aplicación** (Tutorial).

> 🖥️ En una **tablet** el menú pasa a ser una barra fija a la izquierda, solo con iconos (pulsa el botón de arriba para ver los nombres y vuelve a pulsarlo para plegarla); **Documentos** también tiene su icono directo en Datos. Abajo tiene el tutorial y los enlaces. En **Tickets** ves la lista y el detalle a la vez, **Ofertas** y **Packs** se reparten en columnas, y **Inicio** muestra la caja total y el acceso al balance a la izquierda, las mismas tarjetas que el móvil a la derecha, y debajo los últimos tickets y el stock que se acaba. En el **móvil** (y, igual, en la tablet), Inicio muestra primero **Hoy** (ventas de hoy, con una flecha verde o roja y lo que llevas de más o de menos respecto a la última fecha en que vendiste, y número de tickets, con hace cuánto fue el último) y después **Almacén y balance** (coste del almacén con sus unidades, valor de venta con el margen que sacarías si lo vendes todo, beneficio neto real —el acumulado de siempre, no el de hoy— con su % de margen, y lo que queda por reponer con cuántos están agotados y cuántos bajos): toca una tarjeta y sale una ficha que explica la cifra (en coste, los productos que más valen; en valor de venta y beneficio, una barra que separa el coste de lo que ganas; en ventas de hoy, con la comparación con la última fecha en que vendiste y el desglose por método de pago con sus barritas; en tickets de hoy, con el ticket medio y cada ticket con su hora, forma de pago e importe —o «Devuelto»—; en por reponer, con el detalle; todas con un acceso a la pantalla completa). El modo privacidad (ojo) también oculta el número de tickets. El aviso de copia pendiente es una franja fina de una línea con el botón **Copiar ahora**.
>
> 📱 Los formularios se adaptan a la pantalla: en el móvil se abren a pantalla completa desde abajo (desliza la pestaña para cerrar), en una tablet en horizontal como panel lateral sin perder de vista la lista, y en vertical como ventana con letra grande. En el móvil la app se queda siempre en vertical; en tablet gira con el dispositivo. Respeta el tamaño de letra de Android hasta el 130 %, para que no se corten importes ni nombres.
>
> 🎓 La primera vez que abres la app aparece un **tutorial** muy breve (una o dos frases por página): bienvenida, el recorrido Inventario → Caja → Documentos con dónde están las guías de cada pantalla y la copia diaria; en Google Play también los códigos de barras. Si aún no tienes productos, el menú se abre solo con **Inventario** resaltado para que sepas por dónde empezar. Puedes volver a ver el tutorial desde **menú → Tutorial**.
>
> 💡 Además, cada pantalla (Inicio, Inventario, Categorías, Caja, Ofertas, Packs, Tickets, Historial de cambios, Copias, Sincronización por QR y Balance detallado) te enseña lo esencial **la primera vez que la abres**: oscurece la pantalla, ilumina un elemento y lo explica en una burbuja corta. Si aún no tienes datos, te invita a crear los tuyos propios (un producto, una oferta…) para practicar. Cuando ya tienes alguno, ilumina el primero de la lista y explica qué puedes hacer con él (también si viste la guía cuando la pantalla estaba vacía). Repite la guía de la pantalla con el icono **?** de la barra superior.

El botón o gesto **Atrás** vuelve a la pantalla anterior o a Inicio; desde Inicio pide confirmación antes de cerrar la app. En Caja (Productos/Packs) y en el gráfico de balance (Todos/Ferias/Días) se cambia de vista deslizando. El gráfico de balance se cierra tirando hacia abajo, sin tener que llegar al botón.

### 1. Da de alta tu inventario
1. Abre **Inventario** y pulsa **＋**.
2. Rellena nombre, precio de venta, coste y unidades (el botón *Siguiente* del teclado salta de campo). Bajo el coste verás el **margen por unidad** en vivo, en rojo si vendes a pérdidas. Añade una foto si quieres; se comprime automáticamente. Para dar de alta varios seguidos, pulsa **Guardar y otro**: el formulario se queda abierto y vacío, con la misma categoría.
   Si quieres, asígnale una **categoría** (opcional): elige una de la lista o escribe una nueva. Puedes cambiarla luego tocando su etiqueta en el inventario, igual que la promoción.

   ¿Es un trabajo y no una cosa? Arriba del formulario elige **Servicio**: desaparecen las unidades y podrás venderlo sin límite. Puedes cambiarlo más tarde al editar; si un producto pasa a servicio, sus unidades se quedan a 0 (te avisa antes de guardar), y si un servicio que ya está en packs pasa a producto, esos packs no le suman unidades al desmontarlos.
3. Usa los filtros para ver rápidamente qué está **bajo de stock**, **agotado**, **con promoción** o de una **categoría**, y ordena: en la tabla tocando la cabecera (la cabecera *Foto* vuelve al orden por defecto) y en el móvil con el botón **Ordenar**.
4. Para retocar algo rápido, toca − / + en el stock o toca directamente el nombre, precio o coste. Si al **editar** un producto subes las unidades y el coste ha cambiado, aparece **Promediar con el stock que tenías**: activado, guarda el coste medio de lo viejo y lo nuevo; apagado, el coste nuevo sustituye al anterior.
5. Para cambiar **varios productos a la vez**, pulsa el botón de selección (☑) de la barra, o mantén pulsada una tarjeta, y marca los que quieras. Con **Editar** puedes cambiar a la vez su categoría, promoción, precio y coste (fijar un valor, subir o bajar un % o sumar/restar un importe); lo que no marques no se toca y el stock tampoco. Con **Eliminar** los borras todos (se pide confirmación). Si te equivocas, el cambio queda anotado en el historial.

### 2. Crea packs (opcional)
1. En **Packs**, pulsa **＋**, ponle nombre, precio y foto.
2. Pulsa **Añadir producto** (con buscador) para elegir los productos que lo forman y cuántas unidades de cada uno lleva. Verás cuánto ahorra el cliente frente a comprarlos sueltos.
3. Indica cuántos packs tienes hechos: al crearlos (o cambiar su cantidad) sus componentes salen del inventario, porque ya están en la bolsa; al venderlos solo baja el número de packs. Con − / + en la lista haces o deshaces packs; toca **Ver productos** para ver qué lleva, cuántos te quedan de cada uno y para cuántos packs más te da; toca esa lista para editar el pack.

### 3. Configura promociones y combos (opcional)
1. En **Ofertas → Promociones**, crea una promoción eligiendo el tipo:
   - **Lote a precio fijo** → N unidades por X € (p. ej. *3 por 12 €*).
   - **% de descuento** → X % a partir de N unidades.

   Una frase te explica la regla y el nombre se rellena solo (puedes cambiarlo). Al crearla, la app te pregunta a qué productos aplicarla (una categoría, elegir productos o más tarde). Toca una tarjeta para editarla; en su menú ⋮ tienes **Elegir productos…** y **Aplicar a una categoría…**, que pone la promoción a todos los productos de esa categoría de golpe (luego puedes cambiar cualquiera por separado). Cada promoción muestra a cuántos productos se aplica.
2. Asigna la promoción a los productos desde su ficha de inventario. Los productos que comparten promoción se combinan entre sí (Mix & Match).
3. En **Ofertas → Combos** crea un combo cuando quieras vender **productos distintos juntos** a un precio fijo (p. ej. *1 camiseta + 1 gorra = 20 €*):
   - Elige cada producto (o *cualquier producto de una categoría*) y su cantidad, y el precio del combo; verás el ahorro frente a comprarlos por separado.
   - Solo se aplica si el carrito tiene **todos** los productos del combo (2 camisetas no cuentan), se repite por cada combo completo y lo que sobra va a precio normal.
   - Si un producto tiene además su propia promoción, dentro del combo gana el combo y las unidades sueltas mantienen su promoción.
   - Cada combo lleva una **letra** (A, B, C…) junto a la pieza 🧩. La verás igual en Ofertas, en el inventario y en la Caja, para saber de un vistazo qué productos van juntos.

### 4. Vende
1. Abre **Caja (TPV)**, busca o toca los productos / packs para añadirlos al carrito (si usas categorías, los chips bajo el buscador filtran el catálogo). Los productos que forman parte de un combo llevan el icono de combo (la pieza de puzle) con la letra del suyo (p. ej. **A**). **Mantén pulsado** un producto o pack, en el catálogo o en el carrito, para ver su foto en grande, sus ofertas y combos, y cambiar cuántas unidades llevas con **−** y **+**.
2. En el móvil, toca la barra del carrito para abrirlo y tócala otra vez para plegarlo. Ajusta cantidades: el total ya incluye promociones y combos. Para acordar otro importe, abre el menú junto al total y elige **Ajustar total**; el total anterior queda tachado y el ajuste se reparte proporcionalmente por toda la venta. Si cambias el contenido del carrito, el total acordado se quita (con un aviso) para no cobrar por error un importe pensado para otra venta. Si un producto tiene promoción, verás el precio original tachado junto al aplicado en el carrito y el ticket. Para hacer un descuento puntual a una línea (sin tocar el producto), pulsa el botón de la etiqueta 🏷️ junto al **−** de esa línea: elige **%**, **€** o **Precio final** (*«lo dejo en 8 €»*), teclea el valor o usa los atajos 5 / 10 / 20 % y mira la vista previa antes de **Aplicar**. El descuento se aplica al total de la línea, aparece como *«Descuento −10 %»* con el precio original tachado, el carrito muestra el *Ahorro* bajo el total y el ticket lo conserva (las devoluciones parciales devuelven lo realmente cobrado). Si la promoción del producto ya está activa y cubre todas sus unidades, o el producto va dentro de un combo, manda la promoción o el combo y no admite descuento manual; mientras la promoción asignada no se cumpla sí puedes ponerlo, y en cuanto se activa, el descuento manual se quita. Con un lote de precio fijo (*«3 por 15 €»*) que deja unidades fuera (la 4.ª), esas unidades sueltas sí admiten descuento. La etiqueta del descuento manual sale en **rojo** porque esa línea **no se puede devolver**. El descuento de línea y el total acordado no conviven: al fijar uno se quita el otro, con confirmación. Los combos aparecen agrupados en el carrito, con sus productos dentro. Si tienes medio combo, el carrito te avisa (*"falta Gorra"*): toca el aviso para ir al producto en el catálogo, o pulsa **＋ Añadir** para meterlo en el carrito de un toque.
Si sales de la caja por el menú, el carrito se conserva al volver (se pierde si cierras la app).
3. Pulsa **COBRAR**, elige el método de pago y confirma. Si cobras en **Efectivo**, a la izquierda de COBRAR tienes el botón de la **calculadora de vueltas** 🧮: toca los billetes y monedas que te da el cliente (de 1 céntimo a 200 €) (cada pieza marcada muestra su contador; o **Justo**; si te equivocas, **Deshacer** quita la última) y verás al momento cuánto debes devolver y con qué billetes y monedas, o cuánto falta si no llega; desde ahí también puedes cobrar. Con tarjeta, Bizum o PayPal no aparece. El stock se descuenta solo (si alguien lo cambió mientras tanto y ya no alcanza, la venta no se guarda y la app te avisa) y un check animado con vibración, más un aviso, confirman la venta (*"Venta #12 registrada · 22,00 € · Efectivo"*).
4. Si vendes las últimas unidades de un producto, la app te avisa (*"Última unidad de…"*, *"Quedan 2 en stock"*). Los servicios no tienen unidades, así que nunca avisan.

### 5. Consulta el historial y haz devoluciones
1. En **Tickets y ferias** verás las ventas agrupadas por día con su ticket. Arriba puedes ver **Todo**, solo las **Ferias** o solo los **Días sueltos**. Solo sale desplegada la fecha más reciente: toca otra para ver sus tickets (al buscar, se despliegan las que tengan resultados). Para agrupar un día bajo una **feria**, pulsa el botón de feria: busca una de tu lista o escribe una nueva y toca *Crear*. Solo cambian los tickets de ese día que **aún no tienen feria**, así que puedes repartir un mismo día entre varias. Para mover **un solo ticket**, ábrelo y toca la línea *Feria*: elige otra, crea una nueva o quítala. En un grupo de feria, cambiarla o quitarla afecta a **todos** sus tickets (de todos los días); al quitarla, cada ticket vuelve a su día. Como una feria puede durar varios días, sus tickets llevan la **fecha** junto a la hora. Las ferias se quedan en la lista aunque no tengan tickets, y puedes borrarlas con la papelera (sus tickets no se borran, solo se quedan sin feria).
2. Para devolver, abre la venta y elige qué y cuántas unidades devolver (o **Devolver combo** / **Devolver todo** de golpe). El importe se recalcula teniendo en cuenta promociones, combos y el ajuste global aplicado al total (si la devolución deshace una oferta o rompe un combo, se recalcula el valor restante antes de prorratear el ajuste). El stock vuelve al inventario y cada devolución queda anotada en el ticket (*"Devuelto 1,50 € · 18:30 · 1× …"*). Si devuelves el ticket entero, no desaparece: se queda en el historial como **Reembolsado**, con total 0 € y su devolución anotada.
3. Para quitar de la vista un ticket (una venta de prueba, uno ya revisado…), ábrelo y pulsa **Ocultar**. No se borra ni se anula: sigue contando en el total del día o la feria, en su desglose por forma de pago y en el Inicio, y la cabecera del grupo lo indica (*«incluye 1 oculto»*). Si hay alguno oculto, aparece junto al buscador el interruptor **Mostrar ocultos** (con el icono de una caja y cuántos hay): actívalo y los verás atenuados y con la etiqueta *Oculto*; ábrelo y pulsa **Mostrar** para devolverlo a la lista. Al salir de la pantalla vuelven a esconderse.
4. Si te equivocaste de **método de pago** al cobrar, abre el ticket y toca la forma de pago, en la línea *Pagado con*. El desglose del día o la feria y el del Inicio se corrigen solos; el total no cambia y la app no cobra ni devuelve dinero.

### 6. Revisa el Inicio
**Inicio** resume ingresos, beneficio y cuánto se ha cobrado por cada método de pago: perfecto para cuadrar la caja al final del día. La tarjeta de **caja** muestra el total acumulado, una curva de cómo ha crecido la caja en las **5 últimas fechas en las que vendiste** (los días sin ventas no cuentan, así que las ferias salen seguidas aunque estén separadas por meses) y, en pequeño, lo cobrado la última fecha («+48,00 € desde la última fecha»). Al tocarla se abre una ficha con lo cobrado por cada forma de pago, con una barrita de color que muestra qué parte del total es. Toca la gráfica para verla a pantalla completa.

En el **balance por ferias y días**, elige una barra para ver su detalle y pulsa **Ver tickets** para ir directo a los de esa feria o ese día. Si vendiste con promociones o combos, el detalle dice también lo que **dejaste de ganar** con cada uno: lo que habrían costado esas unidades sueltas menos lo que cobraste. El total de todas tus ventas está en la tarjeta de **beneficio** del Inicio, como un tramo amarillo de la barra; es solo informativo y no cambia tu beneficio ni tu margen.

### 7. Documentos: exporta tus datos
En **Datos → Documentos** del menú lateral (una página más del menú, con ☰; desde el historial vuelves con la flecha de atrás) o con el botón **Documentos** de cualquier día o feria en **Tickets y ferias**, eliges en este orden:
- **Qué**: *Ventas* (resumen por feria o día con el desglose por forma de pago, cada ticket y cada línea vendida) y/o *Inventario* (productos con sus unidades, coste, precio y lo que vale el almacén).
- **Periodo** de las ventas: toca la fila del periodo y elige todo, este mes, el mes anterior, este año, un rango de fechas o una feria (cada una con su nº de tickets). Desde un grupo del historial ya viene puesto su día o su feria.
- **Tickets ocultos y productos desactivados**: entran por defecto. Desactiva *Incluir tickets ocultos* para dejarlos fuera (el resumen avisa de cuántos faltan) o *Incluir desactivados/eliminados* para que el inventario y el simulador lleven solo los productos activos; los desactivados salen con su estado en la última columna.
- **Formato** (despuÃ©s del periodo; en el mÃ³vil se elige en una hoja como la del periodo):
  - **PDF** (recomendado): un resumen para leer o imprimir: caja, tickets, ticket medio y beneficio del periodo, las ventas por feria o día y los productos con sus unidades y precio.
  - **Excel**: una pestaña por tabla, con filtros, y los importes, costes, beneficios y totales como **fórmulas**: si cambias una cantidad o un precio en *Líneas*, los tickets y el resumen se recalculan. Cada línea lleva su feria, forma de pago y categoría para filtrar, los **packs** van en su pestaña y el total del almacén coincide con el del Inicio. Se imprime en horizontal, con la cabecera en cada hoja. Si exportas el inventario lleva además una pestaña **Simulador**: cambia en las celdas amarillas el precio, el descuento, cuánto esperas vender, los gastos de la feria, los días o la comisión de la tarjeta, y verás el beneficio previsto y las unidades que hacen falta para cubrir gastos.
  - **CSV**: un archivo por tabla, sin fórmulas ni fila de totales (para que otro programa no la sume) y con códigos de ticket y de producto para cruzarlas.
- **Guía**: la primera vez que abres Documentos (o con el botón **?**) se iluminan una a una las opciones, la vista previa y el botón.
- **Antes de exportar**: abajo ves siempre qué saldrá («PDF · Ventas · 16 tickets · 1.255,20 €»).

El beneficio se calcula con el coste que tenía cada producto **cuando lo vendiste**: cambiar un coste no altera los informes antiguos (las ventas anteriores a esta versión usan el coste que tenían al actualizar).

Al pulsar **Exportar** el archivo se guarda siempre en la carpeta **Exports** (mismo nombre en cualquier idioma; en *Documentos › KeepInventory* si la app tiene acceso a archivos; si no, en su carpeta propia) sin borrar las anteriores, y un aviso te deja **Abrirlo** con tu app de hojas de cálculo o de PDF o **Compartirlo** por correo, WhatsApp, la nube… La exportación solo lee los datos: no cambia nada.

---

## 🔄 Sincronizar entre móviles

Ideal para pasar el inventario a otro móvil del puesto. Ve a **Copias y sincronización → Sincronización por QR**:

1. **Emisor** (el que tiene los datos): elige *enviar*. La app crea un punto de acceso propio y muestra un **QR**.
2. **Receptor**: elige *recibir* y escanea el QR. Se conecta solo, sin necesidad de Wi‑Fi común.
3. El emisor recibe una **solicitud de aprobación** y debe aceptarla; sin esa aprobación no se envía nada.
4. El receptor descarga la base de datos y la app se reinicia con los datos nuevos.

> ⚠️ La sincronización **sustituye** los datos del receptor por los del emisor. Haz un backup antes si lo necesitas.
> 📲 Los dos móviles deben tener **exactamente la misma versión** de la app. Si no coinciden, la app lo avisa y no sincroniza (las versiones nuevas pueden cambiar la base de datos).
> 🔐 Cada QR lleva un token de un solo uso.

---

## 💾 Copias de seguridad

Las fotos van dentro de la base de datos, así que **una copia es un solo archivo** con todo. En **Copias y sincronización** tienes:

### Copia automática en el móvil
- Activa **Copia diaria a las 00:00**: se guarda en `Documentos/KeepInventory` y se conservan los últimos 7 días. Además se copia al abrir la app y al pasarla a segundo plano si hay cambios. Debajo verás **cuándo se revisó por última vez** y, si el móvil frena la copia, un aviso con un botón a sus ajustes.
- La app pide el permiso **Acceso a todos los archivos** justo antes de activarla: es lo que permite que la copia **sobreviva a desinstalar la app**. Si no lo das, la copia queda dentro de la app y se borra al desinstalarla (puedes elegir *Entiendo los riesgos* para que no vuelva a avisar).
- Android no garantiza la hora exacta: puede hacerse unos minutos más tarde, o al abrir la app si el móvil estaba apagado.
- **Hacer copia de seguridad** (en la tarjeta de estado) guarda una copia local y, si Google está conectado y hay conexión, también la sube a Drive. Sin conexión se conserva la copia local y la app avisa de que Drive no se ha actualizado. La tarjeta indica cuándo se guardó la última copia en cada sitio. En el Inicio aparece un aviso si hay cambios sin copiar y la última copia local tiene más de un día.
- **Restaurar copia** reúne todo en un solo sitio: las copias del móvil (con fecha, tamaño y resumen de productos y ventas, y un botón para **compartirlas** por correo o Telegram), la copia de **Google Drive** y **Elegir otro archivo…** para una copia que te hayan pasado. Antes de confirmar ves lado a lado lo que tienes **ahora** y lo que hay **en la copia** (productos, ventas y última venta), con un aviso si la copia tiene menos. Antes de sustituir tus datos se guarda una copia de los actuales por si te equivocas.

### Instalación nueva o cambio de móvil
Al abrir la app por primera vez sin datos aparece **¿Tienes una copia de este móvil?**: restaura la más reciente de un toque, elige otro archivo, restaura desde Google Drive o empieza desde cero.

### Google Drive (versión de Google Play)
Solo está en la versión de Google Play; la de GitHub guarda las copias en `Documentos/KeepInventory`. Conecta tu cuenta de Google en la sección **Google Drive**. Al usar **Hacer copia de seguridad**, la copia local también se sube a una carpeta oculta y privada de la app (no ve el resto de tu Drive); cada subida **sobrescribe la anterior**. Si no hay conexión, solo se guarda la copia local y se avisa. También puedes restaurar la copia de Drive desde **Restaurar copia**. Verás lo que lleva **antes de descargarla** (si la subiste con una versión antigua de la app, después).


### Más información
- Se pueden restaurar copias de **versiones anteriores** de la app (se actualizan solas); las de una versión más nueva se rechazan sin cambiar nada.
- Antes de restaurar, la copia se **comprueba a fondo**: si está dañada o incompleta se rechaza y tus datos no cambian. Si aun así la copia restaurada no arranca, la app **vuelve sola a tus datos de antes** y te avisa. Y si la app no puede abrir tus datos, la pantalla de error ofrece **Volver a una copia anterior** del móvil.
- Si una copia está **dañada**, puedes pulsar **Intentar recuperar**: la app salva en una copia nueva todo lo que se pueda leer (sin tocar el archivo original), te dice cuánto ha recuperado («23 de 25 productos · 140 de 143 ventas») y decides si restaurarlo.
- **Borrar la base de datos** (en la *Zona peligrosa*) no borra las copias del móvil ni la de Drive, y ofrece hacer una copia antes.
- En tablet la pantalla se organiza en dos columnas: la tarjeta de estado y copia manual a la izquierda; copia diaria, restauración y conexión con Google Drive a la derecha. El QR queda arriba y la zona peligrosa al final.

---

## 🛠️ Desarrollo

**Stack:** Flutter · Dart · SQLite (`sqflite`) · `shelf` (servidor de sincronización local) · Kotlin (canal nativo del hotspot).

```bash
git clone https://github.com/nesherben/KeepInventory.git
cd KeepInventory
flutter pub get
flutter run            # con un móvil Android conectado o un emulador
flutter test           # tests unitarios
flutter build apk --release --flavor github      # APK de GitHub Releases
```


**Estructura** (capas limpias por funcionalidad):

```
lib/                         # Código de la aplicación
├── core/                     # Infraestructura y componentes compartidos
│   ├── database/             # Base de datos SQLite, esquema y migraciones
│   ├── localization/         # Utilidades comunes de localización
│   ├── services/             # Servicios de aplicación
│   ├── shared_widgets/       # Widgets compartidos
│   ├── theme/                # Tema y estilos
│   └── utils/                # Utilidades generales
├── features/                 # Funcionalidades organizadas por módulo
│   ├── dashboard/            # Inicio y resumen
│   ├── inventory/            # Productos e inventario
│   ├── packs/                # Packs de productos
│   ├── promotions/           # Promociones y combos
│   ├── sales/                # Ventas, caja y devoluciones
│   ├── sync/                 # Copias de seguridad y sincronización
│   └── tutorial/             # Tutorial de bienvenida
└── l10n/                     # Traducciones y archivos ARB
```

Cada módulo de `features/` se organiza en `domain/` (entidades y lógica), `data/` (modelos, datasources y repositorios) y `presentation/` (pantallas y widgets).

- **Cambios de esquema:** sube la versión en `database_helper.dart`, añade la migración en `database_migration_runner.dart` y actualiza `database_schema_creator.dart`.
- **CI:** cada push a `main` pasa el análisis y los tests y compila un APK de prueba (GitHub Actions). Las releases se compilan en local y se publican en GitHub Releases.

---

## 🌍 Idiomas

La app sigue el idioma del móvil: español (`lib/l10n/app_es.arb`) e inglés (`lib/l10n/app_en.arb`), mirando los idiomas preferidos del móvil por orden. Si ninguno está traducido, se muestra en inglés. Para añadir o cambiar textos, edita el catálogo ARB correspondiente y ejecuta `flutter gen-l10n` para regenerar la API de traducciones.

---

## 🐞 Informar de un problema

Cuéntalo en las [incidencias del repositorio](https://github.com/nesherben/KeepInventory/issues) (también desde el botón **Informar**, al final del menú lateral). Hace falta una cuenta de GitHub, y lo que escribas es público: no incluyas datos de tu negocio.

---

## ☕ Donaciones

Si la app te resulta útil, puedes invitarme a un café ☕ (también desde el botón al final del menú lateral de la app).

www.paypal.me/nestor8299

---

<div align="center">

Hecho con ❤️ por **Néstor Hernández** · [Licencia personalizada (no open source OSI)](LICENSE)

</div>
