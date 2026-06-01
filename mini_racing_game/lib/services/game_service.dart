import 'package:flutter/material.dart';
import '../models/racer_model.dart';
import 'auth_service.dart';

class GameService {
  static final GameService _instance = GameService._internal();
  factory GameService() => _instance;
  GameService._internal();

  final List<RacerModel> racers = [
    RacerModel(
      id: 1,
      name: 'Milky Daisy',
      emoji: '🐄',
      color: const Color(0xFFECEFF1), // Dairy cow grey-white
      odds: 1.8,
      rating: 'Ứng cử viên số 1 (1.8x)',
    ),
    RacerModel(
      id: 2,
      name: 'Golden Horn',
      emoji: '🐂',
      color: const Color(0xFFFFB300), // Golden Ox Amber
      odds: 2.2,
      rating: 'Đối thủ nặng ký (2.2x)',
    ),
    RacerModel(
      id: 3,
      name: 'Muddy Buffalo',
      emoji: '🐃',
      color: const Color(0xFF78909C), // Water Buffalo Charcoal
      odds: 2.8,
      rating: 'Ưa đường bùn lầy (2.8x)',
    ),
    RacerModel(
      id: 4,
      name: 'Bison Blazer',
      emoji: '🦬',
      color: const Color(0xFF8D6E63), // Brown Bison
      odds: 3.5,
      rating: 'Bền bỉ dẻo dai (3.5x)',
    ),
    RacerModel(
      id: 5,
      name: 'Bessie Bolt',
      emoji: '🐮',
      color: const Color(0xFFFF8A80), // Cute Calf Peach
      odds: 4.5,
      rating: 'Ngựa ô bất ngờ (4.5x)',
    ),
  ];

  int? lastWinnerId;
  double? lastNetChange;

  // Store bets: racerId -> bet amount
  final Map<int, double> _activeBets = {1: 0.0, 2: 0.0, 3: 0.0, 4: 0.0, 5: 0.0};

  Map<int, double> get activeBets => Map.unmodifiable(_activeBets);

  double get totalBetAmount => _activeBets.values.fold(0.0, (sum, val) => sum + val);

  double get remainingBalance {
    final currentBalance = AuthService.currentUser?.balance ?? 0.0;
    return currentBalance - totalBetAmount;
  }

  void placeBet(int racerId, double amount) {
    if (!_activeBets.containsKey(racerId)) return;
    _activeBets[racerId] = amount;
  }

  void clearBets() {
    _activeBets.updateAll((key, value) => 0.0);
  }

  // Resolves the race results, updates database, and returns net balance change
  Future<double> resolveRace(int winnerId) async {
    final currentBalance = AuthService.currentUser?.balance ?? 0.0;
    final winningBet = _activeBets[winnerId] ?? 0.0;
    final payout = winningBet * (racers.firstWhere((r) => r.id == winnerId).odds);
    
    // Net profit/loss: payout from winning racer - total amount bet
    final netGainLoss = payout - totalBetAmount;
    
    final newBalance = currentBalance + netGainLoss;
    await AuthService.updateBalance(newBalance);
    
    lastWinnerId = winnerId;
    lastNetChange = netGainLoss;
    
    return netGainLoss;
  }
}
