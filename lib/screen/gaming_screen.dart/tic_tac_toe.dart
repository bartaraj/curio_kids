import 'dart:async';
import 'package:flutter/material.dart';

class TicTacToe extends StatefulWidget {
  const TicTacToe({super.key});
  @override
  State<TicTacToe> createState() => _TicTacToeState();
}

class _TicTacToeState extends State<TicTacToe> {
  List<String> board = List.filled(9, '');
  bool userTurn = true; // User is 'X', Computer is 'O'
  String status = 'Your Turn (X)';
  bool gameOver = false;

  void _tapped(int index) {
    if (board[index] != '' || gameOver || !userTurn) return;

    setState(() {
      board[index] = 'X';
      userTurn = false;
      status = 'Computer is thinking...';
      if (!_checkResult()) {
        // Trigger Computer move after a short delay
        Timer(const Duration(milliseconds: 600), _computerMove);
      }
    });
  }

  void _computerMove() {
    int bestMove = _findBestMove();
    setState(() {
      board[bestMove] = 'O';
      userTurn = true;
      status = 'Your Turn (X)';
      _checkResult();
    });
  }

  // --- AI LOGIC (Minimax) ---
  int _findBestMove() {
    int bestVal = -1000;
    int bestMove = -1;

    for (int i = 0; i < 9; i++) {
      if (board[i] == '') {
        board[i] = 'O';
        int moveVal = _minimax(0, false);
        board[i] = '';
        if (moveVal > bestVal) {
          bestMove = i;
          bestVal = moveVal;
        }
      }
    }
    return bestMove;
  }

  int _minimax(int depth, bool isMax) {
    String winner = _getWinner();
    if (winner == 'O') return 10 - depth;
    if (winner == 'X') return depth - 10;
    if (!board.contains('')) return 0;

    if (isMax) {
      int best = -1000;
      for (int i = 0; i < 9; i++) {
        if (board[i] == '') {
          board[i] = 'O';
          best = _max(best, _minimax(depth + 1, false));
          board[i] = '';
        }
      }
      return best;
    } else {
      int best = 1000;
      for (int i = 0; i < 9; i++) {
        if (board[i] == '') {
          board[i] = 'X';
          best = _min(best, _minimax(depth + 1, true));
          board[i] = '';
        }
      }
      return best;
    }
  }

  // --- Helpers ---
  int _max(int a, int b) => a > b ? a : b;
  int _min(int a, int b) => a < b ? a : b;

  String _getWinner() {
    const winPatterns = [
      [0, 1, 2], [3, 4, 5], [6, 7, 8], // Rows
      [0, 3, 6], [1, 4, 7], [2, 5, 8], // Cols
      [0, 4, 8], [2, 4, 6], // Diagonals
    ];
    for (var p in winPatterns) {
      if (board[p[0]] != '' &&
          board[p[0]] == board[p[1]] &&
          board[p[0]] == board[p[2]]) {
        return board[p[0]];
      }
    }
    return '';
  }

  bool _checkResult() {
    String winner = _getWinner();
    if (winner != '') {
      setState(() {
        status = winner == 'X' ? 'You Win!' : 'Computer Wins!';
        gameOver = true;
      });
      return true;
    } else if (!board.contains('')) {
      setState(() {
        status = 'Draw!';
        gameOver = true;
      });
      return true;
    }
    return false;
  }

  void _reset() {
    setState(() {
      board = List.filled(9, '');
      userTurn = true;
      status = 'Your Turn (X)';
      gameOver = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            status,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 40),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: GridView.builder(
              shrinkWrap: true,
              itemCount: 9,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemBuilder: (context, i) => GestureDetector(
                onTap: () => _tapped(i),
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF16213E),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Center(
                    child: Text(
                      board[i],
                      style: TextStyle(
                        color: board[i] == 'X' ? Colors.cyan : Colors.pink,
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 50),
          ElevatedButton(
            onPressed: _reset,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.pink,
              padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
            ),
            child: const Text(
              'Restart Game',
              style: TextStyle(fontSize: 18, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
