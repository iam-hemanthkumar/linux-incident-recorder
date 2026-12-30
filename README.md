# Linux Incident Recorder

Captures diagnostic evidence automatically when a Linux service fails.

> **Status:** Work in progress

## Why
After a service fails, useful evidence is scattered and can be lost. This tool gathers it into one timestamped report.

## Planned Features
- [ ] Trigger on service failure using systemd
- [ ] Collect logs, memory, disk, network and process details
- [ ] Redact secrets and restrict report access
- [ ] Test port conflict and bad configuration failures

## Tech Stack
Linux · Bash · systemd

## Author
M.Hemanth Kumar
