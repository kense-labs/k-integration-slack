namespace integration_slack;
import std;
import .internal.integration_slack_core;

struct SlackPostResult {
    ok:              bool = false,
    rc:              i64  = 0,
    retry_after_sec: i64  = 0,
    delivered_bytes: i64  = 0,
}

inline fn slack_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_slack_channel_id"; }
    if rc == 2 { return "invalid_message_length"; }
    if rc == 3 { return "slack_rate_limited_429"; }
    if rc == 4 { return "slack_api_error"; }
    return "unknown_slack_error";
}

inline fn post_message(
    channel:     const u8[:],
    text_len:    i64,
    http_status: i64,
    retry_after: i64,
) -> SlackPostResult {
    if !integration_slack_core::valid_channel(channel) {
        return SlackPostResult { ok: false, rc: 1, .. };
    }
    if text_len <= 0 || text_len > 4000 {
        return SlackPostResult { ok: false, rc: 2, .. };
    }
    if http_status == 429 {
        let wait = if retry_after > 0 { retry_after } else { 1 };
        return SlackPostResult { ok: false, rc: 3, retry_after_sec: wait, .. };
    }
    if http_status != 200 {
        return SlackPostResult { ok: false, rc: 4, .. };
    }
    return SlackPostResult { ok: true, rc: 0, retry_after_sec: 0, delivered_bytes: text_len };
}
