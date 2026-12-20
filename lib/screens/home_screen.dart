import 'dart:ui';
import 'package:flutter/material.dart';
import '../data/ahadees_data.dart';
import '../models/mood_model.dart';
import '../services/audio_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/hadees_card.dart';
import '../widgets/mood_orb.dart';
import '../widgets/petal_overlay.dart';
import 'favorites_screen.dart';
import 'waqia_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final Set<String> favoriteIds;
  final double fontSize;
  final ValueChanged<String> onToggleFavorite;
  final ValueChanged<double> onFontSizeChanged;

  const HomeScreen({
    super.key,
    required this.favoriteIds,
    required this.fontSize,
    required this.onToggleFavorite,
    required this.onFontSizeChanged,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AmbientAudioController _audio = AmbientAudioController();
  late PageController _pageController;
  int _selectedMoodIndex = 0;
  int _currentCardIndex = 0;
  bool _showPetals = true;
  String? _customAudioTitle;

  MoodInfo get _currentMood => appMoods[_selectedMoodIndex];

  List<HadeesWaqia> get _moodItems => ahadeesWaqiyaat
      .where((e) => e.mood == _currentMood.type)
      .toList();

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.92);
    _audio.addListener(_onAudioChanged);
  }

  void _onAudioChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _audio.removeListener(_onAudioChanged);
    _audio.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _selectMood(int index) {
    if (index == _selectedMoodIndex) return;
    setState(() {
      _selectedMoodIndex = index;
      _currentCardIndex = 0;
      _customAudioTitle = null;
    });
    _pageController.jumpToPage(0);
    if (_audio.isPlaying) {
      _audio.loadAndPlay(_currentMood.audioAsset, autoPlay: true);
    }
  }

  void _openAudioSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF131926),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text('ماحول کی آواز (Ambient Sound)',
                      style: AppTheme.urduTitleStyle(17)),
                  const SizedBox(height: 12),
                  ListTile(
                    leading: Icon(_currentMood.icon,
                        color: _currentMood.accentColor),
                    title: Text('${_currentMood.urduName} کی آواز (موجودہ موڈ)',
                        style: AppTheme.urduBodyStyle(15, color: Colors.white)),
                    trailing: _audio.currentAsset == _currentMood.audioAsset
                        ? Icon(Icons.graphic_eq_rounded,
                            color: _currentMood.accentColor)
                        : null,
                    onTap: () async {
                      setState(() => _customAudioTitle = null);
                      await _audio.loadAndPlay(_currentMood.audioAsset,
                          autoPlay: true);
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                  ),
                  ...extraAmbientSounds.map((sound) {
                    final asset = sound['asset']!;
                    final title = sound['title']!;
                    return ListTile(
                      leading: Icon(Icons.music_note_rounded,
                          color: _currentMood.accentColor),
                      title: Text(title,
                          style:
                              AppTheme.urduBodyStyle(15, color: Colors.white)),
                      trailing: _audio.currentAsset == asset
                          ? Icon(Icons.graphic_eq_rounded,
                              color: _currentMood.accentColor)
                          : null,
                      onTap: () async {
                        setState(() => _customAudioTitle = title);
                        await _audio.loadAndPlay(asset, autoPlay: true);
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                    );
                  }),
                  const Divider(color: Colors.white12),
                  Row(
                    children: [
                      const Icon(Icons.volume_down_rounded,
                          color: Colors.white70),
                      Expanded(
                        child: Slider(
                          value: _audio.volume,
                          activeColor: _currentMood.accentColor,
                          onChanged: (v) {
                            _audio.setVolume(v);
                            setSheetState(() {});
                          },
                        ),
                      ),
                      const Icon(Icons.volume_up_rounded,
                          color: Colors.white70),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _moodItems;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Animated Mood Background
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 650),
            child: Image.asset(
              _currentMood.bgImage,
              key: ValueKey(_currentMood.bgImage),
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
            ),
          ),

          // Atmospheric Dark Gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.55),
                  Colors.black.withOpacity(0.35),
                  const Color(0xFF090D16).withOpacity(0.88),
                ],
              ),
            ),
          ),

          // Sakura Petals Overlay
          PetalOverlay(enabled: _showPetals),

          // Main Content
          SafeArea(
            child: Column(
              children: [
                // Top Bar
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.asset(
                          'assets/icon/app_icon.png',
                          width: 34,
                          height: 34,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'احساسِ حدیث',
                            style: AppTheme.urduTitleStyle(19),
                          ),
                          Text(
                            'موڈ کے مطابق احادیث اور واقعات',
                            style: AppTheme.urduBodyStyle(
                              11.5,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: 'پتوں کی اینیمیشن',
                        icon: Icon(
                          _showPetals
                              ? Icons.filter_vintage_rounded
                              : Icons.filter_vintage_outlined,
                          color: _showPetals
                              ? _currentMood.accentColor
                              : Colors.white60,
                        ),
                        onPressed: () =>
                            setState(() => _showPetals = !_showPetals),
                      ),
                      IconButton(
                        tooltip: 'پسندیدہ واقعات',
                        icon: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            const Icon(Icons.bookmarks_rounded,
                                color: Colors.white),
                            if (widget.favoriteIds.isNotEmpty)
                              Positioned(
                                top: -4,
                                left: -4,
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: _currentMood.accentColor,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    '${widget.favoriteIds.length}',
                                    style: const TextStyle(
                                      color: Colors.black,
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => FavoritesScreen(
                                favoriteIds: widget.favoriteIds,
                                fontSize: widget.fontSize,
                                onToggleFavorite: widget.onToggleFavorite,
                                onFontSizeChanged: widget.onFontSizeChanged,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),

                // Mood Orb & Subtitle
                const SizedBox(height: 4),
                MoodOrb(mood: _currentMood, size: 88),
                const SizedBox(height: 6),
                Text(
                  _currentMood.subtitle,
                  style: AppTheme.urduBodyStyle(
                    13.5,
                    color: _currentMood.accentColor.withOpacity(0.95),
                  ),
                ),
                const SizedBox(height: 10),

                // Horizontal Mood Selector
                SizedBox(
                  height: 44,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: appMoods.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final m = appMoods[index];
                      final selected = index == _selectedMoodIndex;
                      return GestureDetector(
                        onTap: () => _selectMood(index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: selected
                                ? m.accentColor.withOpacity(0.28)
                                : Colors.white.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: selected
                                  ? m.accentColor
                                  : Colors.white.withOpacity(0.18),
                              width: selected ? 1.4 : 1.0,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                m.icon,
                                size: 16,
                                color: selected ? m.accentColor : Colors.white70,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                m.urduName,
                                style: AppTheme.urduTitleStyle(
                                  13.5,
                                  color: selected ? Colors.white : Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 12),

                // Swipeable Ahadees & Waqiyaat Cards
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: items.length,
                    onPageChanged: (idx) =>
                        setState(() => _currentCardIndex = idx),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 4),
                        child: HadeesCard(
                          item: item,
                          mood: _currentMood,
                          isFavorite: widget.favoriteIds.contains(item.id),
                          fontSize: widget.fontSize,
                          onToggleFavorite: () =>
                              widget.onToggleFavorite(item.id),
                          onOpenDetail: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => WaqiaDetailScreen(
                                  item: item,
                                  mood: _currentMood,
                                  isFavorite:
                                      widget.favoriteIds.contains(item.id),
                                  initialFontSize: widget.fontSize,
                                  onToggleFavorite: () =>
                                      widget.onToggleFavorite(item.id),
                                  onFontSizeChanged: widget.onFontSizeChanged,
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),

                // Page Indicator Dots
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(items.length, (i) {
                      final active = i == _currentCardIndex;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: active ? 20 : 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: active
                              ? _currentMood.accentColor
                              : Colors.white30,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                  ),
                ),

                // Floating Ambient Audio Bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.45),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _currentMood.accentColor.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            InkWell(
                              onTap: () =>
                                  _audio.togglePlay(_currentMood.audioAsset),
                              borderRadius: BorderRadius.circular(30),
                              child: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: _currentMood.accentColor,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  _audio.isPlaying
                                      ? Icons.pause_rounded
                                      : Icons.play_arrow_rounded,
                                  color: Colors.black,
                                  size: 24,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: InkWell(
                                onTap: _openAudioSheet,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _customAudioTitle ??
                                          '${_currentMood.urduName} — پُرسکون آواز',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTheme.urduTitleStyle(13.5),
                                    ),
                                    Text(
                                      _audio.isPlaying
                                          ? 'چل رہی ہے • تبدیل کرنے کے لیے دبائیں'
                                          : 'آواز چلانے کے لیے پلے دبائیں',
                                      style: AppTheme.urduBodyStyle(
                                        11,
                                        color: Colors.white60,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: 'آواز اور والیوم',
                              icon: const Icon(Icons.tune_rounded,
                                  color: Colors.white70),
                              onPressed: _openAudioSheet,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
