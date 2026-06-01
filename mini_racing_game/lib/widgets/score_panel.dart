import 'package:flutter/material.dart';

class ScorePanel extends StatelessWidget {
  final String username;
  final double balance;
  final double totalBet;

  const ScorePanel({
    super.key,
    required this.username,
    required this.balance,
    required this.totalBet,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // 1. Decorative hanging ropes
        Positioned(
          top: -14,
          left: 48,
          child: _buildHangingRope(),
        ),
        Positioned(
          top: -14,
          right: 48,
          child: _buildHangingRope(),
        ),

        // 2. Main wooden placard
        Container(
          margin: const EdgeInsets.only(top: 8),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF8D6E63), // Light warm wood
                Color(0xFF5D4037), // Dark rich wood
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color(0xFF3E2F23), // Dark wooden rim
              width: 3.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.4),
                blurRadius: 10,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Username bar with organic farm styling
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Color(0xFF3E2F23),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.face_retouching_natural_rounded,
                          color: Color(0xFFFFD54F), // Golden sunflower yellow
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        username.split('@').first.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.0,
                          shadows: [
                            Shadow(color: Colors.black, blurRadius: 2, offset: Offset(0, 1)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF3E2F23),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFF5D4037), width: 1),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '👩‍🌾 NÔNG DÂN',
                          style: TextStyle(
                            color: Color(0xFFFFD54F),
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Divider(color: Color(0xFF3E2F23), height: 20, thickness: 2),
              
              // Balance displays
              Row(
                children: [
                  // Available Balance
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.grass_rounded, color: Color(0xFFC8E6C9), size: 12),
                            SizedBox(width: 4),
                            Text(
                              'XU NÔNG TRẠI',
                              style: TextStyle(
                                color: Color(0xFFC8E6C9),
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1,
                                shadows: [
                                  Shadow(color: Colors.black54, blurRadius: 2),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '\$${balance.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: Color(0xFF81C784), // Light fresh green
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            shadows: [
                              Shadow(color: Colors.black, blurRadius: 4, offset: Offset(0, 1.5)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    height: 42,
                    width: 2.5,
                    color: const Color(0xFF3E2F23), // Wood joint line
                  ),
                  // Total Bets
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.shopping_bag_rounded, color: Color(0xFFFFE082), size: 12),
                              SizedBox(width: 4),
                              Text(
                                  'TIỀN ĐANG CƯỢC',
                                style: TextStyle(
                                  color: Color(0xFFFFE082),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1,
                                  shadows: [
                                    Shadow(color: Colors.black54, blurRadius: 2),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '\$${totalBet.toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: Color(0xFFFFD54F), // Golden amber yellow
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              shadows: [
                                Shadow(color: Colors.black, blurRadius: 4, offset: Offset(0, 1.5)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHangingRope() {
    return Container(
      width: 6,
      height: 18,
      decoration: BoxDecoration(
        color: const Color(0xFF3E2F23), // Dark rustic rope color
        borderRadius: BorderRadius.circular(3),
        boxShadow: const [
          BoxShadow(
            color: Colors.black38,
            blurRadius: 1.5,
            offset: Offset(0, 1),
          ),
        ],
      ),
    );
  }
}
