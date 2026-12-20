import std;
import integration_slack from "..";

fn main() {
    // 01: valid channel post at exact 4000-byte limit
    let r = integration_slack::post_message("C01AB23CD", 4000, 200, 0);
    assert(r.ok && r.delivered_bytes == 4000 && r.retry_after_sec == 0);

    // 02: diagnostics for 429 rate limit, >4000 length, bad channel
    let e1 = integration_slack::post_message("C01AB23CD", 100, 429, 30);
    assert(!e1.ok && e1.rc == 3 && e1.retry_after_sec == 30 && integration_slack::slack_diagnostic(e1.rc) == "slack_rate_limited_429");
    let e2 = integration_slack::post_message("C01AB23CD", 4001, 200, 0);
    assert(!e2.ok && e2.rc == 2 && integration_slack::slack_diagnostic(e2.rc) == "invalid_message_length");
    let e3 = integration_slack::post_message("X123", 10, 200, 0);
    assert(!e3.ok && e3.rc == 1 && integration_slack::slack_diagnostic(e3.rc) == "invalid_slack_channel_id");

    // 03: DM channel D... succeeds
    let r2 = integration_slack::post_message("D998877", 12, 200, 0);
    assert(r2.ok && r2.delivered_bytes == 12);
    // diagnostic coverage
    assert(integration_slack::slack_diagnostic(0) == "ok");
    assert(integration_slack::slack_diagnostic(1) == "invalid_slack_channel_id");
    assert(integration_slack::slack_diagnostic(2) == "invalid_message_length");
    assert(integration_slack::slack_diagnostic(3) == "slack_rate_limited_429");
    assert(integration_slack::slack_diagnostic(4) == "slack_api_error");
    assert(integration_slack::slack_diagnostic(99) == "unknown_slack_error");
    assert(integration_slack::slack_diagnostic(-1) == "unknown_slack_error");
    // edge coverage
    let e4 = integration_slack::post_message("C01AB23CD", 100, 500, 0);
    assert(!e4.ok && e4.rc == 4 && integration_slack::slack_diagnostic(e4.rc) == "slack_api_error");
    print("E2E OK");
}
