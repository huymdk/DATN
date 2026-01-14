import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

class ListeningLessonScreen extends StatefulWidget {
  final Map<String, dynamic> lessonData;
  const ListeningLessonScreen({super.key, required this.lessonData});

  @override
  _ListeningLessonScreenState createState() => _ListeningLessonScreenState();
}

class _ListeningLessonScreenState extends State<ListeningLessonScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  PlayerState _playerState = PlayerState.stopped;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  bool _showTranscript = false;
  int? _selectedOptionIndex;
  bool? _isCorrect;

  @override
  void initState() {
    super.initState();
    _initAudioPlayer();
  }

  void _initAudioPlayer() {
    if (widget.lessonData['audio_url'] != null &&
        widget.lessonData['audio_url'].isNotEmpty) {
      _audioPlayer.setSourceUrl(widget.lessonData['audio_url']);
    }

    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted)
        setState(() {
          _playerState = state;
        });
    });
    _audioPlayer.onDurationChanged.listen((d) {
      if (mounted)
        setState(() {
          _duration = d;
        });
    });
    _audioPlayer.onPositionChanged.listen((p) {
      if (mounted)
        setState(() {
          _position = p;
        });
    });
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  void _checkAnswer(int index, String selectedAnswer) {
    if (_selectedOptionIndex != null) return;
    setState(() {
      _selectedOptionIndex = index;
      _isCorrect = selectedAnswer == widget.lessonData['correct_answer'];
    });
  }

  Color _getOptionColor(int index, String answer) {
    if (_selectedOptionIndex == null) return Theme.of(context).cardColor;
    if (index == _selectedOptionIndex) {
      return _isCorrect! ? Colors.green.shade100 : Colors.red.shade100;
    }
    if (answer == widget.lessonData['correct_answer'] &&
        _selectedOptionIndex != null) {
      return Colors.green.shade100;
    }
    return Theme.of(context).cardColor;
  }

  String _formatDuration(Duration d) {
    return d.toString().split('.').first.padLeft(8, "0");
  }

  @override
  Widget build(BuildContext context) {
    final options = List<String>.from(widget.lessonData['options'] ?? []);

    return Scaffold(
      appBar: AppBar(title: Text(widget.lessonData['title'] ?? 'Bài nghe')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Audio Player UI
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          icon: Icon(
                            _playerState == PlayerState.playing
                                ? Icons.pause_circle_filled
                                : Icons.play_circle_filled,
                            color: Theme.of(context).primaryColor,
                          ),
                          iconSize: 64,
                          onPressed: () async {
                            if (_playerState == PlayerState.playing) {
                              await _audioPlayer.pause();
                            } else {
                              await _audioPlayer.resume();
                            }
                          },
                        ),
                      ],
                    ),
                    Slider(
                      min: 0,
                      max: _duration.inSeconds.toDouble(),
                      value: _position.inSeconds.toDouble(),
                      onChanged: (value) async {
                        await _audioPlayer
                            .seek(Duration(seconds: value.toInt()));
                      },
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(_formatDuration(_position)),
                          Text(_formatDuration(_duration))
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Transcript
            OutlinedButton.icon(
              icon: Icon(
                  _showTranscript ? Icons.visibility_off : Icons.visibility),
              label: Text(_showTranscript ? 'Ẩn nội dung' : 'Hiện nội dung'),
              onPressed: () => setState(() {
                _showTranscript = !_showTranscript;
              }),
            ),
            AnimatedCrossFade(
              firstChild: Container(),
              secondChild: Card(
                margin: const EdgeInsets.symmetric(vertical: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                      widget.lessonData['transcript'] ?? 'Không có nội dung.'),
                ),
              ),
              crossFadeState: _showTranscript
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 300),
            ),
            const Divider(height: 32),
            // Question
            Text(widget.lessonData['question'] ?? 'Câu hỏi',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ...List.generate(options.length, (index) {
              return Card(
                color: _getOptionColor(index, options[index]),
                child: ListTile(
                  title: Text(options[index]),
                  onTap: () => _checkAnswer(index, options[index]),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
