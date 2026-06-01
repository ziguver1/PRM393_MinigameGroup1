import 'package:flutter/material.dart';
import '../services/audio_service.dart';

class GameButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final Color baseColor;
  final bool isSecondary;
  final bool isLoading;

  const GameButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.baseColor = const Color(0xFF4CAF50), // Default Grass Green
    this.isSecondary = false,
    this.isLoading = false,
  });

  @override
  State<GameButton> createState() => _GameButtonState();
}

class _GameButtonState extends State<GameButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final isEnabled = widget.onPressed != null && !widget.isLoading;

    Color faceColor;
    Color shadowColor;

    if (!isEnabled) {
      faceColor = Colors.grey.shade600;
      shadowColor = Colors.grey.shade800;
    } else {
      if (widget.isSecondary) {
        faceColor = const Color(0xFF8D6E63); // Wooden Brown Face
        shadowColor = const Color(0xFF4E342E); // Dark Wood Shadow
      } else {
        faceColor = widget.baseColor;
        // Darken the base color by 15% for the 3D block depth effect
        try {
          final hsl = HSLColor.fromColor(widget.baseColor);
          shadowColor = hsl.withLightness((hsl.lightness - 0.15).clamp(0.0, 1.0)).toColor();
        } catch (_) {
          shadowColor = widget.baseColor.withOpacity(0.8);
        }
      }
    }

    return GestureDetector(
      onTapDown: isEnabled ? (_) => setState(() => _isPressed = true) : null,
      onTapUp: isEnabled ? (_) => setState(() => _isPressed = false) : null,
      onTapCancel: isEnabled ? () => setState(() => _isPressed = false) : null,
      onTap: isEnabled ? () {
        AudioService().playClick();
        widget.onPressed?.call();
      } : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 60),
        margin: EdgeInsets.only(
          top: _isPressed ? 6.0 : 0.0,
          bottom: _isPressed ? 0.0 : 6.0,
        ),
        height: 50,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: faceColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: shadowColor.withOpacity(0.5),
            width: 1.5,
          ),
          boxShadow: _isPressed
              ? []
              : [
                  BoxShadow(
                    color: shadowColor,
                    offset: const Offset(0, 6), // 3D depth block shadow
                  ),
                ],
        ),
        child: widget.isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.0,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Text(
                widget.text,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w900, // Chunky farm style font
                  letterSpacing: 1.5,
                  shadows: [
                    Shadow(
                      color: Colors.black45,
                      offset: Offset(0, 1.5),
                      blurRadius: 1.5,
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
