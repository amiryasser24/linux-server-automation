# Automated Linux Server Administration on AWS

A hands-on project that builds and manages a Linux server on AWS from scratch. The server hosts an internal website. The repeated work (users, monitoring, backup, log cleanup) is automated with Bash scripts and scheduled with cron.

## Environment

- Cloud: AWS EC2, Amazon Linux 2023
- Extra EBS volume (10 GB) for company data, managed with LVM
- Extra EBS volume (20 GB) for backups, kept off the system disk
- Web server: Nginx
- Security group: only SSH and HTTP are open

## What was built

**Manual work**

- LVM: Physical Volume, Volume Group and Logical Volume, XFS filesystem, permanent mount on `/data`, and online extension of the volume (see [docs/lvm-setup.md](docs/lvm-setup.md))
- Two groups (`devops`, `developers`) with users and folder permissions
- Nginx serving an internal page stored on the LVM volume

**Security**

- SSH key login only, password login disabled
- Direct root login disabled
- SELinux in Enforcing mode, with the correct context on the website folder so Nginx can read it
- Security group limited to the required ports

**Automation**

- Bash scripts for users, monitoring, backup and log cleanup
- Cron jobs to run them on a schedule

## Repository structure

```
linux-server-automation/
├── README.md
├── config/
│   └── users.yaml
├── scripts/
│   ├── create_users.sh
│   ├── system_monitor.sh
│   ├── disk_monitor.sh
│   ├── service_monitor.sh
│   ├── backup.sh
│   └── log_cleanup.sh
├── cron/
│   └── crontab.txt
└── docs/
    ├── lvm-setup.md
    └── screenshots/
```

## Scripts

| Script | What it does |
|--------|--------------|
| `create_users.sh` | Reads `config/users.yaml` with `yq` and creates the groups and users. It sets a random temporary password and forces a change at first login. It checks first whether a group or user exists, so it can run more than once without errors. |
| `system_monitor.sh` | Collects CPU, memory and disk usage, uptime and load average, and writes them to a log with date and time. |
| `disk_monitor.sh` | Checks every filesystem and logs a warning at 80% or more. If `/data` reaches the limit, it extends the LVM volume by 1 GB while the server keeps running. |
| `service_monitor.sh` | Checks that Nginx is running. If it is stopped, it tries to start it up to 3 times and logs each result. |
| `backup.sh` | Checks that the backup disk is mounted, then archives the website, the Nginx config, `sshd_config` and `fstab` with `tar`. The date is part of the file name. It keeps the last 7 backups. |
| `log_cleanup.sh` | Compresses each monitoring log into a dated `.gz` file, empties the original, and deletes compressed copies older than 30 days. |

## Schedule

The jobs run from the root crontab. The full file is in [cron/crontab.txt](cron/crontab.txt).

| Job | Schedule |
|-----|----------|
| System monitoring | Every 5 minutes |
| Service monitoring | Every 5 minutes |
| Disk monitoring | Every 10 minutes |
| Backup | Daily at 02:00 |
| Log cleanup | Weekly, Sunday at 03:00 |

Times follow the server clock (UTC).

## Backup and restore

Backups are saved on the separate backup disk mounted on `/backup`. The restore was tested by extracting an archive into a temporary folder and comparing the files with the originals using `diff`. No differences were found.

## Security notes

- No passwords or SSH keys are stored in this repository.
- `.gitignore` blocks key files (`.pem`, `.key`, SSH keys), `.env` files, logs and compressed archives.
- Temporary user passwords are generated at run time and are never written in a file.

## Usage

The scripts need root access because they write to `/var/log` and manage services and LVM.

```
sudo ./scripts/system_monitor.sh
```

Runs one script by hand. Test each script manually before adding it to cron.

`yq` must be installed to run `create_users.sh`.

## Screenshots

### LVM

The full steps are in [docs/lvm-setup.md](docs/lvm-setup.md).

![PV, VG and LV created](docs/screenshots/lvm-01-pv-vg-lv.png)

![Filesystem mounted on /data](docs/screenshots/lvm-02-mounted.png)

![fstab entry and mount test](docs/screenshots/lvm-03-fstab.png)

![Logical Volume extended](docs/screenshots/lvm-04-extended.png)

### Security

SSH uses keys only, with password login and direct root login disabled:

![SSH hardening](docs/screenshots/ssh-01-hardening.png)

SELinux is in Enforcing mode, and the website folder has the correct context so Nginx can read it:

![SELinux enforcing](docs/screenshots/selinux-01-enforcing.png)

The security group allows only SSH (22) and HTTP (80), and both rules are limited to a single IP address:

![Security group](docs/screenshots/security-01-security-group.png)

### Groups, users and Nginx

Groups and department folders. The `s` in the permissions is the setgid bit:

![Groups and permissions](docs/screenshots/users-01-groups-permissions.png)

Users and groups defined in `config/users.yaml`. The file has no passwords:

![users.yaml](docs/screenshots/users-02-yaml.png)

Nginx serving the internal page from the LVM volume:

![Nginx running](docs/screenshots/nginx-01-running.png)

### Monitoring

Logs written by the monitoring scripts, which run from cron:

![Monitoring logs](docs/screenshots/monitoring-01-logs.png)

### Backup, restore and log cleanup

Daily backups on the separate backup disk, created by cron at 02:00:

![Backup archives](docs/screenshots/backup-01-archives.png)

Restore test: an archive was extracted and compared with the original files:

![Restore test](docs/screenshots/backup-02-restore.png)

Log cleanup: compressed copies of the logs and the cleanup log:

![Log cleanup](docs/screenshots/cleanup-01-archives.png)

### Cron

The root crontab with all scheduled jobs:

![Crontab](docs/screenshots/cron-01-crontab.png)
