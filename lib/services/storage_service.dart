// ignore_for_file: depend_on_referenced_packages

import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:convert';
import 'package:wordcrush/models/game_models.dart';
import 'package:wordcrush/constants/game_constants.dart';

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  Database? _database;
  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _database = await _initDatabase();
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'wordcrush.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE game_history (
            id TEXT PRIMARY KEY,
            gameNumber INTEGER,
            date TEXT,
            gridSize TEXT,
            score INTEGER,
            wordsFound INTEGER,
            longestWord TEXT,
            durationSeconds INTEGER,
            playerName TEXT
          )
        ''');
      },
    );
  }

  // --- Kullanıcı adı ---
  String? getUsername() => _prefs?.getString('username');

  Future<void> setUsername(String name) async {
    await _prefs?.setString('username', name);
  }

  bool hasUsername() => _prefs?.containsKey('username') ?? false;

  // --- Altın ---
  int getGold() => _prefs?.getInt('gold') ?? initialGold;

  Future<void> setGold(int gold) async {
    await _prefs?.setInt('gold', gold);
  }

  // --- Joker envanteri ---
  Map<JokerType, int> getJokerInventory() {
    final jsonStr = _prefs?.getString('joker_inventory');
    if (jsonStr == null) return {for (var j in JokerType.values) j: 0};
    final map = json.decode(jsonStr) as Map<String, dynamic>;
    final inventory = <JokerType, int>{};
    for (final j in JokerType.values) {
      inventory[j] = map[j.name] ?? 0;
    }
    return inventory;
  }

  Future<void> setJokerInventory(Map<JokerType, int> inventory) async {
    final map = <String, int>{};
    for (final entry in inventory.entries) {
      map[entry.key.name] = entry.value;
    }
    await _prefs?.setString('joker_inventory', json.encode(map));
  }

  Future<void> buyJoker(JokerType type) async {
    final gold = getGold();
    if (gold >= type.cost) {
      await setGold(gold - type.cost);
      final inventory = getJokerInventory();
      inventory[type] = (inventory[type] ?? 0) + 1;
      await setJokerInventory(inventory);
    }
  }

  Future<void> useJoker(JokerType type) async {
    final inventory = getJokerInventory();
    if ((inventory[type] ?? 0) > 0) {
      inventory[type] = inventory[type]! - 1;
      await setJokerInventory(inventory);
    }
  }

  // --- Oyun geçmişi ---
  Future<void> saveGameHistory(GameHistory history) async {
    await _database?.insert('game_history', history.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<GameHistory>> getGameHistoryList() async {
    final maps = await _database?.query('game_history', orderBy: 'date DESC') ?? [];
    return maps.map((m) => GameHistory.fromMap(m)).toList();
  }

  Future<int> getNextGameNumber() async {
    final result = await _database?.rawQuery('SELECT MAX(gameNumber) as maxNum FROM game_history');
    if (result == null || result.isEmpty || result.first['maxNum'] == null) return 1;
    return (result.first['maxNum'] as int) + 1;
  }

  Future<PlayerStats> getPlayerStats() async {
    final games = await getGameHistoryList();
    if (games.isEmpty) {
      return PlayerStats(
        totalGames: 0,
        highestScore: 0,
        averageScore: 0,
        totalWordsFound: 0,
        longestWord: '-',
        totalPlayTime: Duration.zero,
      );
    }

    int highestScore = 0;
    int totalScore = 0;
    int totalWords = 0;
    String longestWord = '';
    Duration totalTime = Duration.zero;

    for (final game in games) {
      if (game.score > highestScore) highestScore = game.score;
      totalScore += game.score;
      totalWords += game.wordsFound;
      if (game.longestWord.length > longestWord.length) {
        longestWord = game.longestWord;
      }
      totalTime += game.duration;
    }

    return PlayerStats(
      totalGames: games.length,
      highestScore: highestScore,
      averageScore: totalScore / games.length,
      totalWordsFound: totalWords,
      longestWord: longestWord.isEmpty ? '-' : longestWord,
      totalPlayTime: totalTime,
    );
  }
}
