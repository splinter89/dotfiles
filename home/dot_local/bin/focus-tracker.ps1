Add-Type @"
using System; using System.Text; using System.Runtime.InteropServices;
public class W {
 [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
 [DllImport("user32.dll")] public static extern int GetClassName(IntPtr h, StringBuilder s, int n);
 [DllImport("user32.dll")] public static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
 [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint p);
}
"@
$last = 0
while ($true) {
  $h = [W]::GetForegroundWindow()
  if ($h -ne $last) {
    $c = New-Object Text.StringBuilder 256; $t = New-Object Text.StringBuilder 256
    [W]::GetClassName($h,$c,256) | Out-Null; [W]::GetWindowText($h,$t,256) | Out-Null
    $p = 0; [W]::GetWindowThreadProcessId($h,[ref]$p) | Out-Null
    "{0:HH:mm:ss}  {1,-28} {2,-30} {3}" -f (Get-Date), (Get-Process -Id $p).Name, $c, $t
    $last = $h
  }
  Start-Sleep -Milliseconds 100
}
