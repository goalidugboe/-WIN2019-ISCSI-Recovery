# Windows Server 2019 Bootable Recovery ISO with iSCSI Support

Build a custom WinRE/WinPE recovery ISO for Windows Server 2019 that includes the
**iSCSI Initiator**, so you can perform bare-metal restores from a Windows Server
Backup stored on an iSCSI target/LUN. The stock Server 2019 recovery environment
does not include iSCSI support out of the box — this guide patches it in.

> Originally written and tested February 2026.

## Contents

- [Prerequisites](#prerequisites)
- [Overview](#overview)
- [Step 1 — Prepare Local Folders](#step-1--prepare-local-folders)
- [Step 2 — Extract winre.wim from Install Media](#step-2--extract-winrewim-from-install-media)
- [Step 3 — Copy iSCSI Files from Install Media](#step-3--copy-iscsi-files-from-install-media)
- [Step 4 — Network + iSCSI Init Script](#step-4--network--iscsi-init-script)
- [Step 5 — Copy Required Packages from the ADK](#step-5--copy-required-packages-from-the-adk)
- [Step 6 — Patch winre.wim](#step-6--patch-winrewim)
- [Step 7–9 — Build the Bootable ISO](#step-79--build-the-bootable-iso)
- [Troubleshooting](#troubleshooting)
- [Repo Contents](#repo-contents)

## Prerequisites

| Requirement | Notes |
|---|---|
| Windows 10/11 machine | With local admin rights |
| Windows Server 2019 ISO | Can be mounted or extracted |
| Windows ADK 1809 + WinPE add-on | Download from the [Microsoft archive](https://learn.microsoft.com/en-us/windows-hardware/get-started/adk-install) if no longer on the current page |
| ~15 GB free space | On `C:\` |
| A working iSCSI target | Must already contain a valid Windows Server Backup |

## Overview

At a high level, the process is:

1. Pull the recovery image (`winre.wim`) out of the Server 2019 install media.
2. Pull the iSCSI driver/binaries out of the same install media.
3. Inject those files + required WinPE optional components into `winre.wim` via DISM.
4. Repackage the patched image as `boot.wim` inside a fresh WinPE folder structure.
5. Burn it all into a bootable, BIOS+UEFI ISO with `oscdimg`.

## Step 1 — Prepare Local Folders

Create this exact structure on `C:\`:

```
C:\iSCSI_WinRE_2019\
├── 2019_iscsifiles\
│   └── Drivers\
├── en-us\
├── 2019_packages\
│   └── en-us\
├── netcmds\
├── Orig2019winre\
├── Updated2019winre\
└── TempMount\
```

## Step 2 — Extract winre.wim from Install Media

Mount the Server 2019 ISO, then run [`scripts/01-extract-winre.cmd`](scripts/01-extract-winre.cmd)
as Administrator (edit the `D:` drive letter first if your ISO mounts elsewhere).

This mounts `install.wim` (index 1), copies `winre.wim` to two locations —
`Orig2019winre` (untouched backup) and `Updated2019winre` (the copy you'll
modify) — then unmounts and discards changes so the original media stays clean.

You can unmount `install.wim` after this step to free resources, or leave it
mounted and unmount it at the end of Step 3 — either works.

## Step 3 — Copy iSCSI Files from Install Media

While `install.wim` is still mounted (or remount it):

| From | Copy | To |
|---|---|---|
| `D:\mount\Windows\System32\` | all files starting with `iscsi*` | `C:\iSCSI_WinRE_2019\2019_iscsifiles\` |
| `D:\mount\Windows\System32\Drivers\` | `msiscsi.sys` | `C:\iSCSI_WinRE_2019\2019_iscsifiles\Drivers\` |

> **Note:** There are no iSCSI files in the `en-us` folder for Server 2019 — skip it.

## Step 4 — Network + iSCSI Init Script

[`scripts/netdhcp.cmd`](scripts/netdhcp.cmd) enables WinPE networking, brings up
the network interface, and starts the Microsoft iSCSI Initiator service inside
the recovery environment. Save it to `C:\iSCSI_WinRE_2019\netcmds\`.

```bat
netcfg -winpe
wpeutil InitializeNetwork
net start msiscsi
```

During testing, the graphical iSCSI Initiator UI (`iscsicpl`) was unreliable —
use the CLI (`iscsicli`) instead when it's time to connect to the target.

## Step 5 — Copy Required Packages from the ADK

From:
```
C:\Program Files (x86)\Windows Kits\10\Assessment and Deployment Kit\Windows Preinstallation Environment\amd64\WinPE_OCs\
```

Copy **all** `.cab` files (from that folder and its `en-us` subfolder) into:

```
C:\iSCSI_WinRE_2019\2019_packages\
C:\iSCSI_WinRE_2019\2019_packages\en-us\
```

## Step 6 — Patch winre.wim

Run [`scripts/UpdateWinRE_2019.bat`](scripts/UpdateWinRE_2019.bat) as
Administrator from `C:\iSCSI_WinRE_2019\`. It will:

1. Mount `Updated2019winre\winre.wim`
2. Copy in the iSCSI files and `netdhcp.cmd`
3. Add the required WinPE packages: WMI, NetFx, Scripting, PowerShell, StorageWMI (+ `en-us` language packs)
4. Commit and unmount

The script pauses between major steps — press any key to continue each time.
Wait for **"The operation completed successfully"** on the final unmount before closing.

## Step 7–9 — Build the Bootable ISO

Open **Deployment and Imaging Tools Environment** as Administrator and run
[`scripts/02-build-iso.cmd`](scripts/02-build-iso.cmd). It will:

- Rebuild a clean WinPE media folder (`copype`)
- Drop your patched `winre.wim` in as `boot.wim`
- Package everything into `CustomWinRE_2019.iso` with dual BIOS/UEFI boot support via `oscdimg`

> Before building, confirm `boot.wim` is the **updated** file — check file size;
> the patched version should be noticeably larger than the original.

Output: `C:\iSCSI_WinRE_2019\CustomWinRE_2019.iso`

## Troubleshooting

| Problem | Solution |
|---|---|
| Mount fails with Error 2 | Run `Dism /Cleanup-Mountpoints`, then delete the `WinREMount` folder |
| ISO says "Non-system disk" / "no bootmgr" | Make sure you used the dual-boot `oscdimg` command from Step 9 |
| Restore asks for drive E: but LUN is on F: | Use the GUI (System Image Recovery) instead — it locates the backup automatically |
| Backup not visible in restore wizard | Re-run `netdhcp.cmd`, reconnect iSCSI, then retry the wizard |

## Repo Contents

```
.
├── README.md
└── scripts/
    ├── 01-extract-winre.cmd     # Step 2
    ├── netdhcp.cmd              # Step 4
    ├── UpdateWinRE_2019.bat     # Step 6
    └── 02-build-iso.cmd         # Steps 7-9
```
