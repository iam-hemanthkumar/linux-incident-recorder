# Linux Incident Recorder

A Bash and systemd tool that automatically captures diagnostic evidence when a Linux service fails.

## Why
After a service fails, useful evidence is spread across several places and can be lost. This tool collects it into one timestamped report.

## How It Works
```text
Service fails → OnFailure= → collector@<service> → collector.sh → report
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
│   ├── collector.sh
│   └── test-app.sh
├── systemd/
│   ├── collector@.service
│   └── test-app.service
├── tests/
│   ├── bad-config.md
│   └── port-conflict.md
├── samples/
│   └── sample-report.txt
└── README.md
```

## Requirements
Ubuntu or another Linux with systemd, Bash and `sudo` access.

## Setup
```bash
git clone https://github.com/iam-hemanthkumar/linux-incident-recorder.git
cd linux-incident-recorder
```
Change `User=` and `ExecStart=` in `systemd/*.service` to match your system, then:
```bash
chmod +x src/*.sh
sudo cp systemd/*.service /etc/systemd/system/
sudo systemctl daemon-reload
```

## Usage
```bash
sudo systemctl start test-app
sudo systemctl kill -s SIGKILL test-app
ls -l reports/
```

## Tested Failures
- Process killed (see the [sample report](samples/sample-report.txt))
- [Bad configuration](tests/bad-config.md)
- [Port conflict](tests/port-conflict.md)

## Security
- New reports are readable only by their owner
- Values after `password=`, `token=` and `secret=` are redacted
- `reports/` is excluded from Git
- Review any report before sharing it

## Limitations
- Reacts to service failures, not high resource usage
- The snapshot is taken just after the failure
- Redaction does not catch every form of secret

## Author
**Marada Hemanth Kumar** · [GitHub](https://github.com/iam-hemanthkumar)
