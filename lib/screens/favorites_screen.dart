import 'package:flutter/material.dart';
import '../data/ahadees_data.dart';
import '../theme/app_theme.dart';
import 'waqia_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  final Set<String> favoriteIds;
  final double fontSize;
  final ValueChanged<String> onToggleFavorite;
  final ValueChanged<double> onFontSizeChanged;

  const FavoritesScreen({
    super.key,
    required this.favoriteIds,
    required this.fontSize,
    required this.onToggleFavorite,
    required this.onFontSizeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final savedItems = ahadeesWaqiyaat
        .where((item) => favoriteIds.contains(item.id))
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFF0B0F17),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text('Saved Ahadees', style: AppTheme.uiTitle(19)),
      ),
      body: savedItems.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.bookmark_border_rounded,
                        size: 64, color: Colors.white.withOpacity(0.28)),
                    const SizedBox(height: 16),
                    Text(
                      'No saved Ahadees yet',
                      textAlign: TextAlign.center,
                      style: AppTheme.uiTitle(17, color: Colors.white70),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tap the bookmark icon on any Hadees card to save it here.',
                      textAlign: TextAlign.center,
                      style: AppTheme.uiBody(14, color: Colors.white54),
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: savedItems.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = savedItems[index];
                final mood =
                    appMoods.firstWhere((m) => m.type == item.mood);
                return InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => WaqiaDetailScreen(
                          item: item,
                          mood: mood,
                          isFavorite: favoriteIds.contains(item.id),
                          initialFontSize: fontSize,
                          onToggleFavorite: () => onToggleFavorite(item.id),
                          onFontSizeChanged: onFontSizeChanged,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: mood.accentColor.withOpacity(0.3),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: mood.accentColor.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                mood.englishName,
                                style: AppTheme.uiTitle(
                                  12,
                                  color: mood.accentColor,
                                ),
                              ),
                            ),
                            const Spacer(),
                            IconButton(
                              icon: Icon(Icons.bookmark_remove_rounded,
                                  color: mood.accentColor),
                              onPressed: () => onToggleFavorite(item.id),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Directionality(
                          textDirection: TextDirection.rtl,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(item.title,
                                  style: AppTheme.urduTitleStyle(16)),
                              const SizedBox(height: 6),
                              Text(
                                item.urduWaqia,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.urduBodyStyle(13.5,
                                    color: Colors.white70),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                item.reference,
                                style: AppTheme.urduBodyStyle(
                                  12,
                                  color: mood.accentColor.withOpacity(0.9),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
