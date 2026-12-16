import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_colors.dart';

/// Visible back arrow for every pushed screen (v5.1.5). Pops when a
/// back stack exists; otherwise goes to [fallback] so the user is
/// never stuck on a sub-screen (bottom-nav `go` clears the stack).
class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, this.fallback = '/home'});
  final String fallback;
  @override
  Widget build(BuildContext context) => IconButton(
        icon: const Icon(Icons.arrow_back),
        tooltip: 'Back',
        onPressed: () {
          try {
            if (context.canPop()) {
              context.pop();
              return;
            }
          } catch (_) {
            // No GoRouter in this subtree (tests/previews).
          }
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          } else {
            try {
              context.go(fallback);
            } catch (_) {}
          }
        },
      );
}

/// Full-width green button (min touch target 48 dp, SRS MOB-32).
class PrimaryButton extends StatelessWidget {
  const PrimaryButton(
      {super.key,
      required this.label,
      this.onPressed,
      this.trailing,
      this.loading = false,
      this.color});
  final String label;
  final VoidCallback? onPressed;
  final IconData? trailing;
  final bool loading;
  final Color? color;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
        // Grows with large text instead of clipping the label.
        constraints:
            const BoxConstraints(minHeight: 54, minWidth: double.infinity),
        child: FilledButton(
          style: FilledButton.styleFrom(
              backgroundColor: color ?? AppColors.primary,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14))),
          onPressed: loading ? null : onPressed,
          child: loading
              ? const SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(
                      strokeWidth: 2.5, color: Colors.white))
              : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Flexible(
                      child: Text(label,
                          maxLines: 2,
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w600))),
                  if (trailing != null) ...[
                    const SizedBox(width: 10),
                    Icon(trailing, size: 20)
                  ],
                ]),
        ),
      );
}

class OutlineButtonX extends StatelessWidget {
  const OutlineButtonX(
      {super.key, required this.label, this.onPressed, this.icon});
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
        // Grows with large text instead of clipping the label.
        constraints:
            const BoxConstraints(minHeight: 54, minWidth: double.infinity),
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              side: const BorderSide(color: AppColors.primary, width: 1.5),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14))),
          onPressed: onPressed,
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            if (icon != null) ...[
              Icon(icon, size: 20),
              const SizedBox(width: 8)
            ],
            Flexible(
                child: Text(label,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w600))),
          ]),
        ),
      );
}

class AppField extends StatefulWidget {
  const AppField(
      {super.key,
      required this.controller,
      required this.hint,
      this.icon,
      this.password = false,
      this.phone = false,
      this.keyboard,
      this.validator,
      this.maxLines = 1,
      this.autovalidateMode = AutovalidateMode.onUserInteraction,
      this.inputFormatters,
      this.autofillHints,
      this.textInputAction,
      this.label,
      this.onChanged});
  final TextEditingController controller;
  final String hint;

  /// Stays visible after typing, unlike [hint].
  final String? label;
  final IconData? icon;
  final bool password, phone;
  final TextInputType? keyboard;
  final String? Function(String?)? validator;
  final int maxLines;
  final AutovalidateMode autovalidateMode;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  @override
  State<AppField> createState() => _AppFieldState();
}

class _AppFieldState extends State<AppField> {
  bool _hide = true;
  @override
  Widget build(BuildContext context) => TextFormField(
        controller: widget.controller,
        validator: widget.validator,
        autovalidateMode: widget.autovalidateMode,
        inputFormatters: widget.inputFormatters,
        autofillHints: widget.autofillHints,
        onChanged: widget.onChanged,
        maxLines: widget.password ? 1 : widget.maxLines,
        obscureText: widget.password && _hide,
        keyboardType:
            widget.keyboard ?? (widget.phone ? TextInputType.phone : null),
        textInputAction: widget.textInputAction ??
            (widget.maxLines > 1
                ? TextInputAction.newline
                : TextInputAction.next),
        style: const TextStyle(fontSize: 15, color: AppColors.text),
        decoration: InputDecoration(
          labelText: widget.label,
          hintText: widget.hint,
          errorMaxLines: 3,
          prefixIcon: widget.phone
              ? const Padding(
                  padding: EdgeInsets.only(left: 14, right: 10),
                  child: Center(
                      widthFactor: 1,
                      child: Text('+92',
                          style: TextStyle(fontWeight: FontWeight.w600))))
              : (widget.icon == null
                  ? null
                  : Icon(widget.icon, color: AppColors.textSecondary)),
          suffixIcon: widget.password
              ? IconButton(
                  tooltip: _hide ? 'Show password' : 'Hide password',
                  icon: Icon(_hide
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined),
                  onPressed: () => setState(() => _hide = !_hide))
              : null,
        ),
      );
}

class SelectChip extends StatelessWidget {
  const SelectChip(
      {super.key,
      required this.label,
      required this.selected,
      required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: selected,
        label: label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: selected ? AppColors.primary : Colors.white,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                  color: selected ? AppColors.primary : AppColors.borderStrong),
            ),
            // Only as wide as its label, so options share a row.
            child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Text(label,
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: selected ? Colors.white : AppColors.text))),
          ),
        ),
      );
}

class StepBar extends StatelessWidget {
  const StepBar({super.key, required this.current, required this.total});
  final int current, total;
  @override
  Widget build(BuildContext context) => Row(children: [
        for (var i = 0; i < total; i++)
          Expanded(
              child: Container(
                  height: 5,
                  margin: const EdgeInsets.only(right: 6),
                  decoration: BoxDecoration(
                      color: i < current ? AppColors.primary : AppColors.border,
                      borderRadius: BorderRadius.circular(3)))),
      ]);
}

class BottomBarButton extends StatelessWidget {
  const BottomBarButton({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: AppColors.border)),
              boxShadow: [
                BoxShadow(
                    color: Color(0x14000000),
                    blurRadius: 12,
                    offset: Offset(0, -3))
              ]),
          child: child,
        ),
      );
}

String pkr(num v) =>
    'Rs. ${v.toStringAsFixed(0).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',')}';

/// Two-option choice cards (e.g. verify by e-mail / by mobile number).
/// Stacks labels so both options stay readable at 360 px.
class MethodChoice extends StatelessWidget {
  const MethodChoice({
    super.key,
    required this.selected,
    required this.onChanged,
    required this.options,
  });

  /// Index of the selected option.
  final int selected;
  final void Function(int index) onChanged;

  /// (icon, label, sublabel) per option; exactly two.
  final List<(IconData, String, String)> options;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < options.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: Semantics(
                  button: true,
                  selected: selected == i,
                  label: options[i].$2,
                  child: InkWell(
                    onTap: () => onChanged(i),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 104),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 14),
                      decoration: BoxDecoration(
                        color: selected == i ? AppColors.tint : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color: selected == i
                                ? AppColors.primary
                                : AppColors.border,
                            width: selected == i ? 2 : 1),
                      ),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Icon(options[i].$1,
                            color: selected == i
                                ? AppColors.primary
                                : AppColors.textSecondary),
                        const SizedBox(height: 6),
                        Text(options[i].$2,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: selected == i
                                    ? AppColors.primaryPressed
                                    : AppColors.textSecondary)),
                        Text(options[i].$3,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.textSecondary)),
                      ]),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      );
}

/// Manual price entry with − / + steppers, shared by every bidding
/// price input (worker offer, edit bid, customer counter-offer and
/// the customer's proposed request price). The user can always type
/// the amount directly; the buttons adjust it by [step].
class PriceStepperField extends StatelessWidget {
  const PriceStepperField({
    super.key,
    required this.controller,
    this.label = 'Your price (Rs.)',
    this.step = 50,
    this.min = 1,
    this.max = 100000000,
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final int step;
  final int min;
  final int max;
  final ValueChanged<int?>? onChanged;

  static int? parse(String text) =>
      int.tryParse(text.replaceAll(RegExp(r'[^0-9]'), ''));

  String? _validate(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'Enter a price.';
    final price = parse(text);
    if (price == null) return 'Enter a valid whole-number price.';
    if (price < min) return 'Price must be more than Rs. 0.';
    if (price > max) return 'Price is too high.';
    return null;
  }

  void _adjust(int delta) {
    final current = parse(controller.text) ?? 0;
    var next = current + delta;
    if (next < min) next = current > step ? step : current;
    if (next > max) next = max;
    if (next <= 0) next = step;
    controller.text = '$next';
    controller.selection =
        TextSelection.collapsed(offset: controller.text.length);
    onChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) => TextFormField(
        controller: controller,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.done,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        validator: _validate,
        onChanged: (v) => onChanged?.call(parse(v)),
        decoration: InputDecoration(
          labelText: label,
          prefixText: 'Rs. ',
          errorMaxLines: 2,
          suffixIcon: Row(mainAxisSize: MainAxisSize.min, children: [
            IconButton(
              key: const ValueKey('price-decrement'),
              tooltip: 'Decrease price by Rs. $step',
              icon: const Icon(Icons.remove),
              onPressed: () => _adjust(-step),
            ),
            IconButton(
              key: const ValueKey('price-increment'),
              tooltip: 'Increase price by Rs. $step',
              icon: const Icon(Icons.add),
              onPressed: () => _adjust(step),
            ),
          ]),
        ),
      );
}
