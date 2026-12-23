import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/features/sales/domain/sale.dart';
import 'package:keepinventory/features/sales/presentation/sale_history_group.dart';
import 'package:keepinventory/features/sales/presentation/widgets/payment_method_widgets.dart';
import 'package:keepinventory/features/sales/presentation/widgets/sale_history_group_card.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('group card forwards fair and refund actions', (tester) async {
    const locale = Locale('es');
    final localizations = await AppLocalizations.delegate.load(locale);
    final sale = Sale(
      id: 8,
      date: DateTime(2026, 10, 2, 14, 5),
      totalAmount: 10,
      fairName: 'Autumn Fair',
      items: [
        SaleItem(
          productId: 1,
          productName: 'Taza',
          quantity: 2,
          historicalPrice: 4,
          originalPrice: 5,
        ),
      ],
    );
    final group = SaleHistoryGroup(
      key: 'fair:Autumn Fair',
      datePrefix: '2026-10-02',
      sales: [sale],
    );
    String? assignedDate;
    String? assignedFair;
    Sale? refundedSale;
    Sale? toggledSale;
    Sale? paidSale;
    Sale? fairSale;

    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SaleHistoryGroupCard(
            group: group,
            onAssignFair: (date, fair) {
              assignedDate = date;
              assignedFair = fair;
            },
            onRefund: (sale) => refundedSale = sale,
            onToggleHidden: (sale) => toggledSale = sale,
            onChangePayment: (sale) => paidSale = sale,
            onChangeFair: (sale) => fairSale = sale,
            onExport: (_) {},
          ),
        ),
      ),
    );

    expect(find.text(group.label), findsOneWidget);
    expect(find.textContaining('02/10'), findsOneWidget);
    await tester.tap(find.text(localizations.changeFair));
    await tester.pump();
    expect(assignedDate, '2026-10-02');
    expect(assignedFair, 'Autumn Fair');

    await tester.tap(find.text(localizations.ticketTitle('8')));
    await tester.pumpAndSettle();
    final originalPriceFinder = find.byWidgetPredicate(
      (widget) =>
          widget is Text &&
          widget.data?.contains('10,00') == true &&
          widget.style?.decoration == TextDecoration.lineThrough,
    );
    expect(originalPriceFinder, findsOneWidget);
    final originalPrice = tester.widget<Text>(originalPriceFinder);
    expect(
      originalPrice.style?.color,
      // El rojo se reserva a borrar: el precio tachado va neutro
      Theme.of(tester.element(originalPriceFinder))
          .colorScheme
          .onSurfaceVariant,
    );
    await tester.tap(find.text(localizations.refund));
    await tester.pump();
    expect(refundedSale, sale);
    await tester.tap(find.text(localizations.historyHideTicket));
    await tester.pump();
    expect(toggledSale, sale);

    // Toda la fila responde, también el texto «Pagado con»
    await tester.tap(find.text(localizations.ticketPaidWith));
    await tester.pump();
    expect(paidSale, sale);

    // La feria del ticket (SALES-028)
    await tester.tap(find.text(localizations.ticketFair));
    await tester.pump();
    expect(fairSale, sale);
  });

  testWidgets('shows the manual discount label on a discounted line', (
    tester,
  ) async {
    const locale = Locale('es');
    final localizations = await AppLocalizations.delegate.load(locale);
    final sale = Sale(
      id: 9,
      date: DateTime(2026, 10, 2, 14, 5),
      totalAmount: 9,
      items: [
        SaleItem(
          productId: 1,
          productName: 'Camiseta',
          quantity: 1,
          historicalPrice: 9,
          originalPrice: 10,
          manualDiscountType: ManualDiscountType.percent,
          manualDiscountValue: 10,
        ),
      ],
    );
    final group = SaleHistoryGroup(
      key: 'day:2026-10-02',
      datePrefix: '2026-10-02',
      sales: [sale],
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: SaleHistoryGroupCard(
              group: group,
              onAssignFair: (_, _) {},
              onRefund: (_) {},
              onToggleHidden: (_) {},
              onChangePayment: (_) {},
              onChangeFair: (_) {},
              onExport: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text(localizations.ticketTitle('9')));
    await tester.pumpAndSettle();

    expect(find.text(localizations.lineDiscountTag('−10 %')), findsOneWidget);
    expect(find.text(localizations.discountApplied), findsNothing);
  });
  testWidgets(
    'a fully refunded ticket shows its payment but cannot change it',
    (tester) async {
      const locale = Locale('es');
      final localizations = await AppLocalizations.delegate.load(locale);
      final date = DateTime(2026, 10, 2, 14, 5);
      var changes = 0;
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SaleTicketDetail(
              sale: Sale(
                id: 4,
                date: date,
                totalAmount: 0,
                items: const [],
                refunds: [
                  SaleRefund(date: date, amount: 5, summary: '1× Taza'),
                ],
              ),
              onRefund: () {},
              onToggleHidden: () {},
              onChangePayment: () => changes++,
              onChangeFair: () {},
            ),
          ),
        ),
      );

      // La feria sí se puede cambiar; el pago no
      expect(
        find.descendant(
          of: find.byType(PaymentMethodBadge),
          matching: find.byIcon(Icons.arrow_drop_down),
        ),
        findsNothing,
      );
      expect(find.text(localizations.ticketNoFair), findsOneWidget);
      await tester.tap(
        find.text(localizations.ticketPaidWith),
        warnIfMissed: false,
      );
      expect(changes, 0);
    },
  );

  testWidgets('a group follows the screen and reports taps', (tester) async {
    const locale = Locale('es');
    final localizations = await AppLocalizations.delegate.load(locale);
    final group = SaleHistoryGroup(
      key: 'day:02/10/2026',
      datePrefix: '2026-10-02',
      sales: [
        Sale(
          id: 5,
          date: DateTime(2026, 10, 2, 14, 5),
          totalAmount: 10,
          items: const [],
        ),
      ],
    );
    final changes = <bool>[];
    Future<void> pump(bool expanded) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: SaleHistoryGroupCard(
                group: group,
                expanded: expanded,
                onExpandedChanged: changes.add,
                onAssignFair: (_, _) {},
                onRefund: (_) {},
                onToggleHidden: (_) {},
                onChangePayment: (_) {},
                onChangeFair: (_) {},
                onExport: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    final ticket = find.text(localizations.ticketTitle('5'));
    // Plegado: cabecera con su total, sin tickets
    await pump(false);
    expect(find.text(group.label), findsOneWidget);
    expect(find.textContaining('10,00'), findsWidgets);
    expect(ticket, findsNothing);

    await tester.tap(find.text(group.label));
    await tester.pumpAndSettle();
    expect(ticket, findsOneWidget);
    expect(changes, [true]);

    // La pantalla lo pliega y lo abre (p. ej. al buscar) sin avisar de vuelta
    await pump(true);
    await pump(false);
    expect(ticket, findsNothing);
    await pump(true);
    expect(ticket, findsOneWidget);
    expect(changes, [true]);
  });

  testWidgets('hidden tickets count in the total and are tagged', (
    tester,
  ) async {
    const locale = Locale('es');
    final localizations = await AppLocalizations.delegate.load(locale);
    Sale sale(int id, {bool hidden = false}) => Sale(
      id: id,
      date: DateTime(2026, 10, 2, 14, 5),
      totalAmount: 10,
      hidden: hidden,
      items: [
        SaleItem(
          productId: id,
          productName: 'Taza',
          quantity: 1,
          historicalPrice: 10,
        ),
      ],
    );
    final visible = sale(1);
    final hidden = sale(2, hidden: true);

    Future<void> pump(SaleHistoryGroup group) => tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: SaleHistoryGroupCard(
              group: group,
              onAssignFair: (_, _) {},
              onRefund: (_) {},
              onToggleHidden: (_) {},
              onChangePayment: (_) {},
              onChangeFair: (_) {},
              onExport: (_) {},
            ),
          ),
        ),
      ),
    );

    // Oculto escondido: no se ve, pero cuenta en el total y se avisa
    await pump(
      SaleHistoryGroup(
        key: 'day:02/10/2026',
        datePrefix: '2026-10-02',
        sales: [visible],
        allSales: [visible, hidden],
      ),
    );
    expect(
      find.textContaining(localizations.historyGroupIncludesHidden(1)),
      findsOneWidget,
    );
    expect(find.textContaining('20,00'), findsWidgets);
    expect(find.text(localizations.ticketTitle('2')), findsNothing);

    // Con los ocultos visibles: etiqueta «Oculto» y botón «Mostrar»
    await pump(
      SaleHistoryGroup(
        key: 'day:02/10/2026',
        datePrefix: '2026-10-02',
        sales: [visible, hidden],
      ),
    );
    expect(find.text(localizations.historyHiddenLabel), findsOneWidget);
    await tester.tap(find.text(localizations.ticketTitle('2')));
    await tester.pumpAndSettle();
    expect(find.text(localizations.historyShowTicket), findsOneWidget);
  });
}
