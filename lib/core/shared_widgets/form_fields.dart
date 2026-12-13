import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:keepinventory/l10n/app_localizations_ext.dart';

import '../services/feedback_service.dart';
import '../utils/app_numbers.dart';

/// Símbolo («€», «%») siempre visible al final del campo (CORE-031).
/// `suffixText` solo se pinta con el campo enfocado o con valor.
extension FieldSymbol on InputDecoration {
  InputDecoration withSymbol(String symbol) => copyWith(
    suffixIcon: _FieldSymbolText(symbol),
    suffixIconConstraints: const BoxConstraints(),
  );
}

class _FieldSymbolText extends StatelessWidget {
  const _FieldSymbolText(this.symbol);

  final String symbol;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(start: 4, end: 14),
    child: Text(
      symbol,
      style: TextStyle(
        fontSize: 16,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    ),
  );
}

/// Campo de unidades con − y + al final (CORE-031). Se puede escribir a mano;
/// los botones avisan por el mismo [onChanged] que el teclado.
class UnitsFormField extends StatefulWidget {
  const UnitsFormField({
    super.key,
    required this.label,
    this.controller,
    this.initialValue = '',
    this.min = 0,
    this.textInputAction,
    this.validator,
    this.onChanged,
    this.onSaved,
    this.onFieldSubmitted,
  });

  final String label;

  /// Si es nulo se usa uno propio que empieza en [initialValue].
  final TextEditingController? controller;
  final String initialValue;

  /// Valor más bajo al que llega el botón −.
  final int min;
  final TextInputAction? textInputAction;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final FormFieldSetter<String>? onSaved;
  final ValueChanged<String>? onFieldSubmitted;

  @override
  State<UnitsFormField> createState() => _UnitsFormFieldState();
}

class _UnitsFormFieldState extends State<UnitsFormField>
    with SingleTickerProviderStateMixin {
  TextEditingController? _own;
  TextEditingController get _controller =>
      widget.controller ??
      (_own ??= TextEditingController(text: widget.initialValue));

  // Sacudida al pulsar un botón en su límite, como en QuantityStepper
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
  );

  @override
  void dispose() {
    _shake.dispose();
    _own?.dispose();
    super.dispose();
  }

  /// Valor tras sumar [delta], o null si no se puede: en el límite o con un
  /// texto no válido, que se deja como está para que se vea el error.
  int? _next(String text, int delta) {
    final empty = text.trim().isEmpty;
    final current = empty ? 0 : AppNumbers.parseInt(text);
    if (current == null || (empty && delta < 0)) return null;
    // Desde vacío o por debajo del mínimo, + lleva al mínimo
    final next = delta > 0
        ? math.max(current + delta, widget.min)
        : current + delta;
    return next < widget.min || next > AppNumbers.maxInteger ? null : next;
  }

  void _press(int delta) {
    final next = _next(_controller.text, delta);
    if (next == null) {
      FeedbackService.limit();
      if (!MediaQuery.disableAnimationsOf(context)) _shake.forward(from: 0);
      return;
    }
    FeedbackService.tap();
    final text = '$next';
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    widget.onChanged?.call(text);
  }

  Widget _button(IconData icon, String name, int delta) {
    final colors = Theme.of(context).colorScheme;
    final enabled = _next(_controller.text, delta) != null;
    return Semantics(
      button: true,
      // Con el nombre del campo, para TalkBack
      label: '$name, ${widget.label}',
      enabled: enabled,
      onTap: enabled ? () => _press(delta) : null,
      excludeSemantics: true,
      child: InkWell(
        // El foco (y el teclado) se quedan donde estaban
        canRequestFocus: false,
        onTap: () => _press(delta),
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 40,
          height: 48,
          child: Icon(
            icon,
            size: 20,
            color: enabled
                ? colors.primary
                : colors.onSurfaceVariant.withValues(alpha: 0.4),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _shake,
    builder: (context, child) => Transform.translate(
      offset: Offset(
        math.sin(_shake.value * math.pi * 6) * 4 * (1 - _shake.value),
        0,
      ),
      child: child,
    ),
    child: TextFormField(
      controller: _controller,
      textInputAction: widget.textInputAction,
      keyboardType: TextInputType.number,
      inputFormatters: AppNumbers.integerInputFormatters,
      decoration: InputDecoration(
        labelText: widget.label,
        errorMaxLines: 3,
        suffixIconConstraints: const BoxConstraints(),
        suffixIcon: ListenableBuilder(
          listenable: _controller,
          builder: (context, _) => Padding(
            padding: const EdgeInsetsDirectional.only(end: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _button(Icons.remove, context.l10n.decreaseOneTooltip, -1),
                _button(Icons.add, context.l10n.increaseOneTooltip, 1),
              ],
            ),
          ),
        ),
      ),
      validator: widget.validator,
      onChanged: widget.onChanged,
      onSaved: widget.onSaved,
      onFieldSubmitted: widget.onFieldSubmitted,
    ),
  );
}
