import 'package:flutter/material.dart';

class NeoColors {
  static const background = Color(0xFFFFFBF0);
  static const primary    = Color(0xFF6C47FF);
  static const secondary  = Color(0xFFFFD93D);
  static const accent     = Color(0xFFFF6B6B);
  static const success    = Color(0xFF6BCB77);
  static const surface    = Color(0xFFFFFFFF);
  static const black      = Color(0xFF000000);
  static const textDark   = Color(0xFF1A1A1A);
  static const textMuted  = Color(0xFF555555);
}

class NeoBox extends StatelessWidget {
  final Widget child;
  final Color color;
  final EdgeInsetsGeometry? padding;
  final double borderWidth;
  final double shadowOffset;
  final Color shadowColor;
  final double borderRadius;
  final VoidCallback? onTap;

  const NeoBox({
    super.key,
    required this.child,
    this.color = NeoColors.surface,
    this.padding = const EdgeInsets.all(16),
    this.borderWidth = 2.5,
    this.shadowOffset = 4,
    this.shadowColor = NeoColors.black,
    this.borderRadius = 8,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final box = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: NeoColors.black, width: borderWidth),
        boxShadow: [
          BoxShadow(
            color: shadowColor,
            offset: Offset(shadowOffset, shadowOffset),
            blurRadius: 0, // solid shadow, no blur
          ),
        ],
      ),
      child: child,
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: box,
      );
    }
    return box;
  }
}

class NeoButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final Color textColor;
  final IconData? icon;
  final bool isLoading;
  final double width;

  const NeoButton({
    super.key,
    required this.label,
    this.onPressed,
    this.color = NeoColors.primary,
    this.textColor = Colors.white,
    this.icon,
    this.isLoading = false,
    this.width = double.infinity,
  });

  @override
  State<NeoButton> createState() => _NeoButtonState();
}

class _NeoButtonState extends State<NeoButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final disabled = widget.onPressed == null && !widget.isLoading;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        if (!disabled && !widget.isLoading) widget.onPressed?.call();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        width: widget.width,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
        transform: _pressed
            ? Matrix4.translationValues(3, 3, 0)
            : Matrix4.identity(),
        decoration: BoxDecoration(
          color: disabled
              ? Colors.grey.shade300
              : (_pressed ? widget.color.withOpacity(0.85) : widget.color),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: NeoColors.black, width: 2.5),
          boxShadow: _pressed
              ? []
              : [
                  const BoxShadow(
                    color: NeoColors.black,
                    offset: Offset(4, 4),
                    blurRadius: 0,
                  ),
                ],
        ),
        child: widget.isLoading
            ? const Center(
                child: SizedBox(
                  height: 20, width: 20,
                  child: CircularProgressIndicator(
                      strokeWidth: 2.5, color: Colors.white),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (widget.icon != null) ...[
                    Icon(widget.icon, color: widget.textColor, size: 18),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    widget.label,
                    style: TextStyle(
                      color: widget.textColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class NeoTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final bool obscureText;
  final TextInputType? keyboardType;
  final Widget? suffixIcon;
  final int maxLines;

  const NeoTextField({
    super.key,
    required this.controller,
    required this.label,
    this.obscureText = false,
    this.keyboardType,
    this.suffixIcon,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: NeoColors.textDark)),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: NeoColors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: NeoColors.black, width: 2.5),
            boxShadow: const [
              BoxShadow(
                  color: NeoColors.black, offset: Offset(3, 3), blurRadius: 0)
            ],
          ),
          child: TextField(
            controller: controller,
            obscureText: obscureText,
            keyboardType: keyboardType,
            maxLines: maxLines,
            decoration: InputDecoration(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              border: InputBorder.none,
              suffixIcon: suffixIcon,
            ),
          ),
        ),
      ],
    );
  }
}

// AppBar neobrutalism
PreferredSizeWidget neoAppBar(String title,
    {List<Widget>? actions, bool showBack = true}) {
  return AppBar(
    title: Text(title,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
    backgroundColor: NeoColors.secondary,
    foregroundColor: NeoColors.black,
    elevation: 0,
    actions: actions,
    bottom: PreferredSize(
      preferredSize: const Size.fromHeight(3),
      child: Container(height: 3, color: NeoColors.black),
    ),
  );
}
