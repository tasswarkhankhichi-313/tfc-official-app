import 'package:flutter_test/flutter_test.dart';
import 'package:tfc_official/services/tfc_draw_generator.dart';

void main() {
  const generator = TfcDrawGenerator();

  group('TFC draw generator', () {
    test('distributes teams evenly across groups', () {
      final groups = generator.generateGroups(
        ['A', 'B', 'C', 'D', 'E'],
        groupCount: 2,
      );
      expect(groups['Group A'], ['A', 'C', 'E']);
      expect(groups['Group B'], ['B', 'D']);
    });

    test('creates the expected round-robin match count for four teams', () {
      final rounds = generator.generateLeague(['A', 'B', 'C', 'D']);
      expect(rounds.length, 3);
      expect(rounds.values.fold<int>(0, (sum, matches) => sum + matches.length), 6);
      for (final matches in rounds.values) {
        expect(matches.length, 2);
        expect(matches.every((match) => !match.isBye), isTrue);
      }
    });

    test('adds a bye for odd-sized league groups', () {
      final rounds = generator.generateLeague(['A', 'B', 'C']);
      expect(rounds.length, 3);
      expect(rounds.values.fold<int>(0, (sum, matches) => sum + matches.length), 6);
      expect(rounds.values.expand((matches) => matches).where((m) => m.isBye).length, 3);
    });

    test('generates a valid knockout bracket for five teams', () {
      final rounds = generator.generateKnockoutRounds(['A', 'B', 'C', 'D', 'E']);
      expect(rounds[1], hasLength(4));
      expect(rounds[1]!.where((match) => match.isBye), hasLength(3));
      expect(rounds[2], hasLength(2));
      expect(rounds[3], hasLength(1));
    });

    test('rejects duplicate and insufficient team names', () {
      expect(() => generator.generateLeague(['A', 'a']), throwsArgumentError);
      expect(() => generator.generateKnockout(['Only one']), throwsArgumentError);
    });

    test('rejects an invalid group count', () {
      expect(
        () => generator.generateGroups(['A', 'B'], groupCount: 3),
        throwsArgumentError,
      );
    });
  });
}
