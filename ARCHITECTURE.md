# Architecture — Luxury Flash Drop

## State Management: Riverpod

Riverpod was chosen for its compile-safe, testable, and boilerplate-free approach. Providers are declared at module level and composed cleanly without context drilling.

**Provider breakdown:**

| Provider | Type | Purpose |
|---|---|---|
| `priceStreamProvider` | `StreamProvider<PriceTick>` | Mock WebSocket — emits price + inventory every 800ms |
| `historicalDataProvider` | `FutureProvider<List<BidPoint>>` | Triggers the isolate parse on first read |
| `chartDataProvider` | `NotifierProvider<List<BidPoint>>` | Merges historical + live points; capped at 400 entries |

The `_ChartNotifier` uses `ref.listen` inside `build()` to react to both the historical future and the live stream — this is the idiomatic Riverpod 2.x pattern for derived, accumulating state.

---

## Isolate Communication

Heavy work lives in `BidHistoryRepository.loadHistoricalData()`:

1. `Isolate.run(_generatePrices)` spawns a fresh isolate and runs the top-level `_generatePrices` function there. This generates 50,000 price samples using a seeded RNG and returns a `Float64List` (a `TypedData`, transferred efficiently).
2. Back on the main thread, only the **last 300 prices** are wrapped into `BidPoint` objects — creating 300 objects is trivial and causes zero frame jank.
3. The main thread is fully unblocked during the entire parse; the loading indicator in the chart footer proves it.

The isolate function is top-level (not a closure) because `Isolate.run` requires a sendable callback.

---

## Folder Structure

```
lib/
├── domain/
│   └── models/
│       ├── price_tick.dart      # PriceTick — price, inventory, timestamp
│       └── bid_point.dart       # BidPoint — price, timestamp
├── data/
│   └── repositories/
│       ├── price_repository.dart         # Mock stream (800ms periodic)
│       └── bid_history_repository.dart   # Isolate-based heavy parse
├── presentation/
│   ├── providers/
│   │   └── flash_drop_providers.dart     # All Riverpod providers
│   ├── pages/
│   │   └── flash_drop_page.dart          # PDP page
│   └── widgets/
│       ├── price_chart.dart              # CustomPainter line chart
│       └── hold_to_buy_button.dart       # Hold-to-secure button
└── main.dart
```

---

## Animation Details

**Price ticker** — `_AnimatedPrice` is a `StatefulWidget` that owns an `AnimationController`. On `didUpdateWidget`, it creates a new `Tween` from the *current animated value* to the new price and replays the controller. This gives a smooth number roll on every tick without any frame discontinuity.

**Chart** — `CustomPainter` with a `RepaintBoundary` wrapper. `shouldRepaint` returns true only when the last price or point count changes, so the chart never repaints on unrelated rebuilds.

**Hold-to-Secure button** — Three-phase state machine:
- `idle → holding`: `GestureDetector.onTapDown` starts a 2s `AnimationController`; a `_RingPainter` draws the filling arc each frame.
- Early release: `reverse()` snaps the ring back to 0.
- Completion: `AnimationStatus.completed` transitions to `verifying` (spinner), then `success` (checkmark with `elasticOut` scale), then resets to `idle`.

**Pulse dot** — `AnimationController` set to `repeat(reverse: true)` drives a `Color.lerp` and a `BoxShadow` alpha for the live indicator, with zero rebuild cost outside its own `AnimatedBuilder`.
