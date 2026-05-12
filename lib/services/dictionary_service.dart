// ignore_for_file: depend_on_referenced_packages

import 'dart:io';
import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;

// Trie düğümü - hızlı prefix kontrolü için
class _TrieNode {
  final Map<String, _TrieNode> children = {};
  bool isWord = false;
}

class DictionaryService {
  static final DictionaryService _instance = DictionaryService._internal();
  factory DictionaryService() => _instance;
  DictionaryService._internal();

  final Set<String> _words = {};
  final _TrieNode _root = _TrieNode();
  bool _isLoaded = false;
  Database? _db;

  static const int _dbVersion = 2;

  bool get isLoaded => _isLoaded;

  // Türkçe'ye özel büyük harf dönüşümü (i→İ, ı→I)
  static String _turkishUpperCase(String s) {
    return s
        .replaceAll('i', 'İ')
        .replaceAll('ı', 'I')
        .replaceAll('ö', 'Ö')
        .replaceAll('ü', 'Ü')
        .replaceAll('ş', 'Ş')
        .replaceAll('ç', 'Ç')
        .replaceAll('ğ', 'Ğ')
        .toUpperCase();
  }

  void _insertToTrie(String word) {
    var node = _root;
    for (int i = 0; i < word.length; i++) {
      final ch = word[i];
      node.children.putIfAbsent(ch, () => _TrieNode());
      node = node.children[ch]!;
    }
    node.isWord = true;
  }

  Future<void> loadDictionary() async {
    if (_isLoaded) return;
    try {
      final dbPath = await getDatabasesPath();
      final path = p.join(dbPath, 'turkish_words.db');

      // Asset'ten cihaza kopyala (ilk kurulum veya versiyon güncellemesi)
      await _copyDbFromAssetIfNeeded(path);

      _db = await openDatabase(path, readOnly: true);

      // SQLite'dan belleğe yükle
      final rows = await _db!.query('words');
      for (final row in rows) {
        final word = _turkishUpperCase(row['word'] as String);
        _words.add(word);
        _insertToTrie(word);
      }

      _isLoaded = true;
    } catch (e) {
      _isLoaded = false;
    }
  }

  // Asset'teki DB'yi cihaz depolama alanına kopyala
  static Future<void> _copyDbFromAssetIfNeeded(String targetPath) async {
    final file = File(targetPath);
    final versionFile = File('$targetPath.version');

    bool needsCopy = !file.existsSync();
    if (!needsCopy && versionFile.existsSync()) {
      final currentVersion = int.tryParse(versionFile.readAsStringSync().trim()) ?? 0;
      if (currentVersion < _dbVersion) needsCopy = true;
    } else if (!needsCopy && !versionFile.existsSync()) {
      needsCopy = true;
    }

    if (needsCopy) {
      // Asset'ten oku ve cihaza yaz
      final data = await rootBundle.load('assets/turkish_words.db');
      final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      await file.writeAsBytes(bytes, flush: true);
      await versionFile.writeAsString('$_dbVersion');
    }
  }

  bool isValidWord(String word) {
    return _words.contains(_turkishUpperCase(word));
  }

  // Alt kelimeleri bul (combo mekaniği)
  List<String> findSubWords(String word) {
    final upperWord = _turkishUpperCase(word);
    final subWords = <String>{};

    // Ana kelimeyi dahil et
    if (isValidWord(upperWord)) {
      subWords.add(upperWord);
    }

    // Tüm alt dizileri kontrol et (ardışık harfler, sıra korunmalı)
    for (int i = 0; i < upperWord.length; i++) {
      for (int j = i + 3; j <= upperWord.length; j++) {
        final sub = upperWord.substring(i, j);
        if (sub != upperWord && isValidWord(sub)) {
          subWords.add(sub);
        }
      }
    }

    return subWords.toList();
  }

  // Grid üzerinde oluşturulabilecek kelimeleri bul (Trie ile optimize)
  List<String> findWordsOnGrid(List<List<String>> grid) {
    final int size = grid.length;
    final foundWords = <String>{};
    final visited = List.generate(size, (_) => List.filled(size, false));

    const directions = [
      [-1, 0], [1, 0], [0, -1], [0, 1],
      [-1, -1], [-1, 1], [1, -1], [1, 1],
    ];

    void dfs(int row, int col, String current, _TrieNode node, List<List<bool>> vis) {
      if (current.length >= 3 && node.isWord) {
        foundWords.add(current);
      }
      if (current.length >= 7) return;

      for (final dir in directions) {
        final newRow = row + dir[0];
        final newCol = col + dir[1];
        if (newRow >= 0 && newRow < size && newCol >= 0 && newCol < size && !vis[newRow][newCol]) {
          final nextChar = grid[newRow][newCol];
          final nextNode = node.children[nextChar];
          if (nextNode != null) {
            vis[newRow][newCol] = true;
            dfs(newRow, newCol, current + nextChar, nextNode, vis);
            vis[newRow][newCol] = false;
          }
        }
      }
    }

    for (int i = 0; i < size; i++) {
      for (int j = 0; j < size; j++) {
        final startChar = grid[i][j];
        final startNode = _root.children[startChar];
        if (startNode != null) {
          for (var row in visited) {
            row.fillRange(0, size, false);
          }
          visited[i][j] = true;
          dfs(i, j, startChar, startNode, visited);
          visited[i][j] = false;
        }
      }
    }

    return foundWords.toList();
  }

  // Grid üzerindeki kelime sayısı
  int countAvailableWords(List<List<String>> grid) {
    return findWordsOnGrid(grid).length;
  }

  // Hızlı kontrol: gridde en az 1 kelime var mı?
  bool hasAtLeastOneWord(List<List<String>> grid) {
    final int size = grid.length;

    const directions = [
      [-1, 0], [1, 0], [0, -1], [0, 1],
      [-1, -1], [-1, 1], [1, -1], [1, 1],
    ];

    bool dfs(int row, int col, String current, _TrieNode node, List<List<bool>> vis) {
      if (current.length >= 3 && node.isWord) {
        return true;
      }
      if (current.length >= 7) return false;

      for (final dir in directions) {
        final newRow = row + dir[0];
        final newCol = col + dir[1];
        if (newRow >= 0 && newRow < size && newCol >= 0 && newCol < size && !vis[newRow][newCol]) {
          final nextChar = grid[newRow][newCol];
          final nextNode = node.children[nextChar];
          if (nextNode != null) {
            vis[newRow][newCol] = true;
            if (dfs(newRow, newCol, current + nextChar, nextNode, vis)) {
              return true;
            }
            vis[newRow][newCol] = false;
          }
        }
      }
      return false;
    }

    final visited = List.generate(size, (_) => List.filled(size, false));
    for (int i = 0; i < size; i++) {
      for (int j = 0; j < size; j++) {
        final startChar = grid[i][j];
        final startNode = _root.children[startChar];
        if (startNode != null) {
          for (var row in visited) {
            row.fillRange(0, size, false);
          }
          visited[i][j] = true;
          if (dfs(i, j, startChar, startNode, visited)) return true;
          visited[i][j] = false;
        }
      }
    }
    return false;
  }

  int get wordCount => _words.length;
}
