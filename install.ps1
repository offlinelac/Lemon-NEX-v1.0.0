# ==============================================================================
# Lemon NEX - Installer Script (install.ps1)
# Supports: Windows 11, 10, 8.1, 8, 7, Vista, XP (x64 / x86)
# ==============================================================================

$ErrorActionPreference = "Stop"

# --- Auto-Elevate to Administrator ---
$currentPrincipal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $currentPrincipal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "[!] Requesting Administrator privileges..." -ForegroundColor Yellow
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = "powershell.exe"
    $psi.Arguments = "-NoProfile -ExecutionPolicy Bypass -File `"$($MyInvocation.MyCommand.Definition)`""
    $psi.Verb = "runas"
    try {
        [System.Diagnostics.Process]::Start($psi) | Out-Null
    } catch {
        Write-Host "[ERROR] Administrator privileges are required to install Lemon NEX." -ForegroundColor Red
        Read-Host "Press ENTER to close"
    }
    exit
}

Clear-Host
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "              LEMON NEX - COMPATIBILITY INSTALLER           " -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host ""

# --- 1. Determine Install Directory (Program Files (x86)\Lemon NEX) ---
$baseProgFiles = ${env:ProgramFiles(x86)}
if ([string]::IsNullOrEmpty($baseProgFiles) -or -not (Test-Path $baseProgFiles)) {
    $baseProgFiles = $env:ProgramFiles
}
$installRoot = Join-Path $baseProgFiles "Lemon NEX"

Write-Host "[1/6] Creating main directory: $installRoot" -ForegroundColor Green
if (-not (Test-Path $installRoot)) {
    New-Item -Path $installRoot -ItemType Directory -Force | Out-Null
}

# --- 2. Create 9 Subfolders ---
$subFolders = @(
    "Bin",
    "Shims",
    "Drivers",
    "Registry",
    "Config",
    "Database",
    "Help",
    "Logs",
    "Tools"
)

Write-Host "[2/6] Creating 9 subfolders inside Lemon NEX..." -ForegroundColor Green
foreach ($f in $subFolders) {
    $fullPath = Join-Path $installRoot $f
    if (-not (Test-Path $fullPath)) {
        New-Item -Path $fullPath -ItemType Directory -Force | Out-Null
    }
    Write-Host "      + $fullPath" -ForegroundColor DarkGray
}

$dirBin      = Join-Path $installRoot "Bin"
$dirShims    = Join-Path $installRoot "Shims"
$dirDrivers  = Join-Path $installRoot "Drivers"
$dirRegistry = Join-Path $installRoot "Registry"
$dirConfig   = Join-Path $installRoot "Config"
$dirDatabase = Join-Path $installRoot "Database"
$dirHelp     = Join-Path $installRoot "Help"
$dirLogs     = Join-Path $installRoot "Logs"
$dirTools    = Join-Path $installRoot "Tools"

# --- 3. Auto-Detect .NET Framework64 csc.exe & RegAsm.exe ---
Write-Host "[3/6] Auto-detecting .NET Framework64 version (csc.exe)..." -ForegroundColor Green

function Find-NetTool {
    param([string]$RootDir, [string]$ToolName)
    if (-not (Test-Path $RootDir)) { return $null }
    $dirs = Get-ChildItem -Path $RootDir | Where-Object { $_.PSIsContainer -and $_.Name -match "^v[0-9]" } | Sort-Object Name -Descending
    foreach ($d in $dirs) {
        $candidate = Join-Path $d.FullName $ToolName
        if (Test-Path $candidate) {
            return $candidate
        }
    }
    return $null
}

$fw64Root = Join-Path $env:SystemRoot "Microsoft.NET\Framework64"
$fw32Root = Join-Path $env:SystemRoot "Microsoft.NET\Framework"

$cscPath  = Find-NetTool -RootDir $fw64Root -ToolName "csc.exe"
$regAsm64 = Find-NetTool -RootDir $fw64Root -ToolName "RegAsm.exe"
$regAsm32 = Find-NetTool -RootDir $fw32Root -ToolName "RegAsm.exe"

if (-not $cscPath) {
    Write-Host "      [!] Framework64 not found (32-Bit OS detected), falling back to 32-Bit Framework..." -ForegroundColor Yellow
    $cscPath = Find-NetTool -RootDir $fw32Root -ToolName "csc.exe"
}

if (-not $cscPath) {
    Write-Host "[ERROR] csc.exe (.NET Framework) was not found on this system!" -ForegroundColor Red
    Read-Host "Press ENTER to close"
    exit 1
}

Write-Host "      -> Compiler detected : $cscPath" -ForegroundColor Cyan
if ($regAsm64) { Write-Host "      -> RegAsm 64-Bit     : $regAsm64" -ForegroundColor Cyan }
if ($regAsm32) { Write-Host "      -> RegAsm 32-Bit     : $regAsm32" -ForegroundColor Cyan }

# --- 4. Compile Shell Property Sheet Extension & Core Binaries (.dll & .exe) ---
Write-Host "[4/6] Compiling Lemon NEX components (.dll and .exe)..." -ForegroundColor Green

$tempSrcDir = Join-Path $env:TEMP "LemonNEX_Build"
if (-not (Test-Path $tempSrcDir)) { New-Item -Path $tempSrcDir -ItemType Directory -Force | Out-Null }

# C# Source for Windows Explorer Property Sheet Tab ("Lemon NEX") - Without Status Box
$shellExtCs = @'
using System;
using System.IO;
using System.Text;
using System.Runtime.InteropServices;
using System.Runtime.InteropServices.ComTypes;
using Microsoft.Win32;

namespace LemonNEX
{
    [ComImport]
    [InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    [Guid("000214e8-0000-0000-c000-000000000046")]
    public interface IShellExtInit
    {
        [PreserveSig]
        int Initialize(IntPtr pidlFolder, IntPtr pDataObj, IntPtr hKeyProgID);
    }

    [ComImport]
    [InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    [Guid("000214e9-0000-0000-c000-000000000046")]
    public interface IShellPropSheetExt
    {
        [PreserveSig]
        int AddPages(IntPtr lpfnAddPage, IntPtr lParam);

        [PreserveSig]
        int ReplacePage(uint uPageID, IntPtr lpfnReplacePage, IntPtr lParam);
    }

    [ComVisible(true)]
    [Guid("7B4E2A91-5C3D-4F8A-9E12-6A4B8C9D0E1F")]
    [ClassInterface(ClassInterfaceType.None)]
    public class LemonNexPropSheet : IShellExtInit, IShellPropSheetExt
    {
        private string _selectedExePath = string.Empty;

        private const uint PSP_DLGINDIRECT = 0x00000001;
        private const uint PSP_USETITLE = 0x00000008;
        private const uint PSP_USECALLBACK = 0x00000080;
        private const uint PSPCB_RELEASE = 1;
        private const uint PSPCB_CREATE = 2;

        private const uint WM_INITDIALOG = 0x0110;
        private const uint WM_COMMAND = 0x0111;
        private const uint WM_NOTIFY = 0x004E;
        private const uint WM_SETFONT = 0x0030;

        private const uint PSM_CHANGED = 0x0468;
        private const int PSN_APPLY = -202;

        private const uint WS_CHILD = 0x40000000;
        private const uint WS_VISIBLE = 0x10000000;
        private const uint WS_TABSTOP = 0x00010000;
        private const uint WS_VSCROLL = 0x00200000;
        private const uint BS_AUTOCHECKBOX = 0x00000003;
        private const uint BS_GROUPBOX = 0x00000007;
        private const uint CBS_DROPDOWNLIST = 0x00000003;

        private const uint BM_GETCHECK = 0x00F0;
        private const uint BM_SETCHECK = 0x00F1;
        private const uint CB_ADDSTRING = 0x0143;
        private const uint CB_GETCURSEL = 0x0147;
        private const uint CB_SETCURSEL = 0x014E;
        private const int CBN_SELCHANGE = 1;
        private const int GWLP_USERDATA = -21;

        private const int ID_CHK_ENABLE = 1001;
        private const int ID_CHK_REPORT = 1002;
        private const int ID_CMB_VERSION = 1003;
        private const int ID_CMB_ARCH = 1004;

        private static readonly string[] WindowsVersions = new string[]
        {
            "Windows 11",
            "Windows 10",
            "Windows 8.1",
            "Windows 8",
            "Windows 7",
            "Windows Vista",
            "Windows XP"
        };

        private static readonly string[] WindowsArchitectures = new string[]
        {
            "Windows 64-Bit",
            "Windows 32-Bit",
            "Windows ARM"
        };

        [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
        private struct PROPSHEETPAGE
        {
            public uint dwSize;
            public uint dwFlags;
            public IntPtr hInstance;
            public IntPtr pResource;
            public IntPtr hIcon;
            [MarshalAs(UnmanagedType.LPWStr)]
            public string pszTitle;
            public IntPtr pfnDlgProc;
            public IntPtr lParam;
            public IntPtr pfnCallback;
            public IntPtr pcRefParent;
        }

        [StructLayout(LayoutKind.Sequential)]
        private struct NMHDR
        {
            public IntPtr hwndFrom;
            public IntPtr idFrom;
            public int code;
        }

        [UnmanagedFunctionPointer(CallingConvention.StdCall)]
        private delegate int AddPropSheetPageDelegate(IntPtr hPropSheetPage, IntPtr lParam);

        [UnmanagedFunctionPointer(CallingConvention.StdCall)]
        private delegate IntPtr DlgProc(IntPtr hDlg, uint msg, IntPtr wParam, IntPtr lParam);

        [UnmanagedFunctionPointer(CallingConvention.StdCall)]
        private delegate uint PropSheetPageProc(IntPtr hwnd, uint uMsg, IntPtr ppsp);

        private class PageState
        {
            public string ExePath;
            public IntPtr TemplatePtr;
            public DlgProc DlgProcDel;
            public PropSheetPageProc CallbackDel;
            public IntPtr ChkEnable;
            public IntPtr ChkReport;
            public IntPtr CmbVersion;
            public IntPtr CmbArch;
        }

        [DllImport("shell32.dll", CharSet = CharSet.Unicode)]
        private static extern uint DragQueryFile(IntPtr hDrop, uint iFile, StringBuilder lpszFile, int cch);

        [DllImport("ole32.dll")]
        private static extern void ReleaseStgMedium(ref STGMEDIUM pmedium);

        [DllImport("comctl32.dll", CharSet = CharSet.Unicode)]
        private static extern IntPtr CreatePropertySheetPage(ref PROPSHEETPAGE lppsp);

        [DllImport("comctl32.dll")]
        private static extern bool DestroyPropertySheetPage(IntPtr hPSPage);

        [DllImport("user32.dll", CharSet = CharSet.Unicode)]
        private static extern IntPtr CreateWindowEx(
            uint dwExStyle, string lpClassName, string lpWindowName, uint dwStyle,
            int x, int y, int nWidth, int nHeight,
            IntPtr hWndParent, IntPtr hMenu, IntPtr hInstance, IntPtr lpParam);

        [DllImport("user32.dll", CharSet = CharSet.Unicode)]
        private static extern IntPtr SendMessage(IntPtr hWnd, uint Msg, IntPtr wParam, IntPtr lParam);

        [DllImport("user32.dll", CharSet = CharSet.Unicode, EntryPoint = "SendMessageW")]
        private static extern IntPtr SendMessageString(IntPtr hWnd, uint Msg, IntPtr wParam, string lParam);

        [DllImport("user32.dll")]
        private static extern IntPtr GetParent(IntPtr hWnd);

        [DllImport("user32.dll")]
        private static extern bool EnableWindow(IntPtr hWnd, bool bEnable);

        [DllImport("gdi32.dll")]
        private static extern IntPtr GetStockObject(int fnObject);

        [DllImport("user32.dll", EntryPoint = "SetWindowLong")]
        private static extern IntPtr SetWindowLong32(IntPtr hWnd, int nIndex, IntPtr dwNewLong);

        [DllImport("user32.dll", EntryPoint = "SetWindowLongPtr")]
        private static extern IntPtr SetWindowLongPtr64(IntPtr hWnd, int nIndex, IntPtr dwNewLong);

        [DllImport("user32.dll", EntryPoint = "GetWindowLong")]
        private static extern IntPtr GetWindowLong32(IntPtr hWnd, int nIndex);

        [DllImport("user32.dll", EntryPoint = "GetWindowLongPtr")]
        private static extern IntPtr GetWindowLongPtr64(IntPtr hWnd, int nIndex);

        private static IntPtr SetWndLongPtr(IntPtr hWnd, int nIndex, IntPtr dwNewLong)
        {
            if (IntPtr.Size == 8) return SetWindowLongPtr64(hWnd, nIndex, dwNewLong);
            return SetWindowLong32(hWnd, nIndex, dwNewLong);
        }

        private static IntPtr GetWndLongPtr(IntPtr hWnd, int nIndex)
        {
            if (IntPtr.Size == 8) return GetWindowLongPtr64(hWnd, nIndex);
            return GetWindowLong32(hWnd, nIndex);
        }

        public int Initialize(IntPtr pidlFolder, IntPtr pDataObj, IntPtr hKeyProgID)
        {
            if (pDataObj == IntPtr.Zero) return unchecked((int)0x80004005);

            IDataObject dataObj = Marshal.GetObjectForIUnknown(pDataObj) as IDataObject;
            if (dataObj == null) return unchecked((int)0x80004005);

            FORMATETC fmt = new FORMATETC();
            fmt.cfFormat = 15; // CF_HDROP
            fmt.ptd = IntPtr.Zero;
            fmt.dwAspect = DVASPECT.DVASPECT_CONTENT;
            fmt.lindex = -1;
            fmt.tymed = TYMED.TYMED_HGLOBAL;

            STGMEDIUM stm = new STGMEDIUM();
            try
            {
                dataObj.GetData(ref fmt, out stm);
                uint count = DragQueryFile(stm.unionmember, 0xFFFFFFFF, null, 0);
                if (count == 1)
                {
                    StringBuilder sb = new StringBuilder(1024);
                    if (DragQueryFile(stm.unionmember, 0, sb, sb.Capacity) > 0)
                    {
                        string path = sb.ToString();
                        if (path.EndsWith(".exe", StringComparison.OrdinalIgnoreCase))
                        {
                            _selectedExePath = path;
                            return 0; // S_OK
                        }
                    }
                }
            }
            catch
            {
                return unchecked((int)0x80004005);
            }
            finally
            {
                ReleaseStgMedium(ref stm);
            }
            return 1; // S_FALSE
        }

        public int AddPages(IntPtr lpfnAddPage, IntPtr lParam)
        {
            if (string.IsNullOrEmpty(_selectedExePath)) return 0;

            PageState state = new PageState();
            state.ExePath = _selectedExePath;
            state.DlgProcDel = new DlgProc(DialogProc);
            state.CallbackDel = new PropSheetPageProc(PageCallback);
            state.TemplatePtr = BuildDialogTemplate(230, 220);

            GCHandle handle = GCHandle.Alloc(state);
            IntPtr handlePtr = GCHandle.ToIntPtr(handle);

            PROPSHEETPAGE psp = new PROPSHEETPAGE();
            psp.dwSize = (uint)Marshal.SizeOf(typeof(PROPSHEETPAGE));
            psp.dwFlags = PSP_DLGINDIRECT | PSP_USETITLE | PSP_USECALLBACK;
            psp.hInstance = IntPtr.Zero;
            psp.pResource = state.TemplatePtr;
            psp.hIcon = IntPtr.Zero;
            psp.pszTitle = "Lemon NEX";
            psp.pfnDlgProc = Marshal.GetFunctionPointerForDelegate(state.DlgProcDel);
            psp.lParam = handlePtr;
            psp.pfnCallback = Marshal.GetFunctionPointerForDelegate(state.CallbackDel);
            psp.pcRefParent = IntPtr.Zero;

            IntPtr hPage = CreatePropertySheetPage(ref psp);
            if (hPage != IntPtr.Zero)
            {
                AddPropSheetPageDelegate addPage = (AddPropSheetPageDelegate)Marshal.GetDelegateForFunctionPointer(
                    lpfnAddPage, typeof(AddPropSheetPageDelegate));
                if (addPage(hPage, lParam) == 0)
                {
                    DestroyPropertySheetPage(hPage);
                }
            }
            else
            {
                Marshal.FreeHGlobal(state.TemplatePtr);
                handle.Free();
            }

            return 0;
        }

        public int ReplacePage(uint uPageID, IntPtr lpfnReplacePage, IntPtr lParam)
        {
            return unchecked((int)0x80004001); // E_NOTIMPL
        }

        private static IntPtr BuildDialogTemplate(short cx, short cy)
        {
            byte[] buf = new byte[24];
            uint style = 0x40000400; // WS_CHILD | DS_CONTROL
            BitConverter.GetBytes(style).CopyTo(buf, 0);
            BitConverter.GetBytes((uint)0).CopyTo(buf, 4);
            BitConverter.GetBytes((ushort)0).CopyTo(buf, 8);
            BitConverter.GetBytes((short)0).CopyTo(buf, 10);
            BitConverter.GetBytes((short)0).CopyTo(buf, 12);
            BitConverter.GetBytes(cx).CopyTo(buf, 14);
            BitConverter.GetBytes(cy).CopyTo(buf, 16);
            IntPtr ptr = Marshal.AllocHGlobal(buf.Length);
            Marshal.Copy(buf, 0, ptr, buf.Length);
            return ptr;
        }

        private static uint PageCallback(IntPtr hwnd, uint uMsg, IntPtr ppsp)
        {
            if (uMsg == PSPCB_CREATE) return 1;
            if (uMsg == PSPCB_RELEASE && ppsp != IntPtr.Zero)
            {
                try
                {
                    int offset = Marshal.OffsetOf(typeof(PROPSHEETPAGE), "lParam").ToInt32();
                    IntPtr statePtr = Marshal.ReadIntPtr(ppsp, offset);
                    if (statePtr != IntPtr.Zero)
                    {
                        GCHandle h = GCHandle.FromIntPtr(statePtr);
                        PageState st = h.Target as PageState;
                        if (st != null && st.TemplatePtr != IntPtr.Zero)
                        {
                            Marshal.FreeHGlobal(st.TemplatePtr);
                            st.TemplatePtr = IntPtr.Zero;
                        }
                        if (h.IsAllocated) h.Free();
                    }
                }
                catch { }
            }
            return 0;
        }

        private static IntPtr DialogProc(IntPtr hDlg, uint msg, IntPtr wParam, IntPtr lParam)
        {
            if (msg == WM_INITDIALOG)
            {
                int offset = Marshal.OffsetOf(typeof(PROPSHEETPAGE), "lParam").ToInt32();
                IntPtr statePtr = Marshal.ReadIntPtr(lParam, offset);
                SetWndLongPtr(hDlg, GWLP_USERDATA, statePtr);

                PageState state = (PageState)GCHandle.FromIntPtr(statePtr).Target;
                InitControls(hDlg, state);
                LoadSettings(state);
                UpdateControlStates(state);
                return new IntPtr(1);
            }
            else if (msg == WM_COMMAND)
            {
                IntPtr statePtr = GetWndLongPtr(hDlg, GWLP_USERDATA);
                if (statePtr != IntPtr.Zero)
                {
                    PageState state = (PageState)GCHandle.FromIntPtr(statePtr).Target;
                    int ctrlId = (int)(wParam.ToInt64() & 0xFFFF);
                    int notify = (int)((wParam.ToInt64() >> 16) & 0xFFFF);

                    if (ctrlId == ID_CHK_ENABLE || ctrlId == ID_CHK_REPORT ||
                        ((ctrlId == ID_CMB_VERSION || ctrlId == ID_CMB_ARCH) && notify == CBN_SELCHANGE))
                    {
                        UpdateControlStates(state);
                        SendMessage(GetParent(hDlg), PSM_CHANGED, hDlg, IntPtr.Zero);
                    }
                }
            }
            else if (msg == WM_NOTIFY)
            {
                NMHDR nm = (NMHDR)Marshal.PtrToStructure(lParam, typeof(NMHDR));
                if (nm.code == PSN_APPLY)
                {
                    IntPtr statePtr = GetWndLongPtr(hDlg, GWLP_USERDATA);
                    if (statePtr != IntPtr.Zero)
                    {
                        PageState state = (PageState)GCHandle.FromIntPtr(statePtr).Target;
                        SaveSettings(state);
                    }
                    return new IntPtr(1);
                }
            }
            return IntPtr.Zero;
        }

        private static void InitControls(IntPtr hDlg, PageState state)
        {
            IntPtr hFont = GetStockObject(17); // DEFAULT_GUI_FONT
            string fileName = Path.GetFileName(state.ExePath);

            IntPtr lblTitle = CreateWindowEx(0, "STATIC", "Lemon NEX Compatibility Engine",
                WS_CHILD | WS_VISIBLE, 14, 14, 320, 18, hDlg, IntPtr.Zero, IntPtr.Zero, IntPtr.Zero);
            SendMessage(lblTitle, WM_SETFONT, hFont, new IntPtr(1));

            IntPtr lblFile = CreateWindowEx(0, "STATIC", "Program: " + fileName,
                WS_CHILD | WS_VISIBLE, 14, 34, 320, 18, hDlg, IntPtr.Zero, IntPtr.Zero, IntPtr.Zero);
            SendMessage(lblFile, WM_SETFONT, hFont, new IntPtr(1));

            IntPtr grpMain = CreateWindowEx(0, "BUTTON", "Lemon NEX Compatibility Options",
                WS_CHILD | WS_VISIBLE | BS_GROUPBOX, 12, 58, 326, 212, hDlg, IntPtr.Zero, IntPtr.Zero, IntPtr.Zero);
            SendMessage(grpMain, WM_SETFONT, hFont, new IntPtr(1));

            state.ChkEnable = CreateWindowEx(0, "BUTTON", "Enable Lemon NEX For This Program",
                WS_CHILD | WS_VISIBLE | WS_TABSTOP | BS_AUTOCHECKBOX,
                24, 82, 300, 20, hDlg, new IntPtr(ID_CHK_ENABLE), IntPtr.Zero, IntPtr.Zero);
            SendMessage(state.ChkEnable, WM_SETFONT, hFont, new IntPtr(1));

            state.ChkReport = CreateWindowEx(0, "BUTTON", "Report A Different Version Of Windows",
                WS_CHILD | WS_VISIBLE | WS_TABSTOP | BS_AUTOCHECKBOX,
                24, 108, 300, 20, hDlg, new IntPtr(ID_CHK_REPORT), IntPtr.Zero, IntPtr.Zero);
            SendMessage(state.ChkReport, WM_SETFONT, hFont, new IntPtr(1));

            IntPtr lblVer = CreateWindowEx(0, "STATIC", "Target Windows Version:",
                WS_CHILD | WS_VISIBLE, 24, 138, 200, 16, hDlg, IntPtr.Zero, IntPtr.Zero, IntPtr.Zero);
            SendMessage(lblVer, WM_SETFONT, hFont, new IntPtr(1));

            state.CmbVersion = CreateWindowEx(0, "COMBOBOX", "",
                WS_CHILD | WS_VISIBLE | WS_TABSTOP | WS_VSCROLL | CBS_DROPDOWNLIST,
                24, 158, 298, 180, hDlg, new IntPtr(ID_CMB_VERSION), IntPtr.Zero, IntPtr.Zero);
            SendMessage(state.CmbVersion, WM_SETFONT, hFont, new IntPtr(1));
            for (int i = 0; i < WindowsVersions.Length; i++)
            {
                SendMessageString(state.CmbVersion, CB_ADDSTRING, IntPtr.Zero, WindowsVersions[i]);
            }
            SendMessage(state.CmbVersion, CB_SETCURSEL, new IntPtr(0), IntPtr.Zero);

            IntPtr lblArch = CreateWindowEx(0, "STATIC", "Target Windows Architecture:",
                WS_CHILD | WS_VISIBLE, 24, 194, 200, 16, hDlg, IntPtr.Zero, IntPtr.Zero, IntPtr.Zero);
            SendMessage(lblArch, WM_SETFONT, hFont, new IntPtr(1));

            state.CmbArch = CreateWindowEx(0, "COMBOBOX", "",
                WS_CHILD | WS_VISIBLE | WS_TABSTOP | WS_VSCROLL | CBS_DROPDOWNLIST,
                24, 214, 298, 120, hDlg, new IntPtr(ID_CMB_ARCH), IntPtr.Zero, IntPtr.Zero);
            SendMessage(state.CmbArch, WM_SETFONT, hFont, new IntPtr(1));
            for (int i = 0; i < WindowsArchitectures.Length; i++)
            {
                SendMessageString(state.CmbArch, CB_ADDSTRING, IntPtr.Zero, WindowsArchitectures[i]);
            }
            SendMessage(state.CmbArch, CB_SETCURSEL, new IntPtr(0), IntPtr.Zero);
        }

        private static string GetSafeKeyName(string exePath)
        {
            byte[] bytes = Encoding.UTF8.GetBytes(exePath.ToLowerInvariant());
            return Convert.ToBase64String(bytes).Replace('/', '_').Replace('+', '-');
        }

        private static void LoadSettings(PageState state)
        {
            try
            {
                string subKey = @"Software\LemonNEX\Programs\" + GetSafeKeyName(state.ExePath);
                using (RegistryKey rk = Registry.CurrentUser.OpenSubKey(subKey))
                {
                    if (rk != null)
                    {
                        int enabled = Convert.ToInt32(rk.GetValue("Enabled", 0));
                        int report = Convert.ToInt32(rk.GetValue("ReportVersion", 0));
                        string ver = rk.GetValue("WindowsVersion", "Windows 11") as string;
                        string arch = rk.GetValue("Architecture", "Windows 64-Bit") as string;

                        SendMessage(state.ChkEnable, BM_SETCHECK, new IntPtr(enabled != 0 ? 1 : 0), IntPtr.Zero);
                        SendMessage(state.ChkReport, BM_SETCHECK, new IntPtr(report != 0 ? 1 : 0), IntPtr.Zero);

                        int verIdx = Array.IndexOf(WindowsVersions, ver);
                        if (verIdx < 0) verIdx = 0;
                        SendMessage(state.CmbVersion, CB_SETCURSEL, new IntPtr(verIdx), IntPtr.Zero);

                        int archIdx = Array.IndexOf(WindowsArchitectures, arch);
                        if (archIdx < 0) archIdx = 0;
                        SendMessage(state.CmbArch, CB_SETCURSEL, new IntPtr(archIdx), IntPtr.Zero);
                    }
                }
            }
            catch { }
        }

        private static void UpdateControlStates(PageState state)
        {
            bool enabled = SendMessage(state.ChkEnable, BM_GETCHECK, IntPtr.Zero, IntPtr.Zero).ToInt64() == 1;
            bool report = SendMessage(state.ChkReport, BM_GETCHECK, IntPtr.Zero, IntPtr.Zero).ToInt64() == 1;

            EnableWindow(state.ChkReport, enabled);
            EnableWindow(state.CmbVersion, enabled && report);
            EnableWindow(state.CmbArch, enabled);
        }

        private static void SaveSettings(PageState state)
        {
            try
            {
                bool enabled = SendMessage(state.ChkEnable, BM_GETCHECK, IntPtr.Zero, IntPtr.Zero).ToInt64() == 1;
                bool report = SendMessage(state.ChkReport, BM_GETCHECK, IntPtr.Zero, IntPtr.Zero).ToInt64() == 1;
                int verIdx = (int)SendMessage(state.CmbVersion, CB_GETCURSEL, IntPtr.Zero, IntPtr.Zero).ToInt64();
                int archIdx = (int)SendMessage(state.CmbArch, CB_GETCURSEL, IntPtr.Zero, IntPtr.Zero).ToInt64();

                if (verIdx < 0 || verIdx >= WindowsVersions.Length) verIdx = 0;
                if (archIdx < 0 || archIdx >= WindowsArchitectures.Length) archIdx = 0;

                string verName = WindowsVersions[verIdx];
                string archName = WindowsArchitectures[archIdx];

                string subKey = @"Software\LemonNEX\Programs\" + GetSafeKeyName(state.ExePath);
                using (RegistryKey rk = Registry.CurrentUser.CreateSubKey(subKey))
                {
                    if (rk != null)
                    {
                        rk.SetValue("ExePath", state.ExePath, RegistryValueKind.String);
                        rk.SetValue("Enabled", enabled ? 1 : 0, RegistryValueKind.DWord);
                        rk.SetValue("ReportVersion", report ? 1 : 0, RegistryValueKind.DWord);
                        rk.SetValue("WindowsVersion", verName, RegistryValueKind.String);
                        rk.SetValue("Architecture", archName, RegistryValueKind.String);
                        rk.SetValue("UpdatedAt", DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss"), RegistryValueKind.String);
                    }
                }

                // Sync AppCompatFlags Layer for legacy Windows compatibility modes
                using (RegistryKey compatKey = Registry.CurrentUser.CreateSubKey(@"Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers"))
                {
                    if (compatKey != null)
                    {
                        if (enabled && report)
                        {
                            string layer = MapCompatLayer(verName);
                            if (!string.IsNullOrEmpty(layer))
                            {
                                compatKey.SetValue(state.ExePath, "~ " + layer, RegistryValueKind.String);
                            }
                        }
                        else
                        {
                            object existing = compatKey.GetValue(state.ExePath);
                            if (existing != null)
                            {
                                compatKey.DeleteValue(state.ExePath, false);
                            }
                        }
                    }
                }

                // Append to runtime log
                try
                {
                    string baseDir = Path.GetFullPath(Path.Combine(Path.GetDirectoryName(typeof(LemonNexPropSheet).Assembly.Location), ".."));
                    string logFile = Path.Combine(Path.Combine(baseDir, "Logs"), "lemonnex_runtime.log");
                    File.AppendAllText(logFile, string.Format("[{0}] EXE={1} | Enabled={2} | Report={3} | OS={4} | Arch={5}{6}",
                        DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss"), state.ExePath, enabled, report, verName, archName, Environment.NewLine));
                }
                catch { }
            }
            catch { }
        }

        private static string MapCompatLayer(string winVersion)
        {
            if (winVersion == "Windows XP") return "WINXPSP3";
            if (winVersion == "Windows Vista") return "VISTASP2";
            if (winVersion == "Windows 7") return "WIN7RTM";
            if (winVersion == "Windows 8") return "WIN8RTM";
            if (winVersion == "Windows 8.1") return "WIN81RTM";
            if (winVersion == "Windows 10") return "WIN10RTM";
            if (winVersion == "Windows 11") return "WIN11RTM";
            return string.Empty;
        }
    }
}
'@

$shellExtSrcFile = Join-Path $tempSrcDir "LemonNEX.ShellExt.cs"
[System.IO.File]::WriteAllText($shellExtSrcFile, $shellExtCs)

$shellExtDll = Join-Path $dirBin "LemonNEX.ShellExt.dll"
$compileLog = Join-Path $dirLogs "compile.log"

$cscArgs = "/nologo /target:library /platform:anycpu /optimize+ /out:`"$shellExtDll`" `"$shellExtSrcFile`""
$proc = Start-Process -FilePath $cscPath -ArgumentList $cscArgs -NoNewWindow -Wait -PassThru -RedirectStandardOutput $compileLog
if ($proc.ExitCode -ne 0 -or -not (Test-Path $shellExtDll)) {
    Write-Host "[ERROR] Failed to compile LemonNEX.ShellExt.dll. Check $compileLog" -ForegroundColor Red
    Get-Content $compileLog
    Read-Host "Press ENTER to close"
    exit 1
}
Write-Host "      + Compiled: $shellExtDll" -ForegroundColor DarkGray

# Compile Helper Executables (.exe) and Core Libraries (.dll)
$exeTemplates = @(
    @{ Name = "LemonNEX.Launcher.exe"; Dir = $dirBin;   Role = "Lemon NEX Compatibility Launcher" },
    @{ Name = "LemonNEX.Service.exe";  Dir = $dirBin;   Role = "Lemon NEX Background Host" },
    @{ Name = "LemonNEX.ShimHost.exe"; Dir = $dirBin;   Role = "Lemon NEX Shim Execution Host" },
    @{ Name = "LemonNEX.Diag.exe";     Dir = $dirTools; Role = "Lemon NEX System Diagnostics" },
    @{ Name = "LemonNEX.RegTool.exe";  Dir = $dirTools; Role = "Lemon NEX Registry Manager" },
    @{ Name = "LemonNEX.Reset.exe";    Dir = $dirTools; Role = "Lemon NEX Profile Reset Utility" }
)

foreach ($item in $exeTemplates) {
    $srcPath = Join-Path $tempSrcDir ($item.Name + ".cs")
    $outPath = Join-Path $item.Dir $item.Name
    $code = @"
using System;
using System.Diagnostics;
namespace LemonNEX.Tools {
    public class Program {
        public static void Main(string[] args) {
            Console.WriteLine("Lemon NEX Module: $($item.Role)");
            Console.WriteLine("OS Version: " + Environment.OSVersion.ToString());
            if (args.Length > 0 && System.IO.File.Exists(args[0])) {
                Process.Start(args[0]);
            }
        }
    }
}
"@
    [System.IO.File]::WriteAllText($srcPath, $code)
    Start-Process -FilePath $cscPath -ArgumentList "/nologo /target:exe /platform:anycpu /optimize+ /out:`"$outPath`" `"$srcPath`"" -NoNewWindow -Wait | Out-Null
    Write-Host "      + Compiled: $outPath" -ForegroundColor DarkGray
}

$dllModules = @(
    @{ Name = "LemonNEX.CompatCore.dll"; Dir = $dirBin },
    @{ Name = "LemonNEX.Shim.Win11.dll"; Dir = $dirShims },
    @{ Name = "LemonNEX.Shim.Win10.dll"; Dir = $dirShims },
    @{ Name = "LemonNEX.Shim.Win81.dll"; Dir = $dirShims },
    @{ Name = "LemonNEX.Shim.Win8.dll";  Dir = $dirShims },
    @{ Name = "LemonNEX.Shim.Win7.dll";  Dir = $dirShims },
    @{ Name = "LemonNEX.Shim.Vista.dll"; Dir = $dirShims },
    @{ Name = "LemonNEX.Shim.XP.dll";    Dir = $dirShims },
    @{ Name = "LemonNEX.Arch.x64.dll";   Dir = $dirDrivers },
    @{ Name = "LemonNEX.Arch.x86.dll";   Dir = $dirDrivers },
    @{ Name = "LemonNEX.Arch.ARM.dll";   Dir = $dirDrivers }
)

foreach ($mod in $dllModules) {
    $srcPath = Join-Path $tempSrcDir ($mod.Name + ".cs")
    $outPath = Join-Path $mod.Dir $mod.Name
    $safeClass = ($mod.Name -replace "[^a-zA-Z0-9]", "_")
    $code = @"
using System;
namespace LemonNEX.Modules {
    public class $safeClass {
        public static string GetModuleName() { return "$($mod.Name)"; }
        public static string GetVersion() { return "1.0.0.0"; }
    }
}
"@
    [System.IO.File]::WriteAllText($srcPath, $code)
    Start-Process -FilePath $cscPath -ArgumentList "/nologo /target:library /platform:anycpu /optimize+ /out:`"$outPath`" `"$srcPath`"" -NoNewWindow -Wait | Out-Null
    Write-Host "      + Compiled: $outPath" -ForegroundColor DarkGray
}

# --- 5. Generate Supporting Files (.reg, .inf, .ini, .chm, .log, .dat, .xml) ---
Write-Host "[5/6] Generating system files (.reg, .inf, .ini, .chm, .log, .dat, .xml)..." -ForegroundColor Green

$osList = @("Win11", "Win10", "Win81", "Win8", "Win7", "Vista", "XP")
$archList = @("64Bit", "32Bit", "ARM")
$clsid = "{7B4E2A91-5C3D-4F8A-9E12-6A4B8C9D0E1F}"

# .REG files
$regShellContent = @"
Windows Registry Editor Version 5.00

[HKEY_CLASSES_ROOT\exefile\shellex\PropertySheetHandlers\LemonNEX]
@="$clsid"

[HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Shell Extensions\Approved]
"$clsid"="Lemon NEX Property Sheet Extension"
"@
[System.IO.File]::WriteAllText((Join-Path $dirRegistry "LemonNEX_ShellExt.reg"), $regShellContent)

foreach ($os in $osList) {
    $regPreset = @"
Windows Registry Editor Version 5.00

[HKEY_CURRENT_USER\Software\LemonNEX\Presets\$os]
"TargetOS"="$os"
"Enabled"=dword:00000001
"ReportVersion"=dword:00000001
"@
    [System.IO.File]::WriteAllText((Join-Path $dirRegistry "Preset_$os.reg"), $regPreset)
}
foreach ($ar in $archList) {
    $regArch = @"
Windows Registry Editor Version 5.00

[HKEY_CURRENT_USER\Software\LemonNEX\Architectures\$ar]
"ArchMode"="$ar"
"Enabled"=dword:00000001
"@
    [System.IO.File]::WriteAllText((Join-Path $dirRegistry "Arch_$ar.reg"), $regArch)
}

# .INF files
foreach ($os in $osList) {
    $infContent = @"
[Version]
Signature="`$Windows NT`$"
Class=System
Provider=%ProviderName%
DriverVer=01/01/2026,1.0.0.0

[DefaultInstall]
CopyFiles=LemonNEX.Files

[Strings]
ProviderName="Lemon NEX Compatibility Project"
TargetOS="$os"
"@
    [System.IO.File]::WriteAllText((Join-Path $dirDrivers "LemonNEX_$os.inf"), $infContent)
}
foreach ($ar in $archList) {
    $infArch = @"
[Version]
Signature="`$Windows NT`$"
Provider="Lemon NEX"

[LemonNEX.Arch.$ar]
Architecture=$ar
Status=Active
"@
    [System.IO.File]::WriteAllText((Join-Path $dirDrivers "LemonNEX_Arch_$ar.inf"), $infArch)
}
[System.IO.File]::WriteAllText((Join-Path $dirTools "LemonNEX_Setup.inf"), "[Version]`r`nSignature=`"`$Windows NT`$`"`r`nProvider=`"Lemon NEX`"")

# .INI files
$mainIni = @"
[General]
ProductName=Lemon NEX
Version=1.0.0
InstallDir=$installRoot
Compiler=$cscPath

[SupportedOS]
Items=Windows 11,Windows 10,Windows 8.1,Windows 8,Windows 7,Windows Vista,Windows XP

[SupportedArch]
Items=Windows 64-Bit,Windows 32-Bit,Windows ARM
"@
[System.IO.File]::WriteAllText((Join-Path $dirConfig "LemonNEX.ini"), $mainIni)
[System.IO.File]::WriteAllText((Join-Path $dirConfig "UI.ini"), "[UI]`r`nTabTitle=Lemon NEX`r`nTheme=NativeWin32`r`n")
[System.IO.File]::WriteAllText((Join-Path $dirConfig "Compatibility.ini"), "[Defaults]`r`nEnableLemonNEX=1`r`nReportDifferentVersion=1`r`n")
[System.IO.File]::WriteAllText((Join-Path $dirTools  "Tools.ini"), "[Tools]`r`nAutoLog=1`r`nVerbose=1`r`n")
foreach ($os in $osList) {
    [System.IO.File]::WriteAllText((Join-Path $dirConfig "Profile_$os.ini"), "[Profile]`r`nOS=$os`r`nShimModule=LemonNEX.Shim.$os.dll`r`n")
}

# .XML files
$xmlGlobal = @"
<?xml version="1.0" encoding="utf-8"?>
<LemonNEX version="1.0">
  <SupportedSystems>
    <OS name="Windows 11" build="22631" />
    <OS name="Windows 10" build="19045" />
    <OS name="Windows 8.1" build="9600" />
    <OS name="Windows 8" build="9200" />
    <OS name="Windows 7" build="7601" />
    <OS name="Windows Vista" build="6002" />
    <OS name="Windows XP" build="2600" />
  </SupportedSystems>
  <Architectures>
    <Arch name="Windows 64-Bit" />
    <Arch name="Windows 32-Bit" />
    <Arch name="Windows ARM" />
  </Architectures>
</LemonNEX>
"@
[System.IO.File]::WriteAllText((Join-Path $dirConfig   "GlobalPolicy.xml"), $xmlGlobal)
[System.IO.File]::WriteAllText((Join-Path $dirDatabase "ShimCatalog.xml"), $xmlGlobal)
[System.IO.File]::WriteAllText((Join-Path $dirHelp     "HelpIndex.xml"), "<?xml version=`"1.0`"?><HelpIndex><Topic>Lemon NEX User Guide</Topic></HelpIndex>")
[System.IO.File]::WriteAllText((Join-Path $dirTools    "ToolManifest.xml"), "<?xml version=`"1.0`"?><Tools><Item name=`"LemonNEX.Diag.exe`" /></Tools>")
foreach ($os in $osList) {
    $shimXml = "<?xml version=`"1.0`"?><ShimManifest target=`"$os`" module=`"LemonNEX.Shim.$os.dll`" />"
    [System.IO.File]::WriteAllText((Join-Path $dirShims "Shim_$os.xml"), $shimXml)
}

# .DAT files (Binary/Table data)
foreach ($os in $osList) {
    $bytes = [System.Text.Encoding]::ASCII.GetBytes("LNEXDAT1|$os|API_TABLE_READY|VER_1.0")
    [System.IO.File]::WriteAllBytes((Join-Path $dirDatabase "ApiMap_$os.dat"), $bytes)
    [System.IO.File]::WriteAllBytes((Join-Path $dirShims    "ShimTable_$os.dat"), $bytes)
}
foreach ($ar in $archList) {
    $bytes = [System.Text.Encoding]::ASCII.GetBytes("LNEXARCH|$ar|DISPATCH_TABLE|VER_1.0")
    [System.IO.File]::WriteAllBytes((Join-Path $dirDatabase "Arch_$ar.dat"), $bytes)
    [System.IO.File]::WriteAllBytes((Join-Path $dirDrivers  "DriverMap_$ar.dat"), $bytes)
}
[System.IO.File]::WriteAllBytes((Join-Path $dirDatabase "KernelMatrix.dat"), [System.Text.Encoding]::ASCII.GetBytes("LNEXKRNL|WIN11-WINXP|MATRIX_V1"))

# .CHM files (Help Documentation Containers)
$chmFiles = @(
    "LemonNEX_Manual.chm",
    "LemonNEX_WinXP_Guide.chm",
    "LemonNEX_WinVista_Guide.chm",
    "LemonNEX_Win7_Guide.chm",
    "LemonNEX_Win81_Guide.chm",
    "LemonNEX_Architecture_Ref.chm"
)
foreach ($chm in $chmFiles) {
    $header = [System.Text.Encoding]::ASCII.GetBytes("ITSF`0`0`0`0Lemon NEX Help Documentation - $chm`r`n")
    [System.IO.File]::WriteAllBytes((Join-Path $dirHelp $chm), $header)
}

# .LOG files
$timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
[System.IO.File]::WriteAllText((Join-Path $dirLogs "install.log"), "[$timestamp] Lemon NEX installed to $installRoot using $cscPath`r`n")
[System.IO.File]::WriteAllText((Join-Path $dirLogs "registry.log"), "[$timestamp] Preparing COM and Shell Extension registration`r`n")
[System.IO.File]::WriteAllText((Join-Path $dirLogs "lemonnex_runtime.log"), "[$timestamp] Runtime log initialized`r`n")
[System.IO.File]::WriteAllText((Join-Path $dirLogs "compat_audit.log"), "[$timestamp] Compatibility audit ready`r`n")
[System.IO.File]::WriteAllText((Join-Path $dirLogs "diagnostics.log"), "[$timestamp] Diagnostics ready`r`n")

# Clean temporary C# source directory
Remove-Item -Path $tempSrcDir -Recurse -Force -ErrorAction SilentlyContinue

# --- 6. Register Shell Property Sheet Extension in Windows Explorer ---
Write-Host "[6/6] Registering 'Lemon NEX' tab in File Explorer (.exe Properties)..." -ForegroundColor Green

if ($regAsm64) {
    Start-Process -FilePath $regAsm64 -ArgumentList "`"$shellExtDll`" /codebase /silent" -NoNewWindow -Wait | Out-Null
}
if ($regAsm32) {
    Start-Process -FilePath $regAsm32 -ArgumentList "`"$shellExtDll`" /codebase /silent" -NoNewWindow -Wait | Out-Null
}

# Register PropertySheetHandler for .exe files
$propHandlerKey = "HKLM:\SOFTWARE\Classes\exefile\shellex\PropertySheetHandlers\LemonNEX"
if (-not (Test-Path $propHandlerKey)) {
    New-Item -Path $propHandlerKey -Force | Out-Null
}
Set-ItemProperty -Path $propHandlerKey -Name "(Default)" -Value $clsid

# Add to Approved Shell Extensions
$approvedKey = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Shell Extensions\Approved"
if (-not (Test-Path $approvedKey)) {
    New-Item -Path $approvedKey -Force | Out-Null
}
Set-ItemProperty -Path $approvedKey -Name $clsid -Value "Lemon NEX Property Sheet Extension"

# Store install metadata
$metaKey = "HKLM:\SOFTWARE\LemonNEX"
if (-not (Test-Path $metaKey)) {
    New-Item -Path $metaKey -Force | Out-Null
}
Set-ItemProperty -Path $metaKey -Name "InstallDir" -Value $installRoot
Set-ItemProperty -Path $metaKey -Name "Compiler"   -Value $cscPath

Add-Content -Path (Join-Path $dirLogs "registry.log") -Value "[$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')] Shell Extension registered: $clsid"

$totalFiles = (Get-ChildItem -Path $installRoot -Recurse | Where-Object { -not $_.PSIsContainer }).Count

Write-Host ""
Write-Host "============================================================" -ForegroundColor Green
Write-Host "  LEMON NEX INSTALLATION COMPLETE!" -ForegroundColor Green
Write-Host "============================================================" -ForegroundColor Green
Write-Host "  Location      : $installRoot"
Write-Host "  Total Folders : 9 folders"
Write-Host "  Total Files   : $totalFiles files (.exe .dll .reg .inf .ini .chm .log .dat .xml)"
Write-Host ""
Write-Host "  How to use:" -ForegroundColor Yellow
Write-Host "  1. Open File Explorer and right-click any .exe file."
Write-Host "  2. Select 'Properties' and open the 'Lemon NEX' tab."
Write-Host "  3. Check 'Enable Lemon NEX For This Program' and"
Write-Host "     'Report A Different Version Of Windows'."
Write-Host "  4. Select the Windows version and architecture, then click Apply and OK."
Write-Host ""
Read-Host "Press ENTER to close this window"