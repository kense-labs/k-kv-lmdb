import std;
import kv_lmdb from "..";

fn main() {
    var db = kv_lmdb::MvccEnv { .. };
    let t1 = kv_lmdb::commit_put(db, 1, 100);
    let t2 = kv_lmdb::commit_put(db, 1, 200);
    assert(t1 == 1 && t2 == 2);

    let r1 = kv_lmdb::read_tx(db, t1, 1);
    let r2 = kv_lmdb::read_tx(db, t2, 1);
    assert(r1.ok && r1.value == 100 && r1.version_tx == 1);
    assert(r2.ok && r2.value == 200 && r2.version_tx == 2);

    let bad = kv_lmdb::read_tx(db, 9, 1);
    assert(!bad.ok && bad.rc == 1);
    assert(kv_lmdb::lmdb_diagnostic(bad.rc) == "invalid snapshot transaction id");

    var db2 = kv_lmdb::MvccEnv { .. };
    let t3 = kv_lmdb::commit_put(db2, 5, 55);
    assert(kv_lmdb::read_tx(db2, t3, 5).value == 55 && kv_lmdb::read_tx(db, t1, 1).value == 100);
    // diagnostic coverage
    assert(kv_lmdb::lmdb_diagnostic(0) == "ok");
    assert(kv_lmdb::lmdb_diagnostic(1) == "invalid snapshot transaction id");
    assert(kv_lmdb::lmdb_diagnostic(99) == "key not visible in snapshot");
    assert(kv_lmdb::lmdb_diagnostic(-1) == "key not visible in snapshot");
    // edge coverage
    let miss = kv_lmdb::read_tx(db, t1, 99);
    assert(!miss.ok && miss.rc == 2);
    print("E2E OK");
}
