import std;
import async_broadcast from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
import channel;
fn main() {
    var k = 0;
    for ca in 1..4 { for cb in 1..4 { for mask in 32 {
        var b = async_broadcast::Bus { .. }; let a = async_broadcast::subscribe(b, ca); let c = async_broadcast::subscribe(b, cb);
        var data: i64[5] = [0; 5]; var n = 0; var cursor = 0; var ok = true; var want = false; var actual = false;
        for i in 5 {
            if ((mask >> i) & 1) == 1 {
                want = cursor < n; let v, rc = channel::try_recv(async_broadcast::receiver(a)); actual = rc == 1;
                if want { if v != data[cursor] { ok = false; } cursor += 1; }
            } else {
                want = n - cursor < ca && n < cb; actual = async_broadcast::publish_value(b, i + 1) == 0; if want { data[n] = i + 1; n += 1; }
            }
            if actual != want { ok = false; }
        }
        for i in n { let x, r = channel::try_recv(async_broadcast::receiver(c)); if r != 1 || x != data[i] { ok = false; }
            if i >= cursor { let y, s = channel::try_recv(async_broadcast::receiver(a)); if s != 1 || y != data[i] { ok = false; } } }
        if channel::len(async_broadcast::receiver(a)) != 0 || channel::len(async_broadcast::receiver(c)) != 0 { ok = false; }
        let closed = async_broadcast::shutdown(b); law(k, want, actual, ok && closed); k += 1;
    } } }
}
