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

  const RacingTrack({
    super.key,
    required this.racer,
    required this.position,
    required this.hasBet,
    required this.hopOffset,
    required this.wobbleTick,
    this.activeEffect,
  });

  @override
  Widget build(BuildContext context) {
    const trackHeight = 42.0; // Compact track height to fit the dirt road on landscape screen

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 3), // Spacing between tracks
      height: trackHeight,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final trackWidth = constraints.maxWidth;
          const racerSize = 84.0; // Larger bounding box size for scaled cows (scale = 2.15)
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

              // 3. Racer Name Overlay (inside the lane, top-left)
              Positioned(
                left: 10,
                top: 4,
                child: Row(
                  children: [
                    Text(
                      racer.name.toUpperCase(),
                      style: TextStyle(
                        color: racer.color,
                        fontWeight: FontWeight.bold,
                        fontSize: 10, // Small but readable overlay text
                        shadows: const [
                          Shadow(color: Colors.black54, blurRadius: 4),
                        ],
                      ),
                    ),
                    if (hasBet) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1.5),
                        decoration: BoxDecoration(
                          color: racer.color,
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: const Text(
                          'BET',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 7,
                            fontWeight: FontWeight.bold,
                          ),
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
              AnimatedPositioned(
                duration: const Duration(milliseconds: 15), // Matched to high 15ms frame rate
                curve: Curves.linear,
                left: position * maxTravelDistance,
                top: -21 + hopOffset, // Centers a 84-pixel height box over 42-pixel height track
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    // Mud kick trail / glowing speed trail during sprint
                    if (position > 0.05)
                      Positioned(
                        right: 32,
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
                          // Ground shadow at cow's feet
                          Positioned(
                            bottom: 12,
                            child: Container(
                              width: 32,
                              height: 5,
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.35),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                          // Scaled CowWidget
                          CowWidget(
                            racerId: racer.id,
                            racerColor: racer.color,
                            isRunning: position > 0.0 && position < 1.0,
                            wobbleTick: wobbleTick,
                            activeEffect: activeEffect,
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
