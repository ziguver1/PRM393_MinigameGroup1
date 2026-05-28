import 'dart:math';
import 'package:flutter/material.dart';

class CowWidget extends StatelessWidget {
  final int racerId;
  final Color racerColor;
  final bool isRunning;
  final int wobbleTick;
  final String? activeEffect; // 'sprint', 'stumble', or null

  const CowWidget({
    super.key,
    required this.racerId,
    required this.racerColor,
    required this.isRunning,
    required this.wobbleTick,
    this.activeEffect,
  });

  @override
  Widget build(BuildContext context) {
    // 1. Determine cow colors based on ID to make each cow unique
    Color bodyColor;
    Color spotColor;
    Color snoutColor = const Color(0xFFFF8A80); // Classic pink snout
    bool hasHump = false;
    double hornHeight = 3.0;
    Color hornColor = Colors.grey.shade400;

    switch (racerId) {
      case 1: // Milky Daisy (Dairy Cow)
        bodyColor = const Color(0xFFECEFF1);
        spotColor = const Color(0xFF37474F);
        break;
      case 2: // Golden Horn (Amber Ox)
        bodyColor = const Color(0xFFFFA000);
        spotColor = const Color(0xFFFFD54F);
        hornHeight = 5.0; // Taller horns
        hornColor = const Color(0xFFFFC107);
        break;
      case 3: // Muddy Buffalo (Water Buffalo)
        bodyColor = const Color(0xFF546E7A);
        spotColor = const Color(0xFF263238);
        hornColor = const Color(0xFF37474F);
        break;
      case 4: // Bison Blazer (Brown Bison)
        bodyColor = const Color(0xFF8D6E63);
        spotColor = const Color(0xFF4E342E);
        hasHump = true; // Bison hump
        break;
      case 5: // Bessie Bolt (Cute pinkish heifer)
        bodyColor = const Color(0xFFFFAB91);
        spotColor = Colors.white.withOpacity(0.6);
        snoutColor = const Color(0xFFFF8A80);
        break;
      default:
        bodyColor = racerColor;
        spotColor = Colors.white54;
    }

    // 2. Leg swing angle calculation (Alternating trot cycle)
    // Frequency matches running tick. WobbleTick changes every 50ms.
    final double swingAngle = isRunning 
        ? sin(wobbleTick * 0.5) * 0.45 // Swing back and forth up to ~25 degrees
        : 0.0;
    
    // Tail wag angle calculation
    final double tailAngle = isRunning 
        ? cos(wobbleTick * 0.5) * 0.35 
        : 0.0;

    // 3. Dynamic tilt and scale transformations
    final double tilt = isRunning
        ? (activeEffect == 'sprint'
            ? -0.15 // Tilt forward more during sprint
            : (activeEffect == 'stumble'
                ? 0.25 // Tilt backward during stumble
                : -0.05)) // Normal forward tilt
        : 0.0;

    return Transform(
      transform: Matrix4.identity()
        ..scale(2.15) // Scale cow up by 2.15x
        ..rotateZ(tilt),
      alignment: Alignment.bottomCenter,
      child: SizedBox(
        width: 48,
        height: 36,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // A. Tail (at the rear - left side)
            Positioned(
              left: 7,
              top: 10,
              child: Transform(
                transform: Matrix4.identity()..rotateZ(tailAngle),
                alignment: Alignment.topCenter,
                child: Container(
                  width: 2.5,
                  height: 10,
                  decoration: BoxDecoration(
                    color: bodyColor.withOpacity(0.85),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(1.5),
                      bottomRight: Radius.circular(1.5),
                    ),
                  ),
                ),
              ),
            ),

            // B. Legs (Under the body - layered in background/foreground)
            // Leg 1: Back-Left (Outer Back)
            _buildLeg(swingAngle, 12, bodyColor),
            // Leg 2: Front-Left (Outer Front)
            _buildLeg(-swingAngle, 26, bodyColor),
            
            // C. Cow Torso/Body (Center)
            if (hasHump) // Bison Hump
              Positioned(
                left: 12,
                top: 4,
                width: 14,
                height: 5,
                child: Container(
                  decoration: BoxDecoration(
                    color: spotColor,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(4),
                      topRight: Radius.circular(4),
                    ),
                  ),
                ),
              ),
            Positioned(
              left: 10,
              top: 8,
              width: 24,
              height: 15,
              child: Container(
                decoration: BoxDecoration(
                  color: bodyColor,
                  borderRadius: BorderRadius.circular(3),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 2,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    // Spots markings
                    Positioned(
                      left: 3,
                      top: 2,
                      width: 7,
                      height: 6,
                      child: Container(
                        decoration: BoxDecoration(
                          color: spotColor,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 13,
                      top: 6,
                      width: 8,
                      height: 6,
                      child: Container(
                        decoration: BoxDecoration(
                          color: spotColor,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 8,
                      top: 9,
                      width: 5,
                      height: 4,
                      child: Container(
                        decoration: BoxDecoration(
                          color: spotColor,
                          borderRadius: BorderRadius.circular(1.5),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // D. Foreground Legs (Closer to view)
            // Leg 3: Back-Right (Inner Back)
            _buildLeg(-swingAngle, 16, bodyColor.withOpacity(0.9)),
            // Leg 4: Front-Right (Inner Front)
            _buildLeg(swingAngle, 22, bodyColor.withOpacity(0.9)),

            // E. Head
            Positioned(
              left: 31,
              top: 3,
              width: 11,
              height: 12,
              child: Container(
                decoration: BoxDecoration(
                  color: bodyColor,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(2),
                    topRight: Radius.circular(3),
                    bottomLeft: Radius.circular(1),
                    bottomRight: Radius.circular(2),
                  ),
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Eyes
                    Positioned(
                      right: 3,
                      top: 3,
                      width: 2,
                      height: 2,
                      child: Container(
                        color: Colors.black,
                      ),
                    ),
                    // Snout (Pink)
                    Positioned(
                      right: -4,
                      top: 5,
                      width: 5,
                      height: 6,
                      child: Container(
                        decoration: BoxDecoration(
                          color: snoutColor,
                          borderRadius: const BorderRadius.only(
                            topRight: Radius.circular(2),
                            bottomRight: Radius.circular(2),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // F. Horns (on head)
            Positioned(
              left: 30,
              top: 3 - hornHeight,
              width: 2,
              height: hornHeight,
              child: Container(
                color: hornColor,
              ),
            ),
            Positioned(
              left: 34,
              top: 3 - hornHeight,
              width: 2,
              height: hornHeight,
              child: Container(
                color: hornColor,
              ),
            ),

            // G. Effect Indicator (Floating Emojis for Sprints & Stumbles)
            if (activeEffect != null && activeEffect!.isNotEmpty)
              Positioned(
                left: 20,
                top: -20,
                child: Transform.scale(
                  scale: 1.2,
                  child: Text(
                    activeEffect == 'sprint'
                        ? '🔥'
                        : (activeEffect == 'stumble' ? '💦' : ''),
                    style: const TextStyle(
                      fontSize: 14,
                      shadows: [
                        Shadow(
                          color: Colors.black45,
                          blurRadius: 4,
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLeg(double angle, double left, Color color) {
    return Positioned(
      left: left,
      top: 22, // Align with the bottom overlap of the cow body
      child: Transform(
        transform: Matrix4.identity()..rotateZ(angle),
        alignment: Alignment.topCenter,
        child: Container(
          width: 3.2,
          height: 11,
          decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(1),
              bottomRight: Radius.circular(1),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              // Dark Hoof at the bottom of the leg
              Container(
                height: 2.2,
                width: 3.2,
                decoration: const BoxDecoration(
                  color: Color(0xFF1E1711), // dark hoof
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(1),
                    bottomRight: Radius.circular(1),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
