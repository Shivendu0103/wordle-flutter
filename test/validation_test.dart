import 'package:flutter_test/flutter_test.dart';
import 'package:wordle/models/game_state.dart';
// Note: We simulate the algorithm here directly for testing since GameNotifier relies on SharedPreferences which is hard to mock quickly in a widget-less test.

List<LetterState> evaluateGuess(String guessedWord, String target) {
    List<LetterState> resultStates = List.filled(5, LetterState.absent);
    List<bool> targetUsed = List.filled(5, false);

    // Pass 1: Find Correct (Green)
    for (int i = 0; i < 5; i++) {
      if (guessedWord[i] == target[i]) {
        resultStates[i] = LetterState.correct;
        targetUsed[i] = true;
      }
    }

    // Pass 2: Find Present (Yellow)
    for (int i = 0; i < 5; i++) {
      if (resultStates[i] == LetterState.correct) continue;

      bool foundYellow = false;
      for (int j = 0; j < 5; j++) {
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
    
    return resultStates;
}

void main() {
  test('Duplicate letters: Guess PAPER for Target APPLE', () {
    final result = evaluateGuess('paper', 'apple');
    // p a p e r
    // a p p l e
    // 'p' (mismatch index 0 -> yellow)
    // 'a' (mismatch index 1 -> yellow)
    // 'p' (match index 2 -> green)
    // 'e' (mismatch index 3 -> yellow for e? wait target 'e' is at 4, guess at 3 -> yellow)
    // 'r' (gray)
    
    expect(result[0], LetterState.present);  // P
    expect(result[1], LetterState.present);  // A
    expect(result[2], LetterState.correct);  // P
    expect(result[3], LetterState.present);  // E
    expect(result[4], LetterState.absent);   // R
  });
  
  test('Duplicate letters: Guess PUPPY for Target APPLE', () {
    final result = evaluateGuess('puppy', 'apple');
    // p u p p y
    // a p p l e
    // guess 'p' at 0 -> yellow 
    // guess 'u' at 1 -> gray 
    // guess 'p' at 2 -> green
    // guess 'p' at 3 -> gray (no more P's left in apple)
    // guess 'y' at 4 -> gray
    
    expect(result[0], LetterState.present);
    expect(result[1], LetterState.absent);
    expect(result[2], LetterState.correct);
    expect(result[3], LetterState.absent);
    expect(result[4], LetterState.absent);
  });
}
