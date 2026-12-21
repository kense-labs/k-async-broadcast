import std;
import async_broadcast from "..";
import os;
import tasks;
async fn deliver(b: async_broadcast::Bus) -> i64 { let _ = await delay_ms(3); return async_broadcast::publish_value(b, 99); }
async fn read(id: u64) -> i64 { let x, ok = await async_broadcast::receive(id); return if ok { x } else { -1 }; }
async fn main() {
    var bus = async_broadcast::Bus { .. };
    assert(!async_broadcast::is_closed(bus) && async_broadcast::subscriber_count(bus) == 0);
    let a = async_broadcast::subscribe(bus, 1);
    let b = async_broadcast::subscribe(bus, 1);
    assert(async_broadcast::subscriber_count(bus) == 2);
    let x, y, rc = await tasks::join3(read(a), read(b), deliver(bus));
    assert(x == 99 && y == 99 && rc == 0);
    let val, timely = await tasks::timeout(read(a), 2); assert(!timely);
    assert(async_broadcast::publish_value(bus, 7) == 0 && async_broadcast::pending(a) == 1);
    let tv, tok = async_broadcast::try_receive(a);
    assert(tok && tv == 7 && async_broadcast::pending(a) == 0);
    assert(async_broadcast::broadcast_diagnostic(async_broadcast::publish_value(bus, 8)) == "subscriber full" && await read(b) == 7);
    assert(async_broadcast::unsubscribe(bus, b) && !async_broadcast::unsubscribe(bus, b) && async_broadcast::subscriber_count(bus) == 1);
    assert(async_broadcast::publish_value(bus, 9) == 0 && await read(a) == 9);
    assert(async_broadcast::shutdown(bus) && async_broadcast::is_closed(bus) && !async_broadcast::shutdown(bus) && async_broadcast::publish_value(bus, 10) == 1);
    var full = async_broadcast::Bus { .. };
    for i in 64 { assert(async_broadcast::subscribe(full, 1) > 0); }
    assert(async_broadcast::subscriber_count(full) == 64 && async_broadcast::subscribe(full, 1) == 0 && async_broadcast::shutdown(full));
    print("E2E OK");
}
