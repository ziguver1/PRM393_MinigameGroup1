import 'package:flutter/material.dart';
import '../models/racer_model.dart';

class RacerCard extends StatelessWidget {
  final RacerModel racer;
  final double currentBet;
  final double maxAllowedBet; // Remaining balance + current bet on this racer
  final ValueChanged<double> onBetChanged;

  const RacerCard({
    super.key,
    required this.racer,
    required this.currentBet,
    required this.maxAllowedBet,
    required this.onBetChanged,
  });

  @override
  Widget build(BuildContext context) {
    final potentialPayout = currentBet * racer.odds;
    final hasBet = currentBet > 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFDF6EC), // Warm Cream Stable Card
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: hasBet ? racer.color : const Color(0xFF8D6E63), // Glow color or wood border
          width: hasBet ? 3.0 : 2.0,
        ),
        boxShadow: [
          BoxShadow(
            color: hasBet ? racer.color.withOpacity(0.2) : Colors.black.withOpacity(0.1),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header info: stable panel
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: racer.color.withOpacity(0.25),
                  shape: BoxShape.circle,
                  border: Border.all(color: racer.color, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: racer.color.withOpacity(0.1),
                      blurRadius: 4,
                    ),
                  ],
                ),
                child: Text(
                  racer.emoji,
                  style: const TextStyle(fontSize: 24),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      racer.name.toUpperCase(),
                      style: const TextStyle(
                        color: Color(0xFF3E2F23), // Deep wood brown text
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      racer.rating.toUpperCase(),
                      style: const TextStyle(
                        color: Color(0xFF8D6E63), // Secondary wood brown
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${racer.odds.toStringAsFixed(1)}x',
                    style: TextStyle(
                      color: racer.color == const Color(0xFFECEFF1) ? Colors.blueGrey.shade700 : racer.color,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      shadows: const [
                        Shadow(
                          color: Colors.black26,
                          offset: Offset(0, 1),
                          blurRadius: 2,
                        ),
                      ],
                    ),
                  ),
                  const Text(
                    'PAYOUT',
                    style: TextStyle(
                      color: Color(0xFF8D6E63),
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          // Bet adjuster row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // +/- buttons and current bet box
              Row(
                children: [
                  _buildBetAdjustButton(
                    icon: Icons.remove,
                    onPressed: currentBet > 0
                        ? () {
                            final newBet = (currentBet - 10).clamp(0.0, maxAllowedBet);
                            onBetChanged(newBet);
                          }
                        : null,
                  ),
                  Container(
                    width: 64,
                    alignment: Alignment.center,
                    child: Text(
                      '\$${currentBet.toStringAsFixed(0)}',
                      style: TextStyle(
                        color: hasBet ? const Color(0xFF3E2F23) : Colors.grey.shade500,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  _buildBetAdjustButton(
                    icon: Icons.add,
                    onPressed: maxAllowedBet >= 10
                        ? () {
                            final newBet = (currentBet + 10).clamp(0.0, maxAllowedBet);
                            onBetChanged(newBet);
                          }
                        : null,
                  ),
                ],
              ),
              
              // Preset shortcuts
              Row(
                children: [
                  _buildPresetButton(
                    text: '+10',
                    onPressed: maxAllowedBet >= 10
                        ? () {
                            final newBet = (currentBet + 10).clamp(0.0, maxAllowedBet);
                            onBetChanged(newBet);
                          }
                        : null,
                  ),
                  const SizedBox(width: 4),
                  _buildPresetButton(
                    text: 'MAX',
                    onPressed: maxAllowedBet > currentBet
                        ? () {
                            onBetChanged(maxAllowedBet);
                          }
                        : null,
                  ),
                  const SizedBox(width: 4),
                  _buildPresetButton(
                    text: 'CLR',
                    onPressed: currentBet > 0
                        ? () {
                            onBetChanged(0.0);
                          }
                        : null,
                  ),
                ],
              ),
            ],
          ),
          
          // Potential win calculation
          if (hasBet) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: racer.color.withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: racer.color.withOpacity(0.2), width: 1),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'EXPECTED PAYOUT:',
                    style: TextStyle(
                      color: Color(0xFF8D6E63),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '\$${potentialPayout.toStringAsFixed(2)}',
                    style: TextStyle(
                      color: racer.color == const Color(0xFFECEFF1) ? Colors.blueGrey.shade700 : racer.color,
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBetAdjustButton({required IconData icon, VoidCallback? onPressed}) {
    final isEnabled = onPressed != null;
    return Container(
      decoration: BoxDecoration(
        color: isEnabled ? const Color(0xFF8D6E63) : const Color(0xFFE6DED7), // Wooden block
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF5D4037), width: 1.5),
        boxShadow: isEnabled
            ? [
                const BoxShadow(
                  color: Color(0xFF4E342E), // Wooden shadow depth
                  offset: Offset(0, 3.5),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onPressed,
          child: SizedBox(
            width: 36,
            height: 32,
            child: Icon(
              icon,
              color: isEnabled ? Colors.white : Colors.grey.shade400,
              size: 16,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPresetButton({required String text, VoidCallback? onPressed}) {
    final isEnabled = onPressed != null;
    return Container(
      decoration: BoxDecoration(
        color: isEnabled ? const Color(0xFF8D6E63) : const Color(0xFFE6DED7), // Wooden block
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFF5D4037), width: 1.2),
        boxShadow: isEnabled
            ? [
                const BoxShadow(
                  color: Color(0xFF4E342E),
                  offset: Offset(0, 2.5),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Text(
              text,
              style: TextStyle(
                color: isEnabled ? Colors.white : Colors.grey.shade400,
                fontSize: 9,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
