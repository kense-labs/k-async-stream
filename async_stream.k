namespace async_stream;
import std;
import .internal.async_stream_core;

struct AsyncStream {
    cap:    i64     = 16,
    head:   i64     = 0,
    tail:   i64     = 0,
    len:    i64     = 0,
    closed: bool    = false,
    items:  i64[16] = [0; 16],
}

inline fn stream_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "stream full or closed"; }
    if rc == 2 { return "end of stream"; }
    return "stream pending";
}

inline fn push_item(st: AsyncStream&, val: i64) -> i64 {
    if st.closed || st.cap < 1 || st.cap > 16 || st.len >= st.cap {
        return 1;
    }
    st.items[(st.tail) & 15] = val;
    st.tail = async_stream_core::next_idx(st.tail, st.cap);
    st.len += 1;
    return 0;
}

inline fn close_stream(st: AsyncStream&) {
    st.closed = true;
}

inline fn next_item(st: AsyncStream&, out_val: i64&) -> i64 {
    out_val = 0;
    if st.len == 0 {
        return if st.closed { 2 } else { 3 };
    }
    out_val = st.items[(st.head) & 15];
    st.head = async_stream_core::next_idx(st.head, st.cap);
    st.len -= 1;
    return 0;
}

inline fn peek_item(st: AsyncStream&, out_val: i64&) -> i64 {
    out_val = 0;
    if st.len == 0 {
        return if st.closed { 2 } else { 3 };
    }
    out_val = st.items[(st.head) & 15];
    return 0;
}

inline fn buffered_len(st: AsyncStream&) -> i64 { return st.len; }
inline fn is_closed(st: AsyncStream&) -> bool { return st.closed; }
inline fn is_eof(st: AsyncStream&) -> bool { return st.closed && st.len == 0; }

inline fn reset(st: AsyncStream&) {
    st.head = 0;
    st.tail = 0;
    st.len = 0;
    st.closed = false;
}
