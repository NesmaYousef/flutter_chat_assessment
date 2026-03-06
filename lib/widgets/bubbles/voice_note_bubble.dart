import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../models/chat_message.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../painters/waveform_painter.dart';

class VoiceNoteBubble extends StatefulWidget {
  final ChatMessage message;
  final bool isMe;

  const VoiceNoteBubble({super.key, required this.message, this.isMe = false});

  @override
  State<VoiceNoteBubble> createState() => _VoiceNoteBubbleState();
}

class _VoiceNoteBubbleState extends State<VoiceNoteBubble> {
  late AudioPlayer _audioPlayer;
  PlayerState _playerState = PlayerState.stopped;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  double _playbackSpeed = 1.0;
  bool _sourceInitialized = false;

  bool get _isPlaying => _playerState == PlayerState.playing;
  Color get _accentColor => widget.isMe ? AppColors.statusIconMe : AppColors.appBarBackground;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _initAudio();
  }

  void _initAudio() {
    _audioPlayer.onPlayerStateChanged.listen((s) {
      if (mounted) setState(() => _playerState = s);
    });
    _audioPlayer.onDurationChanged.listen((d) {
      if (mounted) setState(() => _duration = d);
    });
    _audioPlayer.onPositionChanged.listen((p) {
      if (mounted) setState(() => _position = p);
    });
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _playPause() async {
    if (_isPlaying) {
      await _audioPlayer.pause();
    } else if (!_sourceInitialized) {
      await _audioPlayer.play(UrlSource(widget.message.voiceNote!.url));
      _sourceInitialized = true;
    } else {
      await _audioPlayer.resume();
    }
  }

  Future<void> _toggleSpeed() async {
    final newSpeed = _playbackSpeed == 1.0 ? 1.5 : (_playbackSpeed == 1.5 ? 2.0 : 1.0);
    await _audioPlayer.setPlaybackRate(newSpeed);
    setState(() => _playbackSpeed = newSpeed);
  }

  Future<void> _seekTo(double relativePosition) async {
    if (_duration == Duration.zero) return;
    await _audioPlayer.seek(_duration * relativePosition);
  }

  @override
  Widget build(BuildContext context) {
    final vn = widget.message.voiceNote!;
    final totalDuration = _duration == Duration.zero
        ? Duration(milliseconds: vn.durationMs)
        : _duration;
    final progress = _duration.inMilliseconds > 0
        ? _position.inMilliseconds / _duration.inMilliseconds
        : 0.0;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildPlayButton(),
        const SizedBox(width: 12),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWaveform(context, vn.waveform, progress),
              const SizedBox(height: 4),
              _buildControls(totalDuration),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPlayButton() {
    return GestureDetector(
      onTap: _playPause,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: widget.isMe ? Colors.white : AppColors.appBarBackground,
          shape: BoxShape.circle,
          boxShadow: [
            if (widget.isMe)
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        child: Icon(
          _isPlaying ? Icons.pause : Icons.play_arrow,
          color: widget.isMe ? AppColors.statusIconMe : Colors.white,
          size: 28,
        ),
      ),
    );
  }

  Widget _buildWaveform(BuildContext context, List<double> waveform, double progress) {
    return GestureDetector(
      onHorizontalDragUpdate: (details) {
        final box = context.findRenderObject() as RenderBox;
        final dx = box.globalToLocal(details.globalPosition).dx.clamp(0, 180);
        _seekTo(dx / 180);
      },
      onTapDown: (details) {
        _seekTo(details.localPosition.dx.clamp(0, 180) / 180);
      },
      child: SizedBox(
        height: 30,
        width: 180,
        child: CustomPaint(
          painter: WaveformPainter(
            waveform: waveform,
            progress: progress,
            activeColor: _accentColor,
            inactiveColor: widget.isMe ? Colors.black.withValues(alpha: 0.1) : Colors.grey[300]!,
          ),
        ),
      ),
    );
  }

  Widget _buildControls(Duration totalDuration) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildDuration(totalDuration),
        const SizedBox(width: 8),
        _buildSpeedToggle(),
      ],
    );
  }

  Widget _buildDuration(Duration totalDuration) {
    return Text(
      AppFormatters.formatDuration(_position == Duration.zero ? totalDuration : _position),
      style: TextStyle(
        fontSize: 11,
        color: widget.isMe ? AppColors.timeMe : AppColors.timeOther,
      ),
    );
  }

  Widget _buildSpeedToggle() {
    return GestureDetector(
      onTap: _toggleSpeed,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: (widget.isMe ? AppColors.appBarBackground : Colors.blue).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          '${_playbackSpeed}x',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: _accentColor,
          ),
        ),
      ),
    );
  }
}

