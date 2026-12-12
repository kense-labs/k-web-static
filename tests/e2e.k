import std;
import web_static from "..";
import os;
fn main() {
    let dir = str("assets-", random_seed()); assert(make_dir(dir)); defer delete_dir(dir);
    let sub = str(dir, "/charts"); assert(make_dir(sub)); defer delete_dir(sub);
    let path = str(sub, "/demo 1.tgz"); assert(write_file(path, "a\0b")); defer delete_file(path);
    let alias = str(sub, "/alias"); assert(symlink("demo 1.tgz", alias)); defer delete_file(alias);
    let prefix = "/static/"; let target = "/static/charts/demo%201.tgz?version=2";
    var out = str(""); assert(web_static::open_asset(dir, target, prefix, 3, out) == 0 && out[..] == "a\0b");
    assert(web_static::open_asset(dir, target, prefix, 2, out) == 413);
    assert(web_static::open_asset(dir, "/static/charts/alias", prefix, 4, out) == 403);
    assert(web_static::open_asset(dir, "/static/%2E%2e/x", prefix, 3, out) == 403);
    assert(web_static::open_asset(dir, "/static/charts/", prefix, 3, out) == 404 && out[..] == "a\0b");
    assert(write_file(path, "") && web_static::open_asset(dir, target, prefix, 0, out) == 0 && out.len == 0);
    print("E2E OK");
}
