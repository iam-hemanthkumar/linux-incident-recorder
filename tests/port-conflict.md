# Port Conflict Test

**Break:** Occupied port 8080, then made `test-app` try the same port using a temporary systemd override.

**Expected:** The service fails and a report is created automatically.

**Result:** Passed. The report showed `failed (Result: exit-code)`, `Address already in use` and the process holding port 8080.

**Fix:** Stopped the blocking process, removed the override and restarted the service.
