enum GameStatus { ready, needsData, comingSoon }

enum GameSystem { native, steam }

class Game {
  const Game({
    required this.id,
    required this.title,
    required this.system,
    required this.status,
    this.subtitle,
  });

  final String id;
  final String title;
  final String? subtitle;
  final GameSystem system;
  final GameStatus status;
}
