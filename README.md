# Ops Toolkit (Project P1)

A collection of lightweight operational and system administration scripts for Linux environments.

## Scripts

### `healthcheck.sh`
Performs a quick diagnostic check of system resources and logs.

**What it checks:**
- **Disk Usage:** Displays mounted filesystems (excluding `tmpfs` and `devtmpfs`) and triggers a warning if any partition exceeds **80%** usage.
- **Memory Usage:** Shows RAM and swap statistics (`free -h`).
- **System Load:** Displays current uptime and load averages.
- **Top Processes:** Lists the top 5 CPU-consuming processes.
- **System Logs:** Prints the last 20 lines from the `systemd` journal.

**Exit Codes:**
- `0`: All checked disk partitions are at or below 80% usage.
- `1`: One or more disk partitions exceed 80% usage.

---

## Prerequisites
- Linux environment (Ubuntu, Debian, RHEL, or WSL2)
- `bash` (v4.0+)
- `systemd` / `journalctl` (optional; skipped gracefully if unavailable)

## How to Run

1. **Clone the repository:**
   ```bash
   git clone https://github.com
   cd ops-toolkit
   ```

2. **Make the script executable:**
   ```bash
   chmod +x healthcheck.sh
   ```

3. **Execute the health check:**
   ```bash
   ./healthcheck.sh
   ```

4. **Check the exit status (optional):**
   ```bash
   echo \$?
   ```
