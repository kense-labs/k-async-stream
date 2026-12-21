namespace async_stream_core;
import std;

inline fn next_idx(idx: i64, cap: i64) -> i64 {
    let n = idx + 1;
    return if n >= cap { 0 } else { n };
}
