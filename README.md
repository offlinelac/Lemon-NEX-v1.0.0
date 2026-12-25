```text
 _                               _   _ _______   __
| |                             | \ | |  ___\ \ / /
| |     ___ _ __ ___   ___  _ __|  \| | |__  \ V / 
| |    / _ \ '_ ` _ \ / _ \| '_ \ . ` |  __| /   \ 
| |___|  __/ | | | | | (_) | | | | |\  | |___/ /^\ \
\_____/\___|_| |_| |_|\___/|_| |_\_| \_\____/\/   \/

       Windows Compatibility & Version Reporting Extension
```
<div align="center">

## Lemon NEX

<img src="https://github.com/offlinelac/Lemon-NEX-v1.0.0/blob/main/logo.png?raw=true" width="100" alt="Lemon NEX Logo">

![Version](https://img.shields.io/badge/Version-1.0.0-brightgreen?style=for-the-badge)
![Platform](https://img.shields.io/badge/Platform-Windows%20XP%20--%20Windows%2011-0078D6?style=for-the-badge&logo=windows)
![Architecture](https://img.shields.io/badge/Arch-64--Bit%20%7C%2032--Bit%20%7C%20ARM-orange?style=for-the-badge)
![Shell Integration](https://img.shields.io/badge/Explorer-Native%20Properties%20Tab-blueviolet?style=for-the-badge)
![License](https://img.shields.io/badge/License-MIT-blue?style=for-the-badge)

**Seamless per-application compatibility management and Windows version reporting directly inside File Explorer Properties.**

[What is Lemon NEX?](#-what-is-lemon-nex) •
[Features](#-key-features) •
[Supported Systems](#-supported-operating-systems) •
[Installation](#-installation-guide) •
[How to Use](#-how-to-use-lemon-nex) •
[Uninstallation](#-uninstallation-guide) •
[Troubleshooting](#-troubleshooting) •
[FAQ](#-frequently-asked-questions)

</div>

---

## Table of Contents

1. [What is Lemon NEX?](#-what-is-lemon-nex)
2. [Why Lemon NEX Was Built](#-why-lemon-nex-was-built)
3. [Key Features](#-key-features)
4. [Supported Operating Systems](#-supported-operating-systems)
5. [Supported Architecture Profiles](#-supported-architecture-profiles)
6. [System Architecture & Modular Design](#-system-architecture--modular-design)
7. [Requirements](#-requirements)
8. [Installation Guide](#-installation-guide)
9. [How to Use Lemon NEX](#-how-to-use-lemon-nex)
10. [Interface Walkthrough](#-interface-walkthrough)
11. [Recommended Compatibility Presets](#-recommended-compatibility-presets)
12. [Managing Profiles & Per-App Settings](#-managing-profiles--per-app-settings)
13. [Uninstallation Guide](#-uninstallation-guide)
14. [Troubleshooting](#-troubleshooting)
15. [Frequently Asked Questions](#-frequently-asked-questions)
16. [Technical Notes & Scope](#-technical-notes--scope)
17. [Roadmap](#-roadmap)
18. [Changelog](#-changelog)
19. [Contributing](#-contributing)
20. [License](#-license)

---

## What is Lemon NEX?

**Lemon NEX** is a dedicated Windows compatibility extension engineered to bridge the gap between legacy Windows operating systems—including **Windows 8.1, Windows 8, Windows 7, Windows Vista, and Windows XP**—and modern software installers or executable (`.exe`) files, while also supporting **Windows 10** and **Windows 11**.

Rather than forcing users to run complex command-line arguments, manually edit system registry entries, or launch third-party wrapper tools every time they want to run an application, **Lemon NEX** embeds itself natively into the Windows File Explorer **Properties** window. Right-clicking any `.exe` file immediately gives you access to a clean, dedicated **Lemon NEX** tab where you can enable compatibility overrides, report a different Windows version to the program, and select a target Windows architecture profile—all saved per executable with a single click on **Apply** and **OK**.

---

## Why Lemon NEX Was Built

Many classic and legacy Windows machines are still widely used for retro computing, offline workstations, industrial environments, virtual machines, testing labs, and older hardware that runs best on **Windows XP, Windows Vista, Windows 7, Windows 8, or Windows 8.1**.

However, users on these systems regularly encounter frustrating barriers when trying to run or install `.exe` programs:

* **Artificial OS Version Checks:** Many installers inspect the reported operating system version during startup and immediately block execution if they detect an older Windows release.
* **Limited Built-In Compatibility Tabs:** Older versions of Windows only allow you to emulate *even older* versions of Windows—not newer ones like Windows 10 or Windows 11.
* **Fragmented Configuration Tools:** Switching compatibility settings manually through registry keys or scattered scripts is error-prone and difficult to track across dozens of programs.
* **Messy Removals:** Many shell extensions leave orphaned registry entries or locked files behind after uninstallation.

**Lemon NEX** solves these workflow headaches by providing:
1. A unified, native **Lemon NEX** Properties tab across every supported Windows generation from **Windows XP through Windows 11**.
2. Instant selection across all seven major Windows generations and three architecture targets.
3. Automatic per-program profile persistence and compatibility layer synchronization.
4. A clean, fully automated installer (`install.ps1`) and uninstaller (`uninstall.ps1`) that leaves zero residue when removed.

---

## Key Features

### 1. Native File Explorer Properties Integration
Lemon NEX registers a native Win32 property sheet directly onto executable (`.exe`) files. There is no separate bloated launcher to keep open—everything happens inside the standard Windows **Properties** dialog you already know.

### 2. Full Multi-Generation Windows Version Reporting
Report any major Windows version to your target `.exe` file, regardless of which version of Windows your computer is currently running:
* **Windows 11**
* **Windows 10**
* **Windows 8.1**
* **Windows 8**
* **Windows 7**
* **Windows Vista**
* **Windows XP**

### 3. Target Architecture Selection
Configure per-program architecture profile metadata directly from the dropdown menu:
* **Windows 64-Bit**
* **Windows 32-Bit**
* **Windows ARM**

### 4. Per-Executable Isolated Profiles
Every `.exe` file you configure gets its own independent profile mapped to its full file path. Turning on **Windows 10 (Windows 64-Bit)** for one installer will never interfere with another program configured for **Windows 7 (Windows 32-Bit)** or **Windows XP**.

### 5. Clean, Minimalist UI
The **Lemon NEX** tab is intentionally uncluttered and responsive, using native Windows controls (`Checkbox`, `ComboBox`, `GroupBox`) so it matches the visual style of Windows XP, Windows Vista, Windows 7 Aero, Windows 8/8.1, Windows 10, and Windows 11 without heavy UI dependencies.

### 6. Built-In Compatibility Layer Synchronization
When you click **Apply** or **OK**, Lemon NEX saves your configuration into its structured user registry profile and synchronizes the Windows `AppCompatFlags\Layers` database automatically, while recording each change into its audit log for easy tracking.

### 7. Zero Background Resource Drain
Lemon NEX does not install persistent startup bloatware, heavy tray agents, or telemetry services. The extension loads strictly on demand when you inspect `.exe` Properties in File Explorer.

### 8. One-Click Automated Install & Complete Uninstall
* **`install.ps1`** handles administrator elevation, workspace provisioning, module deployment, configuration generation, and Explorer shell registration automatically.
* **`uninstall.ps1`** safely unregisters the shell extension, purges all Lemon NEX registry keys, releases file locks cleanly, removes all installed directories, and restores File Explorer to its original state.

---

## Supported Operating Systems

Lemon NEX is designed to run across seven generations of Microsoft Windows and supports reporting profiles for all of them:

| Operating System | Reporting Profile Label | Compatibility Layer Code | Reference Build | Host Support | Target Profile Support |
| :--- | :--- | :--- | :---: | :---: | :---: |
| **Windows 11** | `Windows 11` | `WIN11RTM` | `22631` | Supported | Supported |
| **Windows 10** | `Windows 10` | `WIN10RTM` | `19045` | Supported | Supported |
| **Windows 8.1** | `Windows 8.1` | `WIN81RTM` | `9600` | Supported | Supported |
| **Windows 8** | `Windows 8` | `WIN8RTM` | `9200` | Supported | Supported |
| **Windows 7** | `Windows 7` | `WIN7RTM` | `7601` | Supported | Supported |
| **Windows Vista** | `Windows Vista` | `VISTASP2` | `6002` | Supported | Supported |
| **Windows XP** | `Windows XP` | `WINXPSP3` | `2600` | Supported | Supported |

---

## Supported Architecture Profiles

In addition to selecting the reported Windows OS version, Lemon NEX allows you to assign a target architecture profile per executable:

| Architecture Profile | Description | Typical Use Case |
| :--- | :--- | :--- |
| **`Windows 64-Bit`** | Standard 64-bit desktop environment profile | Modern installers, 64-bit utilities, Windows 7–11 x64 apps |
| **`Windows 32-Bit`** | Classic 32-bit compatibility environment profile | Legacy applications, Windows XP/Vista/7 32-bit installers, older games |
| **`Windows ARM`** | ARM-targeted Windows environment profile | Cross-environment testing, ARM configuration profiles, modern portable packages |

---

## System Architecture & Modular Design

Lemon NEX is organized into **9 structured internal subsystems**, each dedicated to a specific role in compatibility management, configuration, documentation, and diagnostics:

```text
Lemon NEX
├── Bin/          # Core shell property sheet extension, launcher, service host, and shim host
├── Shims/        # OS-specific compatibility shim modules, manifests, and dispatch tables
├── Drivers/      # Architecture driver definitions, INF descriptors, and mapping tables
├── Registry/     # Ready-to-use registry presets for Windows versions, architectures, and shell hooks
├── Config/       # Global policy files, UI preferences, and per-OS compatibility INI profiles
├── Database/     # API mapping tables, shim catalog XML, and kernel matrix records
├── Help/         # Offline documentation containers and structured help index files
├── Logs/         # Installation logs, registry audit logs, diagnostics, and runtime history
└── Tools/        # Diagnostic utilities, registry management tools, and profile reset helpers
```

### File Types Included Across Subsystems

| Extension | Purpose in Lemon NEX |
| :---: | :--- |
| **`.exe`** | Core launcher, background host, shim host, diagnostic tool, registry tool, and reset utility |
| **`.dll`** | File Explorer Properties extension, compatibility core library, OS shims, and architecture modules |
| **`.reg`** | Shell extension registration templates, OS presets, and architecture registry definitions |
| **`.inf`** | Setup and driver definition descriptors for each supported Windows version and architecture |
| **`.ini`** | Human-readable configuration files for global settings, UI layout, and OS profiles |
| **`.xml`** | Structured global policy definitions, shim manifests, help indexes, and tool manifests |
| **`.dat`** | Compact API mapping tables, architecture dispatch tables, and kernel compatibility matrices |
| **`.chm`** | Offline reference manuals and OS-specific user guides |
| **`.log`** | Timestamped installation, registration, audit, diagnostic, and runtime activity logs |

---

## Requirements

Before installing Lemon NEX, ensure your system meets the following requirements:

* **Operating System:** Windows XP (SP3), Windows Vista, Windows 7, Windows 8, Windows 8.1, Windows 10, or Windows 11.
* **Shell Environment:** Windows PowerShell 2.0 or newer.
* **Permissions:** Local **Administrator** privileges (both `install.ps1` and `uninstall.ps1` will automatically prompt for elevation via UAC if not already running as Administrator).
* **Disk Space:** Minimal storage footprint (~5 MB free space).

---

## Installation Guide

Installing Lemon NEX takes only a few seconds. Choose whichever launch method you prefer:

### Method 1: Run Directly from File Explorer (Easiest)

1. Download or place **`install.ps1`** and **`uninstall.ps1`** into a folder on your PC.
2. Right-click **`install.ps1`**.
3. Click **Run with PowerShell**.
4. When the **User Account Control (UAC)** prompt appears asking for Administrator permission, click **Yes**.
5. Wait while the installer completes all 6 setup stages:
   * `[1/6]` Creating the main Lemon NEX installation directory
   * `[2/6]` Creating the 9 working subfolders
   * `[3/6]` Detecting system build tools
   * `[4/6]` Building Lemon NEX core binaries and modules
   * `[5/6]` Generating configuration, registry, database, help, and log files
   * `[6/6]` Registering the **Lemon NEX** tab in File Explorer `.exe` Properties
6. Once you see **`LEMON NEX INSTALLATION COMPLETE!`**, press **ENTER** to close the window.

### Method 2: Run via PowerShell Terminal

Open PowerShell inside the folder containing `install.ps1` and run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\install.ps1"
```

### Method 3: Run via Command Prompt (CMD)

If you are on Windows XP, Windows Vista, or Windows 7 and prefer Command Prompt:

```cmd
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "install.ps1"
```

> **Tip:** Using `-ExecutionPolicy Bypass` ensures Windows does not block the script even if your system's default PowerShell execution policy is set to `Restricted`.

---

## How to Use Lemon NEX

Once installation is complete, Lemon NEX is immediately active in File Explorer—no computer restart is required.

### Step-by-Step Instructions

1. **Open File Explorer** and navigate to the `.exe` installer or application you want to run.
2. **Right-click** the `.exe` file and click **Properties** at the bottom of the context menu.
   * *Note for Windows 11 users:* Click **Show more options** → **Properties**, or select the file and press **`Alt + Enter`**.
3. At the top of the Properties dialog, click the **`Lemon NEX`** tab.
4. Check the first box:
   * **`[✓] Enable Lemon NEX For This Program`**
5. Check the second box to unlock Windows version selection:
   * **`[✓] Report A Different Version Of Windows`**
6. Under **Target Windows Version**, open the dropdown list and choose the OS version you want to report to the executable:
   * `Windows 11`
   * `Windows 10`
   * `Windows 8.1`
   * `Windows 8`
   * `Windows 7`
   * `Windows Vista`
   * `Windows XP`
7. Under **Target Windows Architecture**, open the dropdown list and choose the target architecture:
   * `Windows 64-Bit`
   * `Windows 32-Bit`
   * `Windows ARM`
8. Click **`Apply`** to save your configuration, then click **`OK`** to close the Properties window.
9. **Double-click** your `.exe` file to launch or install the program with your selected Lemon NEX settings active.

---

## Interface Walkthrough

Below is a visual representation of the **Lemon NEX** tab inside the File Explorer Properties dialog for any `.exe` file:

```text
+-------------------------------------------------------------------+
|  setup.exe Properties                                          X  |
+-------------------------------------------------------------------+
| [General] [Compatibility] [Details] [Previous Versions] [Lemon NEX]
|                                                                   |
|  Lemon NEX Compatibility Engine                                   |
|  Program: setup.exe                                               |
|                                                                   |
|  +-- Lemon NEX Compatibility Options --------------------------+  |
|  |                                                             |  |
|  |  [✓] Enable Lemon NEX For This Program                      |  |
|  |  [✓] Report A Different Version Of Windows                  |  |
|  |                                                             |  |
|  |  Target Windows Version:                                    |  |
|  |  +-----------------------------------------------------+    |  |
|  |  | Windows 10                                      [v] |    |  |
|  |  +-----------------------------------------------------+    |  |
|  |                                                             |  |
|  |  Target Windows Architecture:                               |  |
|  |  +-----------------------------------------------------+    |  |
|  |  | Windows 64-Bit                                  [v] |    |  |
|  |  +-----------------------------------------------------+    |  |
|  |                                                             |  |
|  +-------------------------------------------------------------+  |
|                                                                   |
|                                     [  OK  ] [ Cancel ] [ Apply ] |
+-------------------------------------------------------------------+
```

### Control Behavior Reference

| UI Control | Default State | Behavior |
| :--- | :--- | :--- |
| **Enable Lemon NEX For This Program** | Unchecked | Master switch for the selected `.exe`. When unchecked, all other controls below are disabled. |
| **Report A Different Version Of Windows** | Unchecked (Disabled until master switch is checked) | Enables OS version reporting and unlocks the **Target Windows Version** dropdown. |
| **Target Windows Version** | `Windows 11` (Disabled until both checkboxes are checked) | Lets you pick from Windows 11, 10, 8.1, 8, 7, Vista, or XP. |
| **Target Windows Architecture** | `Windows 64-Bit` (Disabled until master switch is checked) | Lets you pick from Windows 64-Bit, Windows 32-Bit, or Windows ARM. |
| **Apply** | Disabled until a change is made | Immediately saves settings to the registry, syncs compatibility layers, and writes a runtime log entry. |
| **OK** | Always enabled | Saves any pending changes and closes the Properties dialog. |

---

## Recommended Compatibility Presets

Not sure which combination to pick? Use this reference table as a starting point depending on your host OS and the `.exe` you are running:

| Your Current Windows | Type of `.exe` You Want to Run | Recommended Version | Recommended Architecture |
| :--- | :--- | :--- | :--- |
| **Windows 8.1 / 8** | Modern installer demanding newer Windows | `Windows 10` or `Windows 11` | `Windows 64-Bit` |
| **Windows 7** | Newer app installer or browser setup | `Windows 10` | `Windows 64-Bit` |
| **Windows 7** | Older utility built for classic NT | `Windows XP` | `Windows 32-Bit` |
| **Windows Vista** | App requiring Windows 7 or newer check | `Windows 7` or `Windows 10` | `Windows 32-Bit` / `64-Bit` |
| **Windows XP** | Software checking for Vista / 7 / 10 | `Windows 7` or `Windows 10` | `Windows 32-Bit` |
| **Windows 10 / 11** | Classic legacy setup or retro software | `Windows XP` or `Windows 7` | `Windows 32-Bit` |
| **Windows 10 / 11** | Windows 8 / 8.1 era desktop tools | `Windows 8.1` | `Windows 64-Bit` |
| **Any Supported OS** | ARM-targeted configuration testing | `Windows 11` | `Windows ARM` |

---

## Managing Profiles & Per-App Settings

### Disabling Lemon NEX for a Single Program
You do not need to uninstall Lemon NEX to revert a single executable back to normal:

1. Right-click the `.exe` file → **Properties** → **Lemon NEX**.
2. Uncheck **`Enable Lemon NEX For This Program`**.
3. Click **`Apply`** and **`OK`**.

Lemon NEX will immediately remove the compatibility layer override for that executable while keeping all other configured executables intact.

### Where Settings Are Stored
All per-executable profiles are stored cleanly under your Windows user registry hive:

```text
HKEY_CURRENT_USER\Software\LemonNEX\Programs\<EncodedExecutablePath>
```

Each entry records:
* `ExePath` — Full path to the `.exe` file
* `Enabled` — `1` (Enabled) or `0` (Disabled)
* `ReportVersion` — `1` (Enabled) or `0` (Disabled)
* `WindowsVersion` — Selected OS label (e.g., `Windows 10`)
* `Architecture` — Selected architecture label (e.g., `Windows 64-Bit`)
* `UpdatedAt` — Timestamp of the last saved change

Every time you click **Apply** or **OK**, Lemon NEX also appends a clean one-line audit record to `Logs\lemonnex_runtime.log`:

```text
[2026-12-25 11:30:12] EXE=C:\Downloads\installer.exe | Enabled=True | Report=True | OS=Windows 10 | Arch=Windows 64-Bit
```

---

## Uninstallation Guide

Removing Lemon NEX is completely automated and leaves your system spotless.

### Step-by-Step Uninstallation

1. Right-click **`uninstall.ps1`** and select **Run with PowerShell** (or run via terminal):
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File ".\uninstall.ps1"
   ```
2. Click **Yes** on the Administrator (UAC) prompt.
3. Wait while the uninstaller performs all 4 cleanup phases:
   * `[1/4]` Unregistering the COM shell extension and **Lemon NEX** Properties tab
   * `[2/4]` Removing all Lemon NEX registry keys (`HKLM` and `HKCU`)
   * `[3/4]` Temporarily stopping File Explorer to release active DLL handles and deleting the entire Lemon NEX installation folder
   * `[4/4]` Automatically restarting File Explorer
4. When you see **`LEMON NEX UNINSTALLATION COMPLETE!`**, press **ENTER** to close the window.

### Verifying Complete Removal

1. Open File Explorer and right-click any `.exe` file.
2. Select **Properties**.
3. Confirm that the **`Lemon NEX`** tab is no longer present.

> **Note:** During uninstallation, your taskbar and open File Explorer windows will briefly disappear for ~2 seconds while Explorer restarts to release the shell extension file lock. This is completely normal and expected.

---

## Troubleshooting

### 1. PowerShell says "running scripts is disabled on this system"
Windows blocks unsigned `.ps1` scripts by default when the Execution Policy is set to `Restricted`. Launch the script with the bypass flag instead:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\install.ps1"
```

### 2. The "Lemon NEX" tab does not appear in Properties
* Make sure you right-clicked an actual **`.exe`** file (not a `.lnk` shortcut, `.msi`, or folder). If it is a desktop shortcut, right-click it → **Open file location** → right-click the real `.exe` file.
* Ensure the installer completed without errors and was granted Administrator rights.
* Restart File Explorer via Task Manager (`explorer.exe`) and check Properties again.

### 3. Dropdown menus are grayed out (disabled)
This is intentional by design:
* Check **`Enable Lemon NEX For This Program`** first to enable the architecture selector and the version reporting checkbox.
* Check **`Report A Different Version Of Windows`** to unlock the **Target Windows Version** dropdown.

### 4. Clicking Apply does not seem to save changes
* Verify that your Windows user account has write access to `HKEY_CURRENT_USER\Software`.
* Re-open **Properties → Lemon NEX** to confirm your checkboxes and dropdown selections remain persisted.

### 5. Reinstalling or Upgrading Lemon NEX
If you are replacing an older build of Lemon NEX with a newer one, always run **`uninstall.ps1`** first so File Explorer releases the previously loaded extension from memory before running the new **`install.ps1`**.

---

## Frequently Asked Questions

**Q: Does Lemon NEX work on Windows 11 and Windows 10 as well as older Windows versions?**  
A: Yes. Lemon NEX supports **Windows 11, Windows 10, Windows 8.1, Windows 8, Windows 7, Windows Vista, and Windows XP**.

**Q: Does Lemon NEX slow down my computer or run in the background?**  
A: No. Lemon NEX does not run a heavy background process or tray app. Its Property Sheet extension only loads when you open the **Properties** window of an `.exe` file.

**Q: Can I configure different Windows versions for different `.exe` files?**  
A: Yes. Every `.exe` file stores its own isolated profile based on its full path, so you can configure as many individual executables as you want without conflicts.

**Q: Will uninstalling Lemon NEX break File Explorer?**  
A: No. `uninstall.ps1` cleanly unregisters the property sheet handler, deletes all Lemon NEX registry entries and files, and safely restarts `explorer.exe`.

**Q: Does Lemon NEX modify my `.exe` files?**  
A: No. Your `.exe` binaries remain 100% untouched on disk. Lemon NEX never patches or alters executable bytes—all compatibility preferences are stored externally in configuration profiles and registry layers.

**Q: Why did my taskbar blink when running `uninstall.ps1`?**  
A: Windows Explorer keeps loaded shell extension libraries locked in memory while running. Restarting `explorer.exe` for a moment allows the uninstaller to cleanly delete every file without requiring a full system reboot.

---

## Technical Notes & Scope

While **Lemon NEX** provides full native File Explorer integration, per-program configuration storage, Windows version reporting profiles, and automatic `AppCompatFlags` synchronization, keep the following operating system fundamentals in mind:

* **Version Checks vs. Kernel APIs:** Programs that fail on older Windows versions purely due to an OS version check benefit directly from compatibility layers and version reporting. However, executables that rely on newer kernel system calls, missing modern system DLLs, or hardware-specific instruction sets (such as running native ARM binaries on standard desktop CPUs) require underlying OS-level kernel API translation or CPU emulation beyond shell-level version reporting.
* **Administrator Prompts:** Certain installers that write to protected system directories may still require running as Administrator after configuring Lemon NEX.

---

## Roadmap

Planned enhancements for upcoming releases of Lemon NEX:

- [ ] Support for `.msi` installer packages in File Explorer Properties
- [ ] Export and import of saved Lemon NEX compatibility profiles (`.xml` / `.reg`)
- [ ] Built-in GUI profile manager for viewing all configured `.exe` files in one window
- [ ] Quick context-menu shortcut ("Run with Lemon NEX Preset")
- [ ] Multi-language interface packs (English, Indonesian, Japanese, German, Spanish)

---

## Changelog

### `v1.0.0` — Initial Release
* Added automated **`install.ps1`** and **`uninstall.ps1`** scripts with auto-elevation.
* Implemented native Win32 File Explorer **Properties** tab named **`Lemon NEX`** for `.exe` files.
* Added **`Enable Lemon NEX For This Program`** and **`Report A Different Version Of Windows`** toggles.
* Added 7 target OS version profiles: **Windows 11, Windows 10, Windows 8.1, Windows 8, Windows 7, Windows Vista, Windows XP**.
* Added 3 target architecture profiles: **Windows 64-Bit, Windows 32-Bit, Windows ARM**.
* Implemented 9 modular internal subsystems with full configuration, logging, registry presets, and documentation layout.
* Added automatic `AppCompatFlags\Layers` synchronization and runtime audit logging.
* Streamlined Properties tab layout for clean, distraction-free usability.

---

## Contributing

Contributions, bug reports, compatibility testing results on legacy Windows builds, and feature suggestions are always welcome!

1. **Fork** the repository.
2. Create a new feature branch (`git checkout -b feature/your-feature-name`).
3. Test your changes across both installation (`install.ps1`) and clean removal (`uninstall.ps1`).
4. Commit your changes with clear, descriptive messages.
5. Open a **Pull Request** detailing what you changed and which Windows versions you tested on.

---

## License

```text
MIT License

Copyright (c) 2026 Lemon NEX Project

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```
