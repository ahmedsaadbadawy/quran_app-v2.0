import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:just_audio/just_audio.dart';
import 'package:rxdart/rxdart.dart';
import '../../constants.dart';

class SurahContainerWithAudioSlider extends StatefulWidget {
  final dynamic surahModel;
  final String audioUrl;

  const SurahContainerWithAudioSlider({
    super.key,
    required this.surahModel,
    required this.audioUrl,
  });

  @override
  State<SurahContainerWithAudioSlider> createState() =>
      _SurahContainerWithAudioSliderState();
}

class _SurahContainerWithAudioSliderState
    extends State<SurahContainerWithAudioSlider> {
  late final AudioPlayer _player;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _initAudio();
  }

  Future<void> _initAudio() async {
    try {
      await _player.setUrl(widget.audioUrl);
    } catch (e) {
      debugPrint("Error loading audio: $e");
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  String _formatDuration(Duration? duration) {
    if (duration == null) return "00:00";
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }

  @override
  Widget build(BuildContext context) {
    final surahModel = widget.surahModel;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: tm == ThemeMode.dark
            ? const Color(0xFF121931)
            : const Color.fromARGB(255, 228, 226, 232),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          // SURAH INFO
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  Image.asset(
                    'assets/svgs/hexagon.png',
                    height: MediaQuery.of(context).size.width / 10,
                    width: MediaQuery.of(context).size.width / 10,
                    color: primary,
                  ),
                  Text(
                    '${surahModel.number}',
                    style: TextStyle(color: Theme.of(context).primaryColor),
                  ),
                ],
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${surahModel.enName}',
                      style: GoogleFonts.poppins(
                        color: Theme.of(context).primaryColor,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          surahModel.revelation!,
                          style: GoogleFonts.poppins(
                            color: Theme.of(context).hintColor,
                            fontWeight: MediaQuery.of(context).size.width < 365
                                ? FontWeight.w400
                                : FontWeight.w700,
                            fontSize: MediaQuery.of(context).size.width < 365
                                ? 10
                                : 14,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Container(
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(2),
                            color: Theme.of(context).hintColor,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          "${surahModel.numberOfVerses} Ayat",
                          style: GoogleFonts.poppins(
                            color: Theme.of(context).hintColor,
                            fontWeight: MediaQuery.of(context).size.width < 365
                                ? FontWeight.w400
                                : FontWeight.w700,
                            fontSize: MediaQuery.of(context).size.width < 365
                                ? 10
                                : 14,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Text(
                '${surahModel.name}',
                style: GoogleFonts.amiri(
                  color: primary,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // AUDIO PLAYER
          StreamBuilder<PositionData>(
            stream: _player.positionDataStream,
            builder: (context, snapshot) {
              final positionData = snapshot.data;
              final duration = positionData?.duration ?? Duration.zero;
              final position = positionData?.position ?? Duration.zero;

              return Row(
                children: [
                  StreamBuilder<PlayerState>(
                    stream: _player.playerStateStream,
                    builder: (context, snap) {
                      final state = snap.data;
                      final playing = state?.playing ?? false;
                      final processing = state?.processingState;

                      if (processing == ProcessingState.loading ||
                          processing == ProcessingState.buffering) {
                        return const SizedBox(
                          width: 48,
                          height: 48,
                          child: Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        );
                      }

                      return IconButton(
                        icon: Icon(
                          playing
                              ? Icons.pause_circle_outlined
                              : Icons.play_arrow_outlined,
                          color: Theme.of(context).highlightColor,
                        ),
                        onPressed: () =>
                            playing ? _player.pause() : _player.play(),
                      );
                    },
                  ),
                  Expanded(
                    child: Slider(
                      value: position.inSeconds.toDouble(),
                      max: duration.inSeconds.toDouble() > 0
                          ? duration.inSeconds.toDouble()
                          : 1,
                      onChanged: (value) =>
                          _player.seek(Duration(seconds: value.toInt())),
                      activeColor: primary,
                      inactiveColor:
                          Theme.of(context).scaffoldBackgroundColor,
                      thumbColor: primary,
                    ),
                  ),
                  Text(
                    _formatDuration(position),
                    style: TextStyle(color: Theme.of(context).hintColor),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

// PositionData model for cleaner streaming
class PositionData {
  final Duration position;
  final Duration bufferedPosition;
  final Duration duration;
  PositionData(this.position, this.bufferedPosition, this.duration);
}

extension AudioPlayerExt on AudioPlayer {
  Stream<PositionData> get positionDataStream =>
      Rx.combineLatest3<Duration, Duration, Duration?, PositionData>(
        positionStream,
        bufferedPositionStream,
        durationStream,
        (position, buffered, duration) =>
            PositionData(position, buffered, duration ?? Duration.zero),
      );
}
