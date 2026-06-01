import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/game_service.dart';
import '../services/audio_service.dart';
import '../utils/app_routes.dart';
import '../widgets/game_button.dart';
import '../widgets/racer_card.dart';
import '../widgets/score_panel.dart';

class LobbyScreen extends StatefulWidget {
  const LobbyScreen({super.key});

  @override
  State<LobbyScreen> createState() => _LobbyScreenState();
}

class _LobbyScreenState extends State<LobbyScreen> {
  final GameService gameService = GameService();
  double currentBalance = 0.0;
  String email = '';

  @override
  void initState() {
    super.initState();
    _loadUserData();
    // Start background music loop playback if not muted
    AudioService().playBgm();
  }

  @override
  void dispose() {
    // Note: Do not stop BGM here because we might be returning to Main Menu
    // which also uses the same BGM. Only stop BGM when navigating to the race.
    super.dispose();
  }

  void _loadUserData() {
    final user = AuthService.currentUser;
    if (user != null) {
      setState(() {
        currentBalance = user.balance;
        email = user.email;
      });
    }
  }

  void _onBetChanged(int racerId, double newBet) {
    setState(() {
      gameService.placeBet(racerId, newBet);
    });
  }

  void startGame() async {
    if (gameService.totalBetAmount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng đặt cược ít nhất một con bò để bắt đầu!'),
          backgroundColor: Colors.amber,
        ),
      );
      return;
    }
    // Stop BGM when entering the race
    await AudioService().stopBgm();
    if (mounted) {
      Navigator.pushNamed(context, AppRoutes.game).then((result) {
        if (result == true) {
          if (mounted) {
            Navigator.pushNamed(context, AppRoutes.result).then((_) {
              _loadUserData();
              AudioService().playBgm();
            });
          }
        } else {
          _loadUserData();
          AudioService().playBgm();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalBet = gameService.totalBetAmount;
    final remaining = gameService.remainingBalance;

    // Detect orientation to handle layout scaling responsively
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;

    return Scaffold(
      backgroundColor: const Color(0xFF131A12), // Deep Grassy Soil
      appBar: AppBar(
        backgroundColor: Colors.black45, // Semi-transparent appbar overlay
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'SÂN VẬN ĐỘNG BẢY NÚI',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
          ),
        ),
      ),
      body: Stack(
        children: [
          // 1. Full-screen farm background image with fallback
          Positioned.fill(
            child: Image.asset(
              'assets/images/BGCowRace.png',
              fit: BoxFit.cover,
              color: Colors.black.withOpacity(0.3), // Slightly dim for UI readability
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
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: isLandscape
                    ? Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Left Column: User details, balance, and start race actions
                        Expanded(
                          flex: 5,
                          child: SingleChildScrollView(
                            physics: const BouncingScrollPhysics(),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                ScorePanel(
                                  username: email.isNotEmpty ? email.split('@').first : 'Nài đua',
                                  balance: remaining,
                                  totalBet: totalBet,
                                ),
                                const SizedBox(height: 16),
                                if (totalBet == 0)
                                  const Padding(
                                    padding: EdgeInsets.only(bottom: 8.0),
                                    child: Text(
                                      'Đặt cược ít nhất một con bò để bắt đầu đua!',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Color(0xFFFFD54F),
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        shadows: [
                                          Shadow(color: Colors.black, blurRadius: 2, offset: Offset(0, 1)),
                                        ],
                                      ),
                                    ),
                                  ),
                                GameButton(
                                  text: 'BẮT ĐẦU ĐUA',
                                  onPressed: totalBet > 0 ? startGame : null,
                                  baseColor: const Color(0xFF4CAF50), // Grass Green
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 24),
                        // Right Column: Cow List and betting card selectors
                        Expanded(
                          flex: 7,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'CHỌN BÒ & ĐẶT CƯỢC',
                                    style: TextStyle(
                                      color: Color(0xFFC8E6C9), // Light grassy green
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1.5,
                                      shadows: [
                                        Shadow(color: Colors.black, blurRadius: 2, offset: Offset(0, 1)),
                                      ],
                                    ),
                                  ),
                                  TextButton.icon(
                                    onPressed: () async {
                                      await AuthService.addFunds(100.0);
                                      _loadUserData();
                                    },
                                    icon: const Icon(Icons.add, size: 14, color: Color(0xFFFFD54F)),
                                    label: const Text(
                                      r'NHẬN $100',
                                      style: TextStyle(
                                        color: Color(0xFFFFD54F),
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    style: TextButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      minimumSize: Size.zero,
                                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Expanded(
                                child: ListView.builder(
                                  physics: const BouncingScrollPhysics(),
                                  itemCount: gameService.racers.length,
                                  itemBuilder: (context, index) {
                                    final racer = gameService.racers[index];
                                    final currentBetOnRacer = gameService.activeBets[racer.id] ?? 0.0;
                                    final maxAllowed = remaining + currentBetOnRacer;

                                    return RacerCard(
                                      racer: racer,
                                      currentBet: currentBetOnRacer,
                                      maxAllowedBet: maxAllowed,
                                      onBetChanged: (newBet) => _onBetChanged(racer.id, newBet),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Score Panel Card
                        ScorePanel(
                          username: email.isNotEmpty ? email.split('@').first : 'Nài đua',
                          balance: remaining,
                          totalBet: totalBet,
                        ),
                        const SizedBox(height: 18),
                        
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'CHỌN BÒ & ĐẶT CƯỢC',
                              style: TextStyle(
                                color: Color(0xFFC8E6C9), // Light grassy green
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.5,
                                shadows: [
                                  Shadow(color: Colors.black, blurRadius: 2, offset: Offset(0, 1)),
                                ],
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () async {
                                await AuthService.addFunds(100.0);
                                _loadUserData();
                              },
                              icon: const Icon(Icons.add, size: 14, color: Color(0xFFFFD54F)),
                              label: const Text(
                                r'NHẬN $100',
                                style: TextStyle(
                                  color: Color(0xFFFFD54F),
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        // Scrollable list of 5 cows
                        Expanded(
                          child: ListView.builder(
                            physics: const BouncingScrollPhysics(),
                            itemCount: gameService.racers.length,
                            itemBuilder: (context, index) {
                              final racer = gameService.racers[index];
                              final currentBetOnRacer = gameService.activeBets[racer.id] ?? 0.0;
                              final maxAllowed = remaining + currentBetOnRacer;

                              return RacerCard(
                                racer: racer,
                                currentBet: currentBetOnRacer,
                                maxAllowedBet: maxAllowed,
                                onBetChanged: (newBet) => _onBetChanged(racer.id, newBet),
                              );
                            },
                          ),
                        ),
                        
                        // Bottom Start Action Button
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (totalBet == 0)
                                const Padding(
                                  padding: EdgeInsets.only(bottom: 6.0),
                                  child: Text(
                                    'Đặt cược ít nhất một con bò để bắt đầu đua!',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Color(0xFFFFD54F),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      shadows: [
                                        Shadow(color: Colors.black, blurRadius: 2, offset: Offset(0, 1)),
                                      ],
                                    ),
                                  ),
                                ),
                              GameButton(
                                text: 'BẮT ĐẦU ĐUA',
                                onPressed: totalBet > 0 ? startGame : null,
                                baseColor: const Color(0xFF4CAF50), // Grass Green
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
        ],
      ),
    );
  }
}
