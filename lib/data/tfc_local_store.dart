import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/tfc_models.dart';
import '../models/tfc_annual_records.dart';
import '../models/tfc_season_standings.dart';

/// Offline-first cache for development and offline browsing.
/// This is NOT a secure multi-user database and must not be used for
/// authentication, medical records, or final approval authority.
class TfcLocalStore {
  static const _playersKey = 'tfc.players.v1';
  static const _clubsKey = 'tfc.clubs.v1';
  static const _tournamentsKey = 'tfc.tournaments.v1';
  static const _matchesKey = 'tfc.matches.v1';
  static const _transfersKey = 'tfc.transfers.v1';
  static const _newsKey = 'tfc.news.v1';
  static const _annualRecordsKey = 'tfc.annualTournamentRecords.v1';
  static const _seasonMatchesKey = 'tfc.seasonMatches.v1';

  Future<List<T>> _read<T>(String key, T Function(Map<String, dynamic>) decode) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) return <T>[];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((item) => decode(Map<String, dynamic>.from(item as Map))).toList();
    } catch (_) {
      return <T>[];
    }
  }

  Future<void> _write<T>(String key, List<T> items, Map<String, Object?> Function(T) encode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(items.map(encode).toList()));
  }

  Future<List<TfcPlayer>> players() => _read(_playersKey, TfcPlayer.fromJson);
  Future<void> savePlayers(List<TfcPlayer> value) => _write(_playersKey, value, (e) => e.toJson());
  Future<List<TfcClub>> clubs() => _read(_clubsKey, TfcClub.fromJson);
  Future<void> saveClubs(List<TfcClub> value) => _write(_clubsKey, value, (e) => e.toJson());
  Future<List<TfcTournament>> tournaments() => _read(_tournamentsKey, TfcTournament.fromJson);
  Future<void> saveTournaments(List<TfcTournament> value) => _write(_tournamentsKey, value, (e) => e.toJson());
  Future<List<TfcMatch>> matches() => _read(_matchesKey, TfcMatch.fromJson);
  Future<void> saveMatches(List<TfcMatch> value) => _write(_matchesKey, value, (e) => e.toJson());
  Future<List<TfcTransferRequest>> transfers() => _read(_transfersKey, TfcTransferRequest.fromJson);
  Future<void> saveTransfers(List<TfcTransferRequest> value) => _write(_transfersKey, value, (e) => e.toJson());
  Future<List<TfcNewsItem>> news() => _read(_newsKey, TfcNewsItem.fromJson);
  Future<void> saveNews(List<TfcNewsItem> value) => _write(_newsKey, value, (e) => e.toJson());
  Future<List<TfcAnnualTournamentRecord>> annualTournamentRecords() => _read(_annualRecordsKey, TfcAnnualTournamentRecord.fromJson);
  Future<void> saveAnnualTournamentRecords(List<TfcAnnualTournamentRecord> value) => _write(_annualRecordsKey, value, (e) => e.toJson());
  Future<List<TfcSeasonMatchRecord>> seasonMatches() => _read(_seasonMatchesKey, TfcSeasonMatchRecord.fromJson);
  Future<void> saveSeasonMatches(List<TfcSeasonMatchRecord> value) => _write(_seasonMatchesKey, value, (e) => e.toJson());
}
