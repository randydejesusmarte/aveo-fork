import 'dart:math';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../services/media/youtube_service.dart';
import '../../theme/app_theme.dart';
import '../widgets/liquid_glass_container.dart';

class YouTubePanel extends StatefulWidget {
  const YouTubePanel({super.key});

  @override
  State<YouTubePanel> createState() => _YouTubePanelState();
}

class _YouTubePanelState extends State<YouTubePanel> with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  late AnimationController _waveController;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _waveController.dispose();
    super.dispose();
  }

  String _formatDuration(Duration d) {
    String minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    String seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<YouTubeService>(
      builder: (context, yt, child) {
        final current = yt.currentVideo;
        final position = yt.position;
        final duration = yt.duration.inSeconds > 0 ? yt.duration : const Duration(seconds: 210);

        return Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Left Column: Interactive Video/Audio Player Screen
              Expanded(
                flex: 3,
                child: LiquidGlassContainer(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Video Canvas
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.redCritical.withValues(alpha: yt.isPlaying ? 0.35 : 0.1),
                                blurRadius: 24,
                                spreadRadius: 2,
                              ),
                            ],
                            image: current != null
                                ? DecorationImage(
                                    image: NetworkImage(current.thumbnailUrl),
                                    fit: BoxFit.cover,
                                    colorFilter: ColorFilter.mode(
                                      Colors.black.withValues(alpha: yt.isPlaying ? 0.4 : 0.65),
                                      BlendMode.darken,
                                    ),
                                  )
                                : null,
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              if (yt.isBuffering)
                                const CircularProgressIndicator(color: AppTheme.redCritical),

                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  IconButton(
                                    iconSize: 72,
                                    icon: Icon(
                                      yt.isPlaying ? Icons.pause_circle_filled_rounded : Icons.play_circle_fill_rounded,
                                      color: AppTheme.redCritical,
                                    ),
                                    onPressed: () {
                                      if (current != null) yt.togglePlayPause();
                                    },
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    yt.isPlaying ? 'Reproduciendo en Vivo (In-App)' : 'Pausado',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  // Soundwave Visualizer Bars
                                  if (yt.isPlaying)
                                    AnimatedBuilder(
                                      animation: _waveController,
                                      builder: (context, child) {
                                        return Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: List.generate(12, (index) {
                                            double height = 12 + 20 * sin(_waveController.value * pi + index * 0.5).abs();
                                            return Container(
                                              margin: const EdgeInsets.symmetric(horizontal: 2.5),
                                              width: 4,
                                              height: height,
                                              decoration: BoxDecoration(
                                                color: AppTheme.redCritical,
                                                borderRadius: BorderRadius.circular(2),
                                              ),
                                            );
                                          }),
                                        );
                                      },
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      // Video Details & External Link Button
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  current?.title ?? 'Selecciona un video de YouTube',
                                  style: const TextStyle(
                                    color: AppTheme.textPrimary,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  current != null ? '${current.channelTitle} • ${current.duration}' : 'YouTube Stream Engine',
                                  style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          if (current != null)
                            TextButton.icon(
                              icon: const Icon(Icons.open_in_new_rounded, size: 14),
                              label: const Text('YouTube App', style: TextStyle(fontSize: 11)),
                              style: TextButton.styleFrom(
                                foregroundColor: AppTheme.textSecondary,
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                              ),
                              onPressed: () => yt.launchInExternalApp(current),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      // Progress Bar Slider & Timers
                      Row(
                        children: [
                          Text(
                            _formatDuration(position),
                            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11, fontWeight: FontWeight.w600),
                          ),
                          Expanded(
                            child: SliderTheme(
                              data: SliderTheme.of(context).copyWith(
                                trackHeight: 3,
                                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                                activeTrackColor: AppTheme.redCritical,
                                inactiveTrackColor: Colors.white24,
                                thumbColor: AppTheme.redCritical,
                              ),
                              child: Slider(
                                value: position.inSeconds.toDouble().clamp(0.0, duration.inSeconds.toDouble()),
                                min: 0.0,
                                max: max(1.0, duration.inSeconds.toDouble()),
                                onChanged: (val) {
                                  yt.seek(Duration(seconds: val.toInt()));
                                },
                              ),
                            ),
                          ),
                          Text(
                            _formatDuration(duration),
                            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Right Column: Live Search & Video Results
              Expanded(
                flex: 2,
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
                          hintText: 'Buscar en YouTube / Música...',
                          hintStyle: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
                          prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.redCritical, size: 20),
                          suffixIcon: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (_searchController.text.isNotEmpty)
                                IconButton(
                                  icon: const Icon(Icons.clear_rounded, color: AppTheme.textMuted, size: 18),
                                  onPressed: () {
                                    _searchController.clear();
                                    yt.search('');
                                  },
                                ),
                              if (yt.isLoading)
                                const Padding(
                                  padding: EdgeInsets.only(right: 12),
                                  child: SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.redCritical),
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
                        onSubmitted: (val) => yt.search(val),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'RESULTADOS DE BÚSQUEDA',
                            style: TextStyle(color: AppTheme.textSecondary, fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            '${yt.searchResults.length} videos',
                            style: const TextStyle(color: AppTheme.textMuted, fontSize: 10),
                          ),
                        ],
                      ),
                      const Divider(color: AppTheme.cardBorderDark, height: 12),
                      // Results List
                      Expanded(
                        child: yt.isLoading
                            ? const Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    CircularProgressIndicator(color: AppTheme.redCritical),
                                    SizedBox(height: 10),
                                    Text('Buscando en YouTube en vivo...', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                                  ],
                                ),
                              )
                            : ListView.separated(
                                itemCount: yt.searchResults.length,
                                separatorBuilder: (context, index) => const SizedBox(height: 6),
                                itemBuilder: (context, index) {
                                  final video = yt.searchResults[index];
                                  final isSelected = current?.id == video.id;

                                  return ListTile(
                                    dense: true,
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    tileColor: isSelected ? AppTheme.redCritical.withValues(alpha: 0.18) : AppTheme.surfaceDark,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      side: BorderSide(
                                        color: isSelected ? AppTheme.redCritical : Colors.transparent,
                                      ),
                                    ),
                                    leading: Container(
                                      width: 46,
                                      height: 34,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(6),
                                        image: DecorationImage(
                                          image: NetworkImage(video.thumbnailUrl),
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                      child: isSelected && yt.isPlaying
                                          ? const Icon(Icons.equalizer_rounded, color: Colors.white, size: 20)
                                          : null,
                                    ),
                                    title: Text(
                                      video.title,
                                      style: TextStyle(
                                        color: isSelected ? Colors.white : AppTheme.textPrimary,
                                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                        fontSize: 11,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    subtitle: Text(
                                      '${video.channelTitle} • ${video.duration}',
                                      style: const TextStyle(color: AppTheme.textSecondary, fontSize: 10),
                                    ),
                                    trailing: isSelected
                                        ? const Icon(Icons.volume_up_rounded, color: AppTheme.redCritical, size: 18)
                                        : const Icon(Icons.play_circle_fill_rounded, color: AppTheme.textMuted, size: 18),
                                    onTap: () => yt.playVideo(video),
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
