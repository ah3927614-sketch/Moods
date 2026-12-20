import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../models/mood_model.dart';
import '../theme/app_theme.dart';

class WaqiaDetailScreen extends StatefulWidget {
  final HadeesWaqia item;
  final MoodInfo mood;
  final bool isFavorite;
  final double initialFontSize;
  final VoidCallback onToggleFavorite;
  final ValueChanged<double> onFontSizeChanged;

  const WaqiaDetailScreen({
    super.key,
    required this.item,
    required this.mood,
    required this.isFavorite,
    required this.initialFontSize,
    required this.onToggleFavorite,
    required this.onFontSizeChanged,
  });

  @override
  State<WaqiaDetailScreen> createState() => _WaqiaDetailScreenState();
}

class _WaqiaDetailScreenState extends State<WaqiaDetailScreen> {
  late bool _isFav;
  late double _fontSize;

  @override
  void initState() {
    super.initState();
    _isFav = widget.isFavorite;
    _fontSize = widget.initialFontSize;
  }

  String _shareText() {
    final buffer = StringBuffer();
    buffer.writeln('✨ ${widget.item.title}');
    if (widget.item.arabicText != null && widget.item.arabicText!.isNotEmpty) {
      buffer.writeln('\n${widget.item.arabicText}');
    }
    buffer.writeln('\n${widget.item.urduWaqia}');
    buffer.writeln('\n💡 پیغام: ${widget.item.lesson}');
    buffer.writeln(
        '\n📖 حوالہ: ${widget.item.reference} (${widget.item.narrator})');
    buffer.writeln('\n— Moods & Ahadees App');
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          '${widget.mood.englishName} • Hadees',
          style: AppTheme.uiTitle(17),
        ),
        actions: [
          IconButton(
            tooltip: 'Decrease font size',
            icon: const Icon(Icons.text_decrease_rounded),
            onPressed: () {
              setState(() => _fontSize = (_fontSize - 1.5).clamp(14.0, 26.0));
              widget.onFontSizeChanged(_fontSize);
            },
          ),
          IconButton(
            tooltip: 'Increase font size',
            icon: const Icon(Icons.text_increase_rounded),
            onPressed: () {
              setState(() => _fontSize = (_fontSize + 1.5).clamp(14.0, 26.0));
              widget.onFontSizeChanged(_fontSize);
            },
          ),
          IconButton(
            tooltip: 'Save to favorites',
            icon: Icon(
              _isFav ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              color: _isFav ? widget.mood.accentColor : Colors.white,
            ),
            onPressed: () {
              setState(() => _isFav = !_isFav);
              widget.onToggleFavorite();
            },
          ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(widget.mood.heroImage, fit: BoxFit.cover),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.65),
                  const Color(0xFF0A0E17).withOpacity(0.92),
                ],
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          widget.item.title,
                          style: AppTheme.urduTitleStyle(_fontSize + 5),
                        ),
                        const SizedBox(height: 16),
                        if (widget.item.arabicText != null &&
                            widget.item.arabicText!.isNotEmpty) ...[
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: widget.mood.accentColor.withOpacity(0.4),
                              ),
                            ),
                            child: Text(
                              widget.item.arabicText!,
                              textAlign: TextAlign.center,
                              style: AppTheme.arabicStyle(
                                _fontSize + 2,
                                color: widget.mood.accentColor,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
                        Text(
                          widget.item.urduWaqia,
                          style: AppTheme.urduBodyStyle(
                            _fontSize + 1,
                            color: Colors.white.withOpacity(0.94),
                          ),
                        ),
                        const SizedBox(height: 22),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: widget.mood.accentColor.withOpacity(0.14),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: widget.mood.accentColor.withOpacity(0.35),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.lightbulb_rounded,
                                      color: widget.mood.accentColor, size: 20),
                                  const SizedBox(width: 8),
                                  Text(
                                    'خلاصہ اور پیغام',
                                    style: AppTheme.urduTitleStyle(
                                      15,
                                      color: widget.mood.accentColor,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                widget.item.lesson,
                                style: AppTheme.urduBodyStyle(
                                  _fontSize,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.06),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'راوی: ${widget.item.narrator}',
                                style: AppTheme.urduBodyStyle(14,
                                    color: Colors.white70),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'حوالہ: ${widget.item.reference}',
                                style: AppTheme.urduTitleStyle(
                                  14,
                                  color: widget.mood.accentColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Clipboard.setData(
                                ClipboardData(text: _shareText()));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Copied to clipboard'),
                              ),
                            );
                          },
                          icon: const Icon(Icons.copy_rounded),
                          label: Text('Copy', style: AppTheme.uiTitle(14)),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: BorderSide(
                                color: Colors.white.withOpacity(0.3)),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => Share.share(_shareText()),
                          icon: const Icon(Icons.share_rounded),
                          label: Text('Share',
                              style:
                                  AppTheme.uiTitle(14, color: Colors.black)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: widget.mood.accentColor,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
