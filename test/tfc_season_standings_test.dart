import 'package:flutter_test/flutter_test.dart';
import 'package:tfc_official/models/tfc_season_standings.dart';

void main() {
  group('TFC season standings', () {
    test('calculates points, goal difference and table order from confirmed results', () {
      final matches = [
        _match('1', 'A', 'Alpha', 'B', 'Beta', 2, 0),
        _match('2', 'B', 'Beta', 'C', 'Gamma', 1, 1),
        _match('3', 'C', 'Gamma', 'A', 'Alpha', 3, 0),
        _match('4', 'A', 'Alpha', 'C', 'Gamma', 4, 0, confirmed: false),
      ];

      final table = TfcSeasonStandingsCalculator.calculate(matches, 2026);

      expect(table.map((team) => team.teamName).toList(), ['Gamma', 'Alpha', 'Beta']);
      expect(table[0].played, 2);
      expect(table[0].points, 4);
      expect(table[0].goalDifference, 2);
      expect(table[1].points, 3);
      expect(table[1].played, 2);
      expect(table[2].points, 1);
    });

    test('ignores results from other seasons', () {
      final table = TfcSeasonStandingsCalculator.calculate([
        _match('1', 'A', 'Alpha', 'B', 'Beta', 5, 0, year: 2025),
      ], 2026);
      expect(table, isEmpty);
    });

    test('uses alphabetical order only after sporting tie-breaks', () {
      final table = TfcSeasonStandingsCalculator.calculate([
        _match('1', 'A', 'Alpha', 'B', 'Beta', 1, 0),
        _match('2', 'C', 'Charlie', 'D', 'Delta', 1, 0),
      ], 2026);
      expect(table.map((team) => team.teamName).toList(), ['Alpha', 'Charlie', 'Beta', 'Delta']);
      expect(table[0].points, 3);
      expect(table[1].points, 3);
    });
  });
}

TfcSeasonMatchRecord _match(
  String id,
  String homeId,
  String homeName,
  String awayId,
  String awayName,
  int homeGoals,
  int awayGoals, {
  int year = 2026,
  bool confirmed = true,
}) => TfcSeasonMatchRecord(
  id: id,
  seasonYear: year,
  tournamentName: 'TFC League',
  homeTeamId: homeId,
  homeTeamName: homeName,
  awayTeamId: awayId,
  awayTeamName: awayName,
  homeGoals: homeGoals,
  awayGoals: awayGoals,
  matchDate: '$year-01-01',
  isConfirmed: confirmed,
);
