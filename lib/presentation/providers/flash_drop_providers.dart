import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/bid_history_repository.dart';
import '../../data/repositories/price_repository.dart';
import '../../domain/models/bid_point.dart';
import '../../domain/models/price_tick.dart';

final _priceRepoProvider = Provider<PriceRepository>((_) => PriceRepository());
final _historyRepoProvider = Provider<BidHistoryRepository>((_) => BidHistoryRepository());

final historicalDataProvider = FutureProvider<List<BidPoint>>((ref) {
  return ref.watch(_historyRepoProvider).loadHistoricalData();
});

final priceStreamProvider = StreamProvider<PriceTick>((ref) {
  return ref.watch(_priceRepoProvider).stream;
});

class _ChartNotifier extends Notifier<List<BidPoint>> {
  @override
  List<BidPoint> build() {
    ref.listen(historicalDataProvider, (_, next) {
      next.whenData((data) {
        if (state.isEmpty) state = data;
      });
    });

    ref.listen(priceStreamProvider, (_, next) {
      next.whenData((tick) {
        final updated = [
          ...state,
          BidPoint(price: tick.price, timestamp: tick.timestamp),
        ];
        state = updated.length > 400 ? updated.sublist(updated.length - 400) : updated;
      });
    });

    return [];
  }
}

final chartDataProvider =
    NotifierProvider<_ChartNotifier, List<BidPoint>>(_ChartNotifier.new);
