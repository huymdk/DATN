// Vị trí: lib/features/learning/presentation/screens/flashcard_screen.dart

import 'dart:math';

import 'package:flutter/material.dart';

// Màn hình chính chứa các flashcard
class FlashcardScreen extends StatefulWidget {
  final String topicName;
  final List<Map<String, dynamic>> vocabularies;

  const FlashcardScreen({
    super.key,
    required this.topicName,
    required this.vocabularies,
  });

  @override
  State<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends State<FlashcardScreen> {
  late PageController _pageController;
  int _currentIndex = 0;

  // Tổng số lượng thẻ
  late int _totalCards;

  @override
  void initState() {
    super.initState();
    _totalCards = widget.vocabularies.length;
    _pageController = PageController(initialPage: _currentIndex);

    // Thêm listener để cập nhật index khi người dùng vuốt
    _pageController.addListener(_updateIndex);
  }

  void _updateIndex() {
    // Chỉ cập nhật khi index là số nguyên (đã dừng lại ở một trang)
    if (_pageController.page == null ||
        _pageController.page!.round() != _currentIndex) {
      setState(() {
        _currentIndex = _pageController.page!.round();
      });
    }
  }

  @override
  void dispose() {
    _pageController.removeListener(_updateIndex);
    _pageController.dispose();
    super.dispose();
  }

  // Chức năng chuyển thẻ tiếp theo
  void _nextCard() {
    if (_currentIndex < _totalCards - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  // Chức năng chuyển thẻ trước đó
  void _previousCard() {
    if (_currentIndex > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = (_currentIndex + 1) / _totalCards;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(
          'Flashcard: ${widget.topicName}',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
      ),
      body: Column(
        children: [
          // --- PROGRESS BAR ---
          _buildProgressBar(context, progress),

          // --- STATS HEADER ---
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16),
            child: Text(
              'Thẻ ${_currentIndex + 1} / $_totalCards',
              style: TextStyle(fontSize: 16, color: Colors.grey[700]),
            ),
          ),

          // --- PAGE VIEW (FLASHCARD) ---
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: _totalCards,
              onPageChanged: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              itemBuilder: (context, index) {
                final vocab = widget.vocabularies[index];
                // Mỗi trang là một widget FlashcardView
                return FlashcardView(
                  frontText: vocab['word']!,
                  backText: vocab['meaning']!,
                );
              },
            ),
          ),

          // --- NAVIGATION BUTTONS ---
          _buildNavigationButtons(context),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // Helper Widget cho Progress Bar
  Widget _buildProgressBar(BuildContext context, double progress) {
    final primaryColor = Theme.of(context).primaryColor;
    return LinearProgressIndicator(
      value: progress,
      backgroundColor: primaryColor.withOpacity(0.2),
      valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
      minHeight: 8,
    );
  }

  // Helper Widget cho Nút điều hướng
  Widget _buildNavigationButtons(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Nút Previous
          FloatingActionButton(
            heroTag: 'prevBtn',
            onPressed: _currentIndex > 0 ? _previousCard : null,
            backgroundColor:
                _currentIndex > 0 ? primaryColor : Colors.grey[300],
            foregroundColor: Colors.white,
            mini: true,
            child: const Icon(Icons.arrow_back_ios_new_rounded),
          ),

          // Hướng dẫn lật
          Text(
            'Nhấn vào thẻ để lật',
            style:
                TextStyle(color: Colors.grey[600], fontStyle: FontStyle.italic),
          ),

          // Nút Next
          FloatingActionButton(
            heroTag: 'nextBtn',
            onPressed: _currentIndex < _totalCards - 1 ? _nextCard : null,
            backgroundColor: _currentIndex < _totalCards - 1
                ? primaryColor
                : Colors.grey[300],
            foregroundColor: Colors.white,
            mini: true,
            child: const Icon(Icons.arrow_forward_ios_rounded),
          ),
        ],
      ),
    );
  }
}

// =================================================================
// Widget đại diện cho một thẻ flashcard có thể lật
// LOGIC LẬT THẺ GIỮ NGUYÊN HOÀN TOÀN
// =================================================================
class FlashcardView extends StatefulWidget {
  final String frontText;
  final String backText;

  const FlashcardView({
    super.key,
    required this.frontText,
    required this.backText,
  });

  @override
  _FlashcardViewState createState() => _FlashcardViewState();
}

class _FlashcardViewState extends State<FlashcardView> {
  bool _isFlipped = false;

  void _flipCard() {
    setState(() {
      _isFlipped = !_isFlipped;
    });
  }

  @override
  Widget build(BuildContext context) {
    // GestureDetector để bắt sự kiện nhấn vào thẻ
    return GestureDetector(
      onTap: _flipCard,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 16.0),
        // AnimatedSwitcher tạo hiệu ứng chuyển đổi mượt mà
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 500),
          transitionBuilder: (Widget child, Animation<double> animation) {
            final rotate = Tween(begin: pi, end: 0.0).animate(animation);
            return AnimatedBuilder(
              animation: rotate,
              child: child,
              builder: (context, child) {
                final isUnder = (ValueKey(_isFlipped) != child!.key);
                var tilt = ((animation.value - 0.5).abs() - 0.5) * 0.003;
                tilt *= isUnder ? -1.0 : 1.0;
                final value =
                    isUnder ? min(rotate.value, pi / 2) : rotate.value;
                return Transform(
                  // Hiệu ứng lật 3D
                  transform: Matrix4.rotationY(value)..setEntry(3, 0, tilt),
                  alignment: Alignment.center,
                  child: child,
                );
              },
            );
          },
          // Key để AnimatedSwitcher biết khi nào cần thay đổi widget
          child: _isFlipped
              ? _buildCard(
                  key: const ValueKey(true),
                  text: widget.backText,
                  cardType: 'Nghĩa',
                  backgroundColor: Colors.indigo.shade400, // Màu nghĩa
                )
              : _buildCard(
                  key: const ValueKey(false),
                  text: widget.frontText,
                  cardType: 'Từ vựng',
                  backgroundColor:
                      Theme.of(context).colorScheme.primary, // Màu từ
                ),
        ),
      ),
    );
  }

  // Widget helper để xây dựng giao diện của một mặt thẻ (Đã làm lại)
  Widget _buildCard({
    required Key key,
    required String text,
    required String cardType,
    required Color backgroundColor,
  }) {
    return Container(
      key: key,
      constraints: const BoxConstraints.expand(),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            spreadRadius: 0,
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Nhãn loại thẻ (Ví dụ: "Từ vựng" hoặc "Nghĩa")
          Positioned(
            top: 24,
            left: 24,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                cardType,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          ),

          // Nội dung chính
          Padding(
            padding: const EdgeInsets.all(40.0),
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                height: 1.2,
              ),
            ),
          ),

          // Hướng dẫn lật ở phía dưới
          Positioned(
            bottom: 24,
            child: Row(
              children: [
                const Icon(Icons.flip_to_back, color: Colors.white70, size: 18),
                const SizedBox(width: 8),
                Text(
                  'Nhấn để xem ${cardType == 'Từ vựng' ? 'nghĩa' : 'từ'}',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
