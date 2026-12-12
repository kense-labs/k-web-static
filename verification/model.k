import std;
import web_static from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let parts = ["abc", "x.tgz", "x%20a", "%41", "v1+rc", ".", "..", "%2e%2e", "x%2fy", "%00", "x%5C", "%G1", ""];
    let decoded = ["abc", "x.tgz", "x a", "A", "v1+rc"];
    var n = 0; for i in parts.len { for j in parts.len { for mode in 3 {
        let prefix = if mode == 2 { "/other/" } else { "/static/" }; let target = str(prefix, parts[i], "/", parts[j], if mode == 1 { "?q=a" } else { "" });
        var out = str("old"); let rc = web_static::resolve_asset(target, "/static/", out);
        let ok = i < 5 && j < 5 && mode != 2;
        law(n, ok, rc == 0, if ok { out[..] == str(decoded[i], "/", decoded[j]) } else { out[..] == "old" }); n += 1;
    } } }
}
