import 'dart:math';
import 'package:flutter/material.dart';

enum _BtnState { idle, holding, verifying, success }

class HoldToBuyButton extends StatefulWidget {
  const HoldToBuyButton({super.key});

  @override
  State<HoldToBuyButton> createState() => _HoldToBuyButtonState();
}

class _HoldToBuyButtonState extends State<HoldToBuyButton>
    with TickerProviderStateMixin {
  late final AnimationController _progressCtrl;
  late final AnimationController _scaleCtrl;
  _BtnState _state = _BtnState.idle;

  @override
  void initState() {
    super.initState();
    _progressCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _scaleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _progressCtrl.addStatusListener(_onProgressStatus);
  }

  void _onProgressStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    setState(() => _state = _BtnState.verifying);
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      setState(() => _state = _BtnState.success);
      _scaleCtrl.forward(from: 0);
      Future.delayed(const Duration(seconds: 2), () {
        if (!mounted) return;
        setState(() => _state = _BtnState.idle);
        _progressCtrl.reset();
        _scaleCtrl.reset();
      });
    });
  }

  void _onPressDown(TapDownDetails _) {
    if (_state != _BtnState.idle) return;
    setState(() => _state = _BtnState.holding);
    _progressCtrl.forward();
  }

  void _release() {
    if (_state != _BtnState.holding) return;
    setState(() => _state = _BtnState.idle);
    _progressCtrl.reverse();
  }

  @override
  void dispose() {
    _progressCtrl.dispose();
    _scaleCtrl.dispose();
    super.dispose();
  }

  bool get _isCompact =>
      _state == _BtnState.verifying || _state == _BtnState.success;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _onPressDown,
      onTapUp: (_) => _release(),
      onTapCancel: _release,
      child: AnimatedBuilder(
        animation: Listenable.merge([_progressCtrl, _scaleCtrl]),
        builder: (ctx, _) => _buildButton(),
      ),
    );
  }

  Widget _buildButton() {
    return Center(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        width: _isCompact ? 72 : double.infinity,
        height: 64,
        decoration: BoxDecoration(
          gradient: !_isCompact
              ? const LinearGradient(
                  colors: [Color(0xFFC9A84C), Color(0xFF9A7B2A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: _isCompact ? const Color(0xFF1A1A1A) : null,
          borderRadius: BorderRadius.circular(_isCompact ? 36 : 32),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Idle label
            if (_state == _BtnState.idle || _state == _BtnState.holding)
              AnimatedOpacity(
                opacity: _state == _BtnState.idle ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 200),
                child: const Text(
                  'HOLD TO SECURE',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2.5,
                  ),
                ),
              ),

            // Progress ring (holding state)
            if (_state == _BtnState.holding)
              CustomPaint(
                size: const Size(56, 56),
                painter: _RingPainter(
                  progress: _progressCtrl.value,
                  color: Colors.black87,
                ),
              ),

            // Loading spinner (verifying state)
            if (_state == _BtnState.verifying)
              const SizedBox(
                width: 30,
                height: 30,
                child: CircularProgressIndicator(
                  color: Color(0xFFC9A84C),
                  strokeWidth: 2,
                ),
              ),

            // Success checkmark
            if (_state == _BtnState.success)
              ScaleTransition(
                scale: CurvedAnimation(
                  parent: _scaleCtrl,
                  curve: Curves.elasticOut,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: Color(0xFF4CAF50),
                  size: 34,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color color;

  _RingPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2 - 3;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = color.withValues(alpha: 0.2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -pi / 2,
        2 * pi * progress,
        false,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress;
}
