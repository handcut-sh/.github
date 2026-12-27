# Gives the main display of a CI runner the size and scale that the pictures are made for: they
# start with a small one at 100%.
# See action.yml.
# Only for CI: on a PC in use it would change what the user sees.
param([int]$Width = 1920, [int]$Height = 1080, [int]$Scale = 125)
$ErrorActionPreference = 'Stop'
if (!$env:CI) { throw 'This changes the display, so it only runs in CI' }
Add-Type -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;
public static class Display {
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] struct Mode {
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string Device;
        public short Spec, Driver, Size, Extra; public int Fields, X, Y, Orientation, FixedOutput;
        public short Color, Duplex, YRes, TTOption, Collate;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string Form;
        public short LogPixels; public int Bits, Width, Height, Flags, Frequency, IcmMethod, IcmIntent, Media, Dither, R1, R2, PanW, PanH;
    }
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern bool EnumDisplaySettingsW(string device, int n, ref Mode mode);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int ChangeDisplaySettingsW(ref Mode mode, int flags);
    [DllImport("user32.dll")] static extern int GetDisplayConfigBufferSizes(uint flags, out int paths, out int modes);
    [DllImport("user32.dll")] static extern int QueryDisplayConfig(uint flags, ref int paths, byte[] path, ref int modes, byte[] mode, IntPtr topology);
    [DllImport("user32.dll")] static extern int DisplayConfigGetDeviceInfo(int[] packet);
    [DllImport("user32.dll")] static extern int DisplayConfigSetDeviceInfo(int[] packet);
    static Mode New() { var m = new Mode(); m.Size = (short)Marshal.SizeOf(typeof(Mode)); return m; }

    public static string[] Sizes() {
        var all = new List<string>(); var m = New();
        for (int i = 0; EnumDisplaySettingsW(null, i, ref m); i++) { string s = m.Width + "x" + m.Height; if (!all.Contains(s)) all.Add(s); }
        return all.ToArray();
    }
    public static int Resize(int w, int h) {
        var m = New(); EnumDisplaySettingsW(null, -1, ref m);
        m.Width = w; m.Height = h; m.Fields = 0x80000 | 0x100000;
        return ChangeDisplaySettingsW(ref m, 0);
    }
    // What the Settings app does. Windows documents no call for it.
    static readonly int[] Scales = { 100, 125, 150, 175, 200, 225, 250, 300, 350, 400, 450, 500 };
    public static string Rescale(int percent) {
        int paths, modes;
        int e = GetDisplayConfigBufferSizes(2, out paths, out modes); if (e != 0) return "sizes " + e;
        var p = new byte[paths * 72]; var m = new byte[modes * 64];
        e = QueryDisplayConfig(2, ref paths, p, ref modes, m, IntPtr.Zero); if (e != 0) return "query " + e;
        int low = BitConverter.ToInt32(p, 0), high = BitConverter.ToInt32(p, 4), id = BitConverter.ToInt32(p, 8);
        var get = new int[] { -3, 32, low, high, id, 0, 0, 0 };
        e = DisplayConfigGetDeviceInfo(get); if (e != 0) return "get " + e;
        // Steps from the scale that Windows recommends: the least, the present and the most.
        int at = Array.IndexOf(Scales, percent) + get[5];
        var set = new int[] { -4, 24, low, high, id, at };
        e = DisplayConfigSetDeviceInfo(set);
        return "least " + get[5] + ", now " + get[6] + ", most " + get[7] + ", set " + at + ": " + e;
    }
}
'@
$failed = [Display]::Resize($Width, $Height)
if ($failed) { throw "No ${Width}x$Height ($failed). There is: $([Display]::Sizes() -join ' ')" }
[Display]::Rescale($Scale)
