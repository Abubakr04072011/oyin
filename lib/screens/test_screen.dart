import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../services/supabase_service.dart';
import 'result_screen.dart';

class TestScreen extends StatefulWidget {
  final String username;
  const TestScreen({super.key, required this.username});

  @override
  State<TestScreen> createState() => _TestScreenState();
}

class _TestScreenState extends State<TestScreen> {
  int currentQuestionIndex = 0;
  int correctAnswers = 0;
  int totalScore = 0;
  int consecutiveCorrect = 0;
  int timeLeft = 60;
  Timer? timer;
  String? selectedAnswer;
  bool isAnswered = false;
  bool showCorrectAnswer = false;
  bool isLoading = true;
  List<Map<String, dynamic>> questions = [];

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    final loadedQuestions = await SupabaseService.getQuestions(limit: 20);

    // Shuffle answers for each question
    for (var question in loadedQuestions) {
      _shuffleAnswers(question);
    }

    setState(() {
      questions = loadedQuestions;
      isLoading = false;
    });

    if (questions.isNotEmpty) {
      startTimer();
    }
  }

  void _shuffleAnswers(Map<String, dynamic> question) {
    final correctAnswer = question['correct_answer'];

    // Create list of all options with their keys
    final options = [
      {'key': 'option_a', 'value': question['option_a']},
      {'key': 'option_b', 'value': question['option_b']},
      {'key': 'option_c', 'value': question['option_c']},
      {'key': 'option_d', 'value': question['option_d']},
    ];

    // Shuffle the options
    options.shuffle(Random());

    // Find the correct answer after shuffling
    String newCorrectKey = '';
    for (int i = 0; i < options.length; i++) {
      if (options[i]['key'] == correctAnswer) {
        newCorrectKey = 'option_${['a', 'b', 'c', 'd'][i]}';
        break;
      }
    }

    // Update question with shuffled answers
    question['option_a'] = options[0]['value'];
    question['option_b'] = options[1]['value'];
    question['option_c'] = options[2]['value'];
    question['option_d'] = options[3]['value'];
    question['correct_answer'] = newCorrectKey;
  }

  void startTimer() {
    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          if (timeLeft > 0) {
            timeLeft--;
          } else {
            if (!isAnswered) {
              totalScore = (totalScore - 25).clamp(-1000, 10000);
              consecutiveCorrect = 0;
              moveToNextQuestion();
            }
          }
        });
      }
    });
  }

  void checkAnswer(String selected) {
    if (isAnswered) return;

    setState(() {
      selectedAnswer = selected;
      isAnswered = true;
      timer?.cancel();

      String correctAnswer = questions[currentQuestionIndex]['correct_answer'];

      if (selected == correctAnswer) {
        correctAnswers++;
        totalScore += 100;
        consecutiveCorrect++;

        if (consecutiveCorrect % 3 == 0) {
          totalScore += 25;
          _showBonus();
        }

        Future.delayed(const Duration(milliseconds: 1200), () {
          if (mounted) moveToNextQuestion();
        });
      } else {
        totalScore = (totalScore - 25).clamp(-1000, 10000);
        consecutiveCorrect = 0;

        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            setState(() => showCorrectAnswer = true);
            Future.delayed(const Duration(milliseconds: 1200), () {
              if (mounted) moveToNextQuestion();
            });
          }
        });
      }
    });
  }

  void _showBonus() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.celebration_rounded, color: Colors.white),
            SizedBox(width: 12),
            Text('🎉 Bonus +25 ball!'),
          ],
        ),
        backgroundColor: Colors.amber.shade600,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void moveToNextQuestion() {
    if (currentQuestionIndex < questions.length - 1) {
      setState(() {
        currentQuestionIndex++;
        timeLeft = 60;
        selectedAnswer = null;
        isAnswered = false;
        showCorrectAnswer = false;
      });
      startTimer();
    } else {
      timer?.cancel();
      _finishTest();
    }
  }

  Future<void> _finishTest() async {
    await SupabaseService.updateScore(widget.username, totalScore);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => ResultScreen(
          score: totalScore,
          correctAnswers: correctAnswers,
          totalQuestions: questions.length,
          username: widget.username,
        ),
      ),
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(color: Color(0xFF667eea)),
              const SizedBox(height: 24),
              Text(
                'Savollar yuklanmoqda...',
                style: TextStyle(fontSize: 18, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      );
    }

    if (questions.isEmpty) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: Colors.red.shade400),
              const SizedBox(height: 24),
              const Text(
                'Savollarni yuklab bo\'lmadi!',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Orqaga'),
              ),
            ],
          ),
        ),
      );
    }

    var currentQuestion = questions[currentQuestionIndex];
    String correctAnswer = currentQuestion['correct_answer'];
    double progress = (currentQuestionIndex + 1) / questions.length;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Text(
                        'Savol ${currentQuestionIndex + 1}/${questions.length}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.star,
                              color: Colors.amber,
                              size: 20,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '$totalScore',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: timeLeft < 15
                              ? Colors.red
                              : Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.timer,
                              color: timeLeft < 15
                                  ? Colors.white
                                  : Colors.white,
                              size: 20,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '0:${timeLeft.toString().padLeft(2, '0')}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: progress,
                    backgroundColor: Colors.white.withOpacity(0.3),
                    valueColor: const AlwaysStoppedAnimation(Colors.white),
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ],
              ),
            ),

            // Question area
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Question
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.shade200,
                            blurRadius: 15,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Text(
                        currentQuestion['question'],
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          height: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Answers
                    ...['A', 'B', 'C', 'D'].map((letter) {
                      String optionKey = 'option_${letter.toLowerCase()}';
                      String optionText = currentQuestion[optionKey] ?? '';
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _buildAnswerOption(
                          letter,
                          optionText,
                          optionKey,
                          correctAnswer,
                        ),
                      );
                    }).toList(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnswerOption(
    String letter,
    String text,
    String optionKey,
    String correctAnswer,
  ) {
    bool isSelected = selectedAnswer == optionKey;
    bool isCorrect = optionKey == correctAnswer;

    Color bgColor = Colors.white;
    Color borderColor = Colors.grey.shade200;
    Widget? trailing;

    if (isAnswered) {
      if (isSelected && isCorrect) {
        bgColor = Colors.green.shade50;
        borderColor = Colors.green;
        trailing = const Icon(Icons.check_circle, color: Colors.green);
      } else if (isSelected && !isCorrect) {
        bgColor = Colors.red.shade50;
        borderColor = Colors.red;
        trailing = const Icon(Icons.cancel, color: Colors.red);
      }
      if (showCorrectAnswer && isCorrect && !isSelected) {
        bgColor = Colors.green.shade50;
        borderColor = Colors.green;
        trailing = const Icon(Icons.check_circle, color: Colors.green);
      }
    }

    return InkWell(
      onTap: isAnswered ? null : () => checkAnswer(optionKey),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor, width: 2),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFF667eea),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(
                  letter,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (trailing != null) trailing,
          ],
        ),
      ),
    );
  }
}
