import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'data/ahadees_data.dart';
import 'screens/home_screen.dart';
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

  late Set<String> _favoriteIds;
  late double _fontSize;

  @override
  void initState() {
    super.initState();
    _favoriteIds = (widget.prefs.getStringList(_favKey) ?? []).toSet();
    _fontSize = widget.prefs.getDouble(_fontSizeKey) ?? 16.0;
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

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'احساسِ حدیث',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme(appMoods.first.accentColor),
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: HomeScreen(
        favoriteIds: _favoriteIds,
        fontSize: _fontSize,
        onToggleFavorite: _toggleFavorite,
        onFontSizeChanged: _updateFontSize,
      ),
    );
  }
}
