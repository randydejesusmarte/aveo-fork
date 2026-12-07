import 'dart:math';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../services/media/spotify_service.dart';
import '../../theme/app_theme.dart';
import '../widgets/liquid_glass_container.dart';

class SpotifyPanel extends StatefulWidget {
  const SpotifyPanel({super.key});

  @override
  State<SpotifyPanel> createState() => _SpotifyPanelState();
}

class _SpotifyPanelState extends State<SpotifyPanel> with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  late AnimationController _equalizerController;

  @override
  void initState() {
    super.initState();
    _equalizerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _equalizerController.dispose();
    super.dispose();
  }

  String _formatDuration(Duration d) {
    String minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    String seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SpotifyService>(
      builder: (context, spotify, child) {
        final current = spotify.currentTrack;
        final position = spotify.position;
        final duration = spotify.duration.inSeconds > 0 ? spotify.duration : const Duration(seconds: 210);

        return Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Left Column: Currently Playing Album Art & Interactive Transport Controls
              Expanded(
                flex: 2,
                child: LiquidGlassContainer(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Album Cover Art
                      Container(
                        width: 140,
                        height: 140,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: AppTheme.surfaceDark,
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.greenSuccess.withValues(alpha: spotify.isPlaying ? 0.45 : 0.15),
                              blurRadius: 24,
                              spreadRadius: 2,
                            ),
                          ],
                          image: current != null
                              ? DecorationImage(image: NetworkImage(current.coverUrl), fit: BoxFit.cover)
                              : null,
                        ),
                        child: current == null
                            ? const Icon(Icons.music_note_rounded, size: 64, color: AppTheme.greenSuccess)
                            : null,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        current?.title ?? 'Sin reproducción',
                        style: const TextStyle(color: AppTheme.textPrimary, fontSize: 15, fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        current?.artist ?? 'Spotify Car Engine',
                        style: const TextStyle(color: AppTheme.greenSuccess, fontSize: 12, fontWeight: FontWeight.w600),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      // Animated Soundwave Graphic
                      if (spotify.isPlaying)
                        AnimatedBuilder(
                          animation: _equalizerController,
                          builder: (context, child) {
                            return Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(10, (index) {
                                double h = 8 + 16 * sin(_equalizerController.value * pi + index * 0.6).abs();
                                return Container(
                                  margin: const EdgeInsets.symmetric(horizontal: 2),
                                  width: 3.5,
                                  height: h,
                                  decoration: BoxDecoration(
                                    color: AppTheme.greenSuccess,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                );
                              }),
                            );
                          },
                        ),
                      const SizedBox(height: 6),
                      // Time Progress Bar
                      Row(
                        children: [
                          Text(
                            _formatDuration(position),
                            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 10, fontWeight: FontWeight.w600),
                          ),
                          Expanded(
                            child: SliderTheme(
                              data: SliderTheme.of(context).copyWith(
                                trackHeight: 3,
                                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5),
                                activeTrackColor: AppTheme.greenSuccess,
                                inactiveTrackColor: Colors.white24,
                                thumbColor: AppTheme.greenSuccess,
                              ),
                              child: Slider(
                                value: position.inSeconds.toDouble().clamp(0.0, duration.inSeconds.toDouble()),
                                min: 0.0,
                                max: max(1.0, duration.inSeconds.toDouble()),
                                onChanged: (val) {
                                  spotify.seek(Duration(seconds: val.toInt()));
                                },
                              ),
                            ),
                          ),
                          Text(
                            _formatDuration(duration),
                            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 10, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      // Playback Controls
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.skip_previous_rounded, size: 28, color: AppTheme.textPrimary),
                            onPressed: () => spotify.previousTrack(),
                          ),
                          const SizedBox(width: 8),
                          FloatingActionButton.small(
                            backgroundColor: AppTheme.greenSuccess,
                            foregroundColor: Colors.black,
                            onPressed: () => spotify.togglePlayPause(),
                            child: Icon(spotify.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, size: 28),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(Icons.skip_next_rounded, size: 28, color: AppTheme.textPrimary),
                            onPressed: () => spotify.nextTrack(),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Right Column: Search & Playlist View
              Expanded(
                flex: 3,
                child: LiquidGlassContainer(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Search Bar
                      TextField(
                        controller: _searchController,
                        style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13),
                        decoration: InputDecoration(
                          hintText: 'Buscar canciones, artistas o álbumes...',
                          hintStyle: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
                          prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.greenSuccess, size: 20),
                          suffixIcon: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (_searchController.text.isNotEmpty)
                                IconButton(
                                  icon: const Icon(Icons.clear_rounded, color: AppTheme.textMuted, size: 18),
                                  onPressed: () {
                                    _searchController.clear();
                                    spotify.search('');
                                  },
                                ),
                              if (spotify.isLoading)
                                const Padding(
                                  padding: EdgeInsets.only(right: 12),
                                  child: SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.greenSuccess),
                                  ),
                                ),
                            ],
                          ),
                          fillColor: AppTheme.surfaceDark,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        onChanged: (val) => spotify.search(val),
                        onSubmitted: (val) => spotify.search(val),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'CANCIONES & RESULTADOS',
                            style: TextStyle(color: AppTheme.textSecondary, fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            '${spotify.searchResults.length} canciones',
                            style: const TextStyle(color: AppTheme.textMuted, fontSize: 10),
                          ),
                        ],
                      ),
                      const Divider(color: AppTheme.cardBorderDark, height: 12),
                      // Results List
                      Expanded(
                        child: spotify.isLoading
                            ? const Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    CircularProgressIndicator(color: AppTheme.greenSuccess),
                                    SizedBox(height: 10),
                                    Text('Buscando música en vivo...', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                                  ],
                                ),
                              )
                            : ListView.separated(
                                itemCount: spotify.searchResults.length,
                                separatorBuilder: (context, index) => const SizedBox(height: 6),
                                itemBuilder: (context, index) {
                                  final track = spotify.searchResults[index];
                                  final isSelected = current?.id == track.id;

                                  return ListTile(
                                    dense: true,
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    tileColor: isSelected ? AppTheme.greenSuccess.withValues(alpha: 0.18) : AppTheme.surfaceDark,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      side: BorderSide(
                                        color: isSelected ? AppTheme.greenSuccess : Colors.transparent,
                                      ),
                                    ),
                                    leading: Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(8),
                                        image: DecorationImage(
                                          image: NetworkImage(track.coverUrl),
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                    title: Text(
                                      track.title,
                                      style: TextStyle(
                                        color: isSelected ? Colors.white : AppTheme.textPrimary,
                                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                        fontSize: 12,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    subtitle: Text(
                                      '${track.artist} • ${track.album}',
                                      style: const TextStyle(color: AppTheme.textSecondary, fontSize: 10),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    trailing: isSelected
                                        ? const Icon(Icons.graphic_eq_rounded, color: AppTheme.greenSuccess, size: 20)
                                        : const Icon(Icons.play_circle_fill_rounded, color: AppTheme.textMuted, size: 20),
                                    onTap: () => spotify.playTrack(track),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
