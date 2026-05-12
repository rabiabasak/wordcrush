// ignore_for_file: prefer_const_constructors, deprecated_member_use, unused_element_parameter

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:wordcrush/theme/app_theme.dart';
import 'package:wordcrush/constants/game_constants.dart';
import 'package:wordcrush/services/storage_service.dart';

class MarketScreen extends StatefulWidget {
  const MarketScreen({super.key});

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  final _storage = StorageService();
  int _gold = 0;
  Map<JokerType, int> _inventory = {};

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    setState(() {
      _gold = _storage.getGold();
      _inventory = _storage.getJokerInventory();
    });
  }

  Future<void> _buyJoker(JokerType type) async {
    if (_gold < type.cost) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Yeterli altınınız yok!'),
          backgroundColor: AppTheme.errorColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      );
      return;
    }

    await _storage.buyJoker(type);
    _loadData();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${type.icon} ${type.displayName} satın alındı!'),
          backgroundColor: AppTheme.successColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      );
    }
  }

  void _showJokerTutorial(JokerType type) {
    showDialog(
      context: context,
      builder: (ctx) => _JokerTutorialDialog(type: type),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.darkGradient),
        child: SafeArea(
          child: Column(
            children: [
              // Üst bar
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.6),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(Icons.arrow_back_ios_new, color: AppTheme.textPrimary, size: 20),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'MARKET',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 3,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                    // Altın göstergesi
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        gradient: AppTheme.goldGradient,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('🪙', style: TextStyle(fontSize: 16)),
                          const SizedBox(width: 6),
                          Text(
                            '$_gold',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Joker listesi
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: JokerType.values.length,
                  itemBuilder: (context, index) {
                    final type = JokerType.values[index];
                    final owned = _inventory[type] ?? 0;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _buildJokerCard(type, owned),
                    ).animate()
                      .fadeIn(delay: Duration(milliseconds: 200 + index * 100), duration: 500.ms)
                      .slideY(begin: 0.1, end: 0);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildJokerCard(JokerType type, int owned) {
    final canBuy = _gold >= type.cost;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: canBuy
              ? AppTheme.secondaryColor.withOpacity(0.3)
              : AppTheme.textSecondary.withOpacity(0.1),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.secondaryColor.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // İkon
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Center(
                  child: Text(type.icon, style: const TextStyle(fontSize: 28)),
                ),
              ),
              const SizedBox(width: 14),
              // İsim ve açıklama
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            type.displayName,
                            style: TextStyle(
                              color: AppTheme.textPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        // Sahip olunan
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.successColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'x$owned',
                            style: TextStyle(
                              color: AppTheme.successColor,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      type.description,
                      style: TextStyle(
                        color: AppTheme.textSecondary.withOpacity(0.8),
                        fontSize: 12,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              // Info butonu
              GestureDetector(
                onTap: () => _showJokerTutorial(type),
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.12),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppTheme.primaryColor.withOpacity(0.3)),
                  ),
                  child: Center(
                    child: Text(
                      'i',
                      style: TextStyle(
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Satın al butonu - yükseklik artırıldı
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: canBuy ? () => _buyJoker(type) : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: canBuy ? AppTheme.goldColor : AppTheme.surfaceBg,
                foregroundColor: canBuy ? Colors.white : AppTheme.textSecondary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                elevation: canBuy ? 2 : 0,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('🪙', style: TextStyle(fontSize: 18)),
                  const SizedBox(width: 8),
                  Text(
                    '${type.cost} Altın',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: canBuy ? Colors.white : AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Joker eğitim animasyonu dialog'u - çok aşamalı
class _JokerTutorialDialog extends StatefulWidget {
  final JokerType type;
  const _JokerTutorialDialog({required this.type});

  @override
  State<_JokerTutorialDialog> createState() => _JokerTutorialDialogState();
}

class _JokerTutorialDialogState extends State<_JokerTutorialDialog>
    with TickerProviderStateMixin {
  // Faz 1: Seçim/Vurgulama
  late AnimationController _highlightCtrl;
  // Faz 2: Patlama / Swap hareketi
  late AnimationController _actionCtrl;
  // Faz 3: Yerçekimi (düşme)
  late AnimationController _gravityCtrl;
  // Faz 4: Yeni harfler
  late AnimationController _newLettersCtrl;

  // 4x4 demo grid - her hücre için durum
  late List<List<_DemoCell>> _grid;
  // Fazlar: 0=başlangıç, 1=vurgulama, 2=aksiyon, 3=yerçekimi, 4=yeni harfler, 5=bitti
  int _phase = 0;

  // Swap için pozisyon offset'leri
  final _swapCellA = const [1, 1]; // row, col
  final _swapCellB = const [1, 2];

  static const _originalLetters = [
    'K', 'E', 'L', 'İ',
    'M', 'A', 'S', 'Ö',
    'T', 'R', 'U', 'N',
    'B', 'İ', 'Ç', 'A',
  ];

  static const _newLetters = ['D', 'Y', 'Ş', 'G', 'Ü', 'H', 'O', 'P'];
  static const _shuffledLetters = [
    'Ö', 'N', 'A', 'R',
    'İ', 'L', 'K', 'Ç',
    'E', 'A', 'B', 'M',
    'U', 'S', 'T', 'İ',
  ];

  @override
  void initState() {
    super.initState();
    _highlightCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _actionCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _gravityCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _newLettersCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));

    _initDemoGrid();
    _startSequence();
  }

  void _initDemoGrid() {
    _grid = List.generate(4, (r) => List.generate(4, (c) {
      return _DemoCell(
        letter: _originalLetters[r * 4 + c],
        isAffected: false,
        isNew: false,
        fallDistance: 0,
      );
    }));
    _markAffectedCells();
  }

  void _markAffectedCells() {
    switch (widget.type) {
      case JokerType.fish:
        _grid[0][2].isAffected = true; // L (row 0)
        _grid[1][3].isAffected = true; // Ö (row 1)
        _grid[3][0].isAffected = true; // B (row 3)
        break;
      case JokerType.wheel:
        for (int i = 0; i < 4; i++) {
          _grid[1][i].isAffected = true; // satır 1
          _grid[i][1].isAffected = true; // sütun 1
        }
        break;
      case JokerType.lollipop:
        _grid[2][2].isAffected = true; // U
        break;
      case JokerType.freeSwap:
        _grid[1][1].isAffected = true; // A
        _grid[1][2].isAffected = true; // S
        break;
      case JokerType.shuffle:
        for (int r = 0; r < 4; r++) {
          for (int c = 0; c < 4; c++) {
            _grid[r][c].isAffected = true;
          }
        }
        break;
      case JokerType.partyBoost:
        for (int r = 0; r < 4; r++) {
          for (int c = 0; c < 4; c++) {
            _grid[r][c].isAffected = true;
          }
        }
        break;
    }
  }

  Future<void> _startSequence() async {
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;

    // Faz 1: Vurgulama
    setState(() => _phase = 1);
    await _highlightCtrl.forward();
    if (!mounted) return;
    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;

    // Faz 2: Aksiyon (patlama / swap / shuffle)
    setState(() => _phase = 2);
    await _actionCtrl.forward();
    if (!mounted) return;

    if (widget.type == JokerType.freeSwap) {
      // Swap bitti, harfleri gerçekten değiştir
      setState(() {
        final tempLetter = _grid[_swapCellA[0]][_swapCellA[1]].letter;
        _grid[_swapCellA[0]][_swapCellA[1]].letter = _grid[_swapCellB[0]][_swapCellB[1]].letter;
        _grid[_swapCellB[0]][_swapCellB[1]].letter = tempLetter;
        _phase = 5;
      });
      return;
    }

    if (widget.type == JokerType.shuffle) {
      // Karıştırma bitti, harfleri değiştir
      setState(() {
        for (int r = 0; r < 4; r++) {
          for (int c = 0; c < 4; c++) {
            _grid[r][c].letter = _shuffledLetters[r * 4 + c];
          }
        }
        _phase = 5;
      });
      return;
    }

    // Patlayan hücreleri yok et ve yerçekimi hesapla
    await Future.delayed(const Duration(milliseconds: 200));
    if (!mounted) return;
    _computeGravity();

    // Faz 3: Yerçekimi
    setState(() => _phase = 3);
    await _gravityCtrl.forward();
    if (!mounted) return;

    // Gridi güncelle (düşme sonrası)
    _applyGravityToGrid();
    await Future.delayed(const Duration(milliseconds: 200));
    if (!mounted) return;

    // Faz 4: Yeni harfler yukarıdan gelsin
    setState(() => _phase = 4);
    _fillNewLetters();
    await _newLettersCtrl.forward();
    if (!mounted) return;

    setState(() => _phase = 5);
  }

  void _computeGravity() {
    // Her sütun için: etkilenen hücreleri kaldır, üstteki harflerin kaç satır düşeceğini hesapla
    for (int c = 0; c < 4; c++) {
      int emptyBelow = 0;
      for (int r = 3; r >= 0; r--) {
        if (_grid[r][c].isAffected) {
          emptyBelow++;
        } else {
          _grid[r][c].fallDistance = emptyBelow;
        }
      }
    }
  }

  void _applyGravityToGrid() {
    for (int c = 0; c < 4; c++) {
      // Aşağıdan yukarı: boşlukları doldur
      List<String> remaining = [];
      for (int r = 0; r < 4; r++) {
        if (!_grid[r][c].isAffected) {
          remaining.add(_grid[r][c].letter);
        }
      }
      int emptyCount = 4 - remaining.length;
      for (int r = 0; r < 4; r++) {
        if (r < emptyCount) {
          _grid[r][c].letter = '';
          _grid[r][c].isAffected = false;
          _grid[r][c].needsNew = true;
          _grid[r][c].fallDistance = 0;
        } else {
          _grid[r][c].letter = remaining[r - emptyCount];
          _grid[r][c].isAffected = false;
          _grid[r][c].fallDistance = 0;
          _grid[r][c].needsNew = false;
        }
      }
    }
  }

  void _fillNewLetters() {
    int newIdx = 0;
    for (int c = 0; c < 4; c++) {
      for (int r = 0; r < 4; r++) {
        if (_grid[r][c].needsNew) {
          _grid[r][c].letter = _newLetters[newIdx % _newLetters.length];
          _grid[r][c].isNew = true;
          newIdx++;
        }
      }
    }
  }

  String _getTutorialText() {
    switch (widget.type) {
      case JokerType.fish:
        return 'Balık rastgele 3 harfi yok eder.\nYok olan harflerin üstündekiler aşağı düşer.';
      case JokerType.wheel:
        return 'Seçtiğiniz harfin satır ve sütunundaki\ntüm harfler yok olur, üsttekiler düşer.';
      case JokerType.lollipop:
        return 'Seçtiğiniz tek bir harfi yok eder.\nÜstündeki harfler aşağı düşer.';
      case JokerType.freeSwap:
        return 'Komşu iki harfin yerini değiştirir.\nÖnce birini, sonra diğerini seçin.';
      case JokerType.shuffle:
        return 'Tüm harfler rastgele karıştırılır.\nYeni kelime fırsatları oluşur.';
      case JokerType.partyBoost:
        return 'Tüm harfler yok edilir ve\nyenileri yukarıdan düşer.';
    }
  }

  @override
  void dispose() {
    _highlightCtrl.dispose();
    _actionCtrl.dispose();
    _gravityCtrl.dispose();
    _newLettersCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppTheme.cardBg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Başlık
            Row(
              children: [
                Text(widget.type.icon, style: const TextStyle(fontSize: 28)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    widget.type.displayName,
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppTheme.errorColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.close_rounded, color: AppTheme.errorColor, size: 20),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Mini grid animasyonu
            _buildAnimatedGrid(),
            const SizedBox(height: 20),
            // Açıklama metni
            Text(
              _getTutorialText(),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 13,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            // Anladım butonu
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text(
                  'Anladım!',
                  style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white, fontSize: 15),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimatedGrid() {
    return AnimatedBuilder(
      animation: Listenable.merge([_highlightCtrl, _actionCtrl, _gravityCtrl, _newLettersCtrl]),
      builder: (context, child) {
        const gridSize = 180.0;
        const gap = 4.0;
        const cellSize = (gridSize - gap * 3) / 4;

        return SizedBox(
          width: gridSize,
          height: gridSize,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (int r = 0; r < 4; r++)
                for (int c = 0; c < 4; c++)
                  _buildDemoCell(r, c, cellSize, gap),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDemoCell(int r, int c, double cellSize, double gap) {
    final cell = _grid[r][c];
    final isAffected = cell.isAffected;

    double opacity = 1.0;
    double scale = 1.0;
    double offsetY = 0.0;
    double offsetX = 0.0;
    Color bg = AppTheme.getTileColor(r, c);
    Color borderColor = Colors.white.withOpacity(0.4);
    double borderWidth = 1.0;
    String displayLetter = cell.letter;

    // === FAZ 1: Vurgulama ===
    if (_phase >= 1 && isAffected && _phase < 3) {
      final t = _highlightCtrl.value;
      borderColor = AppTheme.goldColor.withOpacity(0.4 + 0.4 * t);
      borderWidth = 1.5 + 1.5 * t;
      bg = AppTheme.goldColor.withOpacity(0.08 + 0.15 * t);
    }

    // === FAZ 2: Aksiyon ===
    if (_phase >= 2) {
      final t = _actionCtrl.value;

      if (widget.type == JokerType.freeSwap && isAffected) {
        // Swap: iki hücre yer değiştirsin
        final isA = (r == _swapCellA[0] && c == _swapCellA[1]);
        final isB = (r == _swapCellB[0] && c == _swapCellB[1]);
        if (isA) {
          offsetX = t * (cellSize + gap); // sağa git
          bg = AppTheme.successColor.withOpacity(0.2 + 0.15 * t);
        } else if (isB) {
          offsetX = -t * (cellSize + gap); // sola git
          bg = AppTheme.primaryColor.withOpacity(0.2 + 0.15 * t);
        }
      } else if (widget.type == JokerType.shuffle && isAffected) {
        // Karıştırma: hücreler sallan + harf değiş
        scale = 1.0 + 0.1 * (1.0 - (t - 0.5).abs() * 2).clamp(0.0, 1.0);
        bg = AppTheme.goldColor.withOpacity(0.1 + 0.15 * t);
        if (t > 0.5) {
          displayLetter = _shuffledLetters[r * 4 + c];
        }
      } else if (isAffected) {
        // Patlama: küçül ve kaybol
        opacity = (1.0 - t).clamp(0.0, 1.0);
        scale = 1.0 - 0.3 * t;
        bg = AppTheme.errorColor.withOpacity(0.3 * (1.0 - t));
      }
    }

    // === FAZ 3: Yerçekimi - etkilenmemiş hücreler aşağı düşer ===
    if (_phase == 3 && !isAffected && cell.fallDistance > 0) {
      final t = _gravityCtrl.value;
      offsetY = cell.fallDistance * (cellSize + gap) * t;
    }
    // Faz 3'te etkilenen hücreleri gizle
    if (_phase == 3 && isAffected) {
      opacity = 0.0;
    }

    // === FAZ 4+: Grid güncellendikten sonra ===
    if (_phase >= 4) {
      // Yeni harfler yukarıdan düşsün
      if (cell.isNew) {
        final t = _newLettersCtrl.value;
        offsetY = -(1.0 - t) * (cellSize + gap) * 2; // yukarıdan aşağı
        opacity = t;
        bg = AppTheme.successColor.withOpacity(0.15 + 0.1 * t);
        borderColor = AppTheme.successColor.withOpacity(0.5);
        borderWidth = 2.0;
      }
    }

    final baseX = c * (cellSize + gap);
    final baseY = r * (cellSize + gap);

    if (displayLetter.isEmpty && _phase < 4) {
      return const SizedBox.shrink();
    }

    return Positioned(
      left: baseX + offsetX,
      top: baseY + offsetY,
      width: cellSize,
      height: cellSize,
      child: Transform.scale(
        scale: scale,
        child: Opacity(
          opacity: opacity.clamp(0.0, 1.0),
          child: Container(
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: borderColor, width: borderWidth),
            ),
            child: Center(
              child: Text(
                displayLetter,
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DemoCell {
  String letter;
  bool isAffected;
  bool isNew;
  int fallDistance;
  bool needsNew;
  _DemoCell({
    required this.letter,
    required this.isAffected,
    required this.isNew,
    required this.fallDistance,
    this.needsNew = false,
  });
}
