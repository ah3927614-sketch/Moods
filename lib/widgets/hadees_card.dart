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

  @override
  State<HadeesCard> createState() => _HadeesCardState();
}

class _HadeesCardState extends State<HadeesCard> {
  static final FlutterTts _tts = FlutterTts();
  static _HadeesCardState? _activeCard;
  bool _isSpeaking = false;

  void _stopFromOutside() {
    if (mounted && _isSpeaking) {
      setState(() => _isSpeaking = false);
    }
  }

  Future<void> _toggleSpeak() async {
    if (_isSpeaking) {
      await _tts.stop();
      if (mounted) setState(() => _isSpeaking = false);
      if (_activeCard == this) _activeCard = null;
      return;
    }

    if (_activeCard != null && _activeCard != this) {
      _activeCard!._stopFromOutside();
    }
    _activeCard = this;

    try {
      await _tts.stop();
      await _tts.setLanguage('ur-PK');
      await _tts.setSpeechRate(0.45);
      await _tts.setPitch(1.0);

      _tts.setCompletionHandler(() {
        if (mounted) setState(() => _isSpeaking = false);
        if (_activeCard == this) _activeCard = null;
      });
      _tts.setCancelHandler(() {
        if (mounted) setState(() => _isSpeaking = false);
        if (_activeCard == this) _activeCard = null;
      });
      _tts.setErrorHandler((_) {
        if (mounted) setState(() => _isSpeaking = false);
        if (_activeCard == this) _activeCard = null;
      });

      final textToSpeak =
          '${widget.item.title}۔ ${widget.item.urduWaqia}۔ پیغام: ${widget.item.lesson}';

      if (mounted) setState(() => _isSpeaking = true);
      await _tts.speak(textToSpeak);
    } catch (e) {
      if (mounted) {
        setState(() => _isSpeaking = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Voice sunane mein masla aaya'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    if (_activeCard == this) {
      _tts.stop();
      _activeCard = null;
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
                  Colors.black
