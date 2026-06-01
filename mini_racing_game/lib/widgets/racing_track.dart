import 'dart:math';
import 'package:flutter/material.dart';
import '../models/racer_model.dart';
import 'cow_widget.dart';

class RacingTrack extends StatelessWidget {
  final RacerModel racer;
  final double position; // Between 0.0 and 1.0
  final bool hasBet;
  final double hopOffset; // Vertical offset for hopping animation
  final int wobbleTick;
  final String? activeEffect; // Active power-up/debuff state ('sprint', 'stumble')
  final double trackHeight;

  const RacingTrack({
    super.key,
    required this.racer,
    required this.position,
    required this.hasBet,
    required this.hopOffset,
    required this.wobbleTick,
    this.activeEffect,
    this.trackHeight = 42.0,
  });

  @override
  Widget build(BuildContext context) {
    final cowScale = trackHeight * 0.0614;
    final racerSize = 100.0 * (cowScale / 2.58);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 3), // Spacing between tracks
      height: trackHeight,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final trackWidth = constraints.maxWidth;
          const finishLineSize = 24.0;
          final maxTravelDistance = trackWidth - racerSize - finishLineSize - 12;

          return Stack(
            clipBehavior: Clip.none,
            children: [
              // 1. Lane background: transparent to blend with dirt road, with highlight only on bet placed
              Container(
                height: trackHeight,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: hasBet ? racer.color.withOpacity(0.08) : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: hasBet ? racer.color.withOpacity(0.4) : Colors.transparent,
                    width: hasBet ? 1.5 : 0.0,
                  ),
                ),
              ),

              // 2. Light wooden rails/divider line at the bottom of the lane
              Positioned(
                bottom: 0,
                left: 0,
                right: finishLineSize,
                child: Container(
                  height: 1.2,
                  color: const Color(0x283E2F23), // Light divider line
                ),
              ),

              // 3. Lane Index & Bet Badge Overlay (inside the lane, top-left)
              Positioned(
                left: 10,
                top: 4,
                child: Row(
                  children: [
                    // Small Lane indicator pill with high contrast border and backdrop
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: Colors.black45, // Black background for extreme contrast on ground
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: racer.color, width: 1.2),
                      ),
                      child: Text(
                        'LANE ${racer.id}',
                        style: TextStyle(
                          color: racer.color,
                          fontWeight: FontWeight.w900,
                          fontSize: 9,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    if (hasBet) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFC107),
                          borderRadius: BorderRadius.circular(4),
                          boxShadow: const [
                            BoxShadow(color: Colors.black26, blurRadius: 2),
                          ],
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.star, color: Colors.black, size: 8),
                            SizedBox(width: 2),
                            Text(
                              'BET',
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 7,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // 4. Percentage Overlay (inside the lane, top-right)
              Positioned(
                right: finishLineSize + 12,
                top: 4,
                child: Text(
                  '${(position * 100).toStringAsFixed(0)}%',
                  style: TextStyle(
                    color: Colors.grey.shade300,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    shadows: const [
                      Shadow(color: Colors.black54, blurRadius: 4),
                    ],
                  ),
                ),
              ),

              // 5. Red Ribbon finish line on the right
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                width: finishLineSize,
                child: _buildFinishRibbon(finishLineSize),
              ),

              // 6. Racer (Cow Widget)
              Positioned(
                left: position * maxTravelDistance,
                top: ((trackHeight - racerSize) / 2) + hopOffset, // Dynamically centers the scaled cow on the track
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    // Mud kick trail / glowing speed trail during sprint
                    if (position > 0.05)
                      Positioned(
                        right: 40,
                        child: Container(
                          height: activeEffect == 'sprint' ? 16 : 8,
                          width: (position * maxTravelDistance).clamp(10.0, 150.0),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                (activeEffect == 'sprint'
                                    ? const Color(0xFFFFB300)
                                    : const Color(0xFF8D6E63)).withOpacity(0.0),
                                (activeEffect == 'sprint'
                                    ? const Color(0xFFFF8F00)
                                    : const Color(0xFF8D6E63)).withOpacity(0.4),
                              ],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                          ),
                        ),
                      ),
                    // Custom 4-legged Cow Runner representation
                    SizedBox(
                      height: racerSize,
                      width: racerSize + 10,
                      child: Stack(
                        alignment: Alignment.center,
                        clipBehavior: Clip.none,
                        children: [
                          // Dynamic ground shadow at cow's feet (shrinks and fades when cow hops high)
                          (() {
                            final double shadowWidth = 32.0 + (hopOffset * 1.4);
                            final double shadowOpacity = (0.38 + (hopOffset * 0.03)).clamp(0.15, 0.45);
                            return Positioned(
                              bottom: 12,
                              child: Container(
                                width: shadowWidth,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(shadowOpacity),
                                  borderRadius: BorderRadius.circular(2),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(shadowOpacity * 0.5),
                                      blurRadius: 1,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          })(),

                          // Flying Particles (Mud chunks or Fire sparks kicked back from heels)
                          if (position > 0.0 && position < 1.0)
                            ...List.generate(4, (i) {
                              // staggered progressive lifecycle (0.0 to 1.0)
                              final double progress = ((wobbleTick + i * 8) % 32) / 32.0;
                              // flies backwards relative to the cow
                              final double particleX = -20.0 - (progress * 55.0);
                              // parabolic trajectory (starts at heel level y=66, arcs up, falls back)
                              final double particleY = 66.0 - (sin(progress * pi) * 16.0) + (progress * 6.0);
                              // shrinks and fades as it dissolves
                              final double particleSize = (3.5 * (1.0 - progress)).clamp(0.5, 3.5);
                              final double opacity = (1.0 - progress).clamp(0.0, 1.0);
                              
                              final Color particleColor = activeEffect == 'sprint'
                                  ? Color.lerp(const Color(0xFFFFEB3B), const Color(0xFFE65100), progress)!
                                  : const Color(0xFF5D4037); // Mud brown
                              
                              return Positioned(
                                left: 50.0 + particleX, // Offset from the center of the racer bounding box
                                top: particleY,
                                child: Opacity(
                                  opacity: opacity,
                                  child: Container(
                                    width: particleSize,
                                    height: particleSize,
                                    decoration: BoxDecoration(
                                      color: particleColor,
                                      shape: BoxShape.circle,
                                      boxShadow: activeEffect == 'sprint' ? [
                                        BoxShadow(
                                          color: particleColor.withOpacity(0.6),
                                          blurRadius: 2.0,
                                          spreadRadius: 0.5,
                                        ),
                                      ] : null,
                                    ),
                                  ),
                                ),
                              );
                            }),

                          // Scaled CowWidget
                          CowWidget(
                            racerId: racer.id,
                            racerColor: racer.color,
                            isRunning: position > 0.0 && position < 1.0,
                            wobbleTick: wobbleTick,
                            activeEffect: activeEffect,
                            scale: cowScale,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFinishRibbon(double width) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFD84315), // Red ribbon banner
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(8),
          bottomRight: Radius.circular(8),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(
          2, // 2 stars is ideal for 42 height
          (index) => const Icon(
            Icons.star,
            color: Color(0xFFFFC107),
            size: 8,
          ),
        ),
      ),
    );
  }
}
