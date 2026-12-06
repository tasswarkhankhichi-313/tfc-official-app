import '../models/tfc_annual_records.dart';
import '../models/tfc_models.dart';

/// Calculates a provisional calendar-year club table from completed matches.
///
/// TFC uses 2 points for a win, 1 for a draw and 0 for a loss. Shoot-out
/// scores are not used for league points; they only decide knockout progress.
class TfcAnnualRankingCalculator {
  const TfcAnnualRankingCalculator();

  List<TfcAnnualTeamRanking> calculate({
    required int seasonYear,
    required List<TfcClub> clubs,
    required List<TfcMatch> matches,
    required List<TfcAnnualTournamentRecord> tournamentRecords,
  }) {
    final clubById = {for (final club in clubs) club.id: club};
    final stats = <String, _ClubSeasonStats>{
      for (final club in clubs) club.id: _ClubSeasonStats(club),
    };
    final seasonMatches = matches.where((match) {
      if (match.status != TfcMatchStatus.fullTime) return false;
      final date = DateTime.tryParse(match.kickoff ?? '');
      return date != null && date.year == seasonYear;
    }).toList();

    for (final match in seasonMatches) {
      final home = stats[match.homeClubId];
      final away = stats[match.awayClubId];
      if (home == null || away == null) continue;
      home.matchesPlayed++;
      away.matchesPlayed++;
      home.goalsFor += match.homeScore;
      home.goalsAgainst += match.awayScore;
      away.goalsFor += match.awayScore;
      away.goalsAgainst += match.homeScore;

      if (match.homeScore > match.awayScore) {
        home.wins++;
        home.matchPoints += 2;
        away.losses++;
      } else if (match.homeScore < match.awayScore) {
        away.wins++;
        away.matchPoints += 2;
        home.losses++;
      } else {
        home.draws++;
        away.draws++;
        home.matchPoints++;
        away.matchPoints++;
      }
    }

    final records = tournamentRecords
        .where((record) => record.seasonYear == seasonYear)
        .toList();
    for (final record in records) {
      final winner = stats[record.winnerClubId];
      final runnerUp = stats[record.runnerUpClubId];
      if (winner != null) winner.titlesWon++;
      if (runnerUp != null) runnerUp.runnerUpFinishes++;
    }

    final rows = stats.values.map((s) {
      final tournamentIds = seasonMatches
          .where((m) => m.homeClubId == s.club.id || m.awayClubId == s.club.id)
          .map((m) => m.tournamentId)
          .toSet();
      return TfcAnnualTeamRanking(
        id: '$seasonYear-${s.club.id}',
        seasonYear: seasonYear,
        clubId: s.club.id,
        clubName: s.club.name,
        rank: 0,
        points: s.matchPoints,
        tournamentsPlayed: tournamentIds.length,
        titlesWon: s.titlesWon,
        runnerUpFinishes: s.runnerUpFinishes,
        matchesPlayed: s.matchesPlayed,
        wins: s.wins,
        draws: s.draws,
        losses: s.losses,
        goalsFor: s.goalsFor,
        goalsAgainst: s.goalsAgainst,
      );
    }).toList();

    rows.sort((a, b) {
      var result = (b.points ?? 0).compareTo(a.points ?? 0);
      if (result != 0) return result;
      result = b.goalDifference.compareTo(a.goalDifference);
      if (result != 0) return result;
      result = b.goalsFor.compareTo(a.goalsFor);
      if (result != 0) return result;
      result = b.titlesWon.compareTo(a.titlesWon);
      if (result != 0) return result;
      result = b.runnerUpFinishes.compareTo(a.runnerUpFinishes);
      if (result != 0) return result;
      return a.clubName.toLowerCase().compareTo(b.clubName.toLowerCase());
    });

    // Equal sporting records share a provisional position. The TFC Committee
    // must resolve any such tie before publishing the official annual table.
    var currentRank = 0;
    TfcAnnualTeamRanking? previous;
    for (var i = 0; i < rows.length; i++) {
      final row = rows[i];
      final sameAsPrevious = previous != null &&
          row.points == previous.points &&
          row.goalDifference == previous.goalDifference &&
          row.goalsFor == previous.goalsFor &&
          row.titlesWon == previous.titlesWon &&
          row.runnerUpFinishes == previous.runnerUpFinishes;
      if (!sameAsPrevious) currentRank = i + 1;
      rows[i] = TfcAnnualTeamRanking(
        id: row.id,
        seasonYear: row.seasonYear,
        clubId: row.clubId,
        clubName: row.clubName,
        rank: currentRank,
        points: row.points,
        tournamentsPlayed: row.tournamentsPlayed,
        titlesWon: row.titlesWon,
        runnerUpFinishes: row.runnerUpFinishes,
        matchesPlayed: row.matchesPlayed,
        wins: row.wins,
        draws: row.draws,
        losses: row.losses,
        goalsFor: row.goalsFor,
        goalsAgainst: row.goalsAgainst,
      );
      previous = row;
    }

    return rows;
  }
}

class _ClubSeasonStats {
  _ClubSeasonStats(this.club);

  final TfcClub club;
  int matchPoints = 0;
  int matchesPlayed = 0;
  int wins = 0;
  int draws = 0;
  int losses = 0;
  int goalsFor = 0;
  int goalsAgainst = 0;
  int titlesWon = 0;
  int runnerUpFinishes = 0;
}
