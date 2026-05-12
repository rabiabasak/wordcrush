import 'dart:math';
import 'package:wordcrush/constants/game_constants.dart';
import 'package:wordcrush/models/game_models.dart';
import 'package:wordcrush/services/dictionary_service.dart';

class GridEngine {
  final DictionaryService _dictionary = DictionaryService();
  final Random _random = Random();

  // Frekans tabanlı rastgele harf üret
  String _generateLetter() {
    final weightedLetters = <String>[];
    letterFrequencies.forEach((letter, freq) {
      for (int i = 0; i < freq; i++) {
        weightedLetters.add(letter);
      }
    });
    return weightedLetters[_random.nextInt(weightedLetters.length)];
  }

  // Grid oluştur ve en az 1 kelime olmasını garanti et
  List<List<LetterCell>> generateGrid(int size) {
    List<List<LetterCell>> grid;
    int attempts = 0;
    const maxAttempts = 50;

    do {
      grid = _createRandomGrid(size);
      attempts++;
    } while (!_dictionary.hasAtLeastOneWord(_gridToStringGrid(grid)) && attempts < maxAttempts);

    // maxAttempts'e ulaşıldıysa, bilinen bir kelimeyi grid'e yerleştir
    if (attempts >= maxAttempts) {
      grid = _createGridWithGuaranteedWord(size);
    }

    return grid;
  }

  List<List<LetterCell>> _createRandomGrid(int size) {
    return List.generate(size, (row) {
      return List.generate(size, (col) {
        return LetterCell(
          letter: _generateLetter(),
          row: row,
          col: col,
        );
      });
    });
  }

  List<List<LetterCell>> _createGridWithGuaranteedWord(int size) {
    final grid = _createRandomGrid(size);
    // Basit güvenli kelimeler yerleştir
    const safeWords = ['ANA', 'ARI', 'ELİ', 'ODA', 'ADA', 'SAL', 'KAL', 'BİR', 'İKİ', 'ALT', 'SON', 'KAR'];
    final word = safeWords[_random.nextInt(safeWords.length)];
    
    // Rastgele bir satırın başına kelimeyi yerleştir
    final startRow = _random.nextInt(size);
    final startCol = _random.nextInt(max(1, size - word.length));
    
    for (int i = 0; i < word.length; i++) {
      grid[startRow][startCol + i].letter = word[i];
    }
    
    return grid;
  }

  List<List<String>> _gridToStringGrid(List<List<LetterCell>> grid) {
    return grid.map((row) => row.map((cell) => cell.letter).toList()).toList();
  }

  // Yerçekimi uygula - boş hücreleri doldur
  void applyGravity(List<List<LetterCell>> grid) {
    final size = grid.length;
    for (int col = 0; col < size; col++) {
      // Alt satırdan yukarı doğru boşlukları doldur
      int writePos = size - 1;
      for (int row = size - 1; row >= 0; row--) {
        if (!grid[row][col].isExploding) {
          if (writePos != row) {
            grid[writePos][col].letter = grid[row][col].letter;
            grid[writePos][col].specialPower = grid[row][col].specialPower;
            grid[writePos][col].hasSpecialPower = grid[row][col].hasSpecialPower;
          }
          writePos--;
        }
      }
      // Üst kısımdaki boş hücrelere yeni harf üret
      for (int row = writePos; row >= 0; row--) {
        grid[row][col].letter = _generateLetter();
        grid[row][col].specialPower = null;
        grid[row][col].hasSpecialPower = false;
      }
    }
    // Patlatma flaglerini temizle
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        grid[r][c].isExploding = false;
        grid[r][c].isSelected = false;
      }
    }
  }

  // Hücreleri patlat
  void explodeCells(List<List<LetterCell>> grid, List<LetterCell> cells) {
    for (final cell in cells) {
      grid[cell.row][cell.col].isExploding = true;
    }
  }

  // Özel güç uygula
  List<LetterCell> applySpecialPower(List<List<LetterCell>> grid, LetterCell cell) {
    final affectedCells = <LetterCell>[];
    final size = grid.length;

    if (!cell.hasSpecialPower || cell.specialPower == null) return affectedCells;

    switch (cell.specialPower!) {
      case SpecialPowerType.rowClear:
        // Satır temizleme
        for (int c = 0; c < size; c++) {
          affectedCells.add(grid[cell.row][c]);
        }
        break;
      case SpecialPowerType.areaClear:
        // Alan patlatma - çevresindeki tüm komşu harfler
        for (int dr = -1; dr <= 1; dr++) {
          for (int dc = -1; dc <= 1; dc++) {
            final nr = cell.row + dr;
            final nc = cell.col + dc;
            if (nr >= 0 && nr < size && nc >= 0 && nc < size) {
              affectedCells.add(grid[nr][nc]);
            }
          }
        }
        break;
      case SpecialPowerType.columnClear:
        // Sütun temizleme
        for (int r = 0; r < size; r++) {
          affectedCells.add(grid[r][cell.col]);
        }
        break;
      case SpecialPowerType.megaClear:
        // Mega patlatma - 2 birim çevresindeki tüm harfler
        for (int dr = -2; dr <= 2; dr++) {
          for (int dc = -2; dc <= 2; dc++) {
            final nr = cell.row + dr;
            final nc = cell.col + dc;
            if (nr >= 0 && nr < size && nc >= 0 && nc < size) {
              affectedCells.add(grid[nr][nc]);
            }
          }
        }
        break;
    }

    return affectedCells;
  }

  // Özel güç yerleştir (kelime patlatıldıktan sonra)
  void placeSpecialPower(List<List<LetterCell>> grid, LetterCell lastCell, SpecialPowerType power) {
    grid[lastCell.row][lastCell.col].specialPower = power;
    grid[lastCell.row][lastCell.col].hasSpecialPower = true;
  }

  // Hücre komşuluğunu kontrol et
  bool areNeighbors(LetterCell a, LetterCell b) {
    final dr = (a.row - b.row).abs();
    final dc = (a.col - b.col).abs();
    return dr <= 1 && dc <= 1 && !(dr == 0 && dc == 0);
  }

  // Grid üzerindeki oluşturulabilir kelime sayısını bul
  int countAvailableWords(List<List<LetterCell>> grid) {
    final stringGrid = _gridToStringGrid(grid);
    final words = _dictionary.findWordsOnGrid(stringGrid);
    return words.length;
  }

  // Grid karıştır (Harf Karıştırma jokeri) - özel güçleri koru
  void shuffleGrid(List<List<LetterCell>> grid) {
    final size = grid.length;
    final allLetters = <String>[];
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        allLetters.add(grid[r][c].letter);
      }
    }
    allLetters.shuffle(_random);
    int idx = 0;
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        grid[r][c].letter = allLetters[idx++];
      }
    }
  }

  // Grid'i tamamen yenile (Parti Güçlendiricisi) - özel güçleri koru
  void regenerateGrid(List<List<LetterCell>> grid) {
    final size = grid.length;
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        grid[r][c].letter = _generateLetter();
        grid[r][c].isExploding = false;
        grid[r][c].isSelected = false;
      }
    }
    // En az 1 kelime var mı kontrol et
    if (!_dictionary.hasAtLeastOneWord(_gridToStringGrid(grid))) {
      // Yoksa güvenli bir kelime yerleştir
      const safeWords = ['ANA', 'ARI', 'ODA', 'ADA', 'SAL'];
      final word = safeWords[_random.nextInt(safeWords.length)];
      final startRow = _random.nextInt(size);
      for (int i = 0; i < word.length && i < size; i++) {
        grid[startRow][i].letter = word[i];
      }
    }
  }

  // Balık jokeri - rastgele harfleri yok et (özel güçlü hücreler hariç)
  List<LetterCell> applyFishJoker(List<List<LetterCell>> grid, int count) {
    final size = grid.length;
    final cells = <LetterCell>[];
    final indices = <int>[];
    for (int i = 0; i < size * size; i++) {
      final r = i ~/ size;
      final c = i % size;
      if (!grid[r][c].hasSpecialPower) {
        indices.add(i);
      }
    }
    indices.shuffle(_random);
    for (int i = 0; i < min(count, indices.length); i++) {
      final r = indices[i] ~/ size;
      final c = indices[i] % size;
      cells.add(grid[r][c]);
    }
    return cells;
  }

  // Tekerlek jokeri - satır ve sütunu yok et (özel güçlü hücreler hariç)
  List<LetterCell> applyWheelJoker(List<List<LetterCell>> grid, int row, int col) {
    final size = grid.length;
    final cells = <LetterCell>{};
    for (int c = 0; c < size; c++) {
      if (!grid[row][c].hasSpecialPower) {
        cells.add(grid[row][c]);
      }
    }
    for (int r = 0; r < size; r++) {
      if (!grid[r][col].hasSpecialPower) {
        cells.add(grid[r][col]);
      }
    }
    return cells.toList();
  }
}
