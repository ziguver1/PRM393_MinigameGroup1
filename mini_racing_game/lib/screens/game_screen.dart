import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../services/game_service.dart';
import '../services/audio_service.dart';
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
  final Map<int, double> racerEffectTicks = {1: 0.0, 2: 0.0, 3: 0.0, 4: 0.0, 5: 0.0};
  String _liveCommentary = 'CUỘC ĐUA BẮT ĐẦU!';
  Color _commentaryColor = Colors.amber;
  double _commentaryCooldown = 0.0;
  DateTime? _lastTickTime;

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
    // Play the start countdown SFX (123Go.mp3)
    AudioService().playCountdown();

    // Use 1375 ms intervals to make the entire sequence (3, 2, 1, GO!) last exactly 5.5 seconds.
    _countdownTimer = Timer.periodic(const Duration(milliseconds: 1375), (timer) {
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
    _lastTickTime = DateTime.now();
    
    // Smooth high-frequency tick rate at 15 milliseconds (~66fps update cycle)
    _raceTimer = Timer.periodic(const Duration(milliseconds: 15), (timer) {
      if (!mounted) return;

      final DateTime now = DateTime.now();
      final double dt;
      if (_lastTickTime == null) {
        dt = 1.0;
      } else {
        final int elapsedMs = now.difference(_lastTickTime!).inMilliseconds;
        dt = (elapsedMs / 15.0).clamp(0.1, 3.0);
      }
      _lastTickTime = now;

      setState(() {
        _wobbleTick++;
        if (_commentaryCooldown > 0.0) {
          _commentaryCooldown = (_commentaryCooldown - dt).clamp(0.0, double.infinity);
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
            double ticksLeft = racerEffectTicks[racer.id] ?? 0.0;
            String currentEffect = racerEffects[racer.id] ?? '';

            if (ticksLeft > 0.0) {
              ticksLeft = (ticksLeft - dt).clamp(0.0, double.infinity);
              racerEffectTicks[racer.id] = ticksLeft;
              if (ticksLeft == 0.0) {
                racerEffects[racer.id] = '';
                currentEffect = '';
              }
            }

            // Random chance to trigger effects if racer has no active effect
            if (currentEffect.isEmpty) {
              final diceRoll = random.nextDouble();
              final double triggerSprintChance = 0.0036 * dt;
              final double triggerStumbleChance = 0.0030 * dt;
              
              if (diceRoll < triggerSprintChance) { // ~1.2% chance per tick to sprint
                racerEffects[racer.id] = 'sprint';
                racerEffectTicks[racer.id] = (random.nextInt(30) + 40).toDouble(); // 40-69 ticks (~0.6s - 1s)
                currentEffect = 'sprint';
                AudioService().playMoo(); // Play cow mooing sound on sprint
                
                // Add sprint commentary
                if (_commentaryCooldown == 0.0) {
                  final sprintPhrases = [
                    '${racer.name} bứt phá lao lên! 🔥',
                    '${racer.name} tăng tốc bất ngờ! ⚡',
                    '${racer.name} đang phi nước đại! 🚀',
                  ];
                  _liveCommentary = sprintPhrases[random.nextInt(sprintPhrases.length)];
                  _commentaryColor = racer.color;
                  _commentaryCooldown = 60.0; // Cooldown of ~0.9 seconds (60 ticks at 15ms)
                }
              } else if (diceRoll < triggerSprintChance + triggerStumbleChance) { // chance to stumble
                racerEffects[racer.id] = 'stumble';
                racerEffectTicks[racer.id] = (random.nextInt(20) + 20).toDouble(); // 20-39 ticks (~0.3s - 0.6s)
                currentEffect = 'stumble';
                AudioService().playMoo(); // Play cow mooing sound on stumble

                // Add stumble commentary
                if (_commentaryCooldown == 0.0) {
                  final stumblePhrases = [
                    '${racer.name} vấp vũng bùn! 💦',
                    '${racer.name} bị trượt chân nhẹ!',
                    'Chú ý! ${racer.name} đang loạng choạng!',
                  ];
                  _liveCommentary = stumblePhrases[random.nextInt(stumblePhrases.length)];
                  _commentaryColor = Colors.orangeAccent;
                  _commentaryCooldown = 50.0;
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

            currentPos = (currentPos + increment * dt).clamp(0.0, 1.0);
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
        } else if (_commentaryCooldown == 0.0) {
          // Highlight leader
          final leader = gameService.racers.firstWhere((r) => r.id == potentialWinner);
          _liveCommentary = '${leader.name} vươn lên dẫn đầu! 👑';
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
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double trackHeight = (screenHeight * 0.08).clamp(24.0, 36.0);
    final double bottomPadding = (screenHeight * 0.08).clamp(20.0, 48.0);
    final double spacing = (screenHeight * 0.008).clamp(2.0, 4.0);

    return Scaffold(
      backgroundColor: const Color(0xFF131A12), // Deep Grassy Soil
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
                      // Compact Title Header
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4.0),
                        child: Text(
                          'ĐƯỜNG ĐUA AN GIANG',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: (screenHeight * 0.05).clamp(13.0, 16.0),
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                            shadows: const [
                              Shadow(color: Colors.black, blurRadius: 4, offset: Offset(0, 1)),
                            ],
                          ),
                        ),
                      ),
                      // Race Status indicator board
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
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
                      SizedBox(height: spacing),
                      _buildSkyLegendPanel(),
                      SizedBox(height: spacing),

                      // Spacer to push the racing lanes to the bottom (dirt road area)
                      const Spacer(),

                      // Tracks column positioned over the dirt road
                      Padding(
                        padding: EdgeInsets.only(bottom: bottomPadding),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: gameService.racers.map((racer) {
                            final pos = racerPositions[racer.id] ?? 0.0;
                            final hasBet = (gameService.activeBets[racer.id] ?? 0.0) > 0;
                            final effect = racerEffects[racer.id] ?? '';

                            final isRunning = pos > 0.0 && pos < 1.0;
                            // Smooth sine-wave vertical hopping curve (always hopping up, landing back on track)
                            final double frequency = effect == 'sprint' ? 0.55 : (effect == 'stumble' ? 0.2 : 0.35);
                            final double amplitude = effect == 'sprint' ? 6.5 : (effect == 'stumble' ? 3.0 : 5.0);
                            final double hop = isRunning
                                ? - (sin((_wobbleTick * frequency) + racer.id * 1.5).abs() * amplitude)
                                : 0.0;

                            return RacingTrack(
                              key: ValueKey('racing_track_${racer.id}'),
                              racer: racer,
                              position: pos,
                              hasBet: hasBet,
                              hopOffset: hop,
                              wobbleTick: _wobbleTick,
                              activeEffect: effect,
                              trackHeight: trackHeight,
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

  Widget _buildSkyLegendPanel() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      decoration: BoxDecoration(
        color: const Color(0x991E2A1E), // Semi-transparent dark slate green to stand out against sky clouds
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0x66FFC107), width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: gameService.racers.map((racer) {
            final hasBet = (gameService.activeBets[racer.id] ?? 0.0) > 0;
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF261D15).withOpacity(0.85), // Earthen Barn Wood
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: hasBet ? const Color(0xFFFFC107) : racer.color.withOpacity(0.5),
                  width: hasBet ? 1.5 : 1.0,
                ),
                boxShadow: hasBet ? [
                  BoxShadow(
                    color: const Color(0xFFFFC107).withOpacity(0.3),
                    blurRadius: 4,
                    spreadRadius: 0.5,
                  )
                ] : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1.5),
                    decoration: BoxDecoration(
                      color: racer.color.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'L${racer.id}',
                      style: TextStyle(
                        color: racer.color,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    racer.emoji,
                    style: const TextStyle(fontSize: 13),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    racer.name.split(' ').first.toUpperCase(),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: hasBet ? FontWeight.w900 : FontWeight.bold,
                    ),
                  ),
                  if (hasBet) ...[
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.star,
                      color: Color(0xFFFFC107),
                      size: 10,
                    ),
                  ],
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildStatusText() {
    if (!_raceStarted) {
      return const Text(
        'CÁC CHÚ BÒ ĐANG KHỞI ĐỘNG...',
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
        'CHIẾN THẮNG: ${winner.name.toUpperCase()} ${winner.emoji}!',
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
      countText = 'XUẤT PHÁT!';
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
              scale: _countdown == 0 ? 1.2 : 1.0,
              duration: const Duration(milliseconds: 300),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  countText,
                  style: TextStyle(
                    color: lightColor,
                    fontSize: 64,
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
                    'CUỘC ĐUA KẾT THÚC!',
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
                    'Đang tính toán tiền thưởng...',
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