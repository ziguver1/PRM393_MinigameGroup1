import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../services/game_service.dart';
import '../utils/app_routes.dart';
import '../widgets/racing_track.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final GameService gameService = GameService();
  final Map<int, double> racerPositions = {1: 0.0, 2: 0.0, 3: 0.0, 4: 0.0, 5: 0.0};

  Timer? _countdownTimer;
  Timer? _raceTimer;

  int _countdown = 3;
  bool _raceStarted = false;
  bool _raceFinished = false;
  int? _winnerId;
  bool _isResolving = false;

  // Track ticks to animate the vertical hops of running cows
  int _wobbleTick = 0;

  // States for dramatic race dynamics
  final Map<int, String> racerEffects = {1: '', 2: '', 3: '', 4: '', 5: ''};
  final Map<int, int> racerEffectTicks = {1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
  String _liveCommentary = 'THE RACE HAS BEGUN!';
  Color _commentaryColor = Colors.amber;
  int _commentaryCooldown = 0;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _raceTimer?.cancel();
    super.dispose();
  }

  void _startCountdown() {
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          if (_countdown > 1) {
            _countdown--;
          } else if (_countdown == 1) {
            _countdown = 0; // Represents "GO!"
          } else {
            timer.cancel();
            _raceStarted = true;
            _startRace();
          }
        });
      }
    });
  }

  void _startRace() {
    final random = Random();
    
    // Smooth high-frequency tick rate at 15 milliseconds (~66fps update cycle)
    _raceTimer = Timer.periodic(const Duration(milliseconds: 15), (timer) {
      if (!mounted) return;

      setState(() {
        _wobbleTick++;
        if (_commentaryCooldown > 0) {
          _commentaryCooldown--;
        }
        
        bool finished = false;
        double maxPosition = 0;
        int potentialWinner = 1;

        // Find current leader position to calculate rubber-banding
        double leaderPos = 0.0;
        for (final pos in racerPositions.values) {
          if (pos > leaderPos) {
            leaderPos = pos;
          }
        }

        for (final racer in gameService.racers) {
          double currentPos = racerPositions[racer.id] ?? 0.0;
          if (currentPos < 1.0) {
            // Update effect duration ticks
            int ticksLeft = racerEffectTicks[racer.id] ?? 0;
            String currentEffect = racerEffects[racer.id] ?? '';

            if (ticksLeft > 0) {
              ticksLeft--;
              racerEffectTicks[racer.id] = ticksLeft;
              if (ticksLeft == 0) {
                racerEffects[racer.id] = '';
                currentEffect = '';
              }
            }

            // Random chance to trigger effects if racer has no active effect
            if (currentEffect.isEmpty) {
              final diceRoll = random.nextDouble();
              if (diceRoll < 0.0036) { // ~1.2% / 3.33 chance per tick to sprint
                racerEffects[racer.id] = 'sprint';
                racerEffectTicks[racer.id] = random.nextInt(30) + 40; // 40-69 ticks (~0.6s - 1s)
                currentEffect = 'sprint';
                
                // Add sprint commentary
                if (_commentaryCooldown == 0) {
                  final sprintPhrases = [
                    '${racer.name} surges forward! 🔥',
                    'A sudden burst from ${racer.name}! ⚡',
                    '${racer.name} is sprinting! 🚀',
                  ];
                  _liveCommentary = sprintPhrases[random.nextInt(sprintPhrases.length)];
                  _commentaryColor = racer.color;
                  _commentaryCooldown = 60; // Cooldown of ~0.9 seconds (60 ticks at 15ms)
                }
              } else if (diceRoll < 0.0066) { // ~1.0% / 3.33 chance to stumble
                racerEffects[racer.id] = 'stumble';
                racerEffectTicks[racer.id] = random.nextInt(20) + 20; // 20-39 ticks (~0.3s - 0.6s)
                currentEffect = 'stumble';

                // Add stumble commentary
                if (_commentaryCooldown == 0) {
                  final stumblePhrases = [
                    '${racer.name} stumbles on mud! 💦',
                    '${racer.name} slips slightly!',
                    'Watch out! ${racer.name} is losing grip!',
                  ];
                  _liveCommentary = stumblePhrases[random.nextInt(stumblePhrases.length)];
                  _commentaryColor = Colors.orangeAccent;
                  _commentaryCooldown = 50;
                }
              }
            }

            // Calculate base speed increment based on state (scaled down for 15ms ticks)
            double increment;
            if (currentEffect == 'sprint') {
              increment = 0.0015 + random.nextDouble() * 0.0015; // 0.0015 - 0.0030
            } else if (currentEffect == 'stumble') {
              increment = 0.00003 + random.nextDouble() * 0.0002; // Almost stops
            } else {
              increment = 0.0003 + random.nextDouble() * 0.00126; // Normal (0.0003 - 0.00156)
            }

            // Rubber-banding: Catch-up logic for cows left behind
            if (leaderPos - currentPos > 0.16 && currentEffect != 'sprint') {
              // Add a subtle boost to help catch up, making it tighter
              increment += 0.0003 + random.nextDouble() * 0.00054;
            }

            currentPos = (currentPos + increment).clamp(0.0, 1.0);
            racerPositions[racer.id] = currentPos;
          }

          if (currentPos >= 1.0) {
            finished = true;
          }

          if (currentPos > maxPosition) {
            maxPosition = currentPos;
            potentialWinner = racer.id;
          }
        }

        if (finished) {
          timer.cancel();
          _raceFinished = true;
          _winnerId = potentialWinner;
          _resolveGame();
        } else if (_commentaryCooldown == 0) {
          // Highlight leader
          final leader = gameService.racers.firstWhere((r) => r.id == potentialWinner);
          _liveCommentary = '${leader.name} takes the lead! 👑';
          _commentaryColor = leader.color;
        }
      });
    });
  }

  void _resolveGame() async {
    if (_winnerId == null || _isResolving) return;
    _isResolving = true;

    await gameService.resolveRace(_winnerId!);

    await Future.delayed(const Duration(milliseconds: 1800));
    if (mounted) {
      Navigator.pushReplacementNamed(context, AppRoutes.result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF131A12), // Deep Grassy Soil
      appBar: AppBar(
        backgroundColor: Colors.black45, // Semi-transparent overlay for appbar readability
        elevation: 0,
        leading: const SizedBox.shrink(), // Remove back button during race
        title: const Text(
          'AN GIANG SPEEDWAY',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
          ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // 1. Full-screen farm background image with fallback
          Positioned.fill(
            child: Image.asset('assets/images/BGCowRace.png',
              fit: BoxFit.cover,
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
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Stack(
              children: [
                Positioned.fill(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Race Status indicator board
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xCC261D15), // Semi-transparent dark brown board
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFF3E2F23)),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Center(
                          child: _buildStatusText(),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Spacer to push the racing lanes to the bottom (dirt road area)
                      const Spacer(),

                      // Tracks column positioned over the dirt road
                      Padding(
                        padding: const EdgeInsets.only(bottom: 72), // Shift upward to avoid overlapping bottom fence
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: gameService.racers.map((racer) {
                            final pos = racerPositions[racer.id] ?? 0.0;
                            final hasBet = (gameService.activeBets[racer.id] ?? 0.0) > 0;
                            final effect = racerEffects[racer.id] ?? '';

                            final isRunning = pos > 0.0 && pos < 1.0;
                            final speedFactor = effect == 'sprint' ? 2 : 1;
                            final hop = isRunning
                                ? ((((_wobbleTick * speedFactor) ~/ 9) + racer.id) % 2 == 0 // Divided by 9 to match 15ms frame rate
                                    ? 3.0
                                    : -3.0)
                                : 0.0;

                            return RacingTrack(
                              key: ValueKey('racing_track_${racer.id}'),
                              racer: racer,
                              position: pos,
                              hasBet: hasBet,
                              hopOffset: hop,
                              wobbleTick: _wobbleTick,
                              activeEffect: effect,
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),

                // Countdown Overlay
                if (!_raceStarted)
                  Positioned.fill(child: _buildCountdownOverlay()),

                // Finish Overlay
                if (_raceFinished)
                  Positioned.fill(child: _buildFinishOverlay()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusText() {
    if (!_raceStarted) {
      return const Text(
        'WARMING UP COWS...',
        style: TextStyle(
          color: Colors.amber,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.5,
        ),
      );
    }
    if (_raceFinished) {
      final winner = gameService.racers.firstWhere((r) => r.id == _winnerId);
      return Text(
        'WINNER: ${winner.name.toUpperCase()} ${winner.emoji}!',
        style: TextStyle(
          color: winner.color,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.5,
          shadows: [
            Shadow(color: winner.color, blurRadius: 10),
          ],
        ),
      );
    }

    return Text(
      _liveCommentary.toUpperCase(),
      style: TextStyle(
        color: _commentaryColor,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.5,
      ),
    );
  }

  Widget _buildCountdownOverlay() {
    Color lightColor = Colors.red;
    String countText = '$_countdown';
    if (_countdown == 0) {
      lightColor = Colors.green;
      countText = 'GO!';
    } else if (_countdown == 1) {
      lightColor = Colors.yellow;
    }

    return Container(
      color: const Color(0xFF131A12).withOpacity(0.85),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Farm Fence Style Light Board
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF261D15),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFF3E2F23), width: 2),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildLight(Colors.red, active: _countdown >= 2),
                  const SizedBox(width: 12),
                  _buildLight(Colors.yellow, active: _countdown == 1),
                  const SizedBox(width: 12),
                  _buildLight(Colors.green, active: _countdown == 0),
                ],
              ),
            ),
            const SizedBox(height: 40),
            // Countdown text
            AnimatedScale(
              scale: _countdown == 0 ? 1.4 : 1.0,
              duration: const Duration(milliseconds: 300),
              child: Text(
                countText,
                style: TextStyle(
                  color: lightColor,
                  fontSize: 100,
                  fontWeight: FontWeight.w900,
                  shadows: [
                    Shadow(
                      color: lightColor.withOpacity(0.8),
                      blurRadius: 30,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLight(Color color, {required bool active}) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: active ? color : Colors.grey.shade900,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.black, width: 2),
        boxShadow: active
            ? [
                BoxShadow(
                  color: color.withOpacity(0.8),
                  blurRadius: 15,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
    );
  }

  Widget _buildFinishOverlay() {
    final winner = gameService.racers.firstWhere((r) => r.id == _winnerId);
    return Container(
      color: Colors.black.withOpacity(0.7),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
              decoration: BoxDecoration(
                color: const Color(0xFF261D15),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: winner.color, width: 2.0),
                boxShadow: [
                  BoxShadow(
                    color: winner.color.withOpacity(0.3),
                    blurRadius: 20,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'RACE FINISHED!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    winner.emoji,
                    style: const TextStyle(fontSize: 64),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    winner.name,
                    style: TextStyle(
                      color: winner.color,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      shadows: [
                        Shadow(color: winner.color.withOpacity(0.5), blurRadius: 10),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Loading Payouts...',
                    style: TextStyle(
                      color: Colors.grey.shade400,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}