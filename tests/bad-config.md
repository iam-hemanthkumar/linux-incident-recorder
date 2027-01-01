# Bad Configuration Test

**Break:** Set `INTERVAL=abc` for `test-app` using a temporary systemd override.

**Expected:** The service fails and a report is created automatically.

**Result:** Passed. The service showed `failed (Result: exit-code)`, and the report recorded `sleep: invalid time interval 'abc'`.

**Fix:** Removed the override, reloaded systemd and restarted the service.
