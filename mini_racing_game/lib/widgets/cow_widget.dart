import 'dart:math';
import 'package:flutter/material.dart';

class CowWidget extends StatelessWidget {
  final int racerId;
  final Color racerColor;
  final bool isRunning;
  final int wobbleTick;
  final String? activeEffect; // 'sprint', 'stumble', or null
  final double scale;

  const CowWidget({
    super.key,
    required this.racerId,
    required this.racerColor,
    required this.isRunning,
    required this.wobbleTick,
    this.activeEffect,
    this.scale = 2.58,
  });

  @override
  Widget build(BuildContext context) {
    // 1. Determine cow colors based on ID to make each cow unique
    Color bodyColor;
    Color spotColor;
    Color snoutColor = const Color(0xFFFF8A80); // Classic pink snout
    bool hasHump = false;
    double hornHeight = 3.5;
    Color hornColor = Colors.grey.shade400;

    switch (racerId) {
      case 1: // Milky Daisy (Dairy Cow)
        bodyColor = const Color(0xFFECEFF1);
        spotColor = const Color(0xFF37474F);
        break;
      case 2: // Golden Horn (Amber Ox)
        bodyColor = const Color(0xFFFFA000);
        spotColor = const Color(0xFFFFD54F);
        hornHeight = 5.5; // Taller horns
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
        spotColor = Colors.white.withOpacity(0.65);
        snoutColor = const Color(0xFFFF8A80);
        break;
      default:
        bodyColor = racerColor;
        spotColor = Colors.white54;
    }

    // 2. Running Speed Factor and Stride Phase
    final double speedFactor = activeEffect == 'sprint'
        ? 1.5
        : (activeEffect == 'stumble' ? 0.4 : 1.0);
    // frequency base: ~0.35 rads/tick matches 15ms frame rate
    final double speed = wobbleTick * 0.35 * speedFactor;

    // 3. Leg swing & joint bending angle calculations (Alternating trot cycle)
    double upperL1 = 0.0; double lowerL1 = 0.0; // Back-Left
    double upperL2 = 0.0; double lowerL2 = 0.0; // Front-Left
    double upperL3 = 0.0; double lowerL3 = 0.0; // Back-Right
    double upperL4 = 0.0; double lowerL4 = 0.0; // Front-Right

    if (isRunning) {
      // Swing upper legs: max swing angle ~0.5 radians (~28 degrees)
      upperL1 = sin(speed) * 0.5; // Back-Left
      upperL4 = sin(speed) * 0.45; // Front-Right (inner leg has slightly smaller amplitude)
      
      upperL2 = sin(speed + pi) * 0.5; // Front-Left
      upperL3 = sin(speed + pi) * 0.45; // Back-Right
      
      // Knee bends (lower leg angle relative to upper leg):
      // Front knee bends backward (negative angle) when swinging forward (upperL > 0)
      lowerL2 = upperL2 > 0 ? -upperL2 * 1.25 : 0.15 * upperL2;
      lowerL4 = upperL4 > 0 ? -upperL4 * 1.25 : 0.15 * upperL4;
      
      // Back knee bends forward (positive angle) when swinging forward (upperL > 0)
      lowerL1 = upperL1 > 0 ? upperL1 * 1.1 : 0.0;
      lowerL3 = upperL3 > 0 ? upperL3 * 1.1 : 0.0;
    } else {
      // Very subtle idle breathing / leg stance shift
      final double idleTime = wobbleTick * 0.05;
      upperL1 = sin(idleTime) * 0.04;
      upperL2 = sin(idleTime + pi) * 0.03;
      upperL3 = sin(idleTime + 0.5) * 0.03;
      upperL4 = sin(idleTime + pi + 0.5) * 0.04;
    }

    // 4. Tail wag calculations (Two-segment with secondary motion/phase lag)
    final double tailAngle1 = isRunning 
        ? cos(speed * 1.5) * 0.5 
        : sin(wobbleTick * 0.08) * 0.12; // slow fly-swatting when standing still
    final double tailAngle2 = isRunning 
        ? cos(speed * 1.5 - 0.6) * 0.4
        : sin(wobbleTick * 0.08 - 0.8) * 0.06;

    // 5. Head Bobbing, Nodding, and Ear Flopping
    final double headBob = isRunning 
        ? sin(speed * 2.0 - 0.5) * 1.3
        : sin(wobbleTick * 0.08) * 0.35; // slow breathing bob when idle
        
    final double headNod = isRunning
        ? cos(speed * 2.0 - 0.5) * 0.06
        : 0.0;

    final double earAngle = isRunning
        ? sin(speed * 2.0) * 0.25
        : sin(wobbleTick * 0.05) * 0.08; // ear twitch when idle

    // 6. Eye Blinking (last for 3 frames every few seconds)
    final bool isBlinking = (wobbleTick ~/ 45) % 8 == 0 && (wobbleTick % 45) < 3;

    // 7. Udder / Belly Jiggle
    final double udderJiggle = isRunning
        ? sin(speed * 2.0) * 0.15
        : sin(wobbleTick * 0.08) * 0.03;
    final Color? udderColor = (racerId == 1 || racerId == 5) ? const Color(0xFFFFB09C) : null;

    // 8. Dynamic body tilt and pitch wobble
    final double baseTilt = isRunning
        ? (activeEffect == 'sprint'
            ? -0.16 // Tilt forward more during sprint
            : (activeEffect == 'stumble'
                ? 0.25 // Tilt backward during stumble
                : -0.06)) // Normal forward tilt
        : 0.0;
    // Pitch wobble: body rocks back and forth slightly during running stride
    final double bodyPitch = isRunning
        ? sin(speed * 2.0) * 0.035
        : 0.0;
    final double tilt = baseTilt + bodyPitch;

    return Transform(
      transform: Matrix4.identity()
        ..scale(scale) // Scale cow up dynamically
        ..rotateZ(tilt),
      alignment: Alignment.bottomCenter,
      child: SizedBox(
        width: 48,
        height: 36,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // A. Tail (at the rear - left side) with secondary joint motion
            Positioned(
              left: 7,
              top: 10,
              child: Transform(
                transform: Matrix4.identity()..rotateZ(tailAngle1),
                alignment: Alignment.topCenter,
                child: SizedBox(
                  width: 4,
                  height: 12,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // Upper tail segment
                      Positioned(
                        top: 0,
                        left: 0.8,
                        child: Container(
                          width: 2.0,
                          height: 6.0,
                          decoration: BoxDecoration(
                            color: bodyColor.withOpacity(0.85),
                            borderRadius: BorderRadius.circular(1),
                          ),
                        ),
                      ),
                      // Lower tail segment (fluff tip) - rotating relative to bottom of upper segment
                      Positioned(
                        top: 5.0,
                        left: 0.8,
                        child: Transform(
                          transform: Matrix4.identity()..rotateZ(tailAngle2),
                          alignment: Alignment.topCenter,
                          child: Container(
                            width: 2.5,
                            height: 6.0,
                            decoration: BoxDecoration(
                              color: spotColor.withOpacity(0.9), // Dark fluff tip
                              borderRadius: const BorderRadius.only(
                                bottomLeft: Radius.circular(1.5),
                                bottomRight: Radius.circular(1.5),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // B. Background Legs (Inner legs, drawn first so they sit in the background)
            // Leg 3: Back-Right (Inner Back)
            _buildJointedLeg(upperL3, lowerL3, 14.5, bodyColor.withOpacity(0.82), const Color(0xFF130F0B)),
            // Leg 4: Front-Right (Inner Front)
            _buildJointedLeg(upperL4, lowerL4, 22.5, bodyColor.withOpacity(0.82), const Color(0xFF130F0B)),

            // C. Udder (Drawn between body layers)
            if (udderColor != null)
              Positioned(
                left: 14,
                top: 21,
                child: Transform(
                  transform: Matrix4.identity()..rotateZ(udderJiggle),
                  alignment: Alignment.topCenter,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 3.5,
                        height: 3,
                        decoration: BoxDecoration(
                          color: udderColor,
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(1.5),
                            bottomRight: Radius.circular(1.5),
                          ),
                        ),
                      ),
                      const SizedBox(width: 1),
                      Container(
                        width: 2.5,
                        height: 2.5,
                        decoration: BoxDecoration(
                          color: udderColor,
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(1),
                            bottomRight: Radius.circular(1),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // D. Cow Torso/Body (Center)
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

            // E. Bison Shaggy Beard/Wool under the neck
            if (racerId == 4)
              Positioned(
                left: 27,
                top: 11,
                width: 7,
                height: 7,
                child: Container(
                  decoration: const BoxDecoration(
                    color: Color(0xFF4E342E), // Dark brown shaggy beard
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(3.5),
                      bottomRight: Radius.circular(1.5),
                    ),
                  ),
                ),
              ),

            // F. Foreground Legs (Closer to view, drawn on top of body)
            // Leg 1: Back-Left (Outer Back)
            _buildJointedLeg(upperL1, lowerL1, 11.0, bodyColor, const Color(0xFF1E1711)),
            // Leg 2: Front-Left (Outer Front)
            _buildJointedLeg(upperL2, lowerL2, 25.5, bodyColor, const Color(0xFF1E1711)),

            // G. Head, Horns, Ears, and Snout Details (bobbing up/down & nodding)
            Positioned(
              left: 31,
              top: 3 + headBob,
              width: 12,
              height: 12,
              child: Transform.rotate(
                angle: headNod,
                alignment: Alignment.bottomLeft,
                child: Container(
                  decoration: BoxDecoration(
                    color: bodyColor,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(2.5),
                      topRight: Radius.circular(3.5),
                      bottomLeft: Radius.circular(1.5),
                      bottomRight: Radius.circular(2.5),
                    ),
                  ),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // Eyes with Blink effect
                      Positioned(
                        right: 3.5,
                        top: 3.5,
                        width: 2.0,
                        height: isBlinking ? 0.5 : 2.2,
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
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              // Nostril dot
                              Positioned(
                                right: 1,
                                top: 1.5,
                                width: 1,
                                height: 1,
                                child: Container(
                                  decoration: const BoxDecoration(
                                    color: Colors.black54,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                              // Golden Ox Nose Ring (ID 2)
                              if (racerId == 2)
                                Positioned(
                                  right: -2.5,
                                  top: 2.5,
                                  width: 4,
                                  height: 4,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: const Color(0xFFFFD54F), // Gold ring
                                        width: 0.9,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),

                      // Ear (flaps up/down & twitches)
                      Positioned(
                        left: -2.2,
                        top: 2.0,
                        child: Transform(
                          transform: Matrix4.identity()..rotateZ(earAngle),
                          alignment: Alignment.topRight,
                          child: Container(
                            width: 4.5,
                            height: 2.2,
                            decoration: BoxDecoration(
                              color: bodyColor,
                              borderRadius: BorderRadius.circular(1.0),
                            ),
                          ),
                        ),
                      ),

                      // Bessie Bolt Cute Flower decoration (ID 5 Heifer)
                      if (racerId == 5)
                        Positioned(
                          left: -1.0,
                          top: -1.0,
                          width: 3.5,
                          height: 3.5,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                decoration: const BoxDecoration(
                                  color: Colors.redAccent,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              Container(
                                width: 1.2,
                                height: 1.2,
                                decoration: const BoxDecoration(
                                  color: Colors.yellow,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ),
                        ),

                      // Horns (positioned relative to head so they bob and nod together)
                      if (racerId == 3) ...[
                        // Curved Buffalo Horn (Left/Back) - sweeping back & up
                        Positioned(
                          left: -2.2,
                          top: -3.5,
                          width: 5,
                          height: 4,
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border(
                                top: BorderSide(color: hornColor, width: 1.8),
                                left: BorderSide(color: hornColor, width: 1.8),
                              ),
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(4),
                              ),
                            ),
                          ),
                        ),
                        // Curved Buffalo Horn (Right/Front) - sweeping back & up
                        Positioned(
                          left: 3.8,
                          top: -3.5,
                          width: 5,
                          height: 4,
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border(
                                top: BorderSide(color: hornColor, width: 1.8),
                                left: BorderSide(color: hornColor, width: 1.8),
                              ),
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(4),
                              ),
                            ),
                          ),
                        ),
                      ] else ...[
                        // Standard horns
                        Positioned(
                          left: 1.5,
                          top: -hornHeight,
                          width: 1.8,
                          height: hornHeight,
                          child: Container(
                            decoration: BoxDecoration(
                              color: hornColor,
                              borderRadius: BorderRadius.circular(0.5),
                            ),
                          ),
                        ),
                        Positioned(
                          left: 5.5,
                          top: -hornHeight,
                          width: 1.8,
                          height: hornHeight,
                          child: Container(
                            decoration: BoxDecoration(
                              color: hornColor,
                              borderRadius: BorderRadius.circular(0.5),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),

            // H. Effect Indicator (Floating Emojis for Sprints & Stumbles)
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

  // Helper method to build a two-segment jointed leg (upper thigh/shoulder + lower shin/hoof)
  Widget _buildJointedLeg(double upperAngle, double lowerAngle, double left, Color color, Color hoofColor) {
    return Positioned(
      left: left,
      top: 21, // Align with the bottom overlap of the cow body
      child: Transform(
        transform: Matrix4.identity()..rotateZ(upperAngle),
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: 4.5,
          height: 14,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Upper Leg (Thigh / Shoulder)
              Positioned(
                top: 0,
                left: 0.5,
                child: Container(
                  width: 3.2,
                  height: 6.5,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(1.5),
                  ),
                ),
              ),
              // Lower Leg (Shin + Hoof) - rotating relative to the bottom of the upper leg
              Positioned(
                top: 5.5,
                left: 0.7,
                child: Transform(
                  transform: Matrix4.identity()..rotateZ(lowerAngle),
                  alignment: Alignment.topCenter,
                  child: Container(
                    width: 2.6,
                    height: 7.0,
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
                          height: 2.0,
                          width: 2.6,
                          decoration: BoxDecoration(
                            color: hoofColor,
                            borderRadius: const BorderRadius.only(
                              bottomLeft: Radius.circular(1),
                              bottomRight: Radius.circular(1),
                            ),
                          ),
                        ),
                      ],
                    ),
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
