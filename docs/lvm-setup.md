# LVM Setup

This document shows how the company data volume was built with LVM on the EC2 server. There is no script for this part. Every command was run by hand and is documented here with screenshots.

## Overview

| Item | Value |
|------|-------|
| Server | EC2 running Amazon Linux 2023 |
| Disk | Extra 10 GB EBS volume (`/dev/nvme3n1`) |
| Volume Group | `vg_data` |
| Logical Volume | `lv_data` |
| Filesystem | XFS |
| Mount point | `/data` |

## 1. Check the disk

```
lsblk
```

Lists all disks. The new 10 GB disk shows up with no partitions and no mount point.

## 2. Create the Physical Volume

```
sudo pvcreate /dev/nvme3n1
sudo pvs
```

`pvcreate` prepares the disk for LVM. `pvs` confirms it.

## 3. Create the Volume Group

```
sudo vgcreate vg_data /dev/nvme3n1
sudo vgs
```

The Volume Group `vg_data` is a pool of space built from the Physical Volume.

## 4. Create the Logical Volume

```
sudo lvcreate -L 6G -n lv_data vg_data
sudo lvs
```

This takes 6 GB from the pool and names it `lv_data`. The rest of the space is kept free so the volume can grow later.

![PV, VG and LV created](screenshots/lvm-01-pv-vg-lv.png)

## 5. Create the filesystem and mount it

```
sudo mkfs.xfs /dev/vg_data/lv_data
sudo mkdir /data
sudo mount /dev/vg_data/lv_data /data
lsblk -f
```

The volume is formatted as XFS and mounted on `/data`.

![Filesystem mounted on /data](screenshots/lvm-02-mounted.png)

## 6. Make the mount permanent

Get the UUID of the volume:

```
sudo blkid /dev/vg_data/lv_data
```

Add this line to `/etc/fstab`, using the real UUID:

```
UUID=<uuid-from-blkid>  /data  xfs  defaults,nofail  0  0
```

Test the entry without rebooting:

```
sudo umount /data
sudo mount -a
df -h /data
```

If `/data` comes back mounted, the entry is correct. A mistake in `fstab` shows up here instead of at the next boot. `nofail` lets the server boot even if this disk is missing.

![fstab entry and mount test](screenshots/lvm-03-fstab.png)

## 7. Extend the Logical Volume while it is mounted

```
sudo lvextend -L +2G /dev/vg_data/lv_data
sudo xfs_growfs /data
sudo lvs
df -h /data
```

`lvextend` makes the volume bigger. `xfs_growfs` grows the XFS filesystem to use the new space. Nothing is unmounted and the server keeps running.

The `-r` option does both steps in one command:

```
sudo lvextend -r -L +1G /dev/vg_data/lv_data
```

This is the form used by `scripts/disk_monitor.sh` for automatic extension.

![Logical Volume extended](screenshots/lvm-04-extended.png)

## Current state

`lv_data` is now 9 GB:

- 6 GB when it was created
- +2 GB extended by hand
- +1 GB extended automatically by `disk_monitor.sh`

About 1 GB is still free in `vg_data`.

XFS filesystems can grow but cannot shrink.


