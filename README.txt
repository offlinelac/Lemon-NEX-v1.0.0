================================================================================
                        LEMON NEX - COMPATIBILITY SUITE
================================================================================

OVERVIEW
--------
Lemon NEX adds a dedicated "Lemon NEX" tab to the File Explorer Properties
window for .exe files, allowing you to configure per-application Windows
version reporting and architecture profiles.

SUPPORTED HOST OPERATING SYSTEMS
--------------------------------
- Windows 11
- Windows 10
- Windows 8.1
- Windows 8
- Windows 7
- Windows Vista
- Windows XP

TARGET COMPATIBILITY OPTIONS
----------------------------
Windows Versions:
  * Windows 11
  * Windows 10
  * Windows 8.1
  * Windows 8
  * Windows 7
  * Windows Vista
  * Windows XP

Windows Architectures:
  * Windows 64-Bit
  * Windows 32-Bit
  * Windows ARM

PACKAGE CONTENTS
----------------
- install.ps1    : Compiles Lemon NEX binaries, creates directories/files, and
                   registers the "Lemon NEX" Properties tab.
- uninstall.ps1  : Unregisters the Properties tab, removes registry entries,
                   and deletes the Lemon NEX installation directory.

SYSTEM REQUIREMENTS
-------------------
- Administrator privileges (UAC elevation is requested automatically).
- Microsoft .NET Framework (auto-detects Framework64\v*\csc.exe, with automatic
  fallback to 32-bit Framework on 32-bit Windows).
- Windows PowerShell 2.0 or later.

INSTALLATION
------------
1. Right-click "install.ps1" and select "Run with PowerShell"
   (or run from Command Prompt:
   powershell.exe -NoProfile -ExecutionPolicy Bypass -File install.ps1).
2. Click "Yes" when prompted for Administrator privileges.
3. Wait for the installer to create the 9 folders in:
   C:\Program Files (x86)\Lemon NEX\
   (or C:\Program Files\Lemon NEX\ on 32-bit Windows).
4. Press ENTER when the installation finishes to close the window.

HOW TO USE
----------
1. Open File Explorer and right-click any .exe file.
2. Select "Properties" and click the "Lemon NEX" tab.
3. Check "Enable Lemon NEX For This Program".
4. Check "Report A Different Version Of Windows".
5. Select your desired Target Windows Version and Target Windows Architecture.
6. Click "Apply" and then "OK".

UNINSTALLATION
--------------
1. Right-click "uninstall.ps1" and select "Run with PowerShell"
   (or run: powershell.exe -NoProfile -ExecutionPolicy Bypass -File uninstall.ps1).
2. Approve the Administrator prompt.
3. Wait for the uninstaller to unregister the DLL, clean the registry, restart
   File Explorer briefly, and remove the "Lemon NEX" folder.
4. Press ENTER to close the window. Right-clicking any .exe -> Properties will
   no longer display the "Lemon NEX" tab.

================================================================================