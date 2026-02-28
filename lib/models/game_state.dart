enum LetterState {
  initial,
  absent,    // Gray
  present,   // Yellow
  correct,   // Green
}

enum GameMode {
  daily,
  classic,
  duel,
}

class Letter {
  final String text;
  final LetterState state;

  const Letter(this.text, this.state);

  Map<String, dynamic> toJson() => {
        'text': text,
        'state': state.index,
      };

  factory Letter.fromJson(Map<String, dynamic> json) => Letter(
        json['text'],
        LetterState.values[json['state'] as int],
      );
}

class GameState {
  final List<List<Letter>> grid;
  final int currentRow;
  final int currentColumn;
  final String targetWord;
  final bool isGameOver;
  final bool isWin;
  final int coins;
  final int streak;
  final String lastPlayedDate;
  final GameMode mode;
  final int classicLevel;
  final int wordLength;
  final int maxGuesses;
  final int invalidGuessTriggerCount;
  final bool isMatchmaking;
  final List<List<LetterState>> opponentGrid;
  final String? roomCode;

  const GameState({
    required this.grid,
    required this.currentRow,
    required this.currentColumn,
    required this.targetWord,
    required this.isGameOver,
    required this.isWin,
    required this.coins,
    required this.streak,
    required this.lastPlayedDate,
    this.mode = GameMode.daily,
    this.classicLevel = 1,
    required this.wordLength,
    required this.maxGuesses,
    this.invalidGuessTriggerCount = 0,
    this.isMatchmaking = false,
    this.opponentGrid = const [],
    this.roomCode,
  });

  factory GameState.initial(String targetWord, int coins, int streak, {GameMode mode = GameMode.daily, int classicLevel = 1, int maxGuesses = 6}) {
    return GameState(
      grid: List.generate(
          maxGuesses, (_) => List.generate(targetWord.length, (_) => const Letter('', LetterState.initial))),
      currentRow: 0,
      currentColumn: 0,
      targetWord: targetWord,
      isGameOver: false,
      isWin: false,
      coins: coins,
      streak: streak,
      lastPlayedDate: DateTime.now().toIso8601String().substring(0, 10),
      mode: mode,
      classicLevel: classicLevel,
      wordLength: targetWord.length,
      maxGuesses: maxGuesses,
      invalidGuessTriggerCount: 0,
      isMatchmaking: false,
      opponentGrid: List.generate(maxGuesses, (_) => List.generate(targetWord.length, (_) => LetterState.initial)),
      roomCode: null,
    );
  }

  GameState copyWith({
    List<List<Letter>>? grid,
    int? currentRow,
    int? currentColumn,
    String? targetWord,
    bool? isGameOver,
    bool? isWin,
    int? coins,
    int? streak,
    String? lastPlayedDate,
    GameMode? mode,
    int? classicLevel,
    int? wordLength,
    int? maxGuesses,
    int? invalidGuessTriggerCount,
    bool? isMatchmaking,
    List<List<LetterState>>? opponentGrid,
    String? roomCode,
  }) {
    return GameState(
      grid: grid ?? this.grid,
      currentRow: currentRow ?? this.currentRow,
      currentColumn: currentColumn ?? this.currentColumn,
      targetWord: targetWord ?? this.targetWord,
      isGameOver: isGameOver ?? this.isGameOver,
      isWin: isWin ?? this.isWin,
      coins: coins ?? this.coins,
      streak: streak ?? this.streak,
      lastPlayedDate: lastPlayedDate ?? this.lastPlayedDate,
      mode: mode ?? this.mode,
      classicLevel: classicLevel ?? this.classicLevel,
      wordLength: wordLength ?? this.wordLength,
      maxGuesses: maxGuesses ?? this.maxGuesses,
      invalidGuessTriggerCount: invalidGuessTriggerCount ?? this.invalidGuessTriggerCount,
      isMatchmaking: isMatchmaking ?? this.isMatchmaking,
      opponentGrid: opponentGrid ?? this.opponentGrid,
      roomCode: roomCode ?? this.roomCode,
    );
  }

  Map<String, dynamic> toJson() => {
        'grid': grid.map((r) => r.map((c) => c.toJson()).toList()).toList(),
        'currentRow': currentRow,
        'currentColumn': currentColumn,
        'targetWord': targetWord,
        'isGameOver': isGameOver,
        'isWin': isWin,
        'coins': coins,
        'streak': streak,
        'lastPlayedDate': lastPlayedDate,
        'mode': mode.index,
        'classicLevel': classicLevel,
        'wordLength': wordLength,
        'maxGuesses': maxGuesses,
        'invalidGuessTriggerCount': invalidGuessTriggerCount,
        'isMatchmaking': isMatchmaking,
        'opponentGrid': opponentGrid.map((r) => r.map((c) => c.index).toList()).toList(),
        'roomCode': roomCode,
      };

  factory GameState.fromJson(Map<String, dynamic> json) {
    return GameState(
      grid: (json['grid'] as List)
          .map((r) => (r as List).map((c) => Letter.fromJson(c)).toList())
          .toList(),
      currentRow: json['currentRow'],
      currentColumn: json['currentColumn'],
      targetWord: json['targetWord'],
      isGameOver: json['isGameOver'],
      isWin: json['isWin'],
      coins: json['coins'],
      streak: json['streak'],
      lastPlayedDate: json['lastPlayedDate'],
      mode: json['mode'] != null ? GameMode.values[json['mode'] as int] : GameMode.daily,
      classicLevel: json['classicLevel'] ?? 1,
      wordLength: json['wordLength'] ?? 5,
      maxGuesses: json['maxGuesses'] ?? 6,
      invalidGuessTriggerCount: json['invalidGuessTriggerCount'] ?? 0,
      isMatchmaking: json['isMatchmaking'] ?? false,
      opponentGrid: json['opponentGrid'] != null 
          ? (json['opponentGrid'] as List).map((r) => (r as List).map((c) => LetterState.values[c as int]).toList()).toList()
          : [],
      roomCode: json['roomCode'],
    );
  }
}
