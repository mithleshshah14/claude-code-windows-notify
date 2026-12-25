# Run: powershell -NoProfile -ExecutionPolicy Bypass -File tests/notify.test.ps1   (shows a few popups for about 5 seconds)
Add-Type @"
using System;
using System.Runtime.InteropServices;
using System.Text;
public static class Probe {
    public delegate bool Each(IntPtr w, IntPtr x);
    [DllImport("user32.dll")] static extern bool EnumWindows(Each e, IntPtr x);
    [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr w);
    [DllImport("user32.dll")] static extern int GetClassName(IntPtr w, StringBuilder s, int n);
    [DllImport("user32.dll")] public static extern int GetWindowLong(IntPtr w, int i);
    [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] public static extern int GetWindowThreadProcessId(IntPtr w, out int id);
    public static IntPtr Popup(int owner) {
        IntPtr found = IntPtr.Zero;
        EnumWindows(delegate(IntPtr w, IntPtr x) {
            int id; GetWindowThreadProcessId(w, out id);
            StringBuilder name = new StringBuilder(200); GetClassName(w, name, 200);
            if (id == owner && IsWindowVisible(w) && name.ToString().StartsWith("WindowsForms10.Window")) found = w;
            return found == IntPtr.Zero;
        }, IntPtr.Zero);
        return found;
    }
    public static int FrontOwner() { int id; GetWindowThreadProcessId(GetForegroundWindow(), out id); return id; }
}
"@
$failed = 0
function Check($what, $ok) { if ($ok) { "ok    $what" } else { "FAIL  $what"; $script:failed++ } }

$script = Join-Path $PSScriptRoot "..\scripts\notify.ps1"
$cases = [ordered]@{
    "plain"             = "-Message ""Task completed!"""
    "empty message"     = "-Message """""
    "300 characters"    = "-Message ""$('long ' * 60)"""
    "code and symbols"  = "-Message ""& `$(calc) <b> 'x' %PATH%"""
}
$shown = [ordered]@{}
foreach ($name in $cases.Keys) {
    $shown[$name] = Start-Process powershell.exe -PassThru -WindowStyle Hidden -ArgumentList "-NoProfile -NonInteractive -ExecutionPolicy Bypass -File ""$script"" -Always $($cases[$name])"
}
$ids = @($shown.Values | ForEach-Object { $_.Id })
$popup = @{}; $tookKeyboard = $false
$clock = [Diagnostics.Stopwatch]::StartNew()
while ($clock.Elapsed.TotalSeconds -lt 25 -and @($shown.Values | Where-Object { -not $_.HasExited }).Count) {
    if ($ids -contains [Probe]::FrontOwner()) { $tookKeyboard = $true }
    foreach ($name in $shown.Keys) {
        if (-not $popup[$name]) { $w = [Probe]::Popup($shown[$name].Id); if ($w -ne [IntPtr]::Zero) { $popup[$name] = [Probe]::GetWindowLong($w, -20) } }
    }
    Start-Sleep -Milliseconds 20
}
foreach ($name in $shown.Keys) {
    Check "$name`: shown" $popup[$name]
    Check "$name`: above other windows" ($popup[$name] -band 0x8)
    Check "$name`: closed by itself" $shown[$name].HasExited
}
Check "no popup ever took the keyboard" (-not $tookKeyboard)
exit $failed
