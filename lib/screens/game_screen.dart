// ignore_for_file: unnecessary_brace_in_string_interps, prefer_const_declarations, deprecated_member_use, prefer_const_constructors, unnecessary_string_escapes

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:uuid/uuid.dart';
import 'package:wordcrush/theme/app_theme.dart';
import 'package:wordcrush/constants/game_constants.dart';
import 'package:wordcrush/models/game_models.dart';
import 'package:wordcrush/services/dictionary_service.dart';
import 'package:wordcrush/services/grid_engine.dart';
import 'package:wordcrush/services/storage_service.dart';
import 'package:wordcrush/screens/home_screen.dart';

class GameScreen extends StatefulWidget {
  final GridSize gridSize;
  final MoveCount moveCount;

  const GameScreen({
    super.key,
    required this.gridSize,
    required this.moveCount,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  late GameState _gameState;
  final _gridEngine = GridEngine();
  final _dictionary = DictionaryService();
  final _storage = StorageService();
  Timer? _timer;
  Duration _elapsed = Duration.zero;
  String _feedbackMessage = '';
  Color _feedbackColor = AppTheme.textPrimary;
  bool _showFeedback = false;
  int _comboPoints = 0;

  // Joker state
  JokerType? _activeJoker;
  Map<JokerType, int> _jokerInventory = {};
  LetterCell? _swapFirstCell;

  // Joker animasyon
  List<LetterCell> _jokerHighlightCells = [];
  bool _isJokerAnimating = false;
  late AnimationController _jokerPulseCtrl;
  bool _isSwapHighlight = false; // swap için farklı görsel
  SpecialPowerType? _activeSpecialPowerHighlight; // özel güç efekt tipi

  // Shuffle animasyon
  bool _isAnimatingShuffle = false;
  Map<String, List<int>>? _shuffleMapping; // "r,c" -> [sourceR, sourceC]

  // Grid sürükleme için
  final GlobalKey _gridKey = GlobalKey();
  double _gridCellSize = 0;
  final double _gridGap = 4;

  // Animasyon
  late AnimationController _feedbackAnimController;

  // Yerçekimi animasyonu
  late AnimationController _gravityAnimController;
  late Animation<double> _gravityAnimation;
  bool _isAnimatingGravity = false;
  List<List<String>> _previousLetters = [];
  List<List<String>> _targetLetters = [];

  @override
  void initState() {
    super.initState();
    _feedbackAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _gravityAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _gravityAnimation = CurvedAnimation(
      parent: _gravityAnimController,
      curve: Curves.easeInQuad,
    );
    _gravityAnimController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() {
          _isAnimatingGravity = false;
          _isAnimatingShuffle = false;
          _shuffleMapping = null;
        });
      }
    });
    _jokerPulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _initGame();
  }

  void _initGame() {
    final grid = _gridEngine.generateGrid(widget.gridSize.size);
    _gameState = GameState(
      grid: grid,
      gridSize: widget.gridSize.size,
      totalMoves: widget.moveCount.moves,
      remainingMoves: widget.moveCount.moves,
    );
    _jokerInventory = _storage.getJokerInventory();
    _updateAvailableWords();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {
          _elapsed = DateTime.now().difference(_gameState.startTime);
        });
      }
    });
  }

  void _updateAvailableWords() {
    final count = _gridEngine.countAvailableWords(_gameState.grid);
    setState(() {
      _gameState.availableWordsOnGrid = count;
    });
    // Eğer hiç kelime yoksa grid'i yenile
    if (count == 0) {
      _gridEngine.regenerateGrid(_gameState.grid);
      _updateAvailableWords();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _feedbackAnimController.dispose();
    _gravityAnimController.dispose();
    _jokerPulseCtrl.dispose();
    super.dispose();
  }

  void _snapshotGrid() {
    final size = widget.gridSize.size;
    _previousLetters = List.generate(size, (r) =>
      List.generate(size, (c) => _gameState.grid[r][c].letter));
  }

  void _animateGravity() {
    final size = widget.gridSize.size;
    _targetLetters = List.generate(size, (r) =>
      List.generate(size, (c) => _gameState.grid[r][c].letter));
    setState(() => _isAnimatingGravity = true);
    _gravityAnimController.forward(from: 0);
  }

  // Hücreye dokunma başlangıcı
  void _onCellTapDown(LetterCell cell) {
    if (_isJokerAnimating) return;
    // Joker aktifse joker işlemi yap
    if (_activeJoker != null) {
      _handleJokerAction(cell);
      return;
    }

    setState(() {
      // Önceki seçimi temizle
      for (final c in _gameState.selectedCells) {
        c.isSelected = false;
      }
      _gameState.isSelecting = true;
      _gameState.selectedCells = [cell];
      cell.isSelected = true;
      _showFeedback = false;
    });
  }

  // Sürükleme ile hücre seçimi (geri gitme destekli)
  void _onCellEnter(LetterCell cell) {
    if (!_gameState.isSelecting) return;
    if (_isJokerAnimating) return;

    final selected = _gameState.selectedCells;

    // Geri gitme (backtrack): sondan bir önceki hücreye dönülürse son hücre kaldırılır
    if (selected.length >= 2 && cell == selected[selected.length - 2]) {
      setState(() {
        final removed = selected.removeLast();
        removed.isSelected = false;
      });
      return;
    }

    if (selected.contains(cell)) return;

    // Komşuluk kontrolü
    final lastCell = selected.last;
    if (!_gridEngine.areNeighbors(lastCell, cell)) return;

    setState(() {
      selected.add(cell);
      cell.isSelected = true;
    });
  }

  // Parmak kaldırma - kelime doğrulama
  void _onSelectionEnd() {
    if (!_gameState.isSelecting) return;

    setState(() {
      _gameState.isSelecting = false;
    });

    final word = _gameState.selectedWord;

    // Hamle harca (geçerli veya geçersiz)
    setState(() {
      _gameState.remainingMoves--;
    });

    if (word.length < minWordLength) {
      _showFeedbackMessage('En az $minWordLength harf gerekli!', AppTheme.errorColor);
      _clearSelection();
      _checkGameOver();
      return;
    }

    if (_dictionary.isValidWord(word)) {
      _handleValidWord(word);
    } else {
      _showFeedbackMessage('\"$word\" geçersiz kelime!', AppTheme.errorColor);
      _clearSelection();
    }

    _checkGameOver();
  }

  Future<void> _handleValidWord(String word) async {
    // Puan hesapla
    int wordPoints = 0;
    for (final c in word.split('')) {
      wordPoints += letterPoints[c] ?? 0;
    }

    // Combo hesapla
    final subWords = _dictionary.findSubWords(word);
    _comboPoints = 0;
    for (final sub in subWords) {
      if (sub != word) {
        int subPts = 0;
        for (final c in sub.split('')) {
          subPts += letterPoints[c] ?? 0;
        }
        _comboPoints += subPts;
      }
    }

    final totalPoints = wordPoints + _comboPoints;
    final comboCount = subWords.length;

    // Özel güç kontrolü
    SpecialPowerType? power = SpecialPowerType.fromWordLength(word.length);
    LetterCell? lastCell = _gameState.selectedCells.isNotEmpty
        ? _gameState.selectedCells.last
        : null;

    // Özel güç tetikleme - seçilen hücrelerden biri özel güce sahipse
    final specialCells = _gameState.selectedCells
        .where((c) => c.hasSpecialPower && c.specialPower != null)
        .toList();
    
    List<LetterCell> additionalExplode = [];
    SpecialPowerType? triggeredPower;
    for (final sc in specialCells) {
      triggeredPower ??= sc.specialPower;
      additionalExplode.addAll(_gridEngine.applySpecialPower(_gameState.grid, sc));
    }
    // Seçilen hücrelerle çakışanları çıkar
    additionalExplode.removeWhere((c) => _gameState.selectedCells.contains(c));

    if (additionalExplode.isNotEmpty && triggeredPower != null) {
      // Özel güç var: önce etkilenen hücreleri vurgula, sonra hep birlikte patlat
      setState(() {
        _jokerHighlightCells = List.from(additionalExplode);
        _isJokerAnimating = true;
        _activeSpecialPowerHighlight = triggeredPower;
      });
      _jokerPulseCtrl.repeat(reverse: true);

      await Future.delayed(const Duration(milliseconds: 900));
      if (!mounted) return;

      _jokerPulseCtrl.stop();
      _jokerPulseCtrl.value = 0;

      // Kelime + özel güç hücreleri hep birlikte patlat
      _gridEngine.explodeCells(_gameState.grid, _gameState.selectedCells);
      _gridEngine.explodeCells(_gameState.grid, additionalExplode);
      _snapshotGrid();
      _gridEngine.applyGravity(_gameState.grid);
      _clearSelection();
      setState(() {
        _jokerHighlightCells = [];
        _isJokerAnimating = false;
        _activeSpecialPowerHighlight = null;
      });
      _animateGravity();
    } else {
      // Özel güç yoksa normal akış
      _gridEngine.explodeCells(_gameState.grid, _gameState.selectedCells);
      _snapshotGrid();
      _gridEngine.applyGravity(_gameState.grid);
      _clearSelection();
      _animateGravity();
    }

    // Yeni özel güç yerleştir
    if (power != null && lastCell != null) {
      _gridEngine.placeSpecialPower(_gameState.grid, lastCell, power);
    }

    // Skoru güncelle
    setState(() {
      _gameState.score += totalPoints;
      _gameState.wordsFound++;
      _gameState.foundWords.add(word);
      if (word.length > _gameState.longestWord.length) {
        _gameState.longestWord = word;
      }
    });

    // Feedback göster
    String feedback = '+$totalPoints puan! \"$word\"';
    if (comboCount > 1) {
      feedback += ' (${comboCount}x COMBO!)';
    }
    if (triggeredPower != null) {
      feedback += ' ${triggeredPower.icon} ${triggeredPower.name} aktif!';
    }
    if (power != null) {
      feedback += ' ${power.icon} Yeni güç kazanıldı!';
    }
    _showFeedbackMessage(feedback, AppTheme.successColor);

    _updateAvailableWords();
  }

  void _clearSelection() {
    setState(() {
      for (final cell in _gameState.selectedCells) {
        cell.isSelected = false;
      }
      _gameState.selectedCells.clear();
    });
  }

  void _showFeedbackMessage(String message, Color color) {
    setState(() {
      _feedbackMessage = message;
      _feedbackColor = color;
      _showFeedback = true;
    });
    _feedbackAnimController.forward(from: 0);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _showFeedback = false);
      }
    });
  }

  void _checkGameOver() {
    if (_gameState.isGameOver) {
      _timer?.cancel();
      _saveGame();
      _showGameOverDialog();
    }
  }

  Future<void> _saveGame() async {
    final gameNumber = await _storage.getNextGameNumber();
    final history = GameHistory(
      id: const Uuid().v4(),
      gameNumber: gameNumber,
      date: DateTime.now(),
      gridSize: widget.gridSize.displayName,
      score: _gameState.score,
      wordsFound: _gameState.wordsFound,
      longestWord: _gameState.longestWord,
      duration: _elapsed,
      playerName: _storage.getUsername() ?? 'Oyuncu',
    );
    await _storage.saveGameHistory(history);
  }

  void _showGameOverDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          'OYUN BİTTİ!',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontWeight: FontWeight.w800,
            fontSize: 24,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🏆', style: TextStyle(fontSize: 56)),
            const SizedBox(height: 16),
            _buildStatRow('Puan', '${_gameState.score}'),
            _buildStatRow('Bulunan Kelime', '${_gameState.wordsFound}'),
            _buildStatRow('En Uzun Kelime', _gameState.longestWord.isEmpty ? '-' : _gameState.longestWord),
            _buildStatRow('Süre', _formatDuration(_elapsed)),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const HomeScreen()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.secondaryColor,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              child: const Text('ANA EKRANA DÖN', style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
          Text(value, style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w700, fontSize: 14)),
        ],
      ),
    );
  }

  void _confirmExit() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Çıkmak istediğinize emin misiniz?',
          style: TextStyle(color: AppTheme.textPrimary, fontSize: 18, fontWeight: FontWeight.w700)),
        content: Text('Mevcut oyun sonucunuz kaydedilecektir.',
          style: TextStyle(color: AppTheme.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('HAYIR', style: TextStyle(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              _timer?.cancel();
              await _saveGame();
              if (mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const HomeScreen()),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorColor),
            child: const Text('EVET', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // Joker işlemleri
  void _activateJoker(JokerType type) {
    if ((_jokerInventory[type] ?? 0) <= 0) return;
    if (_isJokerAnimating) return;

    if (type == JokerType.fish) {
      _useJokerFish();
      return;
    }
    if (type == JokerType.shuffle) {
      _useJokerShuffle();
      return;
    }
    if (type == JokerType.partyBoost) {
      _useJokerPartyBoost();
      return;
    }

    setState(() {
      _activeJoker = type;
      _swapFirstCell = null;
      _jokerHighlightCells = [];
    });
    _showFeedbackMessage('${type.icon} ${type.displayName} aktif! Bir hücreye dokunun.', AppTheme.goldColor);
  }

  void _handleJokerAction(LetterCell cell) {
    if (_isJokerAnimating) return;
    switch (_activeJoker) {
      case JokerType.fish:
        _useJokerFish();
        break;
      case JokerType.wheel:
        _useJokerWheel(cell);
        break;
      case JokerType.lollipop:
        _useJokerLollipop(cell);
        break;
      case JokerType.freeSwap:
        _useJokerSwap(cell);
        break;
      default:
        break;
    }
  }

  // Joker efektini animasyonlu göster: önce vurgula, sonra patlat
  Future<void> _animateJokerEffect(List<LetterCell> cells, String message) async {
    setState(() {
      _jokerHighlightCells = List.from(cells);
      _isJokerAnimating = true;
    });
    _jokerPulseCtrl.repeat(reverse: true);

    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;

    _jokerPulseCtrl.stop();
    _jokerPulseCtrl.value = 0;
    _gridEngine.explodeCells(_gameState.grid, cells);
    _snapshotGrid();
    _gridEngine.applyGravity(_gameState.grid);

    setState(() {
      _jokerHighlightCells = [];
      _isJokerAnimating = false;
      _activeJoker = null;
    });

    _animateGravity();
    _updateAvailableWords();
    _showFeedbackMessage(message, AppTheme.goldColor);
  }

  void _useJokerFish() {
    _consumeJoker(JokerType.fish);
    final cells = _gridEngine.applyFishJoker(_gameState.grid, 3);
    _animateJokerEffect(cells, '🐟 Balık: ${cells.map((c) => c.letter).join(", ")} yok edildi!');
  }

  void _useJokerWheel(LetterCell cell) {
    _consumeJoker(JokerType.wheel);
    final cells = _gridEngine.applyWheelJoker(_gameState.grid, cell.row, cell.col);
    _animateJokerEffect(cells, '🎯 Tekerlek: ${cells.length} harf yok edildi!');
  }

  void _useJokerLollipop(LetterCell cell) {
    if (cell.hasSpecialPower) {
      _showFeedbackMessage('Özel güçlü hücreler yok edilemez!', AppTheme.errorColor);
      return;
    }
    _consumeJoker(JokerType.lollipop);
    _animateJokerEffect([cell], '🍭 Lolipop: "${cell.letter}" yok edildi!');
  }

  void _useJokerSwap(LetterCell cell) {
    if (_swapFirstCell == null) {
      setState(() {
        _swapFirstCell = cell;
        _jokerHighlightCells = [cell];
        _isSwapHighlight = true;
      });
      _showFeedbackMessage('İkinci harfi seçin (komşu olmalı)', AppTheme.goldColor);
    } else {
      if (_gridEngine.areNeighbors(_swapFirstCell!, cell)) {
        _consumeJoker(JokerType.freeSwap);
        setState(() {
          _jokerHighlightCells = [_swapFirstCell!, cell];
          _isJokerAnimating = true;
          _isSwapHighlight = true;
        });
        _jokerPulseCtrl.repeat(reverse: true);

        Future.delayed(const Duration(milliseconds: 700), () {
          if (!mounted) return;
          _jokerPulseCtrl.stop();
          _jokerPulseCtrl.value = 0;
          final temp = _swapFirstCell!.letter;
          setState(() {
            _gameState.grid[_swapFirstCell!.row][_swapFirstCell!.col].letter = cell.letter;
            _gameState.grid[cell.row][cell.col].letter = temp;
            _activeJoker = null;
            _swapFirstCell = null;
            _jokerHighlightCells = [];
            _isJokerAnimating = false;
            _isSwapHighlight = false;
          });
          _updateAvailableWords();
          _showFeedbackMessage('✋ "${cell.letter}" ↔ "${temp}" değiştirildi!', AppTheme.goldColor);
        });
      } else {
        _showFeedbackMessage('Harfler komşu olmalı!', AppTheme.errorColor);
        setState(() {
          _swapFirstCell = null;
          _jokerHighlightCells = [];
          _isSwapHighlight = false;
        });
      }
    }
  }

  Future<void> _useJokerShuffle() async {
    _consumeJoker(JokerType.shuffle);
    final gridSize = widget.gridSize.size;

    // Önceki harfleri kaydet
    final oldLetters = List.generate(gridSize, (r) =>
      List.generate(gridSize, (c) => _gameState.grid[r][c].letter));

    // Grid'i karıştır
    _gridEngine.shuffleGrid(_gameState.grid);

    // Kaynak-hedef eşleştirmesi hesapla (animasyon için)
    final oldCopy = List.generate(gridSize, (r) => List<String>.from(oldLetters[r]));
    final mapping = <String, List<int>>{};
    for (int r = 0; r < gridSize; r++) {
      for (int c = 0; c < gridSize; c++) {
        final target = _gameState.grid[r][c].letter;
        bool found = false;
        for (int sr = 0; sr < gridSize && !found; sr++) {
          for (int sc = 0; sc < gridSize && !found; sc++) {
            if (oldCopy[sr][sc] == target) {
              mapping['$r,$c'] = [sr, sc];
              oldCopy[sr][sc] = '\x00';
              found = true;
            }
          }
        }
      }
    }

    setState(() {
      _shuffleMapping = mapping;
      _isAnimatingShuffle = true;
      _isJokerAnimating = true;
    });
    _gravityAnimController.forward(from: 0);

    // Animasyon bitince state temizlenecek (status listener'da)
    await Future.delayed(const Duration(milliseconds: 950));
    if (!mounted) return;
    setState(() => _isJokerAnimating = false);
    _updateAvailableWords();
    _showFeedbackMessage('🔀 Harfler karıştırıldı!', AppTheme.goldColor);
  }

  Future<void> _useJokerPartyBoost() async {
    _consumeJoker(JokerType.partyBoost);
    List<LetterCell> allCells = [];
    for (var row in _gameState.grid) {
      allCells.addAll(row);
    }
    setState(() {
      _jokerHighlightCells = allCells;
      _isJokerAnimating = true;
    });
    _jokerPulseCtrl.repeat(reverse: true);

    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;

    _jokerPulseCtrl.stop();
    _jokerPulseCtrl.value = 0;
    _gridEngine.regenerateGrid(_gameState.grid);
    setState(() {
      _jokerHighlightCells = [];
      _isJokerAnimating = false;
    });
    _updateAvailableWords();
    _showFeedbackMessage('🎉 Tüm harfler yenilendi!', AppTheme.goldColor);
  }

  void _consumeJoker(JokerType type) {
    _storage.useJoker(type);
    setState(() {
      _jokerInventory[type] = (_jokerInventory[type] ?? 1) - 1;
    });
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes;
    final s = d.inSeconds % 60;
    return '${m}dk ${s}sn';
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.gridSize.size;
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) _confirmExit();
      },
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(gradient: AppTheme.darkGradient),
          child: SafeArea(
            child: Column(
              children: [
                // Üst bilgi çubuğu
                _buildTopBar(),
                const SizedBox(height: 4),
                // Feedback mesajı
                if (_showFeedback)
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: _feedbackColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: _feedbackColor.withOpacity(0.3)),
                    ),
                    child: Text(
                      _feedbackMessage,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _feedbackColor,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ).animate().fadeIn(duration: 200.ms).slideY(begin: -0.2, end: 0),
                // Seçilen kelime gösterimi
                if (_gameState.selectedCells.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _gameState.selectedWord,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 4,
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                // Grid
                Expanded(
                  child: Center(
                    child: _buildGrid(size),
                  ),
                ),
                const SizedBox(height: 8),
                // Joker çubuğu
                _buildJokerBar(),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          // Geri butonu
          IconButton(
            onPressed: _confirmExit,
            icon: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.arrow_back_ios_new, color: AppTheme.textPrimary, size: 18),
            ),
          ),
          // Skor
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.5),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Text('PUAN', style: TextStyle(color: AppTheme.textSecondary, fontSize: 10, fontWeight: FontWeight.w600)),
                  Text('${_gameState.score}',
                    style: TextStyle(color: AppTheme.goldColor, fontSize: 22, fontWeight: FontWeight.w900)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Hamle sayısı
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: _gameState.remainingMoves <= 5
                  ? AppTheme.errorColor.withOpacity(0.15)
                  : Colors.white.withOpacity(0.5),
              borderRadius: BorderRadius.circular(16),
              border: _gameState.remainingMoves <= 5
                  ? Border.all(color: AppTheme.errorColor.withOpacity(0.4))
                  : null,
            ),
            child: Column(
              children: [
                Text('HAMLE', style: TextStyle(color: AppTheme.textSecondary, fontSize: 10, fontWeight: FontWeight.w600)),
                Text('${_gameState.remainingMoves}',
                  style: TextStyle(
                    color: _gameState.remainingMoves <= 5 ? AppTheme.errorColor : AppTheme.textPrimary,
                    fontSize: 22, fontWeight: FontWeight.w900)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Süre
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.5),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Text('SÜRE', style: TextStyle(color: AppTheme.textSecondary, fontSize: 10, fontWeight: FontWeight.w600)),
                Text(_formatDuration(_elapsed),
                  style: TextStyle(color: AppTheme.textPrimary, fontSize: 14, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Kelime sayısı
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.successColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.successColor.withOpacity(0.3)),
            ),
            child: Column(
              children: [
                Icon(Icons.search_rounded, color: AppTheme.successColor, size: 14),
                Text('${_gameState.availableWordsOnGrid}',
                  style: TextStyle(color: AppTheme.successColor, fontSize: 14, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Parmak konumundan grid hücresini bul
  LetterCell? _getCellFromPosition(Offset globalPosition) {
    final RenderBox? box = _gridKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return null;
    final localPos = box.globalToLocal(globalPosition);
    final step = _gridCellSize + _gridGap;
    final col = (localPos.dx / step).floor();
    final row = (localPos.dy / step).floor();
    final gridSize = widget.gridSize.size;
    if (row < 0 || row >= gridSize || col < 0 || col >= gridSize) return null;
    // Hücre sınırları içinde mi kontrol
    final cellX = localPos.dx - col * step;
    final cellY = localPos.dy - row * step;
    if (cellX > _gridCellSize || cellY > _gridCellSize) return null;
    return _gameState.grid[row][col];
  }

  void _onGridPanStart(DragStartDetails details) {
    if (_isJokerAnimating || _isAnimatingShuffle) return;
    final cell = _getCellFromPosition(details.globalPosition);
    if (cell != null) _onCellTapDown(cell);
  }

  void _onGridPanUpdate(DragUpdateDetails details) {
    final cell = _getCellFromPosition(details.globalPosition);
    if (cell != null) _onCellEnter(cell);
  }

  void _onGridPanEnd(DragEndDetails details) {
    _onSelectionEnd();
  }

  void _onGridTapUp(TapUpDetails details) {
    // Tek dokunuş sadece joker kullanımı için
    final cell = _getCellFromPosition(details.globalPosition);
    if (cell != null && _activeJoker != null) {
      _handleJokerAction(cell);
    }
  }

  Widget _buildGrid(int size) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxSize = constraints.maxWidth < constraints.maxHeight
            ? constraints.maxWidth
            : constraints.maxHeight;
        final gridPadding = 12.0;
        final availableSize = maxSize - (gridPadding * 2);
        final cellSize = (availableSize - (size - 1) * _gridGap) / size;
        _gridCellSize = cellSize;

        return Container(
          padding: EdgeInsets.all(gridPadding),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.4),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppTheme.secondaryColor.withOpacity(0.2), width: 2),
          ),
          child: GestureDetector(
            onPanStart: _onGridPanStart,
            onPanUpdate: _onGridPanUpdate,
            onPanEnd: _onGridPanEnd,
            onTapUp: _onGridTapUp,
            child: AnimatedBuilder(
              animation: Listenable.merge([_gravityAnimation, _jokerPulseCtrl]),
              builder: (context, child) {
                return SizedBox(
                  key: _gridKey,
                  width: availableSize,
                  height: availableSize,
                  child: CustomPaint(
                    painter: _GridPainter(
                      grid: _gameState.grid,
                      gridSize: size,
                      cellSize: cellSize,
                      gap: _gridGap,
                      selectedCells: _gameState.selectedCells,
                    ),
                    child: Stack(
                      clipBehavior: Clip.hardEdge,
                      children: [
                        for (int r = 0; r < size; r++)
                          for (int c = 0; c < size; c++)
                            _buildAnimatedCell(r, c, size, cellSize),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildAnimatedCell(int r, int c, int size, double cellSize) {
    final step = cellSize + _gridGap;
    final targetLeft = c * step;
    final targetTop = r * step;

    // Shuffle animasyonu: 2D hareket
    if (_isAnimatingShuffle && _shuffleMapping != null) {
      final mapping = _shuffleMapping!['$r,$c'];
      if (mapping != null) {
        final sourceRow = mapping[0];
        final sourceCol = mapping[1];
        if (sourceRow != r || sourceCol != c) {
          final fromLeft = sourceCol * step;
          final fromTop = sourceRow * step;
          final t = _gravityAnimation.value;
          final animLeft = fromLeft + (targetLeft - fromLeft) * t;
          final animTop = fromTop + (targetTop - fromTop) * t;
          return Positioned(
            left: animLeft,
            top: animTop,
            child: _buildCell(_gameState.grid[r][c], cellSize),
          );
        }
      }
    }

    // Yerçekimi animasyonu: dikey hareket
    if (_isAnimatingGravity &&
        !_isAnimatingShuffle &&
        _previousLetters.isNotEmpty &&
        _targetLetters.isNotEmpty) {
      final targetLetter = _targetLetters[r][c];
      int? sourceRow;
      for (int pr = r; pr >= 0; pr--) {
        if (_previousLetters[pr][c] == targetLetter) {
          _previousLetters[pr][c] = '\x00';
          sourceRow = pr;
          break;
        }
      }

      if (sourceRow != null && sourceRow != r) {
        final fromTop = sourceRow * step;
        final animatedTop = fromTop + (targetTop - fromTop) * _gravityAnimation.value;
        return Positioned(
          left: targetLeft,
          top: animatedTop,
          child: _buildCell(_gameState.grid[r][c], cellSize),
        );
      }
    }

    return Positioned(
      left: targetLeft,
      top: targetTop,
      child: _buildCell(_gameState.grid[r][c], cellSize),
    );
  }

  // Özel güç tipine göre renk paleti
  Color _specialPowerColor(SpecialPowerType? type) {
    switch (type) {
      case SpecialPowerType.rowClear:
        return const Color(0xFFFFD600); // elektrik sarısı
      case SpecialPowerType.areaClear:
        return const Color(0xFFFF6D00); // patlama turuncusu
      case SpecialPowerType.columnClear:
        return const Color(0xFF00B0FF); // dalga mavisi
      case SpecialPowerType.megaClear:
        return const Color(0xFFD500F9); // mega moru
      default:
        return AppTheme.errorColor;
    }
  }

  String _specialPowerEffectIcon(SpecialPowerType? type) {
    switch (type) {
      case SpecialPowerType.rowClear:
        return '⚡';
      case SpecialPowerType.areaClear:
        return '💥';
      case SpecialPowerType.columnClear:
        return '🌊';
      case SpecialPowerType.megaClear:
        return '☄️';
      default:
        return '✨';
    }
  }

  Widget _buildCell(LetterCell cell, double size) {
    final isSelected = cell.isSelected;
    final hasSpecial = cell.hasSpecialPower && cell.specialPower != null;
    final isJokerTarget = _jokerHighlightCells.contains(cell);
    final isSwap = _isSwapHighlight && isJokerTarget;
    final isSpecialPowerFx = _activeSpecialPowerHighlight != null && isJokerTarget;
    final isDestroy = isJokerTarget && !isSwap && !isSpecialPowerFx;
    final pulse = _jokerPulseCtrl.value;

    Color bgColor = AppTheme.getTileColor(cell.row, cell.col);
    Color borderColor = hasSpecial
        ? AppTheme.accentColor.withOpacity(0.6)
        : Colors.white.withOpacity(0.5);
    double borderWidth = hasSpecial ? 2 : 1;
    Color glowColor = Colors.transparent;
    String effectIcon = '';

    if (isSpecialPowerFx) {
      // Özel güç efekti: her tipe özel renk
      final fxColor = _specialPowerColor(_activeSpecialPowerHighlight);
      bgColor = fxColor.withOpacity(0.12 + 0.18 * pulse);
      borderColor = fxColor.withOpacity(0.6 + 0.35 * pulse);
      borderWidth = 2.5 + 1.5 * pulse;
      glowColor = fxColor;
      effectIcon = _specialPowerEffectIcon(_activeSpecialPowerHighlight);
    } else if (isSwap) {
      bgColor = AppTheme.goldColor.withOpacity(0.15 + 0.1 * pulse);
      borderColor = AppTheme.goldColor.withOpacity(0.6 + 0.3 * pulse);
      borderWidth = 2.5 + pulse;
      glowColor = AppTheme.goldColor;
    } else if (isDestroy) {
      bgColor = AppTheme.errorColor.withOpacity(0.15 + 0.15 * pulse);
      borderColor = AppTheme.errorColor.withOpacity(0.5 + 0.4 * pulse);
      borderWidth = 2.5 + pulse;
      glowColor = AppTheme.errorColor;
    } else if (isSelected) {
      bgColor = AppTheme.tileSelected;
    } else if (hasSpecial) {
      bgColor = AppTheme.accentColor.withOpacity(0.5);
    }

    final double scale = isJokerTarget ? 1.0 + 0.06 * pulse : 1.0;

    return IgnorePointer(
      child: Transform.scale(
        scale: scale,
        child: Container(
          width: size,
          height: size,
          decoration: isSelected && !isJokerTarget
              ? AppTheme.tileSelectedDecoration(bgColor)
              : BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(size * 0.28),
                  border: Border.all(
                    color: borderColor,
                    width: borderWidth,
                  ),
                  boxShadow: [
                    if (isJokerTarget && glowColor != Colors.transparent)
                      BoxShadow(
                        color: glowColor.withOpacity(0.35 * pulse),
                        blurRadius: isSpecialPowerFx ? 14 : 8,
                        spreadRadius: isSpecialPowerFx ? 4 : 2,
                      )
                    else
                      BoxShadow(
                        color: Colors.brown.withOpacity(0.08),
                        blurRadius: 3,
                        offset: const Offset(0, 2),
                      ),
                  ],
                ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: EdgeInsets.all(size * 0.06),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (hasSpecial && !isJokerTarget)
                    Text(
                      cell.specialPower!.icon,
                      style: TextStyle(fontSize: size * 0.16),
                    ),
                  if (isSpecialPowerFx)
                    Text(
                      effectIcon,
                      style: TextStyle(fontSize: size * 0.20),
                    )
                  else if (isSwap)
                    Text(
                      '↔',
                      style: TextStyle(fontSize: size * 0.14, color: AppTheme.goldColor),
                    ),
                  Text(
                    cell.letter,
                    style: TextStyle(
                      color: isSpecialPowerFx
                          ? _specialPowerColor(_activeSpecialPowerHighlight)
                          : isDestroy
                              ? AppTheme.errorColor
                              : isSwap
                                  ? AppTheme.goldColor
                                  : isSelected ? Colors.white : AppTheme.textPrimary,
                      fontSize: isJokerTarget
                          ? size * 0.30
                          : hasSpecial ? size * 0.26 : size * 0.36,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (!isJokerTarget)
                    Text(
                      '${letterPoints[cell.letter] ?? 0}',
                      style: TextStyle(
                        color: isSelected
                            ? Colors.white.withOpacity(0.7)
                            : AppTheme.textSecondary.withOpacity(0.5),
                        fontSize: size * 0.13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildJokerBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.secondaryColor.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: JokerType.values.map((type) {
          final count = _jokerInventory[type] ?? 0;
          final isActive = _activeJoker == type;
          return GestureDetector(
            onTap: count > 0 ? () => _activateJoker(type) : null,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              decoration: BoxDecoration(
                color: isActive
                    ? AppTheme.goldColor.withOpacity(0.15)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                border: isActive
                    ? Border.all(color: AppTheme.goldColor, width: 2)
                    : null,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(type.icon, style: TextStyle(
                    fontSize: 22,
                    color: count > 0 ? null : Colors.grey.shade400,
                  )),
                  Text(
                    'x$count',
                    style: TextStyle(
                      color: count > 0 ? AppTheme.textPrimary : Colors.grey.shade400,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// Seçili hücreler arasında bağlantı çizgisi çizen CustomPainter
class _GridPainter extends CustomPainter {
  final List<List<LetterCell>> grid;
  final int gridSize;
  final double cellSize;
  final double gap;
  final List<LetterCell> selectedCells;

  _GridPainter({
    required this.grid,
    required this.gridSize,
    required this.cellSize,
    required this.gap,
    required this.selectedCells,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (selectedCells.length < 2) return;

    final paint = Paint()
      ..color = AppTheme.primaryColor.withOpacity(0.5)
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final step = cellSize + gap;
    final half = cellSize / 2;

    for (int i = 0; i < selectedCells.length - 1; i++) {
      final from = selectedCells[i];
      final to = selectedCells[i + 1];
      final start = Offset(from.col * step + half, from.row * step + half);
      final end = Offset(to.col * step + half, to.row * step + half);
      canvas.drawLine(start, end, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GridPainter oldDelegate) {
    return oldDelegate.selectedCells.length != selectedCells.length;
  }
}
