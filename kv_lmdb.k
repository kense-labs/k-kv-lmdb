namespace kv_lmdb;

import std;
import .internal.kv_lmdb_core;

struct MvccEnv {
    latest_tx: i64     = 0,
    count:     i64     = 0,
    key:       i64[64] = [0; 64],
    val:       i64[64] = [0; 64],
    txid:      i64[64] = [0; 64],
}

struct ReadResult {
    ok:         bool = false,
    rc:         i64  = 0,
    value:      i64  = 0,
    version_tx: i64  = 0,
}

fn lmdb_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid snapshot transaction id"; }
    return "key not visible in snapshot";
}

fn commit_put(db: MvccEnv&, k: i64, v: i64) -> i64 {
    if db.count >= 64 || k <= 0 { return 0; }
    db.latest_tx += 1;
    let i = db.count;
    db.key[(i) & 63] = k;
    db.val[(i) & 63] = v;
    db.txid[(i) & 63] = db.latest_tx;
    db.count = i + 1;
    return db.latest_tx;
}

fn read_tx(db: MvccEnv&, snap_tx: i64, k: i64) -> ReadResult {
    if !kv_lmdb_core::valid_tx(snap_tx, db.latest_tx) || k <= 0 {
        return ReadResult { ok: false, rc: 1, value: 0, version_tx: 0 };
    }
    var best_tx:  i64 = 0;
    var best_val: i64 = 0;
    for i in 0..db.count {
        if db.key[i] == k && db.txid[i] <= snap_tx {
            if db.txid[(i) & 63] >= best_tx {
                best_tx = db.txid[(i) & 63];
                best_val = db.val[(i) & 63];
            }
        }
    }
    if best_tx == 0 {
        return ReadResult { ok: false, rc: 2, value: 0, version_tx: 0 };
    }
    return ReadResult { ok: true, rc: 0, value: best_val, version_tx: best_tx };
}
