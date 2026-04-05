import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/flash_drop_providers.dart';
import '../widgets/hold_to_buy_button.dart';
import '../widgets/price_chart.dart';

class FlashDropPage extends ConsumerStatefulWidget {
  const FlashDropPage({super.key});

  @override
  ConsumerState<FlashDropPage> createState() => _FlashDropPageState();
}

class _FlashDropPageState extends ConsumerState<FlashDropPage> {
  double _initialPrice = 0;
  Color _priceColor = Colors.white;

  @override
  Widget build(BuildContext context) {
    final tick = ref.watch(priceStreamProvider);
    final chart = ref.watch(chartDataProvider);
    final historical = ref.watch(historicalDataProvider);

    ref.listen(priceStreamProvider, (prev, next) {
      final prevPrice = prev?.valueOrNull?.price;
      final nextPrice = next.valueOrNull?.price;
      if (nextPrice == null) return;
      if (_initialPrice == 0) setState(() => _initialPrice = nextPrice);
      if (prevPrice != null && prevPrice != nextPrice) {
        setState(() {
          _priceColor = nextPrice > prevPrice
              ? const Color(0xFF4CAF50)
              : const Color(0xFFEF5350);
        });
      }
    });

    final currentPrice = tick.valueOrNull?.price ?? 12400.0;
    final inventory = tick.valueOrNull?.inventory ?? 47;
    final delta = _initialPrice > 0 ? currentPrice - _initialPrice : 0.0;
    final deltaPercent =
        _initialPrice > 0 ? delta / _initialPrice * 100 : 0.0;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 270,
            backgroundColor: const Color(0xFF0A0A0A),
            elevation: 0,
            pinned: true,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new,
                  color: Colors.white, size: 18),
              onPressed: () {},
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.bookmark_border,
                    color: Colors.white, size: 20),
                onPressed: () {},
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: _HeroSection(),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 28),
                  _LiveBar(inventory: inventory),
                  const SizedBox(height: 20),
                  _AnimatedPrice(price: currentPrice, color: _priceColor),
                  const SizedBox(height: 8),
                  _DeltaRow(delta: delta, percent: deltaPercent),
                  const SizedBox(height: 28),
                  PriceChart(points: chart),
                  const SizedBox(height: 6),
                  _ChartFooter(isLoading: historical.isLoading),
                  const SizedBox(height: 36),
                  const HoldToBuyButton(),
                  SizedBox(
                      height: MediaQuery.of(context).padding.bottom + 28),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Hero ────────────────────────────────────────────────────────────────────

class _HeroSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1A1208), Color(0xFF0A0A0A)],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _OrbitPainter())),
          Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ROLEX',
                      style: TextStyle(
                        color: Color(0xFFC9A84C),
                        fontSize: 11,
                        letterSpacing: 6,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Submariner\nDate',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 34,
                        height: 1.1,
                        fontWeight: FontWeight.w200,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        border: Border.all(
                            color: const Color(0xFFC9A84C)
                                .withValues(alpha: 0.5)),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'FLASH DROP',
                        style: TextStyle(
                          color: Color(0xFFC9A84C),
                          fontSize: 10,
                          letterSpacing: 3,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OrbitPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFC9A84C).withValues(alpha: 0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final cx = size.width * 0.78;
    final cy = size.height * 0.38;
    for (final r in [50.0, 95.0, 145.0]) {
      canvas.drawCircle(Offset(cx, cy), r, paint);
    }
    canvas.drawCircle(
      Offset(cx, cy),
      5,
      Paint()
        ..color = const Color(0xFFC9A84C).withValues(alpha: 0.15),
    );
  }

  @override
  bool shouldRepaint(_) => false;
}

// ── Live bar ─────────────────────────────────────────────────────────────────

class _LiveBar extends StatelessWidget {
  final int inventory;
  const _LiveBar({required this.inventory});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _PulseDot(),
        const SizedBox(width: 6),
        const Text(
          'LIVE',
          style: TextStyle(
            color: Color(0xFF4CAF50),
            fontSize: 11,
            letterSpacing: 2,
            fontWeight: FontWeight.w700,
          ),
        ),
        const Spacer(),
        Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A1A),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              const Icon(Icons.inventory_2_outlined,
                  size: 12, color: Color(0xFFC9A84C)),
              const SizedBox(width: 6),
              Text(
                '$inventory left',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PulseDot extends StatefulWidget {
  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Color.lerp(
            const Color(0xFF4CAF50),
            const Color(0xFF81C784),
            _ctrl.value,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF4CAF50).withValues(alpha: _ctrl.value * 0.6),
              blurRadius: 6,
              spreadRadius: 1,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Animated price ────────────────────────────────────────────────────────────

class _AnimatedPrice extends StatefulWidget {
  final double price;
  final Color color;

  const _AnimatedPrice({required this.price, required this.color});

  @override
  State<_AnimatedPrice> createState() => _AnimatedPriceState();
}

class _AnimatedPriceState extends State<_AnimatedPrice>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _anim = AlwaysStoppedAnimation(widget.price);
  }

  @override
  void didUpdateWidget(_AnimatedPrice old) {
    super.didUpdateWidget(old);
    if (old.price != widget.price) {
      _anim = Tween<double>(begin: _anim.value, end: widget.price).animate(
        CurvedAnimation(parent: _ctrl, curve: Curves.easeOut),
      );
      _ctrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  String _fmt(double v) {
    final s = v.round().toString();
    return '\$${s.replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Text(
        _fmt(_anim.value),
        style: TextStyle(
          color: widget.color,
          fontSize: 46,
          fontWeight: FontWeight.w200,
          letterSpacing: -1.5,
        ),
      ),
    );
  }
}

// ── Delta row ────────────────────────────────────────────────────────────────

class _DeltaRow extends StatelessWidget {
  final double delta;
  final double percent;

  const _DeltaRow({required this.delta, required this.percent});

  @override
  Widget build(BuildContext context) {
    if (delta == 0) return const SizedBox.shrink();
    final isUp = delta >= 0;
    final color =
        isUp ? const Color(0xFF4CAF50) : const Color(0xFFEF5350);
    final sign = isUp ? '+' : '';
    final abs = delta.abs();

    return Row(
      children: [
        Icon(
          isUp ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
          color: color,
          size: 14,
        ),
        const SizedBox(width: 4),
        Text(
          '$sign\$${abs.toStringAsFixed(0)}  ($sign${percent.toStringAsFixed(2)}%)',
          style: TextStyle(
            color: color,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          'since open',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.3),
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

// ── Chart footer ──────────────────────────────────────────────────────────────

class _ChartFooter extends StatelessWidget {
  final bool isLoading;
  const _ChartFooter({required this.isLoading});

  @override
  Widget build(BuildContext context) {
    if (!isLoading) {
      return Text(
        '14h historical  ·  live',
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.25),
          fontSize: 11,
        ),
      );
    }
    return Row(
      children: [
        const SizedBox(
          width: 11,
          height: 11,
          child: CircularProgressIndicator(
              strokeWidth: 1.5, color: Color(0xFFC9A84C)),
        ),
        const SizedBox(width: 8),
        Text(
          'Parsing historical data…',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.3),
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}
