// ignore_for_file: prefer_const_constructors, deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:wordcrush/theme/app_theme.dart';
import 'package:wordcrush/constants/game_constants.dart';
import 'package:wordcrush/screens/game_screen.dart';

class NewGameScreen extends StatefulWidget {
  const NewGameScreen({super.key});

  @override
  State<NewGameScreen> createState() => _NewGameScreenState();
}

class _NewGameScreenState extends State<NewGameScreen> {
  int _currentStep = 0; // 0: grid seçimi, 1: hamle seçimi
  GridSize? _selectedGrid;
  MoveCount? _selectedMoves;

  void _selectGrid(GridSize grid) {
    setState(() {
      _selectedGrid = grid;
      _currentStep = 1;
    });
  }

  void _selectMoves(MoveCount moves) {
    setState(() {
      _selectedMoves = moves;
    });
    // Oyunu başlat
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => GameScreen(
          gridSize: _selectedGrid!,
          moveCount: _selectedMoves!,
        ),
      ),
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
                      onPressed: () {
                        if (_currentStep == 1) {
                          setState(() => _currentStep = 0);
                        } else {
                          Navigator.pop(context);
                        }
                      },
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
                        'YENİ OYUN',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 3,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),

              // Adım göstergesi
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Row(
                  children: [
                    _buildStepIndicator(0, 'Grid Boyutu'),
                    Expanded(
                      child: Container(
                        height: 2,
                        color: _currentStep >= 1
                            ? AppTheme.primaryColor
                            : AppTheme.textSecondary.withOpacity(0.3),
                      ),
                    ),
                    _buildStepIndicator(1, 'Hamle Sayısı'),
                  ],
                ),
              ),

              const SizedBox(height: 48),

              // İçerik
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  child: _currentStep == 0
                      ? _buildGridSelection()
                      : _buildMoveSelection(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepIndicator(int step, String label) {
    final isActive = _currentStep >= step;
    return Column(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: isActive ? AppTheme.primaryGradient : null,
            color: isActive ? null : Colors.white.withOpacity(0.5),
            border: Border.all(
              color: isActive ? AppTheme.primaryColor : AppTheme.textSecondary.withOpacity(0.3),
              width: 2,
            ),
          ),
          child: Center(
            child: Text(
              '${step + 1}',
              style: TextStyle(
                color: isActive ? Colors.white : AppTheme.textSecondary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            color: isActive ? AppTheme.textPrimary : AppTheme.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildGridSelection() {
    return Padding(
      key: const ValueKey('grid'),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          Text(
            'Grid Boyutunu Seçin',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ).animate().fadeIn(duration: 400.ms),
          const SizedBox(height: 8),
          Text(
            'Küçük grid = Daha zor oyun',
            style: TextStyle(color: AppTheme.textSecondary.withOpacity(0.7)),
          ).animate().fadeIn(delay: 100.ms, duration: 400.ms),
          const SizedBox(height: 32),
          ...GridSize.values.asMap().entries.map((entry) {
            final index = entry.key;
            final grid = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _buildGridCard(grid),
            ).animate()
              .fadeIn(delay: Duration(milliseconds: 200 + index * 100), duration: 500.ms)
              .slideX(begin: 0.1, end: 0);
          }),
        ],
      ),
    );
  }

  Widget _buildGridCard(GridSize grid) {
    final colors = {
      GridSize.small: [const Color(0xFFE8A9A9), const Color(0xFFD4A9A9)],
      GridSize.medium: [const Color(0xFFF7C59F), const Color(0xFFE8B74A)],
      GridSize.large: [const Color(0xFF8BC49E), const Color(0xFFA8D8B9)],
    };

    final icons = {
      GridSize.small: Icons.whatshot_rounded,
      GridSize.medium: Icons.speed_rounded,
      GridSize.large: Icons.spa_rounded,
    };

    return SizedBox(
      width: double.infinity,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _selectGrid(grid),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: colors[grid]!,
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: colors[grid]!.first.withOpacity(0.3),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icons[grid], color: Colors.white, size: 32),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        grid.displayName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '${grid.difficultyLabel} Seviye',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.white.withOpacity(0.7),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMoveSelection() {
    return Padding(
      key: const ValueKey('moves'),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          Text(
            'Hamle Sayısını Seçin',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ).animate().fadeIn(duration: 400.ms),
          const SizedBox(height: 8),
          Text(
            'Grid: ${_selectedGrid?.displayName ?? ""} seçildi',
            style: TextStyle(color: AppTheme.textSecondary.withOpacity(0.7)),
          ).animate().fadeIn(delay: 100.ms, duration: 400.ms),
          const SizedBox(height: 32),
          ...MoveCount.values.asMap().entries.map((entry) {
            final index = entry.key;
            final move = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _buildMoveCard(move),
            ).animate()
              .fadeIn(delay: Duration(milliseconds: 200 + index * 100), duration: 500.ms)
              .slideX(begin: 0.1, end: 0);
          }),
        ],
      ),
    );
  }

  Widget _buildMoveCard(MoveCount move) {
    final colors = {
      MoveCount.easy: [const Color(0xFF8BC49E), const Color(0xFFA8D8B9)],
      MoveCount.medium: [const Color(0xFFF7C59F), const Color(0xFFE8B74A)],
      MoveCount.hard: [const Color(0xFFE8A9A9), const Color(0xFFD4A9A9)],
    };

    return SizedBox(
      width: double.infinity,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _selectMoves(move),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: colors[move]!,
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: colors[move]!.first.withOpacity(0.3),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    '${move.moves}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${move.moves} Hamle',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '${move.label} Seviye',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.play_circle_filled,
                  color: Colors.white.withOpacity(0.8), size: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
