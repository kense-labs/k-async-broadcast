# async_broadcast API

Namespace: `async_broadcast`

## Types

- `struct Bus` — One-publisher, multi-subscriber broadcast bus (up to 64 subscribers).

## Functions

- `broadcast_diagnostic(rc: i64) -> const u8[:]` — Human-readable status string for `publish_value` return codes.
- `is_closed(bus: Bus&) -> bool` — Return `true` if the bus has been shut down.
- `subscriber_count(bus: Bus&) -> i64` — Return the number of active subscribers.
- `subscribe(bus: Bus&, capacity: i64) -> u64` — Open a bounded subscriber channel (`1..=65536`), returning its ID or `0`.
- `receiver(id: u64) -> channel::Channel<i64>` — Wrap a subscriber ID as a `channel::Channel<i64>`.
- `pending(id: u64) -> i64` — Return the number of buffered unread items for subscriber `id`.
- `try_receive(id: u64) -> i64, bool` — Non-blocking receive from subscriber `id`.
- `publish_value(bus: Bus, value: i64) -> i64` — Atomically publish `value` to all subscribers (`0` ok, `1` closed/empty, `2` subscriber full, `3` channel failure).
- `receive(id: u64) -> i64, bool` (async) — Await the next value for subscriber `id`.
- `unsubscribe(bus: Bus&, id: u64) -> bool` — Close and release a single subscriber.
- `shutdown(bus: Bus&) -> bool` — Close the bus and release all active subscribers.
