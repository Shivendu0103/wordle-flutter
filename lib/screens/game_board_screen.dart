import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/game_provider.dart';
import '../models/game_state.dart';

class GameBoardScreen extends ConsumerWidget {
  final GameMode mode;
  final int wordLength;
  
  final String? intent;
  final String? roomCode;
  
  const GameBoardScreen({super.key, this.mode = GameMode.daily, this.wordLength = 5, this.intent, this.roomCode});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GameState gameState;
    final BaseGameNotifier notifier;
    
    if (mode == GameMode.classic) {
      if (wordLength == 4) {
        gameState = ref.watch(classicGameProvider4);
        notifier = ref.read(classicGameProvider4.notifier);
      } else if (wordLength == 6) {
        gameState = ref.watch(classicGameProvider6);
        notifier = ref.read(classicGameProvider6.notifier);
      } else {
        gameState = ref.watch(classicGameProvider);
        notifier = ref.read(classicGameProvider.notifier);
      }
    } else if (mode == GameMode.duel) {
      gameState = ref.watch(duelGameProvider);
      notifier = ref.read(duelGameProvider.notifier);
      
      WidgetsBinding.instance.addPostFrameCallback((_) {
         if (notifier is DuelGameNotifier) {
            notifier.connectWithIntent(intent ?? 'random', roomCode);
         }
      });
    } else {
      gameState = ref.watch(dailyGameProvider);
      notifier = ref.read(dailyGameProvider.notifier);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(mode == GameMode.daily 
             ? 'Daily Wordle' 
             : mode == GameMode.duel ? 'Wordle Duel' : 'Classic Wordle - Level ${gameState.classicLevel}'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: () {},
          )
        ],
      ),
      body: SafeArea(
        child: gameState.isMatchmaking 
           ? Center(
               child: Column(
                 mainAxisAlignment: MainAxisAlignment.center,
                 children: [
                   const CircularProgressIndicator(color: Color(0xFF25F478)),
                   const SizedBox(height: 24),
                   const Text("Matchmaking...", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                   const SizedBox(height: 8),
                   if (gameState.roomCode != null) ...[
                     const Text("Waiting for friend to join with code:", style: TextStyle(color: Colors.white54)),
                     const SizedBox(height: 12),
                     Container(
                       padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                       decoration: BoxDecoration(
                         color: Colors.black45,
                         borderRadius: BorderRadius.circular(12),
                         border: Border.all(color: const Color(0xFF25F478), width: 2),
                       ),
                       child: Text(
                         gameState.roomCode!,
                         style: const TextStyle(fontSize: 32, letterSpacing: 8, fontWeight: FontWeight.w900, color: Color(0xFF25F478)),
                       ),
                     )
                   ] else ...[
                     const Text("Waiting for a worthy random opponent", style: TextStyle(color: Colors.white54)),
                   ]
                 ],
               )
             )
           : Column(
          children: [
            const SizedBox(height: 10),
            
            // Opponent Progress Bar
            if (mode == GameMode.duel)
              Padding(
                padding: const EdgeInsets.only(bottom: 20.0),
                child: _buildOpponentProgress(gameState),
              ),

            // Game Grid
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: _buildGrid(gameState),
              ),
            ),
            
            if (gameState.isGameOver)
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Text(
                      gameState.isWin 
                          ? 'You Won! +50 Coins' 
                          : 'Game Over! Word: ${gameState.targetWord.toUpperCase()}',
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    if (mode == GameMode.classic)
                      Padding(
                        padding: const EdgeInsets.only(top: 16.0),
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                          ),
                          onPressed: () {
                             if (notifier is ClassicGameNotifier) {
                               (notifier).playNextLevel();
                             }
                          },
                          icon: const Icon(Icons.play_arrow),
                          label: const Text('Play Next Level', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                  ],
                ),
              ),
              
            // Keyboard
            Padding(
              padding: const EdgeInsets.only(bottom: 16.0), // give it a extra bump up
              child: _buildKeyboard(notifier, context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGrid(GameState state) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Calculate max size for cells to keep it dynamic based on maxGuesses columns and wordLength rows
        final double availableWidth = constraints.maxWidth;
        final double availableHeight = constraints.maxHeight;
        
        final double maxCellWidthByWidth = (availableWidth - (state.wordLength * 8)) / state.wordLength;
        final double maxCellWidthByHeight = (availableHeight - (state.maxGuesses * 8)) / state.maxGuesses / 1.2;
        
        final double cellWidth = maxCellWidthByWidth < maxCellWidthByHeight ? maxCellWidthByWidth : maxCellWidthByHeight;
        final double cellHeight = cellWidth * 1.2;

        return Column(
          children: List.generate(state.grid.length, (rowIndex) {
            final row = state.grid[rowIndex];
            
            Widget rowWidget = Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(row.length, (colIndex) {
                final letter = row[colIndex];
                
                Widget tileWidget = Container(
                  width: cellWidth,
                  height: cellHeight,
                  margin: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: _getColor(letter.state, isBackground: true),
                    border: Border.all(
                      color: _getColor(letter.state, isBackground: false),
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    letter.text.toUpperCase(),
                    style: TextStyle(
                      fontSize: cellHeight * 0.5,
                      fontWeight: FontWeight.bold,
                      color: letter.state == LetterState.initial 
                          ? Colors.white 
                          : Colors.black,
                    ),
                  ),
                );

                // Animation Logic per Tile
                if (letter.state != LetterState.initial) {
                  // FLIP animation when evaluated
                  tileWidget = tileWidget
                      .animate(key: ValueKey('flip_${rowIndex}_${colIndex}_${letter.state}'))
                      .flipV(
                        begin: -0.5,
                        end: 0,
                        duration: 400.ms,
                        delay: (colIndex * 300).ms,
                        curve: Curves.easeOut,
                      );
                } else if (letter.text.isNotEmpty) {
                  // POP animation when letter typed
                  tileWidget = tileWidget
                      .animate(key: ValueKey('pop_${rowIndex}_${colIndex}_${letter.text}'))
                      .scale(
                        begin: const Offset(0.8, 0.8), 
                        end: const Offset(1.0, 1.0), 
                        duration: 150.ms, 
                        curve: Curves.easeOutBack
                      );
                }

                return tileWidget;
              }),
            );

            // SHAKE animation on invalid word for current row
            if (rowIndex == state.currentRow && state.invalidGuessTriggerCount > 0) {
               rowWidget = rowWidget
                   .animate(key: ValueKey('shake_${rowIndex}_${state.invalidGuessTriggerCount}'))
                   .shakeX(amount: 4, duration: 400.ms);
            }
            // BOUNCE animation on win for current row (which just evaluated)
            if (state.isWin && rowIndex == state.currentRow - 1) {
                rowWidget = rowWidget
                   .animate(key: ValueKey('win_$rowIndex'), delay: (state.wordLength * 300).ms)
                   .slideY(begin: 0, end: -0.3, duration: 300.ms, curve: Curves.easeOut)
                   .then()
                   .slideY(begin: -0.3, end: 0, duration: 300.ms, curve: Curves.bounceOut);
            }

            return rowWidget;
          }),
        );
      }
    );
  }

  Widget _buildOpponentProgress(GameState state) {
     if (state.opponentGrid.isEmpty) return const SizedBox();
     
     return Container(
       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
       decoration: BoxDecoration(
         color: const Color(0xFF1E211E),
         borderRadius: BorderRadius.circular(16),
       ),
       child: Row(
         mainAxisSize: MainAxisSize.min,
         children: [
           const CircleAvatar(radius: 16, backgroundColor: Colors.white24, child: Icon(Icons.person, size: 20)),
           const SizedBox(width: 12),
           Column(
             mainAxisAlignment: MainAxisAlignment.center,
             children: state.opponentGrid.map((row) {
                // If the entire row is initial, don't show it (or show it faded)
                bool isRowEmpty = row.every((element) => element == LetterState.initial);
                if (isRowEmpty) return const SizedBox();

                return Padding(
                  padding: const EdgeInsets.only(bottom: 2.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: row.map((status) {
                       return Container(
                         width: 8,
                         height: 8,
                         margin: const EdgeInsets.symmetric(horizontal: 1),
                         decoration: BoxDecoration(
                           color: status == LetterState.initial ? Colors.grey[850] : _getColor(status, isBackground: true),
                           borderRadius: BorderRadius.circular(1),
                         ),
                       );
                    }).toList(),
                  ),
                );
             }).toList(),
           )
         ],
       ),
     );
  }

  Color _getColor(LetterState state, {required bool isBackground}) {
    switch (state) {
      case LetterState.initial:
        return isBackground ? Colors.transparent : Colors.grey[800]!;
      case LetterState.absent:
        return isBackground ? Colors.grey[800]! : Colors.grey[800]!;
      case LetterState.present:
        return Colors.yellow[600]!;
      case LetterState.correct:
        return const Color(0xFF25F478); // Neon Green
    }
  }

  Widget _buildKeyboard(BaseGameNotifier notifier, BuildContext context) {
    final keyboardState = notifier.keyboardState;
    final keys = [
      ['q', 'w', 'e', 'r', 't', 'y', 'u', 'i', 'o', 'p'],
      ['a', 's', 'd', 'f', 'g', 'h', 'j', 'k', 'l'],
      ['ENTER', 'z', 'x', 'c', 'v', 'b', 'n', 'm', 'DEL'],
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: keys.map((row) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: row.map((key) {
               bool isAction = key == 'ENTER' || key == 'DEL';
               LetterState status = keyboardState[key] ?? LetterState.initial;
               
               return Padding(
                 padding: const EdgeInsets.all(3.0),
                 child: Material(
                   color: _getKeyColor(status, isAction),
                   borderRadius: BorderRadius.circular(4),
                   child: InkWell(
                     onTap: () {
                       if (key == 'ENTER') {
                         notifier.submitGuess();
                       } else if (key == 'DEL') {
                         notifier.removeLetter();
                       } else {
                         notifier.addLetter(key);
                       }
                     },
                     child: Container(
                       height: 50,
                       width: isAction ? 60 : 32,
                       alignment: Alignment.center,
                       child: Text(
                         key.toUpperCase(),
                         style: TextStyle(
                           fontWeight: FontWeight.bold,
                           fontSize: isAction ? 14 : 16,
                           color: status == LetterState.initial || status == LetterState.absent 
                              ? Colors.white 
                              : Colors.black,
                         ),
                       ),
                     ),
                   ),
                 ),
               );
            }).toList(),
          );
        }).toList(),
      ),
    );
  }

  Color _getKeyColor(LetterState state, bool isAction) {
     if (isAction) return Colors.grey[700]!;
     
     switch (state) {
      case LetterState.initial:
        return Colors.grey[800]!;
      case LetterState.absent:
        return Colors.grey[900]!;
      case LetterState.present:
        return Colors.yellow[600]!;
      case LetterState.correct:
        return const Color(0xFF25F478); // Neon Green
    }
  }
}
