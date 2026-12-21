namespace async_broadcast;
import std;
import channel;
// One publisher, independent receiver queues. Close and release only through the owner.
struct Bus { ids: u64[64] = [0; 64], closed: bool = false }

inline fn broadcast_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "closed or empty"; }
    if rc == 2 { return "subscriber full"; }
    return "channel failure";
}

inline fn is_closed(bus: Bus&) -> bool {
    return bus.closed;
}

inline fn subscriber_count(bus: Bus&) -> i64 {
    var c = 0;
    for i in 64 {
        if bus.ids[i] != 0 { c += 1; }
    }
    return c;
}

inline fn subscribe(bus: Bus&, capacity: i64) -> u64 {
    if bus.closed || capacity < 1 || capacity > 65536 { return 0; }
    for i in 64 {
        if bus.ids[i] == 0 {
            let ch = channel::open<i64>(capacity);
            bus.ids[i] = ch.id;
            return ch.id;
        }
    }
    return 0;
}

inline fn receiver(id: u64) -> channel::Channel<i64> {
    return channel::Channel<i64> { id: id };
}

inline fn pending(id: u64) -> i64 {
    if id == 0 { return 0; }
    return channel::len(receiver(id));
}

inline fn try_receive(id: u64) -> i64, bool {
    if id == 0 { return 0, false; }
    let v, rc = channel::try_recv(receiver(id));
    return v, rc == 1;
}

inline fn publish_value(bus: Bus, value: i64) -> i64 {
    if bus.closed { return 1; }
    var count = 0;
    for id in bus.ids {
        if id != 0 {
            let ch = receiver(id);
            if channel::is_closed(ch) { return 3; }
            if channel::len(ch) >= channel::capacity(ch) { return 2; }
            count += 1;
        }
    }
    if count == 0 { return 1; }
    for id in bus.ids {
        if id != 0 && channel::try_send(receiver(id), value) != 1 { return 3; }
    }
    return 0;
}

async fn receive(id: u64) -> i64, bool {
    return await channel::recv_async(receiver(id));
}

inline fn unsubscribe(bus: Bus&, id: u64) -> bool {
    if id == 0 { return false; }
    for i in 64 {
        if bus.ids[i] == id {
            bus.ids[i] = 0;
            let ch = receiver(id);
            channel::close(ch);
            channel::release(ch);
            return true;
        }
    }
    return false;
}

inline fn shutdown(bus: Bus&) -> bool {
    if bus.closed { return false; }
    bus.closed = true;
    for i in 64 {
        let id = bus.ids[i];
        if id != 0 {
            bus.ids[i] = 0;
            let ch = receiver(id);
            channel::close(ch);
            channel::release(ch);
        }
    }
    return true;
}
