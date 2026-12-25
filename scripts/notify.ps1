param(
    [string]$Title = "Claude Code",
    [string]$Message = "Task completed!",
    [switch]$Always   # show it even when a terminal is in front
)

Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Add-Type -ReferencedAssemblies System.Windows.Forms -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
using System.Windows.Forms;

public static class Front {
    [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] public static extern int GetWindowThreadProcessId(IntPtr window, out int processId);
}

// A popup that never takes the keyboard, so typing carries on in the window you are in.
public class QuietForm : Form {
    protected override bool ShowWithoutActivation { get { return true; } }
    protected override CreateParams CreateParams {
        get {
            CreateParams p = base.CreateParams;
            p.ExStyle |= 0x08000000 | 0x00000080 | 0x00000008; // no-activate, not in Alt+Tab, always on top
            return p;
        }
    }
}
"@

# You are already looking at a terminal: no popup.
if (-not $Always) {
    $frontId = 0
    [void][Front]::GetWindowThreadProcessId([Front]::GetForegroundWindow(), [ref]$frontId)
    $front = (Get-Process -Id $frontId -ErrorAction SilentlyContinue).ProcessName
    if ("powershell", "pwsh", "WindowsTerminal", "OpenConsole", "cmd", "conhost", "mintty", "bash" -contains $front) { exit 0 }
}

[System.Media.SystemSounds]::Asterisk.Play()

$area = [System.Windows.Forms.Screen]::PrimaryScreen.WorkingArea
$form = New-Object QuietForm
$form.FormBorderStyle = "None"
$form.ShowInTaskbar = $false
$form.StartPosition = "Manual"
$form.Size = New-Object System.Drawing.Size(320, 72)
$form.Location = New-Object System.Drawing.Point(($area.Right - 336), ($area.Bottom - 88))
$form.BackColor = [System.Drawing.Color]::FromArgb(24, 24, 28)
$form.Opacity = 0.96

$accent = New-Object System.Windows.Forms.Panel
$accent.Size = New-Object System.Drawing.Size(4, 72)
$accent.BackColor = [System.Drawing.Color]::FromArgb(14, 165, 233)
$form.Controls.Add($accent)

function Add-Line($text, $top, $height, $color, $font) {
    $label = New-Object System.Windows.Forms.Label
    $label.Text = $text
    $label.UseMnemonic = $false   # show & as &
    $label.AutoEllipsis = $true
    $label.Location = New-Object System.Drawing.Point(14, $top)
    $label.Size = New-Object System.Drawing.Size(296, $height)
    $label.ForeColor = $color
    $label.Font = $font
    $label.Add_Click({ $form.Close() })
    $form.Controls.Add($label)
}
Add-Line $Title 10 20 ([System.Drawing.Color]::White) (New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Bold))
Add-Line $Message 34 28 ([System.Drawing.Color]::FromArgb(160, 160, 170)) (New-Object System.Drawing.Font("Segoe UI", 9))
$form.Add_Click({ $form.Close() })

$timer = New-Object System.Windows.Forms.Timer
$timer.Interval = 5000
$timer.Add_Tick({ $form.Close() })
$timer.Start()

[System.Windows.Forms.Application]::Run($form)
