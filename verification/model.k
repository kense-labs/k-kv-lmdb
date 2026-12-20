import std;
import kv_lmdb from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var db = kv_lmdb::MvccEnv { .. };
    kv_lmdb::commit_put(db, 1, 10); // tx 1
    kv_lmdb::commit_put(db, 2, 20); // tx 2
    kv_lmdb::commit_put(db, 1, 30); // tx 3
    var idx: i64 = 0;
    for tx in 0..5 {
        for k in 0..4 {
            var exp = false;
            var wv: i64 = 0;
            var wt: i64 = 0;
            if tx >= 1 && tx <= 3 {
                if k == 1 && tx < 3 { exp = true; wv = 10; wt = 1; }
                else if k == 1 && tx == 3 { exp = true; wv = 30; wt = 3; }
                else if k == 2 && tx >= 2 { exp = true; wv = 20; wt = 2; }
            }
            let r = kv_lmdb::read_tx(db, tx, k);
            let post = if exp { r.rc == 0 && r.value == wv && r.version_tx == wt } else { r.rc > 0 && r.version_tx == 0 };
            law(idx, exp, r.ok, post);
            idx += 1;
        }
    }
}
