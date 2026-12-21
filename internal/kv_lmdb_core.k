namespace kv_lmdb_core;

import std;

inline fn valid_tx(snap_tx: i64, latest_tx: i64) -> bool {
    return snap_tx >= 1 && snap_tx <= latest_tx;
}
