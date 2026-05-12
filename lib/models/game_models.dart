import 'package:wordcrush/constants/game_constants.dart';

// Tek bir harf hücresi
class LetterCell {
  String letter;
  int row;
  int col;
  bool isSelected;
  bool isExploding;
  SpecialPowerType? specialPower;
  bool hasSpecialPower;

  LetterCell({
    required this.letter,
    required this.row,
    required this.col,
    this.isSelected = false,
    this.isExploding = false,
    this.specialPower,
    this.hasSpecialPower = false,
  });

  int get points => letterPoints[letter] ?? 0;

  LetterCell copyWith({
    String? letter,
    int? row,
    int? col,
    bool? isSelected,
    bool? isExploding,
    SpecialPowerType? specialPower,
    bool? hasSpecialPower,
  }) {
    return LetterCell(
      letter: letter ?? this.letter,
      row: row ?? this.row,
      col: col ?? this.col,
      isSelected: isSelected ?? this.isSelected,
      isExploding: isExploding ?? this.isExploding,
      specialPower: specialPower ?? this.specialPower,
      hasSpecialPower: hasSpecialPower ?? this.hasSpecialPower,
    );
  }
}

// Oyun durumu
class GameState {
  final List<List<LetterCell>> grid;
  final int gridSize;
  final int totalMoves;
  int remainingMoves;
  int score;
  int wordsFound;
  String longestWord;
  int availableWordsOnGrid;
  List<LetterCell> selectedCells;
  bool isSelecting;
  DateTime startTime;
  List<String> foundWords;

  GameState({
    required this.grid,
    required this.gridSize,
    required this.totalMoves,
    required this.remainingMoves,
    this.score = 0,
    this.wordsFound = 0,
    this.longestWord = '',
    this.availableWordsOnGrid = 0,
    List<LetterCell>? selectedCells,
    this.isSelecting = false,
    DateTime? startTime,
    List<String>? foundWords,
  })  : selectedCells = selectedCells ?? [],
        startTime = startTime ?? DateTime.now(),
        foundWords = foundWords ?? [];

  String get selectedWord => selectedCells.map((c) => c.letter).join();

  bool get isGameOver => remainingMoves <= 0;

  Duration get elapsedTime => DateTime.now().difference(startTime);
}

// Oyun geçmişi (skor tablosu için)
class GameHistory {
  final String id;
  final int gameNumber;
  final DateTime date;
  final String gridSize;
  final int score;
  final int wordsFound;
  final String longestWord;
  final Duration duration;
  final String playerName;

  GameHistory({
    required this.id,
    required this.gameNumber,
    required this.date,
    required this.gridSize,
    required this.score,
    required this.wordsFound,
    required this.longestWord,
    required this.duration,
    required this.playerName,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'gameNumber': gameNumber,
      'date': date.toIso8601String(),
      'gridSize': gridSize,
      'score': score,
      'wordsFound': wordsFound,
      'longestWord': longestWord,
      'durationSeconds': duration.inSeconds,
      'playerName': playerName,
    };
  }

  factory GameHistory.fromMap(Map<String, dynamic> map) {
    return GameHistory(
      id: map['id'],
      gameNumber: map['gameNumber'],
      date: DateTime.parse(map['date']),
      gridSize: map['gridSize'],
      score: map['score'],
      wordsFound: map['wordsFound'],
      longestWord: map['longestWord'],
      duration: Duration(seconds: map['durationSeconds']),
      playerName: map['playerName'],
    );
  }
}

// Oyuncu profili
class PlayerProfile {
  String username;
  int gold;
  Map<JokerType, int> jokerInventory;

  PlayerProfile({
    required this.username,
    this.gold = initialGold,
    Map<JokerType, int>? jokerInventory,
  }) : jokerInventory = jokerInventory ?? {for (var j in JokerType.values) j: 0};

  int getJokerCount(JokerType type) => jokerInventory[type] ?? 0;

  bool canAfford(JokerType type) => gold >= type.cost;
}

// Combo sonucu
class ComboResult {
  final String mainWord;
  final List<String> subWords;
  final int mainWordPoints;
  final int comboPoints;
  final int totalPoints;
  final int comboCount;

  ComboResult({
    required this.mainWord,
    required this.subWords,
    required this.mainWordPoints,
    required this.comboPoints,
    required this.totalPoints,
    required this.comboCount,
  });
}

// Genel istatistikler
class PlayerStats {
  final int totalGames;
  final int highestScore;
  final double averageScore;
  final int totalWordsFound;
  final String longestWord;
  final Duration totalPlayTime;

  PlayerStats({
    required this.totalGames,
    required this.highestScore,
    required this.averageScore,
    required this.totalWordsFound,
    required this.longestWord,
    required this.totalPlayTime,
  });
}
