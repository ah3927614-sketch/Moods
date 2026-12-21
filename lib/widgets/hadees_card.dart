import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:share_plus/share_plus.dart';

import '../models/mood_model.dart';
import '../theme/app_theme.dart';

class HadeesCard extends StatefulWidget {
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

  static Future<void> stopActiveSpeech() =>
      _HadeesCardState.stopActiveSpeech();

  @override
  State<HadeesCard> createState() => _HadeesCardState();
}

class _HadeesCardState extends State<HadeesCard> {
  static final FlutterTts _tts = FlutterTts();
  static _HadeesCardState? _activeCard;

  bool _isSpeaking = false;

  static Future<void> stopActiveSpeech() async {
    await _activeCard?._stopFromOutside();
  }

  Future<void> _stopFromOutside() async {
    if (_activeCard != this) return;
    _activeCard = null;
    await _tts.stop();
    if (mounted && _isSpeaking) {
      setState(() => _isSpeaking = false);
    }
  }

  Future<void> _toggleSpeak() async {
    if (_isSpeaking) {
      await _stopFromOutside();
      return;
    }

    if (_activeCard != null && _activeCard != this) {
      await _activeCard!._stopFromOutside();
    }
    _activeCard = this;

    try {
      await _tts.stop();
      await _tts.setVolume(1.0);
      await _tts.setSpeechRate(0.45);
      await _tts.setPitch(1.0);
      await _tts.awaitSpeakCompletion(false);

      final engine = await _tts.getDefaultEngine();
      if (engine == null || engine.toString().trim().isEmpty) {
        throw StateError('No text-to-speech engine is installed.');
      }

      List<String> availableLanguages;
      try {
        final languageResult = await _tts.getLanguages();
        availableLanguages = languageResult is List
            ? languageResult.map((language) => language.toString()).toList()
            : <String>[];
      } catch (_) {
        availableLanguages = [];
      }
      for (final candidate in ['ur-PK', 'ur-IN', 'ur']) {
        final language = availableLanguages.cast<String?>().firstWhere(
              (available) =>
                  available?.toLowerCase() == candidate.toLowerCase(),
              orElse: () => null,
            );
        if (language != null) {
          try {
            await _tts.setLanguage(language);
            break;
          } catch (_) {
            // Fall through to the next available Urdu language or device default.
          }
        }
      }

      _tts.setCompletionHandler(() {
        if (mounted) setState(() => _isSpeaking = false);
        if (_activeCard == this) _activeCard = null;
      });
      _tts.setCancelHandler(() {
        if (mounted) setState(() => _isSpeaking = false);
        if (_activeCard == this) _activeCard = null;
      });
      _tts.setErrorHandler((error) {
        if (mounted) setState(() => _isSpeaking = false);
        if (_activeCard == this) _activeCard = null;
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Text-to-speech could not play: $error'),
              duration: const Duration(seconds: 3),
            ),
          );
        }
      });

      final textToSpeak =
          '${widget.item.title}۔ ${widget.item.urduWaqia}۔ پیغام: ${widget.item.lesson}';

      if (mounted) setState(() => _isSpeaking = true);
      await _tts.speak(textToSpeak);
    } catch (e) {
      if (_activeCard == this) _activeCard = null;
      if (mounted) {
        setState(() => _isSpeaking = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Could not start text-to-speech. Check that an Android TTS engine is installed and enabled.',
            ),
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    if (_activeCard == this) {
      _activeCard = null;
      unawaited(_tts.stop());
    }
    super.dispose();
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
    final accent = widget.mood.accentColor;
    return GestureDetector(
      onTap: widget.onOpenDetail,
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
                  Colors.black.withOpacity(0.58),
                ],
              ),
              border: Border.all(color: accent.withOpacity(0.35)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Directionality(
                        textDirection: TextDirection.rtl,
                        child: Text(
                          widget.item.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.urduTitleStyle(
                            widget.fontSize + 3,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: _isSpeaking ? 'Stop reading' : 'Read aloud',
                      onPressed: _toggleSpeak,
                      icon: Icon(
                        _isSpeaking
                            ? Icons.stop_circle_rounded
                            : Icons.volume_up_rounded,
                        size: 30,
                        color: accent,
                      ),
                    ),
                    IconButton(
                      tooltip: widget.isFavorite
                          ? 'Remove from favorites'
                          : 'Save to favorites',
                      onPressed: widget.onToggleFavorite,
                      icon: Icon(
                        widget.isFavorite
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        color: widget.isFavorite ? accent : Colors.white70,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Share Hadees',
                      onPressed: () => Share.share(_shareText()),
                      icon: const Icon(
                        Icons.share_rounded,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: SingleChildScrollView(
                    child: Directionality(
                      textDirection: TextDirection.rtl,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (widget.item.arabicText != null &&
                              widget.item.arabicText!.isNotEmpty) ...[
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: accent.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: accent.withOpacity(0.3),
                                ),
                              ),
                              child: Text(
                                widget.item.arabicText!,
                                textAlign: TextAlign.center,
                                style: AppTheme.arabicStyle(
                                  widget.fontSize + 1,
                                  color: accent,
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                          ],
                          Text(
                            widget.item.urduWaqia,
                            style: AppTheme.urduBodyStyle(
                              widget.fontSize,
                              color: Colors.white.withOpacity(0.94),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.all(13),
                            decoration: BoxDecoration(
                              color: accent.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              'پیغام: ${widget.item.lesson}',
                              style: AppTheme.urduBodyStyle(
                                widget.fontSize - 1,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'راوی: ${widget.item.narrator}  •  حوالہ: ${widget.item.reference}',
                            style: AppTheme.urduBodyStyle(
                              12,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
