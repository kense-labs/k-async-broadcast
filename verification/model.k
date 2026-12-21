import std;
import async_broadcast from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
import channel;
fn main() {
    var k = 0;
    for ca in 1..4 { for cb in 1..4 { for mask in 32 {
        var b = async_broadcast::Bus { .. };
        let a = async_broadcast::subscribe(b, ca);
        let c = async_broadcast::subscribe(b, cb);
        var data: i64[5] = [0; 5]; var n = 0; var cursor = 0; var ok = async_broadcast::subscriber_count(b) == 2 && !async_broadcast::is_closed(b);
        var want = false; var actual = false;
        for i in 5 {
            if ((mask >> i) & 1) == 1 {
                want = cursor < n;
                let v, got = async_broadcast::try_receive(a);
                actual = got;
                if want { if v != data[cursor] { ok = false; } cursor += 1; }
            } else {
                want = n - cursor < ca && n < cb;
                actual = async_broadcast::publish_value(b, i + 1) == 0;
                if want { data[n] = i + 1; n += 1; }
            }
            if actual != want { ok = false; }
        }
        if async_broadcast::pending(a) != n - cursor || async_broadcast::pending(c) != n { ok = false; }
        for i in n {
            let x, r = async_broadcast::try_receive(c);
            if !r || x != data[i] { ok = false; }
            if i >= cursor {
                let y, s = async_broadcast::try_receive(a);
                if !s || y != data[i] { ok = false; }
            }
        }
        if async_broadcast::pending(a) != 0 || async_broadcast::pending(c) != 0 { ok = false; }
        let closed = async_broadcast::shutdown(b);
        law(k, want, actual, ok && closed && async_broadcast::is_closed(b) && async_broadcast::subscriber_count(b) == 0);
        k += 1;
    } } }
}
