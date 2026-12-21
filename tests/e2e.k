import std;
import async_stream from "..";

fn main() {
    var st = async_stream::AsyncStream { cap: 4, .. };
    var v: i64 = 0;
    // 01: open & empty is pending; push 2, close, drain both FIFO, then EOF
    assert(async_stream::next_item(st, v) == 3 && async_stream::stream_diagnostic(3) == "stream pending");
    assert(async_stream::push_item(st, 11) == 0 && async_stream::push_item(st, 22) == 0);
    async_stream::close_stream(st);
    assert(async_stream::next_item(st, v) == 0 && v == 11);
    assert(async_stream::next_item(st, v) == 0 && v == 22);

    // 02: closed & empty returns EOF
    let rc_eof = async_stream::next_item(st, v);
    assert(rc_eof == 2 && async_stream::stream_diagnostic(rc_eof) == "end of stream");

    // 03: push after close fails
    assert(async_stream::push_item(st, 33) == 1);
    assert(async_stream::is_closed(st) && async_stream::is_eof(st) && async_stream::buffered_len(st) == 0);
    async_stream::reset(st);
    assert(!async_stream::is_closed(st) && !async_stream::is_eof(st) && async_stream::push_item(st, 44) == 0);
    assert(async_stream::peek_item(st, v) == 0 && v == 44 && async_stream::buffered_len(st) == 1);
    print("E2E OK");
}
