namespace integration_slack_core;
import std;

inline fn valid_channel(ch: const u8[:]) -> bool {
    if ch.len < 4 || ch.len > 16 { return false; }
    let p = ch[0];
    if p != 67 && p != 71 && p != 68 { return false; } // C, G, D
    for i in 1..ch.len {
        let c = ch[i];
        let ok = (c >= 65 && c <= 90) || (c >= 48 && c <= 57);
        if !ok { return false; }
    }
    return true;
}
