import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';

class ProgressTracker extends StatefulWidget {
  final double progress;

  const ProgressTracker({super.key, required this.progress});

  @override
  State<ProgressTracker> createState() => _ProgressTrackerState();
}

class _ProgressTrackerState extends State<ProgressTracker>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  late ConfettiController _confettiController;

  String milestoneMessage = '';
  int _lastMilestone = 0;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _animation = Tween<double>(begin: 0, end: widget.progress).animate(_controller);
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 2));
  }

  @override
  void didUpdateWidget(covariant ProgressTracker oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.progress != oldWidget.progress) {
      _controller.reset();
      _animation = Tween<double>(
        begin: oldWidget.progress,
        end: widget.progress,
      ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
      _controller.forward();

      _updateMilestoneMessage();
    }
  }

  void _updateMilestoneMessage() {
    final percent = (widget.progress * 100).round();

    String message = '';
    int milestone = 0;

    if (percent >= 100) {
      message = "🎉 Ready for adventure!";
      milestone = 100;
    } else if (percent >= 75) {
      message = "🚀 Almost done!";
      milestone = 75;
    } else if (percent >= 50) {
      message = "⚔️ Halfway there!";
      milestone = 50;
    } else if (percent >= 25) {
      message = "🌱 Great start!";
      milestone = 25;
    }

    // ✅ Only trigger confetti and update message — no SnackBars!
    if (milestone != 0 && milestone != _lastMilestone) {
      _lastMilestone = milestone;
      _confettiController.play();
    }

    setState(() => milestoneMessage = message);
  }

  @override
  void dispose() {
    _controller.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Column(
          children: [
            AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                return LinearProgressIndicator(
                  value: _animation.value,
                  backgroundColor: Colors.grey[300],
                  color: Colors.deepPurple,
                  minHeight: 10,
                );
              },
            ),
            const SizedBox(height: 10),
            Text(
              milestoneMessage,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
            const SizedBox(height: 5),
            Text("${(widget.progress * 100).toStringAsFixed(0)}% Complete"),
          ],
        ),
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            maxBlastForce: 6,
            minBlastForce: 2,
            emissionFrequency: 0.05,
            numberOfParticles: 25,
            gravity: 0.2,
            colors: const [
              Colors.deepPurple,
              Colors.purple,
              Colors.blue,
              Colors.orange,
              Colors.green,
            ],
          ),
        ),
      ],
    );
  }
}
