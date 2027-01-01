# Linux Incident Recorder

A Bash and systemd tool that automatically captures diagnostic evidence when a Linux service fails.

## Why
After a service fails, useful evidence is spread across several places and can be lost. This tool collects it into one timestamped report, without anyone having to run commands by hand.

## How It Works
```text
Service fails
   ↓
systemd OnFailure=
   ↓
collector@<service>.service
   ↓
src/collector.sh <service>
   ↓
reports/<service>_<date>_<time>.txt
```

## What It Collects
| Section | Source |
|---|---|
| Service status | `systemctl status` |
| Last 20 log lines | `journalctl` |
| Memory | `free -h` |
| Disk space and inodes | `df -h`, `df -i` |
| Listening ports | `ss -tulpn` |
| Top processes by memory | `ps aux` |

## Project Structure
```text
├── src/
│   ├── collector.sh          # collects the evidence
│   └── test-app.sh           # test application to break on purpose
├── systemd/
│   ├── test-app.service      # runs the test application
│   └── collector@.service    # template that runs the collector
├── samples/
│   └── sample-report.txt     # cleaned example report
├── .gitignore
└── README.md
```

## Requirements
- Linux with systemd (developed on Ubuntu)
- Bash and `sudo` access
- A user allowed to read the system journal

## Setup
1. Clone the repository:
   ```bash
   git clone https://github.com/iam-hemanthkumar/linux-incident-recorder.git
   cd linux-incident-recorder
   ```
2. In both files in `systemd/`, change `User=` and the `ExecStart=` path to match your system.
3. Install:
   ```bash
   chmod +x src/*.sh
   sudo cp systemd/*.service /etc/systemd/system/
   sudo systemctl daemon-reload
   ```

## Usage
Start the test service, then force it to fail:
```bash
sudo systemctl start test-app
sudo systemctl kill -s SIGKILL test-app
ls -l reports/
```

To run the collector by hand:
```bash
bash src/collector.sh test-app
```

To monitor another service, add this under its `[Unit]` section, then reload systemd:
```ini
OnFailure=collector@%N.service
```

## Sample Report
See [samples/sample-report.txt](samples/sample-report.txt).

## Security
- New reports are readable only by their owner
- Values after `password=`, `token=` and `secret=` are redacted
- `reports/` is excluded from Git
- Review any report before sharing it

## Limitations
- Reacts to service failures, not high resource usage
- The snapshot is taken just after the failure
- Redaction does not catch every form of secret
- Process names for other users' ports may be missing


## Author
**Marada Hemanth Kumar** · [GitHub](https://github.com/iam-hemanthkumar)
