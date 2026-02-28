import 'dart:convert';
import 'dart:async';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/game_state.dart';
import '../services/websocket_service.dart';

import 'dart:math';

final dailyGameProvider = NotifierProvider<DailyGameNotifier, GameState>(() {
  return DailyGameNotifier(5);
});

final classicGameProvider = NotifierProvider<ClassicGameNotifier, GameState>(() {
  return ClassicGameNotifier(5);
});

final classicGameProvider4 = NotifierProvider<ClassicGameNotifier, GameState>(() {
  return ClassicGameNotifier(4);
});

final classicGameProvider6 = NotifierProvider<ClassicGameNotifier, GameState>(() {
  return ClassicGameNotifier(6);
});

final duelGameProvider = NotifierProvider<DuelGameNotifier, GameState>(() {
  return DuelGameNotifier(5);
});

abstract class BaseGameNotifier extends Notifier<GameState> {
  final int wordLength;
  
  BaseGameNotifier(this.wordLength);
  late SharedPreferences prefs;
  List<String> answers = [];
  List<String> validGuesses = [];
  bool initialized = false;

  @override
  GameState build() {
    _init();
    return GameState.initial(List.filled(wordLength, 'a').join(), 0, 0);
  }

  Future<void> _init() async {
    prefs = await SharedPreferences.getInstance();
    
    // Load local asset dictionaries
    String answersPath = wordLength == 5 ? 'assets/answers.json' : 'assets/answers_$wordLength.json';
    String validGuessesPath = wordLength == 5 ? 'assets/valid_guesses.json' : 'assets/valid_guesses_$wordLength.json';
    
    final answersString = await rootBundle.loadString(answersPath);
    final validGuessesString = await rootBundle.loadString(validGuessesPath);
    answers = List<String>.from(jsonDecode(answersString));
    validGuesses = List<String>.from(jsonDecode(validGuessesString));

    await loadState();
  }

  Future<void> loadState();
  Future<void> saveState();
  
  Map<String, LetterState> get keyboardState {
    final Map<String, LetterState> states = {};
    for (var row in state.grid) {
      for (var letter in row) {
        if (letter.text.isEmpty) continue;
        
        final current = states[letter.text];
        if (current == null) {
          states[letter.text] = letter.state;
        } else {
          // Upgrade status: initial -> absent -> present -> correct
          if (letter.state == LetterState.correct) {
            states[letter.text] = LetterState.correct;
          } else if (letter.state == LetterState.present && current != LetterState.correct) {
            states[letter.text] = LetterState.present;
          } else if (letter.state == LetterState.absent && current == LetterState.initial) {
            states[letter.text] = LetterState.absent;
          }
        }
      }
    }
    return states;
  }

  void addLetter(String letter) {
    if (!initialized || state.isGameOver || state.currentColumn >= wordLength) return;

    final newGrid = _copyGrid();
    newGrid[state.currentRow][state.currentColumn] = Letter(letter.toLowerCase(), LetterState.initial);

    state = state.copyWith(
      grid: newGrid,
      currentColumn: state.currentColumn + 1,
    );
  }

  void removeLetter() {
    if (!initialized || state.isGameOver || state.currentColumn <= 0) return;

    final newGrid = _copyGrid();
    newGrid[state.currentRow][state.currentColumn - 1] = const Letter('', LetterState.initial);

    state = state.copyWith(
      grid: newGrid,
      currentColumn: state.currentColumn - 1,
    );
  }

  void submitGuess() {
    if (!initialized || state.isGameOver || state.currentColumn < wordLength) return;

    final guessedWord = state.grid[state.currentRow].map((e) => e.text).join('');
    
    // Validate dictionary
    if (!validGuesses.contains(guessedWord) && !answers.contains(guessedWord)) {
      // Invalid word (ui could show toast here)
      state = state.copyWith(invalidGuessTriggerCount: state.invalidGuessTriggerCount + 1);
      return; 
    }

    final newGrid = _copyGrid();
    final target = state.targetWord;

    // Validate Colors logic (Handle duplicates)
    List<LetterState> resultStates = List.filled(wordLength, LetterState.absent);
    List<bool> targetUsed = List.filled(wordLength, false);

    // Pass 1: Find Correct (Green)
    for (int i = 0; i < wordLength; i++) {
      if (guessedWord[i] == target[i]) {
        resultStates[i] = LetterState.correct;
        targetUsed[i] = true;
      }
    }

    // Pass 2: Find Present (Yellow)
    for (int i = 0; i < wordLength; i++) {
      if (resultStates[i] == LetterState.correct) continue;

      bool foundYellow = false;
      for (int j = 0; j < wordLength; j++) {
        if (!targetUsed[j] && guessedWord[i] == target[j]) {
          foundYellow = true;
          targetUsed[j] = true;
          break;
        }
      }

      if (foundYellow) {
        resultStates[i] = LetterState.present;
      }
    }

    // Apply states
    for (int i = 0; i < wordLength; i++) {
      newGrid[state.currentRow][i] = Letter(guessedWord[i], resultStates[i]);
    }

    bool isWin = guessedWord == target;
    bool isGameOver = isWin || state.currentRow >= state.maxGuesses - 1;

    int newCoins = state.coins;
    int newStreak = state.streak;

    if (isWin) {
      newCoins += 50; 
      newStreak += 1;
    } else if (isGameOver) {
      newStreak = 0;
    }

    state = state.copyWith(
      grid: newGrid,
      currentRow: state.currentRow + 1,
      currentColumn: 0,
      isGameOver: isGameOver,
      isWin: isWin,
      coins: newCoins,
      streak: newStreak, 
    );

    saveState();
  }

  List<List<Letter>> _copyGrid() {
    return state.grid
        .map((row) => row.map((letter) => Letter(letter.text, letter.state)).toList())
        .toList();
  }
}

class DailyGameNotifier extends BaseGameNotifier {
  DailyGameNotifier(super.wordLength);
  
  @override
  Future<void> loadState() async {
    final todayDateStr = DateTime.now().toIso8601String().substring(0, 10);
    final int seedIndex = todayDateStr.hashCode.abs() % answers.length;
    final String todayTargetWord = answers[seedIndex];

    int coins = prefs.getInt('coins') ?? 0;
    int streak = prefs.getInt('streak') ?? 0;

    final savedStateJson = prefs.getString('daily_game_state');
    if (savedStateJson != null) {
      try {
        final parsed = GameState.fromJson(jsonDecode(savedStateJson));
        if (parsed.lastPlayedDate == todayDateStr && parsed.targetWord == todayTargetWord) {
           state = parsed;
           initialized = true;
           return;
        }
      } catch (e) {}
    }

    state = GameState.initial(todayTargetWord, coins, streak, mode: GameMode.daily);
    initialized = true;
    saveState();
  }

  @override
  Future<void> saveState() async {
    prefs.setInt('coins', state.coins);
    prefs.setInt('streak', state.streak);
    prefs.setString('daily_game_state', jsonEncode(state.toJson()));
  }
}

class ClassicGameNotifier extends BaseGameNotifier {
  ClassicGameNotifier(super.wordLength);
  
  @override
  Future<void> loadState() async {
    int coins = prefs.getInt('coins') ?? 0;
    int streak = prefs.getInt('streak') ?? 0;

    String key = wordLength == 5 ? 'classic_game_state' : 'classic_game_state_$wordLength';
    final savedStateJson = prefs.getString(key);
    if (savedStateJson != null) {
      try {
        final parsed = GameState.fromJson(jsonDecode(savedStateJson));
        if (!parsed.isGameOver) {
           state = parsed.copyWith(coins: coins, streak: streak);
           initialized = true;
           return;
        } else {
           // Previously finished a classic game, we automatically generate a new level
           _startNewLevel(parsed.classicLevel + (parsed.isWin ? 1 : 0), coins, streak);
           return;
        }
      } catch (e) {}
    }

    _startNewLevel(1, coins, streak);
  }
  
  void _startNewLevel(int level, int coins, int streak) {
     final randomWord = answers[Random().nextInt(answers.length)];
     state = GameState.initial(randomWord, coins, streak, mode: GameMode.classic, classicLevel: level);
     initialized = true;
     saveState();
  }

  void playNextLevel() {
      int nextLevel = state.classicLevel + (state.isWin ? 1 : 0);
      _startNewLevel(nextLevel, state.coins, state.streak);
  }

  @override
  Future<void> saveState() async {
    prefs.setInt('coins', state.coins);
    prefs.setInt('streak', state.streak);
    String key = wordLength == 5 ? 'classic_game_state' : 'classic_game_state_$wordLength';
    prefs.setString(key, jsonEncode(state.toJson()));
  }
}

class DuelGameNotifier extends BaseGameNotifier {
  StreamSubscription? _wsSubscription;
  String? intent;
  String? roomCode;

  DuelGameNotifier(super.wordLength);

  @override
  Future<void> loadState() async {
    // Initial load just sets basic waiting state. Actual connection happens via UI.
    int coins = prefs.getInt('coins') ?? 0;
    int streak = prefs.getInt('streak') ?? 0;
    state = GameState.initial("WAITING", coins, streak, mode: GameMode.duel).copyWith(
      isMatchmaking: true,
    );
    initialized = true;
  }

  void connectWithIntent(String intentVal, String? roomCodeVal) {
    final ws = ref.read(webSocketProvider);

    // If already connected with the EXACT same intent, do nothing.
    if (ws.isConnected && this.intent == intentVal && this.roomCode == roomCodeVal) {
        return;
    }

    // Clean up previous match
    ws.disconnect();
    
    this.intent = intentVal;
    this.roomCode = roomCodeVal;

    // Reset board cleanly for new match
    state = state.copyWith(
      isMatchmaking: true,
      roomCode: intentVal == 'join' ? roomCodeVal : null,
      targetWord: "WAITING",
      isGameOver: false,
      isWin: false,
      currentRow: 0,
      currentColumn: 0,
      grid: List.generate(state.maxGuesses, (_) => List.generate(wordLength, (_) => const Letter("", LetterState.initial))),
      opponentGrid: List.generate(state.maxGuesses, (_) => List.generate(wordLength, (_) => LetterState.initial)),
    );

    // Connect WebSocket and pass intents
    ws.connect(intent: intentVal, roomCode: roomCodeVal);

    _wsSubscription?.cancel();
    _wsSubscription = ws.stream?.listen((message) {
      _handleWebSocketMessage(message);
    });
  }

  void _handleWebSocketMessage(dynamic messageStr) {
    try {
      final msg = jsonDecode(messageStr as String);
      final type = msg['type'];

      if (type == 'room_created') {
         state = state.copyWith(roomCode: msg['room_code']);
      } else if (type == 'match_found') {
        final target = msg['target_word'] as String;
        state = state.copyWith(
          targetWord: target.toLowerCase(),
          isMatchmaking: false,
        );
      } else if (type == 'opponent_update') {
        final data = msg['data'];
        if (data['action'] == 'guess') {
          final row = data['row'] as int;
          final statuses = (data['result'] as List).cast<int>();
          
          final newOpponentGrid = List<List<LetterState>>.from(state.opponentGrid);
          newOpponentGrid[row] = statuses.map((s) => LetterState.values[s]).toList();
          
          state = state.copyWith(opponentGrid: newOpponentGrid);
        }
      } else if (type == 'opponent_disconnected') {
        // Handle disconnect logic (e.g., auto win)
        state = state.copyWith(isWin: true, isGameOver: true);
      }
    } catch (e) {
      print('WS Error handling message: $e');
    }
  }

  @override
  void submitGuess() {
    if (!initialized || state.isGameOver || state.currentColumn < wordLength || state.isMatchmaking) return;

    super.submitGuess();

    // After super.submitGuess(), if the row incremented, grab the results of the exact row we just guessed.
    // The previous row is state.currentRow - 1 because super.submitGuess() increments it.
    if (state.currentRow > 0 && state.invalidGuessTriggerCount == 0) {
      final lastGuessedRowIndex = state.currentRow - 1;
      final resultRow = state.grid[lastGuessedRowIndex];
      final statusIndexes = resultRow.map((letter) => letter.state.index).toList();

      ref.read(webSocketProvider).sendJson({
        'action': 'guess',
        'row': lastGuessedRowIndex,
        'result': statusIndexes,
        'isWin': state.isWin,
        'isGameOver': state.isGameOver,
      });
    }
  }

  @override
  Future<void> saveState() async {
    // We don't save duel state locally permanently, just relying on live match.
  }
}
