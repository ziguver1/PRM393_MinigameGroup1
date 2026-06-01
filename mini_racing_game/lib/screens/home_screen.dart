import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/audio_service.dart';
import '../utils/app_routes.dart';
import '../widgets/game_button.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  double currentBalance = 0.0;
  String email = '';
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    
    // Start background music loop playback
    AudioService().playBgm();

    // Pulse animation for the Play button to make the UI feel alive
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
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

  void logout() async {
    // Stop background music on logout
    await AudioService().stopBgm();
    await AuthService.logout();
    if (mounted) {
      Navigator.pushReplacementNamed(context, AppRoutes.login);
    }
  }

  void _showSettingsDialog() {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Cài đặt',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (context, anim1, anim2) {
        return const SizedBox.shrink();
      },
      transitionBuilder: (context, anim1, anim2, child) {
        return Transform.scale(
          scale: anim1.value,
          child: FadeTransition(
            opacity: anim1,
            child: StatefulBuilder(
              builder: (context, setDialogState) {
                return AlertDialog(
                  backgroundColor: const Color(0xFF261D15), // Warm Barn Wood Dark
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                    side: const BorderSide(color: Color(0xFF8D6E63), width: 3), // Wood plank border
                  ),
                  title: Row(
                    children: [
                      const Icon(Icons.settings, color: Color(0xFFFFC107)),
                      const SizedBox(width: 10),
                      Text(
                        'CÀI ĐẶT',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                          shadows: [
                            Shadow(color: Colors.black.withOpacity(0.5), blurRadius: 2),
                          ],
                        ),
                      ),
                    ],
                  ),
                  content: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                      // BGM Volume Slider
                      const Text(
                        'ÂM LƯỢNG NHẠC NỀN:',
                        style: TextStyle(
                          color: Color(0xFFFFC107),
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF131A12),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFF3E2F23)),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              AudioService().bgmVolume == 0.0 ? Icons.volume_off : Icons.music_note,
                              color: AudioService().bgmVolume == 0.0 ? Colors.grey : const Color(0xFF4CAF50),
                            ),
                            Expanded(
                              child: Slider(
                                value: AudioService().bgmVolume * 100,
                                min: 0.0,
                                max: 100.0,
                                activeColor: const Color(0xFF4CAF50),
                                inactiveColor: Colors.grey.shade800,
                                onChangeEnd: (val) {
                                  AudioService().playClick();
                                },
                                onChanged: (val) async {
                                  await AudioService().setBgmVolume(val / 100.0);
                                  setDialogState(() {});
                                  setState(() {});
                                },
                              ),
                            ),
                            SizedBox(
                              width: 38,
                              child: Text(
                                '${(AudioService().bgmVolume * 100).toStringAsFixed(0)}%',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // SFX Volume Slider
                      const Text(
                        'ÂM LƯỢNG HIỆU ỨNG GAME:',
                        style: TextStyle(
                          color: Color(0xFFFFC107),
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF131A12),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFF3E2F23)),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              AudioService().sfxVolume == 0.0 ? Icons.volume_off : Icons.volume_up,
                              color: AudioService().sfxVolume == 0.0 ? Colors.grey : const Color(0xFF4CAF50),
                            ),
                            Expanded(
                              child: Slider(
                                value: AudioService().sfxVolume * 100,
                                min: 0.0,
                                max: 100.0,
                                activeColor: const Color(0xFF4CAF50),
                                inactiveColor: Colors.grey.shade800,
                                onChangeEnd: (val) {
                                  AudioService().playClick();
                                },
                                onChanged: (val) async {
                                  await AudioService().setSfxVolume(val / 100.0);
                                  setDialogState(() {});
                                  setState(() {});
                                },
                              ),
                            ),
                            SizedBox(
                              width: 38,
                              child: Text(
                                '${(AudioService().sfxVolume * 100).toStringAsFixed(0)}%',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Add Funds Row
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF131A12),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFF3E2F23)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Thiếu xu?',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  'Nhận ngay \$100 miễn phí',
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFFFC107),
                                foregroundColor: Colors.black,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              ),
                              onPressed: () async {
                                AudioService().playClick();
                                final messenger = ScaffoldMessenger.of(context);
                                await AuthService.addFunds(100.0);
                                _loadUserData();
                                messenger.showSnackBar(
                                  const SnackBar(
                                    content: Text('Nhận thành công \$100! 🪙'),
                                    backgroundColor: Colors.green,
                                    duration: Duration(seconds: 1),
                                  ),
                                );
                                setDialogState(() {});
                              },
                              child: const Text(
                                r'+$100',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Help Rules Board
                      const Text(
                        'HƯỚNG DẪN CHƠI:',
                        style: TextStyle(
                          color: Color(0xFFFFC107),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0x7F131A12),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFF3E2F23)),
                        ),
                        child: const Text(
                          '1. Nhấn CHƠI NGAY để vào trường đua.\n'
                          '2. Chọn bò và đặt cược số xu mong muốn.\n'
                          '3. Bắt đầu cuộc đua và theo dõi các chú bò chạy!\n'
                          '4. Người thắng nhận xu thưởng nhân theo tỷ lệ cược.',
                          style: TextStyle(
                            color: Color(0xFFECEFF1),
                            fontSize: 11.5,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                  actions: [
                    TextButton(
                      onPressed: () {
                        AudioService().playClick();
                        Navigator.pop(context);
                      },
                      child: const Text(
                        'ĐÓNG',
                        style: TextStyle(
                          color: Color(0xFFFFC107),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 1. Full-screen farm background image (HomeBG1.png)
          Positioned.fill(
            child: Image.asset(
              'assets/images/HomeBG1.png',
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

          // Dark overlay with slight blur for premium contrast
          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.35),
            ),
          ),

          // 2. Main content overlay
          Positioned.fill(
            child: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                      child: IntrinsicHeight(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Top Status Panel (Jockey info & Coins)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                // User greeting plaque
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF261D15).withOpacity(0.9), // Barn Wood
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: const Color(0xFF8D6E63), width: 1.5),
                                  ),
                                  child: Row(
                                    children: [
                                      const Text('🏇', style: TextStyle(fontSize: 16)),
                                      const SizedBox(width: 8),
                                      ConstrainedBox(
                                        constraints: const BoxConstraints(maxWidth: 120),
                                        child: Text(
                                          email.isNotEmpty ? email.split('@').first : 'Nài đua',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w900,
                                            fontSize: 13,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                // Balance Plaque
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF261D15).withOpacity(0.9),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: const Color(0xFFFFC107), width: 1.5),
                                  ),
                                  child: Row(
                                    children: [
                                      const Text('🪙', style: TextStyle(fontSize: 16)),
                                      const SizedBox(width: 6),
                                      Text(
                                        '\$${currentBalance.toStringAsFixed(1)}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w900,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),

                            const Spacer(flex: 2),

                            // Middle Game Title Logo
                            Column(
                              children: [
                                const Text(
                                  '🐄',
                                  style: TextStyle(
                                    fontSize: 76,
                                    shadows: [
                                      Shadow(color: Colors.black54, blurRadius: 10, offset: Offset(0, 4)),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'ĐUA BÒ BẢY NÚI',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 36,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 2.0,
                                    shadows: [
                                      const Shadow(
                                        color: Color(0xFF4CAF50),
                                        blurRadius: 12,
                                      ),
                                      Shadow(
                                        color: const Color(0xFFFFC107).withOpacity(0.8),
                                        blurRadius: 24,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                ),
                                const Text(
                                  'LỄ HỘI ĐUA BÒ TRUYỀN THỐNG',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Color(0xFFA5D6A7), // Light green-ish silver
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 4.0,
                                    shadows: [
                                      Shadow(color: Colors.black, blurRadius: 4, offset: Offset(0, 1.5)),
                                    ],
                                  ),
                                ),
                              ],
                            ),

                            const Spacer(flex: 3),

                            // Action Buttons Column
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  // Play Button with Pulse animation
                                  ScaleTransition(
                                    scale: _pulseAnimation,
                                    child: GameButton(
                                      text: 'CHƠI NGAY',
                                      onPressed: () {
                                        Navigator.pushNamed(context, AppRoutes.lobby).then((_) {
                                          // Refresh current balance on returning from Lobby/Game
                                          _loadUserData();
                                        });
                                      },
                                      baseColor: const Color(0xFF4CAF50), // Grass Green
                                    ),
                                  ),
                                  const SizedBox(height: 16),

                                  // Settings Button (Glassmorphic look)
                                  GameButton(
                                    text: 'CÀI ĐẶT',
                                    onPressed: _showSettingsDialog,
                                    baseColor: const Color(0xFFFFB300), // Amber/Gold
                                  ),
                                  const SizedBox(height: 16),

                                  // Logout Button (Sleek Red Accent)
                                  GameButton(
                                    text: 'ĐĂNG XUẤT',
                                    onPressed: logout,
                                    baseColor: const Color(0xFFD32F2F), // Dark Rustic Red
                                  ),
                                  const SizedBox(height: 10),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        ],
      ),
    );
  }
}