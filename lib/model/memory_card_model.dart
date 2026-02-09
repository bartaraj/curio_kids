class MemoryCard {
  final int id; // Unique identifier for the pair (e.g., 1 for all 'Dog' cards)
  final String
  content; // The visual content (e.g., 'A', 'Dog', 'Cat' image path)
  bool isFlipped;
  bool isMatched;

  MemoryCard({
    required this.id,
    required this.content,
    this.isFlipped = false,
    this.isMatched = false,
  });

  // Simple copy method to modify state without changing the original
  MemoryCard copyWith({bool? isFlipped, bool? isMatched}) {
    return MemoryCard(
      id: id,
      content: content,
      isFlipped: isFlipped ?? this.isFlipped,
      isMatched: isMatched ?? this.isMatched,
    );
  }
}
