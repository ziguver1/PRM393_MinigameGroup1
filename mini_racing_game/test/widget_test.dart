import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mini_racing_game/services/auth_service.dart';
import 'package:mini_racing_game/services/game_service.dart';

void main() {
  setUp(() async {
    // Mock SharedPreferences before each test
    SharedPreferences.setMockInitialValues({});
    await AuthService.init();
  });

  group('Authentication Service Tests', () {
    test('Register and Login flow works', () async {
      final registerSuccess = await AuthService.register('test@example.com', 'password123');
      expect(registerSuccess, isTrue);

      final loginSuccess = await AuthService.login('test@example.com', 'password123');
      expect(loginSuccess, isTrue);
      expect(AuthService.currentUser, isNotNull);
      expect(AuthService.currentUser!.email, equals('test@example.com'));
      expect(AuthService.currentUser!.balance, equals(100.0));
    });

    test('Duplicate registrations are rejected', () async {
      await AuthService.register('dup@example.com', 'pwd');
      final success = await AuthService.register('dup@example.com', 'pwd2');
      expect(success, isFalse);
    });

    test('Add funds supplements user balance correctly', () async {
      await AuthService.register('fundtest@example.com', 'pwd');
      await AuthService.login('fundtest@example.com', 'pwd');
      expect(AuthService.currentUser!.balance, equals(100.0));

      await AuthService.addFunds(150.0);
      expect(AuthService.currentUser!.balance, equals(250.0));
    });
  });

  group('Game Logic & Betting Service Tests', () {
    test('Initial bets are zero', () async {
      final gameService = GameService();
      gameService.clearBets();
      expect(gameService.totalBetAmount, equals(0.0));
      expect(gameService.activeBets[1], equals(0.0));
    });

    test('Placing bets deducts from remaining balance', () async {
      await AuthService.register('gambler@example.com', 'pwd');
      await AuthService.login('gambler@example.com', 'pwd');

      final gameService = GameService();
      gameService.clearBets();
      
      gameService.placeBet(1, 20.0);
      gameService.placeBet(2, 30.0);

      expect(gameService.totalBetAmount, equals(50.0));
      expect(gameService.remainingBalance, equals(50.0)); // 100.0 - 50.0
    });

    test('Resolving a winning bet updates balance correctly', () async {
      await AuthService.register('winner@example.com', 'pwd');
      await AuthService.login('winner@example.com', 'pwd');

      final gameService = GameService();
      gameService.clearBets();
      
      // Milky Daisy has odds 1.8x
      gameService.placeBet(1, 40.0);
      
      // Resolve race: Milky Daisy wins
      final netGainLoss = await gameService.resolveRace(1);

      // Total bet = 40. Payout = 40 * 1.8 = 72. Net gain = +32.
      expect(netGainLoss, equals(32.0));
      expect(AuthService.currentUser!.balance, equals(132.0));
      expect(gameService.lastWinnerId, equals(1));
    });

    test('Resolving a losing bet updates balance correctly', () async {
      await AuthService.register('loser@example.com', 'pwd');
      await AuthService.login('loser@example.com', 'pwd');

      final gameService = GameService();
      gameService.clearBets();
      
      // Bet on Milky Daisy (odds 1.8x) and Golden Horn (odds 2.2x)
      gameService.placeBet(1, 20.0);
      gameService.placeBet(2, 30.0);
      
      // Resolve race: Muddy Buffalo (ID 3) wins (which has 0 bet)
      final netGainLoss = await gameService.resolveRace(3);

      // Total bet = 50. Payout = 0. Net gain = -50.
      expect(netGainLoss, equals(-50.0));
      expect(AuthService.currentUser!.balance, equals(50.0));
      expect(gameService.lastWinnerId, equals(3));
    });
  });
}
