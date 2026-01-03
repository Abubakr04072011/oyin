import 'dart:async';
import 'package:flutter/material.dart';
import '../services/supabase_service.dart';
import 'home_screen.dart';
import 'login_screen.dart';

class ResultScreen extends StatefulWidget {
  final int score;
  final int correctAnswers;
  final int totalQuestions;
  final String username;

  const ResultScreen({
    super.key,
    required this.score,
    required this.correctAnswers,
    required this.totalQuestions,
    required this.username,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen>
    with TickerProviderStateMixin {
  late AnimationController _emojiController;
  late Animation<double> _emojiAnimation;
  int _currentEmojiIndex = 0;
  Timer? _emojiTimer;

  // Happy emojis
  final List<String> _happyEmojis = [
    '😊',
    '😃',
    '🎉',
    '🎊',
    '🥳',
    '✨',
    '🌟',
    '⭐',
    '🏆',
    '👏',
  ];

  // Sad emojis
  final List<String> _sadEmojis = [
    '😔',
    '😢',
    '😞',
    '😕',
    '😟',
    '🥺',
    '😥',
    '😪',
    '😓',
    '💪',
  ];

  @override
  void initState() {
    super.initState();
    SupabaseService.setOffline(widget.username);

    _emojiController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _emojiAnimation = CurvedAnimation(
      parent: _emojiController,
      curve: Curves.elasticOut,
    );

    _emojiController.forward();

    // Emoji timer - change every 1.5 seconds
    _emojiTimer = Timer.periodic(const Duration(milliseconds: 1500), (timer) {
      if (mounted) {
        setState(() {
          _currentEmojiIndex =
              (_currentEmojiIndex + 1) %
              (widget.correctAnswers >= 18
                  ? _happyEmojis.length
                  : _sadEmojis.length);
        });
        _emojiController.reset();
        _emojiController.forward();
      }
    });
  }

  @override
  void dispose() {
    _emojiController.dispose();
    _emojiTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isPassed = widget.correctAnswers >= 18;
    String emoji = isPassed
        ? _happyEmojis[_currentEmojiIndex]
        : _sadEmojis[_currentEmojiIndex];
    String message = isPassed ? 'Yaxshi!' : 'O\'z ustingizda ishlang';

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isPassed
                ? [
                    Colors.green.shade400,
                    Colors.teal.shade600,
                    Colors.blue.shade700,
                  ]
                : [
                    Colors.orange.shade400,
                    Colors.deepOrange.shade600,
                    Colors.red.shade700,
                  ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Animated emoji
                  ScaleTransition(
                    scale: _emojiAnimation,
                    child: Text(emoji, style: const TextStyle(fontSize: 120)),
                  ),
                  const SizedBox(height: 32),

                  // Message
                  Text(
                    message,
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 48),

                  // Results card
                  Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // Correct answers
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.check_circle,
                              size: 32,
                              color: isPassed ? Colors.green : Colors.orange,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              '${widget.correctAnswers} / ${widget.totalQuestions}',
                              style: TextStyle(
                                fontSize: 48,
                                fontWeight: FontWeight.bold,
                                color: isPassed ? Colors.green : Colors.orange,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'To\'g\'ri javoblar',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),

                        const SizedBox(height: 24),
                        Divider(color: Colors.grey.shade300),
                        const SizedBox(height: 24),

                        // Score
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.star,
                              size: 32,
                              color: Colors.amber,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              '${widget.score}',
                              style: const TextStyle(
                                fontSize: 48,
                                fontWeight: FontWeight.bold,
                                color: Colors.amber,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Umumiy ball',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 48),

                  // Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Try again button
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    HomeScreen(username: widget.username),
                              ),
                              (route) => false,
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: isPassed
                                ? Colors.green
                                : Colors.orange,
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 8,
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.replay_rounded, size: 24),
                              SizedBox(width: 8),
                              Text(
                                'Yana',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),

                      // Exit button
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const LoginScreen(),
                              ),
                              (route) => false,
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(
                              color: Colors.white,
                              width: 2.5,
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.exit_to_app_rounded, size: 24),
                              SizedBox(width: 8),
                              Text(
                                'Chiqish',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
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
