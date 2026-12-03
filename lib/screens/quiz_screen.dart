import 'package:flutter/material.dart';
import '../models/quiz_model.dart';

class QuizScreen extends StatefulWidget {
  final VoidCallback? onExitQuiz;

  const QuizScreen({super.key, this.onExitQuiz});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _currentQuestionIndex = 0;
  int _score = 0;
  int _selectedLevel = 1;
  bool _isQuizStarted = false;
  bool _isLevelSelected = false;
  bool _isDialogShowing = false;

  final List<Question> _questions = [
    Question(
      id: 1,
      questionText: 'Botol air mineral bekas umumnya terbuat dari material apa?',
      imagePath: 'assets/images/asetpage_plastik.png',
      options: ['A. Kaca', 'B. Plastik PET', 'C. Logam'],
      correctAnswerIndex: 1,
    ),
    Question(
      id: 2,
      questionText: 'Kulit pisang termasuk jenis sampah apa?',
      imagePath: 'assets/images/asetpage_organik.png',
      options: ['A. Organik', 'B. Logam', 'C. Kaca'],
      correctAnswerIndex: 0,
    ),
    Question(
      id: 3,
      questionText:
          'Apa yang sebaiknya dilakukan sebelum botol plastik bekas dikumpulkan untuk didaur ulang?',
      imagePath: 'assets/images/icon_botolplasti.png',
      options: [
        'A. Diisi tanah',
        'B. Dibakar',
        'C. Dikosongkan dan dibersihkan seperlunya',
      ],
      correctAnswerIndex: 2,
    ),
    Question(
      id: 4,
      questionText: 'Manakah contoh sampah kertas?',
      imagePath: 'assets/images/asetpage_kertas.png',
      options: ['A. Kaleng minuman', 'B. Kardus bekas', 'C. Kulit jeruk'],
      correctAnswerIndex: 1,
    ),
    Question(
      id: 5,
      questionText: 'Pecahan kaca sebaiknya ditangani dengan cara apa?',
      imagePath: 'assets/images/asetpage_kaca.png',
      options: [
        'A. Dibungkus dengan aman dan diberi tanda',
        'B. Dicampur begitu saja dengan sampah lain',
        'C. Dipegang langsung',
      ],
      correctAnswerIndex: 0,
    ),
    Question(
      id: 6,
      questionText: 'Baterai bekas sebaiknya dibuang ke mana?',
      imagePath: 'assets/images/icon_sampahberbahaya.png',
      options: [
        'A. Tempat sampah organik',
        'B. Tempat sampah kertas',
        'C. Tempat pengumpulan limbah khusus',
      ],
      correctAnswerIndex: 2,
    ),
    Question(
      id: 7,
      questionText:
          'Manakah tindakan terbaik untuk pakaian layak pakai yang sudah tidak digunakan?',
      imagePath: 'assets/images/iconpendukung.png',
      options: [
        'A. Langsung dibakar',
        'B. Didonasikan kepada orang yang membutuhkan',
        'C. Dibuang ke sungai',
      ],
      correctAnswerIndex: 1,
    ),
    Question(
      id: 8,
      questionText: 'Kaleng minuman bekas umumnya termasuk sampah jenis apa?',
      imagePath: 'assets/images/asetpage_logam.png',
      options: ['A. Logam', 'B. Organik', 'C. Kertas'],
      correctAnswerIndex: 0,
    ),
    Question(
      id: 9,
      questionText:
          'Apa yang sebaiknya dilakukan terhadap sisa makanan yang masih aman dan layak dikonsumsi?',
      imagePath: 'assets/images/icon_daun.png',
      options: [
        'A. Langsung dibuang',
        'B. Dicampur dengan baterai bekas',
        'C. Dimanfaatkan atau dibagikan agar tidak terbuang',
      ],
      correctAnswerIndex: 2,
    ),
    Question(
      id: 10,
      questionText: 'Mengapa kita perlu memilah sampah sebelum membuangnya?',
      imagePath: 'assets/images/logo_pilahin.png',
      options: [
        'A. Agar semua sampah tercampur',
        'B. Agar sampah lebih mudah dikelola dan didaur ulang',
        'C. Agar sampah semakin banyak',
      ],
      correctAnswerIndex: 1,
    ),
  ];

  void _resetAndExitQuiz() {
    if (!mounted) return;
    setState(() {
      _currentQuestionIndex = 0;
      _score = 0;
      _selectedLevel = 1;
      _isQuizStarted = false;
      _isLevelSelected = false;
      _isDialogShowing = false;
    });

    if (widget.onExitQuiz != null) {
      widget.onExitQuiz!();
    } else if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  Widget _buildCloseCircleButton({required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: const Color(0xFFF1F8F1),
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFF137516), width: 1.5),
        ),
        child: const Icon(
          Icons.close,
          color: Color(0xFF137516),
          size: 18,
        ),
      ),
    );
  }

  void _showExitDialog() {
    if (!mounted || _isDialogShowing) return;
    _isDialogShowing = true;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        backgroundColor: const Color(0xFFFFF5F5),
        title: const Text(
          'Keluar dari Kuis?',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 18,
            color: Color(0xFF137516),
            fontWeight: FontWeight.w800,
          ),
        ),
        content: const Text(
          'Progres kuis yang sedang berjalan belum akan disimpan.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13.5, color: Colors.black87),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.grey.shade200,
              foregroundColor: Colors.black87,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              Navigator.of(dialogContext).pop();
              _isDialogShowing = false;
            },
            child: const Text(
              'Batal',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD32F2F),
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              Navigator.of(dialogContext).pop();
              _resetAndExitQuiz();
            },
            child: const Text(
              'Ya, Keluar',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    ).then((_) {
      _isDialogShowing = false;
    });
  }

  void _showCorrectAnswerDialog() {
    if (!mounted || _isDialogShowing) return;
    _isDialogShowing = true;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/icon_jawabanbenar.png',
              height: 110,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => const Icon(
                Icons.check_circle,
                color: Color(0xFF137516),
                size: 64,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Hore, Jawabanmu Benar!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: Color(0xFF137516),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              '+10 poin pilah tepat',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF137516),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  _isDialogShowing = false;
                  _nextQuestion();
                },
                child: const Text(
                  'Lanjut',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ).then((_) {
      _isDialogShowing = false;
    });
  }

  void _showWrongAnswerDialog(String correctAnswerText) {
    if (!mounted || _isDialogShowing) return;
    _isDialogShowing = true;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/icon_jawabansalah.png',
              height: 110,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => const Icon(
                Icons.cancel,
                color: Color(0xFFD32F2F),
                size: 64,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Kurang Tepat, Yuk Coba Lagi Lain Kali!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Color(0xFFD32F2F),
              ),
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF4FBF4),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFC8E6C9)),
              ),
              child: Text(
                'Jawaban tepat: $correctAnswerText',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0D5C10),
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF137516),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  _isDialogShowing = false;
                  _nextQuestion();
                },
                child: const Text(
                  'Lanjut',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ).then((_) {
      _isDialogShowing = false;
    });
  }

  void _answerQuestion(int selectedIndex) {
    final currentQ = _questions[_currentQuestionIndex];
    if (selectedIndex == currentQ.correctAnswerIndex) {
      _score += 10;
      _showCorrectAnswerDialog();
    } else {
      _showWrongAnswerDialog(currentQ.options[currentQ.correctAnswerIndex]);
    }
  }

  void _nextQuestion() {
    if (_currentQuestionIndex < _questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
      });
    } else {
      _showResultScreen();
    }
  }

  void _showResultScreen() {
    if (!mounted || _isDialogShowing) return;
    _isDialogShowing = true;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        contentPadding: const EdgeInsets.all(24),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/icon_kuisselesai.png',
              height: 110,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => const Icon(
                Icons.emoji_events,
                color: Colors.amber,
                size: 70,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Kuis Level $_selectedLevel Selesai!',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: Color(0xFF137516),
              ),
            ),
            const SizedBox(height: 18),
            Container(
              width: 128,
              height: 128,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFFFFDE7),
                border: Border.all(color: const Color(0xFF137516), width: 6),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$_score',
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFFFF9800),
                    ),
                  ),
                  const Text(
                    'Total Skor',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF137516),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF137516),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  _resetAndExitQuiz();
                },
                child: const Text(
                  'Kembali ke Home',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ).then((_) {
      _isDialogShowing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _resetAndExitQuiz();
        }
      },
      child: _buildQuizBody(context),
    );
  }

  Widget _buildQuizBody(BuildContext context) {
    if (!_isQuizStarted) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'KUIS INTERAKTIF',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF137516),
                        ),
                      ),
                    ),
                    _buildCloseCircleButton(onTap: _resetAndExitQuiz),
                  ],
                ),
                const Spacer(),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 28,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4FBF4),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: const Color(0xFFC8E6C9),
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    children: [
                      Image.asset(
                        'assets/images/icon_openingkuis.png',
                        height: 155,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => const Icon(
                          Icons.quiz_rounded,
                          size: 90,
                          color: Color(0xFF137516),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Selamat Datang di Kuis PILAH.IN',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF0D5C10),
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Yuk uji pengetahuanmu tentang cara memilah dan menangani barang bekas. Kenali jenisnya, pilah dengan tepat, dan tentukan tindakan terbaik!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.5,
                          color: Colors.black87,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF137516),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      elevation: 0,
                    ),
                    onPressed: () {
                      setState(() {
                        _isQuizStarted = true;
                      });
                    },
                    child: const Text(
                      'Mulai Kuis',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (!_isLevelSelected) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Color(0xFF137516)),
            onPressed: _resetAndExitQuiz,
          ),
          title: const Text(
            'Pilih Level Kuis',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0D5C10),
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 14),
              child: _buildCloseCircleButton(onTap: _resetAndExitQuiz),
            ),
          ],
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.eco_rounded,
                        color: Color(0xFF137516),
                        size: 28,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Selesaikan level secara berurutan untuk melatih keahlianmu memilah sampah sehari-hari.',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF0D5C10),
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: 5,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 1.25,
                  ),
                  itemBuilder: (context, index) {
                    final int levelNumber = index + 1;
                    final bool isUnlocked = index == 0;

                    return GestureDetector(
                      onTap: isUnlocked
                          ? () {
                              setState(() {
                                _selectedLevel = levelNumber;
                                _currentQuestionIndex = 0;
                                _score = 0;
                                _isLevelSelected = true;
                              });
                            }
                          : () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Selesaikan Level 1 terlebih dahulu untuk membuka Level $levelNumber.',
                                  ),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            },
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isUnlocked
                              ? const Color(0xFF137516)
                              : const Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: isUnlocked
                                ? const Color(0xFF137516)
                                : Colors.grey.shade300,
                            width: 1.5,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              isUnlocked
                                  ? Icons.play_circle_fill_rounded
                                  : Icons.lock_rounded,
                              color: isUnlocked ? Colors.white : Colors.grey,
                              size: 32,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Level $levelNumber',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: isUnlocked ? Colors.white : Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isUnlocked ? '10 Soal • Siap Main' : 'Terkunci',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: isUnlocked
                                    ? Colors.white.withValues(alpha: 0.9)
                                    : Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      );
    }

    final currentQ = _questions[_currentQuestionIndex];
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    '${_currentQuestionIndex + 1}/${_questions.length}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0D5C10),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: (_currentQuestionIndex + 1) / _questions.length,
                        backgroundColor: const Color(0xFFE8F5E9),
                        color: const Color(0xFF137516),
                        minHeight: 10,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  _buildCloseCircleButton(onTap: _showExitDialog),
                ],
              ),
              const SizedBox(height: 18),
              Container(
                height: 165,
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF4FBF4),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: const Color(0xFFC8E6C9)),
                ),
                child: Image.asset(
                  currentQ.imagePath,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => const Icon(
                    Icons.image_not_supported,
                    size: 72,
                    color: Colors.grey,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                currentQ.questionText,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0D5C10),
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: ListView.separated(
                  itemCount: currentQ.options.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final rawOption = currentQ.options[index];
                    final optionLetter = String.fromCharCode(65 + index);
                    final optionText = rawOption.length > 3 && rawOption[1] == '.'
                        ? rawOption.substring(2).trim()
                        : rawOption;

                    return Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => _answerQuestion(index),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: const Color(0xFF2E7D32),
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF137516),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  optionLetter,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  optionText,
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.black87,
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right_rounded,
                                color: Color(0xFF137516),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}