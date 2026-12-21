import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ProfileScreen extends StatelessWidget {
  final String? userName;
  final String? userEmail;
  final bool autoWallpaper;
  final int savedCount;
  final int logsCount;
  final ValueChanged<bool> onToggleAutoWallpaper;
  final void Function(String name, String email) onSignIn;
  final VoidCallback onSignOut;
  final VoidCallback onShowWelcomeIntro;

  const ProfileScreen({
    super.key,
    required this.userName,
    required this.userEmail,
    required this.autoWallpaper,
    required this.savedCount,
    required this.logsCount,
    required this.onToggleAutoWallpaper,
    required this.onSignIn,
    required this.onSignOut,
    required this.onShowWelcomeIntro,
  });

  void _showGoogleSignInDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF151C2B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(17),
              ),
              alignment: Alignment.center,
              child: const Text(
                'G',
                style: TextStyle(
                  color: Color(0xFF4285F4),
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text('Sign in with Google', style: AppTheme.uiTitle(17)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Enter your name and Google email to personalize your local profile.',
              style: AppTheme.uiBody(12.5, color: Colors.white60),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: nameCtrl,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Full Name',
                hintText: 'e.g. Ali Hamza',
                filled: true,
                fillColor: Colors.black26,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: emailCtrl,
              keyboardType: TextInputType.emailAddress,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Google Email',
                hintText: 'example@gmail.com',
                filled: true,
                fillColor: Colors.black26,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final name = nameCtrl.text.trim();
              final email = emailCtrl.text.trim();
              if (name.isEmpty || email.isEmpty) return;
              onSignIn(name, email);
              Navigator.pop(ctx);
            },
            child: const Text('Continue'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isSignedIn = userName != null && userName!.isNotEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFF0B0F17),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Profile & Settings', style: AppTheme.uiTitle(20)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Account Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.06),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: Colors.white12),
            ),
            child: isSignedIn
                ? Column(
                    children: [
                      CircleAvatar(
                        radius: 34,
                        backgroundColor: const Color(0xFFFFB74D),
                        child: Text(
                          userName![0].toUpperCase(),
                          style: AppTheme.uiTitle(26, color: Colors.black),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(userName!, style: AppTheme.uiTitle(18)),
                      const SizedBox(height: 4),
                      Text(userEmail ?? '',
                          style: AppTheme.uiBody(13.5, color: Colors.white60)),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: onSignOut,
                        icon: const Icon(Icons.logout_rounded, size: 18),
                        label: const Text('Sign Out'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.redAccent,
                          side: const BorderSide(color: Colors.redAccent),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ],
                  )
                : Column(
                    children: [
                      const Icon(Icons.account_circle_outlined,
                          size: 56, color: Colors.white54),
                      const SizedBox(height: 10),
                      Text('Personalize Your Experience',
                          style: AppTheme.uiTitle(17)),
                      const SizedBox(height: 6),
                      Text(
                        'Sign in to save your profile name and keep your mood logs organized.',
                        textAlign: TextAlign.center,
                        style: AppTheme.uiBody(13, color: Colors.white60),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => _showGoogleSignInDialog(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.black87,
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                'G',
                                style: TextStyle(
                                  color: Color(0xFF4285F4),
                                  fontWeight: FontWeight.w900,
                                  fontSize: 18,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'Continue with Google',
                                style: AppTheme.uiTitle(14.5,
                                    color: Colors.black87),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
          ),

          const SizedBox(height: 16),

          // Stats Row
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    children: [
                      Text('$savedCount',
                          style: AppTheme.uiTitle(22,
                              color: const Color(0xFFFFB74D))),
                      const SizedBox(height: 4),
                      Text('Saved Ahadees',
                          style: AppTheme.uiBody(12.5, color: Colors.white60)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    children: [
                      Text('$logsCount',
                          style: AppTheme.uiTitle(22,
                              color: const Color(0xFF81C784))),
                      const SizedBox(height: 4),
                      Text('Daily Logs',
                          style: AppTheme.uiBody(12.5, color: Colors.white60)),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Auto Phone Wallpaper Setting
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white12),
            ),
            child: SwitchListTile(
              value: autoWallpaper,
              onChanged: onToggleAutoWallpaper,
              activeColor: const Color(0xFFFFB74D),
              title: Text('Auto-Change Phone Wallpaper',
                  style: AppTheme.uiTitle(15)),
              subtitle: Text(
                'Automatically set your phone Home Screen wallpaper when you select a mood.',
                style: AppTheme.uiBody(12.5, color: Colors.white60),
              ),
              secondary: const Icon(Icons.wallpaper_rounded,
                  color: Color(0xFFFFB74D)),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white12),
            ),
            child: ListTile(
              onTap: onShowWelcomeIntro,
              leading: const Icon(Icons.auto_awesome_rounded,
                  color: Color(0xFFFFB74D)),
              title: Text('Show Welcome Intro', style: AppTheme.uiTitle(15)),
              subtitle: Text(
                'Replay the app introduction.',
                style: AppTheme.uiBody(12.5, color: Colors.white60),
              ),
              trailing: const Icon(Icons.chevron_right_rounded,
                  color: Colors.white54),
            ),
          ),
        ],
      ),
    );
  }
}
