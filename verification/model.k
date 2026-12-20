import std;
import integration_slack from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let chs = ["C1234", "X1234"];
    let lens = [0, 100, 4000, 4001];
    let sts = [200, 429];
    for ci in 2 {
        for li in 4 {
            for si in 2 {
                let r = integration_slack::post_message(chs[ci], lens[li], sts[si], 9);
                let exp = ci == 0 && lens[li] >= 1 && lens[li] <= 4000 && sts[si] == 200;
                let post = if exp {
                    r.rc == 0 && r.delivered_bytes == lens[li] && r.retry_after_sec == 0
                } else if ci == 0 && lens[li] >= 1 && lens[li] <= 4000 && sts[si] == 429 {
                    r.rc == 3 && r.retry_after_sec == 9
                } else {
                    r.rc != 0
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
