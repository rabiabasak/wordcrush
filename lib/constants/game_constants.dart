// Harf puanları tablosu
const Map<String, int> letterPoints = {
  'A': 1, 'B': 3, 'C': 4, 'Ç': 4, 'D': 3, 'E': 1, 'F': 7, 'G': 5,
  'Ğ': 8, 'H': 5, 'I': 2, 'İ': 1, 'J': 10, 'K': 1, 'L': 1, 'M': 2,
  'N': 1, 'O': 2, 'Ö': 7, 'P': 5, 'R': 1, 'S': 2, 'Ş': 4, 'T': 1,
  'U': 2, 'Ü': 3, 'V': 7, 'Y': 3, 'Z': 4,
};

// Türkçe harf frekansları (ağırlıklı olasılıklar)
const Map<String, int> letterFrequencies = {
  // Yüksek frekanslı harfler
  'A': 12, 'E': 11, 'İ': 10, 'L': 9, 'R': 9, 'N': 8,
  // Orta frekanslı harfler
  'K': 7, 'M': 6, 'T': 6, 'S': 6, 'Y': 5, 'D': 5,
  'I': 5, 'U': 5, 'O': 4, 'B': 4,
  // Düşük frekanslı harfler
  'Ş': 3, 'Ç': 3, 'H': 3, 'Ü': 2, 'P': 2, 'G': 2,
  'Z': 2, 'C': 2, 'Ö': 1, 'F': 1, 'V': 1, 'J': 1, 'Ğ': 1,
};

// Tüm Türkçe harfler
const List<String> turkishAlphabet = [
  'A', 'B', 'C', 'Ç', 'D', 'E', 'F', 'G', 'Ğ', 'H', 'I', 'İ',
  'J', 'K', 'L', 'M', 'N', 'O', 'Ö', 'P', 'R', 'S', 'Ş', 'T',
  'U', 'Ü', 'V', 'Y', 'Z',
];

// Grid boyutları ve zorluk seviyeleri
enum GridSize {
  small(6, 'Zor', '6x6'),
  medium(8, 'Orta', '8x8'),
  large(10, 'Kolay', '10x10');

  final int size;
  final String difficultyLabel;
  final String displayName;
  const GridSize(this.size, this.difficultyLabel, this.displayName);
}

// Hamle sayıları
enum MoveCount {
  easy(25, 'Kolay'),
  medium(20, 'Orta'),
  hard(15, 'Zor');

  final int moves;
  final String label;
  const MoveCount(this.moves, this.label);
}

// Özel güç tipleri (kelime uzunluğuna göre)
enum SpecialPowerType {
  rowClear(4, 'Satır Temizleme', '⚡'),
  areaClear(5, 'Alan Patlatma', '💣'),
  columnClear(6, 'Sütun Temizleme', '🌊'),
  megaClear(7, 'Mega Patlatma', '☄️');

  final int requiredLength;
  final String name;
  final String icon;
  const SpecialPowerType(this.requiredLength, this.name, this.icon);

  static SpecialPowerType? fromWordLength(int length) {
    if (length >= 7) return megaClear;
    if (length == 6) return columnClear;
    if (length == 5) return areaClear;
    if (length == 4) return rowClear;
    return null;
  }
}

// Joker tipleri
enum JokerType {
  fish('Balık', 100, 'Gridde rastgele olarak harfleri yok etmektedir. Rastgele yok olan harflerin üzerindeki harfler aşağıya düşmektedir.', '🐟'),
  wheel('Tekerlek', 200, 'Gridde seçilen harfin bulunduğu satır ve sütundaki tüm harfler yok olmaktadır.', '🎯'),
  lollipop('Lolipop Kırıcı', 75, 'Gridde seçilen bir harfi yok etmek için kullanılmaktadır. Bu harf yok olduğunda yukarısındaki kelimeler aşağı düşmektedir.', '🍭'),
  freeSwap('Serbest Değiştirme', 125, 'Gridde birbirine temas eden iki harfin yer değiştirilmesini sağlamaktadır.', '✋'),
  shuffle('Harf Karıştırma', 300, 'Bu özellik seçildiğinde gridde bulunan harflerin rastgele bir şekilde karıştırılmasını sağlamaktadır.', '🔀'),
  partyBoost('Parti Güçlendiricisi', 400, 'Bu özellik seçildiğinde gridde bulunan tüm harfler yok edilir ve tekrardan rastgele bir şekilde harfler yukarıdan aşağıya düşmektedir.', '🎉');

  final String displayName;
  final int cost;
  final String description;
  final String icon;
  const JokerType(this.displayName, this.cost, this.description, this.icon);
}

// Başlangıç altını
const int initialGold = 999999999;

// Minimum kelime uzunluğu
const int minWordLength = 3;
