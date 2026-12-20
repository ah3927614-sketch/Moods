import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../models/mood_model.dart';
import '../theme/app_theme.dart';

class HadeesCard extends StatelessWidget {
  final HadeesWaqia item;
  final MoodInfo mood;
  final bool isFavorite;
  final double fontSize;
  final VoidCallback onToggleFavorite;
  final VoidCallback onOpenDetail;

  const HadeesCard({
    super.key,
    required this.item,
    required this.mood,
    required this.isFavorite,
    required this.fontSize,
    required this.onToggleFavorite,
    required this.onOpenDetail,
  });

  String _shareText() {
    final buffer = StringBuffer();
    buffer.writeln('✨ ${item.title}');
    if (item.arabicText != null && item.arabicText!.isNotEmpty) {
      buffer.writeln('\n${item.arabicText}');
    }
    buffer.writeln('\n${item.urduWaqia}');
    buffer.writeln('\n💡 پیغام: ${item.lesson}');
    buffer.writeln('\n📖 حوالہ: ${item.reference} (${item.narrator})');
    buffer.writeln('\n— Moods & Ahadees App');
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onOpenDetail,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withOpacity(0.14),
                  Colors.black.withOpacity(0.45),
                ],
              ),
              border: Border.all(
                color: mood.accentColor.withOpacity(0.35),
                width: 1.2,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header: English Mood badge + Actions
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: mood.accentColor.withOpacity(0.22),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: mood.accentColor.withOpacity(0.5),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(mood.icon, size: 15, color: mood.accentColor),
                          const SizedBox(width: 6),
                          Text(
                            mood.englishName,
                            style: AppTheme.uiTitle(
                              12.5,
                              color: mood.accentColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Copy',
                      icon: const Icon(Icons.copy_rounded,
                          size: 20, color: Colors.white70),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: _shareText()));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Copied to clipboard'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                    ),
                    IconButton(
                      tooltip: 'Share',
                      icon: const Icon(Icons.share_rounded,
                          size: 20, color: Colors.white70),
                      onPressed: () => Share.share(_shareText()),
                    ),
                    IconButton(
                      tooltip: 'Save',
                      icon: Icon(
                        isFavorite
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        size: 22,
                        color: isFavorite ? mood.accentColor : Colors.white70,
                      ),
                      onPressed: onToggleFavorite,
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Urdu/Arabic Content (RTL)
                Expanded(
                  child: Directionality(
                    textDirection: TextDirection.rtl,
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            item.title,
                            style: AppTheme.urduTitleStyle(fontSize + 2),
                          ),
                          const SizedBox(height: 10),
                          if (item.arabicText != null &&
                              item.arabicText!.isNotEmpty) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.28),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: mood.accentColor.withOpacity(0.25),
                                ),
                              ),
                              child: Text(
                                item.arabicText!,
                                textAlign: TextAlign.center,
                                style: AppTheme.arabicStyle(
                                  fontSize,
                                  color: mood.accentColor.withOpacity(0.95),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          Text(
                            item.urduWaqia,
                            style: AppTheme.urduBodyStyle(
                              fontSize,
                              color: Colors.white.withOpacity(0.92),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: mood.accentColor.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Icons.lightbulb_outline_rounded,
                                    size: 18, color: mood.accentColor),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    item.lesson,
                                    style: AppTheme.urduBodyStyle(
                                      fontSize - 1,
                                      color: Colors.white.withOpacity(0.9),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Directionality(
                        textDirection: TextDirection.rtl,
                        child: Text(
                          '${item.reference} • ${item.narrator}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.urduBodyStyle(
                            12,
                            color: Colors.white60,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Read more →',
                      style: AppTheme.uiTitle(
                        12.5,
                        color: mood.accentColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
