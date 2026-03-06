import 'package:flutter/material.dart';
import '../../models/chat_message.dart';
import '../../theme/app_theme.dart';

class PollBubble extends StatefulWidget {
  final ChatMessage message;
  final bool isMe;

  const PollBubble({super.key, required this.message, this.isMe = false});

  @override
  State<PollBubble> createState() => _PollBubbleState();
}

class _PollBubbleState extends State<PollBubble> {
  String? _selectedOptionId;

  bool get _hasVoted => _selectedOptionId != null;

  Color get _accentColor => widget.isMe ? AppColors.appBarBackground : AppColors.statusIconMe;

  @override
  Widget build(BuildContext context) {
    final poll = widget.message.poll!;
    final totalVotes = poll.options.fold<int>(0, (sum, o) => sum + o.votes) +
        (_hasVoted ? 1 : 0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildQuestion(poll.question),
        const SizedBox(height: 12),
        ...poll.options.map((option) => _buildOption(option, totalVotes)),
        const SizedBox(height: 4),
        _buildFooter(poll, totalVotes),
      ],
    );
  }

  Widget _buildQuestion(String question) {
    return Row(
      children: [
        Icon(Icons.poll_rounded, size: 20, color: _accentColor),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            question,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textMe,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOption(PollOption option, int totalVotes) {
    final isSelected = _selectedOptionId == option.id;
    final votes = option.votes + (isSelected ? 1 : 0);
    final pct = totalVotes > 0 ? votes / totalVotes : 0.0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () {
          if (!_hasVoted) setState(() => _selectedOptionId = option.id);
        },
        borderRadius: BorderRadius.circular(10),
        child: Stack(
          children: [
            _buildOptionContainer(option, isSelected, pct),
            if (_hasVoted) _buildProgressBar(isSelected, pct),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionContainer(PollOption option, bool isSelected, double pct) {
    final borderColor = isSelected
        ? _accentColor
        : (widget.isMe ? Colors.black.withValues(alpha: 0.1) : Colors.blue.withValues(alpha: 0.1));

    final textColor = isSelected && !widget.isMe ? AppColors.statusIconMe : AppColors.textMe;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor, width: isSelected ? 1.5 : 1),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              option.text,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: textColor,
              ),
            ),
          ),
          if (_hasVoted)
            Text(
              '${(pct * 100).round()}%',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textColor),
            ),
        ],
      ),
    );
  }

  Widget _buildProgressBar(bool isSelected, double pct) {
    final barColor = isSelected
        ? _accentColor.withValues(alpha: 0.1)
        : (widget.isMe
        ? Colors.black.withValues(alpha: 0.05)
        : AppColors.statusIconMe.withValues(alpha: 0.05));

    return Positioned.fill(
      child: FractionallySizedBox(
        widthFactor: pct,
        alignment: Alignment.centerLeft,
        child: Container(
          decoration: BoxDecoration(
            color: barColor,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }

  Widget _buildFooter(PollData  poll, int totalVotes) {
    return Text(
      '$totalVotes votes · ${poll.isMultiChoice ? 'Multiple choice' : 'Single choice'}',
      style: TextStyle(
        fontSize: 12,
        color: widget.isMe ? AppColors.timeMe : AppColors.timeOther,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}