import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'data/ahadees_data.dart';
import 'models/mood_model.dart';
import 'screens/home_screen.dart';
import 'screens/logs_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/welcome_screen.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(EhsaasAhadeesApp(prefs: prefs));
}

class EhsaasAhadeesApp extends StatefulWidget {
  final SharedPreferences prefs;
  const EhsaasAhadeesApp({super.key, required this.prefs});

  @override
  State<EhsaasAhadeesApp> createState() => _EhsaasAhadeesAppState();
}

class _EhsaasAhadeesAppState extends State<EhsaasAhadeesApp> {
  static const _favKey = 'favorite_hadees_ids';
  static const _fontSizeKey = 'urdu_font_size';
  static const _autoWallpaperKey = 'auto_wallpaper_enabled';
  static const _logsKey = 'mood_logs_json';
  static const _userNameKey = 'profile_user_name';
  static const _userEmailKey = 'profile_user_email';

  int _tabIndex = 0;
  Timer? _splashTimer;
  bool _showSplash = true;
  bool _showWelcome = false;
  late Set<String> _favoriteIds;
  late double _fontSize;
  late bool _autoWallpaper;
  late List<MoodLogEntry> _logs;
  String? _userName;
  String? _userEmail;

  @override
  void initState() {
    super.initState();
    _favoriteIds = (widget.prefs.getStringList(_favKey) ?? []).toSet();
    _fontSize = widget.prefs.getDouble(_fontSizeKey) ?? 16.0;
    _autoWallpaper = widget.prefs.getBool(_autoWallpaperKey) ?? false;
    _userName = widget.prefs.getString(_userNameKey);
    _userEmail = widget.prefs.getString(_userEmailKey);

    final rawLogs = widget.prefs.getStringList(_logsKey) ?? [];
    _logs = rawLogs
        .map((s) => MoodLogEntry.fromJson(jsonDecode(s) as Map<String, dynamic>))
        .toList();
    _splashTimer = Timer(const Duration(milliseconds: 1800), () {
      if (!mounted) return;
      setState(() {
        _showSplash = false;
        _showWelcome = !(widget.prefs.getBool('has_seen_welcome') ?? false);
      });
    });
  }

  @override
  void dispose() {
    _splashTimer?.cancel();
    super.dispose();
  }

  Future<void> _completeWelcome() async {
    await widget.prefs.setBool('has_seen_welcome', true);
    if (mounted) setState(() => _showWelcome = false);
  }

  void _toggleFavorite(String id) {
    setState(() {
      if (_favoriteIds.contains(id)) {
        _favoriteIds.remove(id);
      } else {
        _favoriteIds.add(id);
      }
    });
    widget.prefs.setStringList(_favKey, _favoriteIds.toList());
  }

  void _updateFontSize(double size) {
    setState(() => _fontSize = size);
    widget.prefs.setDouble(_fontSizeKey, size);
  }

  void _toggleAutoWallpaper(bool value) {
    setState(() => _autoWallpaper = value);
    widget.prefs.setBool(_autoWallpaperKey, value);
  }

  void _addLog(MoodLogEntry entry) {
    setState(() => _logs.insert(0, entry));
    widget.prefs.setStringList(
      _logsKey,
      _logs.map((e) => jsonEncode(e.toJson())).toList(),
    );
  }

  void _deleteLog(String id) {
    setState(() => _logs.removeWhere((e) => e.id == id));
    widget.prefs.setStringList(
      _logsKey,
      _logs.map((e) => jsonEncode(e.toJson())).toList(),
    );
  }

  void _signIn(String name, String email) {
    setState(() {
      _userName = name;
      _userEmail = email;
    });
    widget.prefs.setString(_userNameKey, name);
    widget.prefs.setString(_userEmailKey, email);
  }

  void _signOut() {
    setState(() {
      _userName = null;
      _userEmail = null;
    });
    widget.prefs.remove(_userNameKey);
    widget.prefs.remove(_userEmailKey);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        favoriteIds: _favoriteIds,
        fontSize: _fontSize,
        autoWallpaper: _autoWallpaper,
        onToggleFavorite: _toggleFavorite,
        onFontSizeChanged: _updateFontSize,
        onToggleAutoWallpaper: _toggleAutoWallpaper,
      ),
      LogsScreen(
        logs: _logs,
        onAddLog: _addLog,
        onDeleteLog: _deleteLog,
      ),
      ProfileScreen(
        userName: _userName,
        userEmail: _userEmail,
        autoWallpaper: _autoWallpaper,
        savedCount: _favoriteIds.length,
        logsCount: _logs.length,
        onToggleAutoWallpaper: _toggleAutoWallpaper,
        onSignIn: _signIn,
        onSignOut: _signOut,
        onShowWelcomeIntro: () => setState(() => _showWelcome = true),
      ),
    ];

    return MaterialApp(
      title: 'Moods & Ahadees',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme(appMoods.first.accentColor),
      home: _showSplash
          ? const SplashScreen()
          : _showWelcome
              ? WelcomeScreen(onComplete: _completeWelcome)
              : Scaffold(
                  body: IndexedStack(
                    index: _tabIndex,
                    children: pages,
                  ),
                  bottomNavigationBar: NavigationBar(
                    backgroundColor: const Color(0xFF0E131F),
                    indicatorColor:
                        const Color(0xFFFFB74D).withOpacity(0.22),
                    selectedIndex: _tabIndex,
                    onDestinationSelected: (idx) =>
                        setState(() => _tabIndex = idx),
                    destinations: const [
                      NavigationDestination(
                        icon: Icon(Icons.auto_awesome_outlined),
                        selectedIcon: Icon(Icons.auto_awesome_rounded,
                            color: Color(0xFFFFB74D)),
                        label: 'Moods',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.edit_note_outlined),
                        selectedIcon: Icon(Icons.edit_note_rounded,
                            color: Color(0xFFFFB74D)),
                        label: 'Logs',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.person_outline_rounded),
                        selectedIcon: Icon(Icons.person_rounded,
                            color: Color(0xFFFFB74D)),
                        label: 'Profile',
                      ),
                    ],
                  ),
                ),
    );
  }
}
