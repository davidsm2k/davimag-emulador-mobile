import 'package:flutter/material.dart';
import '../../theme.dart';
import 'game.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  static const List<Game> _nativos = [
    Game(
      id: 'zelda3',
      title: 'Zelda 3',
      subtitle: 'A Link to the Past - core nativo',
      system: GameSystem.native,
      status: GameStatus.needsData,
    ),
  ];

  static const List<Game> _steam = [
    Game(
      id: 'steam-placeholder',
      title: 'Jogos da Steam',
      subtitle: 'Fase 2 - via traducao (Wine/FEX)',
      system: GameSystem.steam,
      status: GameStatus.comingSoon,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            const SliverToBoxAdapter(child: _Header()),
            _section('JOGOS NATIVOS', _nativos),
            _section('STEAM', _steam),
            const SliverToBoxAdapter(child: SizedBox(height: 96)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _notImplemented(context),
        backgroundColor: DavimagTheme.accent,
        foregroundColor: const Color(0xFF00141A),
        icon: const Icon(Icons.add),
        label: const Text('Importar jogo'),
      ),
    );
  }

  Widget _section(String title, List<Game> games) {
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
            child: Text(
              title,
              style: const TextStyle(
                color: DavimagTheme.textDim,
                fontSize: 13,
                letterSpacing: 3,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          ...games.map((g) => _GameCard(game: g)),
        ],
      ),
    );
  }

  static void _notImplemented(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Importacao de jogos chega no marco M3.')),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShaderMask(
            shaderCallback: (r) => const LinearGradient(
              colors: [DavimagTheme.accent, DavimagTheme.accent2],
            ).createShader(r),
            child: const Text(
              'DAVIMAG',
              style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w900,
                letterSpacing: 6,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'seus jogos, no seu bolso',
            style: TextStyle(color: DavimagTheme.textDim, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

class _GameCard extends StatelessWidget {
  const _GameCard({required this.game});
  final Game game;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 6, 20, 6),
      decoration: BoxDecoration(
        color: DavimagTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white24),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        leading: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: const LinearGradient(
              colors: [DavimagTheme.accent, DavimagTheme.accent2],
            ),
          ),
          child: Icon(
            game.system == GameSystem.steam
                ? Icons.cloud
                : Icons.videogame_asset,
            color: const Color(0xFF00141A),
          ),
        ),
        title: Text(
          game.title,
          style: const TextStyle(
            color: DavimagTheme.text,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: game.subtitle == null
            ? null
            : Text(
                game.subtitle!,
                style: const TextStyle(color: DavimagTheme.textDim),
              ),
        trailing: _StatusChip(status: game.status),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});
  final GameStatus status;

  @override
  Widget build(BuildContext context) {
    final String label;
    final Color color;
    switch (status) {
      case GameStatus.ready:
        label = 'PRONTO';
        color = DavimagTheme.accent;
        break;
      case GameStatus.needsData:
        label = 'FALTA DADOS';
        color = const Color(0xFFF5A524);
        break;
      case GameStatus.comingSoon:
        label = 'EM BREVE';
        color = DavimagTheme.textDim;
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1,
        ),
      ),
    );
  }
}
