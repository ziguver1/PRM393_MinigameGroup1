import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/game_service.dart';
import '../utils/app_routes.dart';
import '../widgets/game_button.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final GameService gameService = GameService();
    final user = AuthService.currentUser;
    final currentBalance = user?.balance ?? 0.0;

    final winnerId = gameService.lastWinnerId ?? 1;
    final netChange = gameService.lastNetChange ?? 0.0;
    final winner = gameService.racers.firstWhere((r) => r.id == winnerId);

    final bool isUserWinner = (gameService.activeBets[winnerId] ?? 0.0) > 0.0;
    final bool hasProfit = netChange > 0;

    return Scaffold(
      backgroundColor: const Color(0xFF131A12), // Deep Grassy Soil
      body: Stack(
        children: [
          // 1. Full-screen farm background image with fallback
          Positioned.fill(
            child: Image.asset(
              'assets/images/BGCowRace.png',
              fit: BoxFit.cover,
              color: Colors.black.withOpacity(0.4), // Dimmed for UI readability
              colorBlendMode: BlendMode.darken,
              errorBuilder: (context, error, stackTrace) {
                // Fallback to a beautiful dark grassy countryside gradient
                return Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xFF2E4F28), // Grass green
                        Color(0xFF131A12), // Deep soil dark green
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // 2. Main content overlay
          Positioned.fill(
            child: SafeArea(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 12),
                      
                      // Heading / Title Plaque style
                      Text(
                        hasProfit
                            ? 'FARM CHAMPION 🏆'
                            : (isUserWinner ? 'RACE COMPLETED 🏁' : 'NO PAYOUT 🌾'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: hasProfit
                              ? const Color(0xFF81C784) // Winner green
                              : (isUserWinner ? const Color(0xFFFFD54F) : const Color(0xFFFF8A80)),
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                          shadows: const [
                            Shadow(
                              color: Color(0xCC000000),
                              blurRadius: 6,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        hasProfit
                            ? 'YOUR COWS SECURED THE HIGHEST PAYOUT!'
                            : (netChange == 0 ? 'YOU BROKE EVEN IN THIS HEAT!' : 'THE STRAW WENT TO THE OTHER JOCKEYS!'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFFC8E6C9), // Light mint green
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                          shadows: [
                            Shadow(color: Color(0xCC000000), blurRadius: 4, offset: Offset(0, 1)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Winner Display Banner (Wooden trophy stand look)
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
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
                          border: Border.all(color: const Color(0xFF3E2F23), width: 3.5),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.4),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            const Text(
                              '🥇 CHAMPION RACER 🥇',
                              style: TextStyle(
                                color: Color(0xFFFFD54F), // Sunflower Gold
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 2,
                                shadows: [
                                  Shadow(color: Colors.black, blurRadius: 2, offset: Offset(0, 1)),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            // Golden wreath circle containing winning cow
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFF3E2F23).withOpacity(0.6),
                                shape: BoxShape.circle,
                                border: Border.all(color: const Color(0xFFFFD54F), width: 3),
                              ),
                              child: Text(
                                winner.emoji,
                                style: const TextStyle(fontSize: 46),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              winner.name.toUpperCase(),
                              style: TextStyle(
                                color: winner.color == const Color(0xFFECEFF1) ? Colors.white : winner.color,
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1,
                                shadows: const [
                                  Shadow(color: Colors.black, blurRadius: 4, offset: Offset(0, 1.5)),
                                ],
                              ),
                            ),
                            Text(
                              'Payout multiplier: ${winner.odds}x',
                              style: const TextStyle(
                                color: Color(0xFFC8E6C9),
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Net Profit/Loss wooden plank card
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 18),
                        decoration: BoxDecoration(
                          color: const Color(0xFF261D15).withOpacity(0.9), // Barn Wood
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFF3E2F23), width: 2),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'INCOME NET CHANGE:',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 12,
                                letterSpacing: 0.5,
                              ),
                            ),
                            Text(
                              netChange >= 0
                                  ? '+\$${netChange.toStringAsFixed(2)}'
                                  : '-\$${netChange.abs().toStringAsFixed(2)}',
                              style: TextStyle(
                                color: netChange >= 0 ? const Color(0xFF81C784) : Colors.redAccent,
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                shadows: [
                                  Shadow(
                                    color: netChange >= 0 ? Colors.green.withOpacity(0.4) : Colors.redAccent.withOpacity(0.4),
                                    blurRadius: 6,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Betting statistics Chalkboard Table
                      const Text(
                        'BETTING STATISTICS LEDGER',
                        style: TextStyle(
                          color: Color(0xFFC8E6C9),
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                          shadows: [
                            Shadow(color: Color(0xD9000000), blurRadius: 4, offset: Offset(0, 1)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Chalkboard themed table container
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xEC1E2A1E), // Slate dark green chalkboard
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFF8D6E63), width: 3), // Wooden border
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black38,
                              blurRadius: 6,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(13),
                          child: Table(
                            columnWidths: const {
                              0: FlexColumnWidth(2.3),
                              1: FlexColumnWidth(1.2),
                              2: FlexColumnWidth(1.2),
                              3: FlexColumnWidth(1.5),
                            },
                            border: TableBorder.symmetric(
                              inside: const BorderSide(color: Color(0x33FFFFFF), width: 1), // Chalk separator lines
                            ),
                            children: [
                              // Table Header row (wooden header look)
                              TableRow(
                                decoration: const BoxDecoration(
                                  color: Color(0xFF2E3F2E),
                                ),
                                children: [
                                  _buildTableHeader('COW RACER'),
                                  _buildTableHeader('BET'),
                                  _buildTableHeader('STATUS'),
                                  _buildTableHeader('PAYOUT'),
                                ],
                              ),
                              // Table row for 5 cows
                              ...gameService.racers.map((r) {
                                final bet = gameService.activeBets[r.id] ?? 0.0;
                                final isWinner = r.id == winnerId;
                                final payout = isWinner ? bet * r.odds : 0.0;
                                
                                Color rowColor = Colors.white70;
                                if (bet > 0) {
                                  rowColor = isWinner ? const Color(0xFF81C784) : const Color(0xFFFF8A80);
                                } else {
                                  rowColor = Colors.grey.shade500;
                                }

                                return TableRow(
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                      child: Row(
                                        children: [
                                          Text(r.emoji, style: const TextStyle(fontSize: 14)),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text(
                                              r.name.split(' ').first.toUpperCase(),
                                              style: TextStyle(
                                                color: isWinner ? (r.color == const Color(0xFFECEFF1) ? Colors.white : r.color) : Colors.white70,
                                                fontWeight: isWinner ? FontWeight.w900 : FontWeight.normal,
                                                fontSize: 11,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    _buildTableCell('\$${bet.toStringAsFixed(0)}', rowColor),
                                    _buildTableCell(
                                      bet == 0
                                          ? '-'
                                          : (isWinner ? 'WIN' : 'LOSE'),
                                      rowColor,
                                      isBold: bet > 0,
                                    ),
                                    _buildTableCell(
                                      payout > 0 ? '+\$${payout.toStringAsFixed(0)}' : (bet > 0 ? '-\$${bet.toStringAsFixed(0)}' : '\$0'),
                                      rowColor,
                                      isBold: payout > 0,
                                    ),
                                  ],
                                );
                              }),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Updated Balance Plank Card
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Color(0x334CAF50),
                              Color(0x33FFC107),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFF3E2F23), width: 1.5),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'BARN COINS BALANCE:',
                              style: TextStyle(
                                color: Color(0xFFC8E6C9),
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.0,
                              ),
                            ),
                            Text(
                              '\$${currentBalance.toStringAsFixed(2)}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Double action buttons (Tactile 3D blocks)
                      Row(
                        children: [
                          Expanded(
                            child: GameButton(
                              text: 'RACE AGAIN',
                              onPressed: () {
                                Navigator.pushReplacementNamed(context, AppRoutes.home);
                              },
                              baseColor: const Color(0xFF4CAF50), // Green
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: GameButton(
                              text: 'RESET ALL',
                              onPressed: () {
                                gameService.clearBets();
                                Navigator.pushReplacementNamed(context, AppRoutes.home);
                              },
                              isSecondary: true,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableHeader(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFFFFD54F), // Golden chalk chalk header
          fontWeight: FontWeight.w900,
          fontSize: 10,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildTableCell(String text, Color textColor, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          text,
          style: TextStyle(
            color: textColor,
            fontWeight: isBold ? FontWeight.w900 : FontWeight.normal,
            fontSize: 11,
          ),
        ),
      ),
    );
  }
}