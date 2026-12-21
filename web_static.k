namespace web_static;
import std;
import os;
inline fn static_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; } if rc == 400 { return "invalid request path"; } if rc == 403 { return "disallowed asset"; } if rc == 404 { return "not found"; } if rc == 413 { return "asset too large"; } return "asset unavailable";
}
fn resolve_asset(target: const u8[:], prefix: const u8[:], out: u8[>..]&) -> i64 {
    if prefix.len < 1 || prefix[0] != 47 || !ends_with(prefix, "/") || target.len > 8192 || contains(target, 35) { return 400; }
    for b in target { if b <= 32 || b == 127 { return 400; } }
    let path, query, has = split_once(target, 63);
    if !starts_with(path, prefix) || path.len == prefix.len || ends_with(path, "/") { return 404; }
    var buf = str(""); var start = 0; var i = prefix.len;
    while i < path.len {
        var ch = path[i]; i += 1;
        if ch == 47 {
            if buf.len == start { return 400; } buf.push(47); start = buf.len; continue;
        }
        if ch == 37 {
            if i + 2 > path.len { return 400; }
            let high = ascii::hex_value(path[i]); let low = ascii::hex_value(path[i + 1]);
            if high < 0 || low < 0 { return 400; } i += 2; ch = (high * 16 + low) as u8;
        }
        if ch < 32 || ch == 127 || ch == 47 || ch == 92 || ch == 58 || (buf.len == start && ch == 46) { return 403; }
        buf.push(ch); if buf.len - start > 255 || buf.len > 4095 { return 400; }
    }
    out.clear(); out.append(buf); return 0;
}
// Serve from a trusted, stable directory. Metadata checks and open are separate calls.
fn open_asset(root: const u8[:], target: const u8[:], prefix: const u8[:], limit: i64, out: u8[>..]&) -> i64 {
    var relative = str(""); let rc = resolve_asset(target, prefix, relative); if rc != 0 { return rc; }
    if root.len == 0 || contains(root, 0) || limit < 0 || limit > 67108864 || stat_kind(root, false) != 2 { return 500; }
    var path = str(root);
    for part in split(relative, 47) {
        path.push(47); path.append(part);
        let kind = stat_kind(path, false); if kind == 0 { return 404; } if kind != 1 && kind != 2 { return 403; }
    }
    if stat_kind(path, false) != 1 { return 404; }
    let size = stat_size(path, false); if size < 0 { return 500; } if size > limit { return 413; }
    let fd = os_reader::open(path); if fd == 0 { return 500; } defer os_reader::close(fd);
    var buf = str("");
    loop { let n = os_reader::read(fd, buf, 65536); if n < 0 { return 500; } if buf.len > limit { return 413; } if n == 0 { break; } }
    if size != buf.len { return 500; }
    out.clear(); out.append(buf); return 0;
}
