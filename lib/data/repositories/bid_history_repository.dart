import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';
import '../../domain/models/bid_point.dart';

class BidHistoryRepository {
  Future<List<BidPoint>> loadHistoricalData() async {
    // Heavy computation runs entirely off the main thread
    final prices = await Isolate.run(_generatePrices);

    // Only reconstruct the last 300 points for charting (trivially fast)
    final base = DateTime.now().subtract(const Duration(hours: 14));
    const display = 300;
    final start = prices.length - display;
    return List.generate(
      display,
      (i) => BidPoint(
        price: prices[start + i],
        timestamp: base.add(Duration(seconds: (start + i) * 2)),
      ),
    );
  }
}

// Top-level so it's sendable to the isolate
Float64List _generatePrices() {
  final rng = Random(42);
  double price = 12400.0;
  final out = Float64List(50000);
  for (var i = 0; i < 50000; i++) {
    price += (rng.nextDouble() - 0.48) * 120;
    price = price.clamp(9500.0, 15500.0);
    out[i] = price;
  }
  return out;
}
