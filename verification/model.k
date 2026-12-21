import std;
import async_stream from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var k: i64 = 0;
    for cl in 0..2 {
        for n in 0..4 {
            for seed in 0..2 {
                var st = async_stream::AsyncStream { cap: 4, .. };
                for i in n { let _ = async_stream::push_item(st, seed * 10 + i + 1); }
                if cl == 1 { async_stream::close_stream(st); }
                let want = n > 0;
                var val: i64 = -1;
                let rc = async_stream::next_item(st, val);
                var ok = true;
                if want {
                    if rc != 0 || val != seed * 10 + 1 || st.len != n - 1 { ok = false; }
                } else {
                    let exp_rc = if cl == 1 { 2 } else { 3 };
                    if rc != exp_rc || val != 0 || st.len != 0 { ok = false; }
                }
                law(k, want, rc == 0, ok);
                k += 1;
            }
        }
    }
    var stx = async_stream::AsyncStream { cap: 4, .. };
    var pv: i64 = 0;
    let _ = async_stream::push_item(stx, 9);
    let ex_ok = async_stream::buffered_len(stx) == 1 && !async_stream::is_closed(stx) && !async_stream::is_eof(stx)
        && async_stream::peek_item(stx, pv) == 0 && pv == 9 && async_stream::buffered_len(stx) == 1;
    async_stream::close_stream(stx);
    let _ = async_stream::next_item(stx, pv);
    let eof_ok = async_stream::is_closed(stx) && async_stream::is_eof(stx);
    async_stream::reset(stx);
    law(k, true, ex_ok && eof_ok, ex_ok && eof_ok && !async_stream::is_closed(stx) && async_stream::buffered_len(stx) == 0);
}
