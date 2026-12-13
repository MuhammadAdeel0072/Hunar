import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_colors.dart';

class RouteBackButton extends StatelessWidget {
  const RouteBackButton({super.key, required this.fallbackLocation});

  final String fallbackLocation;

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: 'Go back',
        icon: const Icon(Icons.arrow_back),
        onPressed: () {
          final router = GoRouter.maybeOf(context);
          if (router == null) {
            Navigator.of(context).maybePop();
          } else if (router.canPop()) {
            router.pop();
          } else {
            router.go(fallbackLocation);
          }
        },
      );
}

/// Full-width green button (min touch target 48 dp, SRS MOB-32).
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, required this.label, this.onPressed, this.trailing, this.loading = false, this.color});
  final String label; final VoidCallback? onPressed; final IconData? trailing; final bool loading; final Color? color;
  @override
  Widget build(BuildContext context) => SizedBox(
        height: 54, width: double.infinity,
        child: FilledButton(
          style: FilledButton.styleFrom(backgroundColor: color ?? AppColors.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
          onPressed: loading ? null : onPressed,
          child: loading
              ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
              : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                  if (trailing != null) ...[const SizedBox(width: 10), Icon(trailing, size: 20)],
                ]),
        ),
      );
}

class OutlineButtonX extends StatelessWidget {
  const OutlineButtonX({super.key, required this.label, this.onPressed, this.icon});
  final String label; final VoidCallback? onPressed; final IconData? icon;
  @override
  Widget build(BuildContext context) => SizedBox(
        height: 54, width: double.infinity,
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(foregroundColor: AppColors.primary, side: const BorderSide(color: AppColors.primary, width: 1.5), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
          onPressed: onPressed,
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
            Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          ]),
        ),
      );
}

class AppField extends StatefulWidget {
  const AppField({super.key, required this.controller, required this.hint, this.icon, this.password = false, this.phone = false, this.keyboard, this.validator, this.maxLines = 1});
  final TextEditingController controller; final String hint; final IconData? icon;
  final bool password, phone; final TextInputType? keyboard; final String? Function(String?)? validator; final int maxLines;
  @override
  State<AppField> createState() => _AppFieldState();
}

class _AppFieldState extends State<AppField> {
  bool _hide = true;
  @override
  Widget build(BuildContext context) => TextFormField(
        controller: widget.controller, validator: widget.validator, maxLines: widget.password ? 1 : widget.maxLines,
        obscureText: widget.password && _hide,
        keyboardType: widget.keyboard ?? (widget.phone ? TextInputType.phone : null),
        decoration: InputDecoration(
          hintText: widget.hint,
          prefixIcon: widget.phone
              ? const Padding(padding: EdgeInsets.only(left: 14, right: 10), child: Center(widthFactor: 1, child: Text('+92', style: TextStyle(fontWeight: FontWeight.w600))))
              : (widget.icon == null ? null : Icon(widget.icon, color: AppColors.textSecondary)),
          suffixIcon: widget.password ? IconButton(icon: Icon(_hide ? Icons.visibility_outlined : Icons.visibility_off_outlined), onPressed: () => setState(() => _hide = !_hide)) : null,
        ),
      );
}

class SelectChip extends StatelessWidget {
  const SelectChip({super.key, required this.label, required this.selected, required this.onTap});
  final String label; final bool selected; final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.white, borderRadius: BorderRadius.circular(18),
            border: Border.all(color: selected ? AppColors.primary : const Color(0xFFD1D5DB)),
          ),
          child: Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: selected ? Colors.white : const Color(0xFF374151))),
        ),
      );
}

class StepBar extends StatelessWidget {
  const StepBar({super.key, required this.current, required this.total});
  final int current, total;
  @override
  Widget build(BuildContext context) => Row(children: [
        for (var i = 0; i < total; i++) Expanded(child: Container(height: 5, margin: const EdgeInsets.only(right: 6), decoration: BoxDecoration(color: i < current ? AppColors.primary : AppColors.border, borderRadius: BorderRadius.circular(3)))),
      ]);
}

class BottomBarButton extends StatelessWidget {
  const BottomBarButton({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: AppColors.border))),
          child: child,
        ),
      );
}

String pkr(num v) => 'Rs. ${v.toStringAsFixed(0).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',')}';
