import 'dart:math';
import 'package:flutter/material.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  double playerPosition = 0;
  double opponentPosition = 0;
  bool gameFinished = false;
  String resultText = '';

  void movePlayer() {
    if (gameFinished) return;

    setState(() {
      playerPosition += Random().nextInt(20) + 10;
      opponentPosition += Random().nextInt(20) + 8;

      if (playerPosition >= 300 || opponentPosition >= 300) {
        gameFinished = true;

        if (playerPosition > opponentPosition) {
          resultText = 'You Win!';
        } else {
          resultText = 'You Lose!';
        }
      }
    });
  }

  void goToResult() {
    Navigator.pushReplacementNamed(
      context,
      '/result',
      arguments: resultText,
    );
  }

  void resetGame() {
    setState(() {
      playerPosition = 0;
      opponentPosition = 0;
      gameFinished = false;
      resultText = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Race'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text(
              'Tap the button to move your racer!',
              style: TextStyle(fontSize: 20),
            ),

            const SizedBox(height: 32),

            buildTrack('Player', playerPosition, Icons.directions_car),
            const SizedBox(height: 24),
            buildTrack('Opponent', opponentPosition, Icons.directions_car_filled),

            const Spacer(),

            if (gameFinished)
              Text(
                resultText,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),

            const SizedBox(height: 24),

            if (!gameFinished)
              ElevatedButton(
                onPressed: movePlayer,
                child: const Text('Move'),
              )
            else
              Column(
                children: [
                  ElevatedButton(
                    onPressed: goToResult,
                    child: const Text('View Result'),
                  ),
                  TextButton(
                    onPressed: resetGame,
                    child: const Text('Play Again'),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget buildTrack(String name, double position, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(name),
        const SizedBox(height: 8),
        Stack(
          children: [
            Container(
              height: 60,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            Positioned(
              left: position.clamp(0, 300),
              top: 10,
              child: Icon(
                icon,
                size: 40,
              ),
            ),
          ],
        ),
      ],
    );
  }
}