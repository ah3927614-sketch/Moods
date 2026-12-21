import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _scale = Tween<double>(begin: 0.82, end: 1)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0F17),
      body: Center(
        child: FadeTransition(
          opacity: _fade,
          child: ScaleTransition(
            scale: _scale,
            child: Container(
              margin: const EdgeInsets.all(28),
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 38),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.06),
                borderRadius: BorderRadius.circular(32),
                border: Border.all(color: Colors.white.withOpacity(0.15)),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFFB74D).withOpacity(0.12),
                    blurRadius: 40,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Image.asset(
                      'assets/icon/app_icon.png',
                      width: 96,
                      height: 96,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text('Moods & Ahadees', style: AppTheme.uiTitle(23)),
                  const SizedBox(height: 4),
                  Text(
                    'احساسِ حدیث',
                    textDirection: TextDirection.rtl,
                    style: AppTheme.urduTitleStyle(
                      24,
                      color: const Color(0xFFFFB74D),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'A moment of reflection for every mood',
                    textAlign: TextAlign.center,
                    style: AppTheme.uiBody(13, color: Colors.white60),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class WelcomeScreen extends StatefulWidget {
  final Future<void> Function() onComplete;

  const WelcomeScreen({super.key, required this.onComplete});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  static const _slides = [
    _WelcomeSlide(
      icon: Icons.menu_book_rounded,
      title: 'Find calm in every mood',
      description:
          'Explore mood-based Urdu Ahadees and listen to them with voice playback.',
    ),
    _WelcomeSlide(
      icon: Icons.landscape_rounded,
      title: 'Make the moment yours',
      description:
          'Discover auto mood landscape wallpapers and soothing ambient sounds.',
    ),
    _WelcomeSlide(
      icon: Icons.wb_sunny_rounded,
      title: 'Reflect, wherever you are',
      description:
          'Check live local weather and make space for a daily reflection.',
    ),
  ];

  final PageController _pageController = PageController();
  int _page = 0;
  bool _finishing = false;

  Future<void> _finish() async {
    if (_finishing) return;
    setState(() => _finishing = true);
    await widget.onComplete();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0F17),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _finishing ? null : _finish,
                  child: Text('Skip', style: AppTheme.uiTitle(14)),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _slides.length,
                  onPageChanged: (index) => setState(() => _page = index),
                  itemBuilder: (context, index) {
                    final page = _slides[index];
                    return Center(
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(26, 34, 26, 38),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: Colors.white12),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 112,
                              height: 112,
                              decoration: BoxDecoration(
                                color:
                                    const Color(0xFFFFB74D).withOpacity(0.14),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                page.icon,
                                size: 54,
                                color: const Color(0xFFFFB74D),
                              ),
                            ),
                            const SizedBox(height: 30),
                            Text(
                              page.title,
                              textAlign: TextAlign.center,
                              style: AppTheme.uiTitle(24),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              page.description,
                              textAlign: TextAlign.center,
                              style: AppTheme.uiBody(15, color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_slides.length, (index) {
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: index == _page ? 22 : 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: index == _page
                          ? const Color(0xFFFFB74D)
                          : Colors.white30,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _finishing
                      ? null
                      : () {
                          if (_page == _slides.length - 1) {
                            _finish();
                          } else {
                            _pageController.nextPage(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeOut,
                            );
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFB74D),
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    _page == _slides.length - 1
                        ? 'Get Started (شروع کریں)'
                        : 'Next',
                    style: AppTheme.uiTitle(15, color: Colors.black),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WelcomeSlide {
  final IconData icon;
  final String title;
  final String description;

  const _WelcomeSlide({
    required this.icon,
    required this.title,
    required this.description,
  });
}
