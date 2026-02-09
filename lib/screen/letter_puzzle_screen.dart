// lib/letter_puzzle_screen.dart

import 'package:flutter/material.dart';
import 'package:curiokids/model/alphabet_data.dart'; // Ensure this path is correct

class LetterPuzzleScreen extends StatefulWidget {
  final String letter;
  const LetterPuzzleScreen({super.key, required this.letter});

  @override
  State<LetterPuzzleScreen> createState() => _LetterPuzzleScreenState();
}

class _LetterPuzzleScreenState extends State<LetterPuzzleScreen> {
  // Tracks which pieces have been successfully dropped
  final Set<String> _placedPieces = {};
  late List<PuzzlePiece> _currentPieces;

  @override
  void initState() {
    super.initState();
    // Get the pieces for the letter passed to this screen
    _currentPieces = alphabetPuzzles[widget.letter] ?? [];
  }

  // Check if the puzzle is complete
  bool get isComplete => _placedPieces.length == _currentPieces.length;

  // Generic Widget to display a puzzle piece (used for draggable and target)
  Widget _buildPieceWidget(PuzzlePiece piece, {bool isPlaced = false}) {
    // Apply rotation for slanted pieces (like A, K, V, W, Z)
    return Transform.rotate(
      angle: piece.rotation,
      child: Container(
        width: piece.width,
        height: piece.height,
        decoration: BoxDecoration(
          // Use solid color if placed, or transparent/outline color if target
          color: isPlaced ? piece.color : piece.color.withOpacity(0.3),
          borderRadius: BorderRadius.circular(10),
          boxShadow: isPlaced
              ? [
                  BoxShadow(
                    color: piece.color.withOpacity(0.6),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ]
              : null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.yellow.shade50,
      appBar: AppBar(
        title: Text(
          'Puzzle: Letter ${widget.letter}',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
        ),
        backgroundColor: Colors.amber,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            // --- 1. THE ASSEMBLY AREA (DRAG TARGETS) ---
            SizedBox(
              width: kPuzzleAreaSize,
              height: kPuzzleAreaSize,
              child: Stack(
                children: _currentPieces.map((piece) {
                  final bool isPiecePlaced = _placedPieces.contains(piece.id);

                  return Align(
                    alignment: piece.targetAlignment,
                    child: DragTarget<String>(
                      // **ERROR WAS HERE: The 'data' parameter does not belong to DragTarget.**
                      onWillAcceptWithDetails: (DragTargetDetails<String> details) {
                        // Accept only if the spot is NOT placed AND the piece ID matches
                        return !isPiecePlaced && details.data == piece.id;
                      },
                      onAcceptWithDetails: (DragTargetDetails<String> details) {
                        if (details.data == piece.id) {
                          setState(() {
                            _placedPieces.add(piece.id);
                            if (isComplete) {
                              // TODO: Trigger celebration sound and animation!
                              print(
                                'ALPHABET PUZZLE COMPLETE: ${widget.letter}',
                              );
                            }
                          });
                        }
                      },
                      builder: (context, candidateData, rejectedData) {
                        // If placed, show the solid piece. If not, show the outline (target).
                        return _buildPieceWidget(
                          piece,
                          isPlaced: isPiecePlaced,
                        );
                      },
                    ),
                  );
                }).toList(),
              ),
            ),

            // --- Completion Message / Hint ---
            if (isComplete)
              Text(
                'YES! The Letter ${widget.letter}!',
                style: TextStyle(
                  fontSize: 40,
                  color: Colors.green.shade700,
                  fontWeight: FontWeight.bold,
                ),
              )
            else
              Text(
                'Drag the colorful pieces to the outlines!',
                style: TextStyle(fontSize: 20, color: Colors.grey.shade700),
              ),

            // --- 2. THE DRAGGABLE PIECE PALETTE ---
            Container(
              height: 150,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: _currentPieces
                    .where((piece) => !_placedPieces.contains(piece.id))
                    .map((piece) {
                      return Draggable<String>(
                        data: piece.id,
                        // Feedback is the piece the user sees while dragging
                        feedback: Opacity(
                          opacity: 0.7,
                          child: _buildPieceWidget(piece, isPlaced: true),
                        ),
                        // Child is the piece in the palette (full color)
                        child: _buildPieceWidget(piece, isPlaced: true),
                        // Placeholder when the piece is gone
                        childWhenDragging: Transform.rotate(
                          angle: piece.rotation,
                          child: Container(
                            width: piece.width,
                            height: piece.height,
                            color: Colors.transparent,
                          ),
                        ),
                      );
                    })
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
