<div align="center">

<img src="https://capsule-render.vercel.app/api?type=waving&color=0:0d1117,50:161b22,100:21262d&height=260&section=header&text=SysAdmin-Monitor&fontSize=60&animation=fadeIn&fontColor=58a6ff&fontAlignY=38&desc=Automated%20Linux%20Health%20Telemetry%2C%20Alerting%20and%20Cron%20Backup%20Pipeline&descAlignY=56&descAlign=50&descColor=8b949e" width="100%" />

[![Bash Lint & Backup Verification](https://github.com/SubashSK777/SysAdmin-Monitor/actions/workflows/ci.yml/badge.svg)](https://github.com/SubashSK777/SysAdmin-Monitor/actions/workflows/ci.yml)
[![Bash](https://img.shields.io/badge/GNU%20Bash-Shell%20Script-4EAA25?style=for-the-badge&logo=gnubash&logoColor=white)](https://www.gnu.org/software/bash/)
[![Linux](https://img.shields.io/badge/Linux-Ubuntu%20%7C%20Debian-FCC624?style=for-the-badge&logo=linux&logoColor=black)](https://kernel.org)
[![Cron](https://img.shields.io/badge/Cron-Scheduled%2002:00-181717?style=for-the-badge&logo=clockify&logoColor=white)](https://man7.org/linux/man-pages/man5/crontab.5.html)
[![ShellCheck](https://img.shields.io/badge/ShellCheck-Verified-2EA44F?style=for-the-badge&logo=checkmarx&logoColor=white)](https://www.shellcheck.net/)

<br/>

<p align="center">
  <img src="https://readme-typing-svg.demolab.com?font=Fira+Code&weight=600&size=20&pause=1000&color=58A6FF&center=true&vCenter=true&width=740&lines=Real-time+CPU%2C+RAM+%26+Root+Disk+telemetry+via+awk+%2F+free+%2F+df;Threshold-based+disk+alerting+(%E2%89%A5+80%25+%E2%86%92+%5BWARNING%5D);Automated+compressed+tar.gz+backups+of+critical+configs+%26+data;7-day+rolling+retention+cleanup+using+find+-mtime+%2B7;Verified+in+CI+with+ShellCheck+%26+automated+retention+tests" alt="Typing SVG" />
</p>

</div>

---

## <img src="https://raw.githubusercontent.com/Tarikul-Islam-Anik/Animated-Fluent-Emojis/master/Emojis/Smilies/Star-Struck.png" alt="Star-Struck" width="28" height="28" /> Why SysAdmin-Monitor?

Production Linux servers rarely fail all at once—they degrade silently as **disk space fills up, memory leaks accumulate, or unbacked-up config files vanish**. Relying on manual checks or bloated monitoring agents on lightweight VMs creates unnecessary overhead and blind spots.

Manual server maintenance leaves systems exposed to:
- ❌ **Silent Disk Exhaustion** — Root partitions reach 100% capacity, crashing databases and halting logs before anyone notices.
- ❌ **Unprotected Configs & Data** — Critical files like `.conf` and `.csv` datasets lack scheduled, timestamped backups.
- ❌ **Backup Disk Bloat** — Unmanaged archive folders grow indefinitely until old backups consume all remaining storage.

**SysAdmin-Monitor** solves all three with a single, zero-dependency **POSIX/GNU Bash automation script (`health_backup.sh`)** scheduled via **Cron**—capturing system telemetry, checking disk thresholds, generating compressed `.tar.gz` archives, and pruning backups older than 7 days.

<br/>

## <img src="https://raw.githubusercontent.com/Tarikul-Islam-Anik/Animated-Fluent-Emojis/master/Emojis/Travel%20and%20places/High%20Voltage.png" width="28"/> Core Automation Features

- <img src="https://raw.githubusercontent.com/Tarikul-Islam-Anik/Animated-Fluent-Emojis/master/Emojis/Objects/Desktop%20Computer.png" width="20"/> **System Health Telemetry** — Extracts CPU load averages (`uptime`), RAM utilization in `%` and `MB` (`free -m`), and root filesystem usage (`df -h /`) using `awk` and `tr`.
- <img src="https://raw.githubusercontent.com/Tarikul-Islam-Anik/Animated-Fluent-Emojis/master/Emojis/Symbols/Warning.png" width="20"/> **Configurable Threshold Alerting** — Evaluates root disk usage against `THRESHOLD` (default `80%`), logging `[OK]` or `[WARNING]` banners for downstream log-alerting pipelines.
- <img src="https://raw.githubusercontent.com/Tarikul-Islam-Anik/Animated-Fluent-Emojis/master/Emojis/Objects/Package.png" width="20"/> **Timestamped `tar.gz` Backups** — Compresses `target_data/` into `backups/backup_YYYY-MM-DD_HH-MM-SS.tar.gz` with explicit exit-code verification (`[SUCCESS]` / `[ERROR]`).
- <img src="https://raw.githubusercontent.com/Tarikul-Islam-Anik/Animated-Fluent-Emojis/master/Emojis/Objects/Broom.png" width="20"/> **7-Day Rolling Retention Cleanup** — Purges archives older than 7 days (`find ... -name "*.tar.gz" -mtime +7 -print -delete`) and logs the exact deleted count.
- <img src="https://raw.githubusercontent.com/Tarikul-Islam-Anik/Animated-Fluent-Emojis/master/Emojis/Objects/Watch.png" width="20"/> **Unattended Cron Scheduling** — Designed for non-interactive daily execution at `02:00 AM` (`0 2 * * *`), resolving paths dynamically from the script location (`SCRIPT_DIR`).
- <img src="https://raw.githubusercontent.com/Tarikul-Islam-Anik/Animated-Fluent-Emojis/master/Emojis/Objects/Shield.png" width="20"/> **CI-Verified with ShellCheck** — GitHub Actions validates syntax, static lint rules, archive integrity, and `-mtime +7` retention behavior on every push.

<br/>

## <img src="https://raw.githubusercontent.com/Tarikul-Islam-Anik/Animated-Fluent-Emojis/master/Emojis/Objects/Gear.png" width="28"/> Execution & Cron Pipeline Architecture

```
Cron Daemon (0 2 * * * — Daily at 02:00 AM)
                  │
                  ▼
┌─────────────────────────────────────────────────────────────┐
│  1. Configuration & Directory Initialization                │
│     • Resolves BASE_DIR, SOURCE_DIR, BACKUP_DIR, LOG_FILE   │
│     • Ensures logs/ and backups/ directories exist          │
└─────────────────────────────┬───────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│  2. Telemetry Collection (uptime, free -m, df -h /)         │
│     • CPU Load Average  ──► parsed via awk & xargs          │
│     • RAM Utilization   ──► percentage + used/total MB      │
│     • Root Disk Usage   ──► numeric % compared vs THRESHOLD │
└─────────────────────────────┬───────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│  3. Threshold Evaluation (DISK_USAGE >= 80%)                │
│     • True  ──► [WARNING] Disk usage reached/exceeded 80%   │
│     • False ──► [OK] Disk usage within safe limits          │
└─────────────────────────────┬───────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│  4. Archive Creation & Retention Cleanup                    │
│     • tar -czf backups/backup_<TIMESTAMP>.tar.gz            │
│     • find backups/ -name "*.tar.gz" -mtime +7 -delete      │
│     • Appends full audit trail to logs/system.log           │
└─────────────────────────────────────────────────────────────┘
```

<br/>

## <img src="https://raw.githubusercontent.com/Tarikul-Islam-Anik/Animated-Fluent-Emojis/master/Emojis/Objects/Bar%20Chart.png" width="28"/> Manual Ops vs. SysAdmin-Monitor

<table width="100%">
<tr>
<th width="50%" align="center">❌ Manual Server Administration</th>
<th width="50%" align="center">✅ SysAdmin-Monitor</th>
</tr>
<tr>
<td>

- Ad-hoc `df -h` / `free -m` checks only after outages occur
- Uncompressed or overwritten backups with no timestamps
- Old archives accumulate until the disk hits 100%
- Unlinted shell scripts with fragile relative paths under `cron`

</td>
<td>

- Scheduled daily telemetry & structured audit trail in `logs/system.log`
- Timestamped `backup_YYYY-MM-DD_HH-MM-SS.tar.gz` archives
- Automated 7-day retention pruning (`-mtime +7`)
- ShellCheck-clean script with `SCRIPT_DIR` resolution & CI tests

</td>
</tr>
</table>

<br/>

## <img src="https://raw.githubusercontent.com/Tarikul-Islam-Anik/Animated-Fluent-Emojis/master/Emojis/Objects/File%20Folder.png" width="28"/> Project Structure

```
SysAdmin-Monitor/
│
├── .github/
│   └── workflows/
│       └── ci.yml           # ⚙️  GitHub Actions: ShellCheck + Backup & Retention Tests
│
├── target_data/
│   ├── app.conf             # 🔧 Sample production database configuration
│   └── data.csv             # 📊 Sample application dataset
│
├── health_backup.sh         # 🛡️  Executable (755) Bash telemetry, backup & cleanup script
├── .gitattributes           # 📄 Enforces LF line endings for Bash & YAML files
├── .gitignore               # 🙈 Excludes generated logs/ and backups/*.tar.gz artifacts
└── README.md
```

<br/>

## <img src="https://raw.githubusercontent.com/Tarikul-Islam-Anik/Animated-Fluent-Emojis/master/Emojis/Travel%20and%20places/Rocket.png" width="28"/> Quickstart & Verification

### <img src="https://raw.githubusercontent.com/Tarikul-Islam-Anik/Animated-Fluent-Emojis/master/Emojis/Objects/Clipboard.png" width="22"/> Prerequisites
- Any **Linux** environment (Ubuntu, Debian, Kali, WSL2, or Docker `ubuntu:24.04`) with `bash`, `tar`, `find`, `awk`, and `cron`

---

### 1. Clone, Set Permissions & Run

```bash
# 1. Clone the repository
git clone https://github.com/SubashSK777/SysAdmin-Monitor.git
cd SysAdmin-Monitor

# 2. Ensure executable permissions (rwxr-xr-x)
chmod 755 health_backup.sh

# 3. Execute telemetry & backup run
./health_backup.sh

# 4. Inspect log output & verify archive contents
cat logs/system.log
tar -tzf backups/backup_*.tar.gz
```

---

### 2. Test 7-Day Retention & Threshold Alerting

```bash
# Simulate an archive older than 7 days and verify cleanup
touch -d "10 days ago" backups/backup_old_test.tar.gz
./health_backup.sh
tail -n 6 logs/system.log

# Optional: Test disk warning trigger by overriding THRESHOLD
THRESHOLD=1 ./health_backup.sh
```

---

### 3. Schedule Unattended Daily Execution with Cron

```bash
# Register daily 2:00 AM job non-interactively
(crontab -l 2>/dev/null; echo "0 2 * * * $PWD/health_backup.sh") | crontab -

# Verify registered cron entry
crontab -l
```

<br/>

## <img src="https://raw.githubusercontent.com/Tarikul-Islam-Anik/Animated-Fluent-Emojis/master/Emojis/Objects/Memo.png" width="28"/> Sample Telemetry Log Output (`logs/system.log`)

```text
==========================================
[2026-12-02_17-43-12] Starting System Health & Backup
CPU Load Average : 0.14, 0.11, 0.09
RAM Utilization  : 12.4% (984MB/7935MB)
Root Disk Usage  : 18%
[OK] Disk usage is within safe limits (less than 80%).
[SUCCESS] Backup created at: /root/sysadmin-monitor/backups/backup_2026-12-02_17-43-12.tar.gz
[CLEANUP] Removed 1 archive(s) older than 7 days.
```

<br/>

## <img src="https://raw.githubusercontent.com/Tarikul-Islam-Anik/Animated-Fluent-Emojis/master/Emojis/Objects/Light%20Bulb.png" width="28"/> DevOps & Linux Interview Talking Points

- **Why resolve `SCRIPT_DIR` instead of using relative `./` paths?** `cron` executes jobs with a minimal environment and typically sets the working directory to `$HOME`, not the repository folder. Resolving `$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)` ensures the script finds `target_data/`, `backups/`, and `logs/` reliably under `cron`.
- **Why `-C "$SOURCE_DIR" .` in `tar -czf`?** Using `-C` changes into the target directory before archiving `.` so the `.tar.gz` stores clean relative paths (`./app.conf`, `./data.csv`) instead of recreating absolute host paths on restore.
- **Why `-mtime +7` in `find`?** In GNU `find`, `-mtime +7` matches files last modified strictly more than `7 * 24` hours ago (`8+` days), ensuring a full 7-day retention window before deletion.
- **Why test exit status directly (`if tar -czf ...; then`)?** Checking command success directly avoids fragile `$?` checks (ShellCheck `SC2181`) and guarantees immediate failure logging if disk space or permissions break archiving.

<br/>

## <img src="https://raw.githubusercontent.com/Tarikul-Islam-Anik/Animated-Fluent-Emojis/master/Emojis/Hand%20gestures/Handshake.png" width="28"/> Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the Project
2. Create your Feature Branch (`git checkout -b feature/AmazingFeature`)
3. Commit your Changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the Branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

<br/>

<div align="center">

<img src="https://raw.githubusercontent.com/Tarikul-Islam-Anik/Animated-Fluent-Emojis/master/Emojis/Objects/Shield.png" width="50" alt="Shield"/>

### Built for Linux System Reliability, Automated Backups & Cron Operations

<img src="https://capsule-render.vercel.app/api?type=waving&color=0:0d1117,50:161b22,100:21262d&height=100&section=footer" width="100%"/>

</div>
