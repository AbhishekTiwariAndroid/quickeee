import 'dart:math';
import '../../domain/models/price_tick.dart';

class PriceRepository {
  static const _startPrice = 12400.0;
  static const _startInventory = 47;

  final _rng = Random();
  double _price = _startPrice;
  int _inventory = _startInventory;

  Stream<PriceTick> get stream {
    return Stream.periodic(const Duration(milliseconds: 800), (_) {
      _price += (_rng.nextDouble() - 0.47) * 220;
      _price = _price.clamp(9500.0, 15500.0);
      if (_rng.nextDouble() < 0.12 && _inventory > 0) _inventory--;
      return PriceTick(
        price: _price,
        inventory: _inventory,
        timestamp: DateTime.now(),
      );
    });
  }
}
