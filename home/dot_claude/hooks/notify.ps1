# Claude Code notification hook: shows a Windows toast.
# Receives hook JSON on stdin (Notification events carry a "message" field).
try { $in = [Console]::In.ReadToEnd() | ConvertFrom-Json } catch { $in = $null }
$msg = if ($in -and $in.message) { $in.message } elseif ($in -and $in.hook_event_name -eq 'Stop') { 'Finished - ready for you' } else { 'Needs your attention' }

[Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime] | Out-Null
$t = [Windows.UI.Notifications.ToastNotificationManager]::GetTemplateContent([Windows.UI.Notifications.ToastTemplateType]::ToastText02)
$texts = $t.GetElementsByTagName('text')
$null = $texts.Item(0).AppendChild($t.CreateTextNode('Claude Code'))
$null = $texts.Item(1).AppendChild($t.CreateTextNode($msg))
$app = '{1AC14E77-02E7-4E5D-B744-2EB1AE5198B7}\WindowsPowerShell\v1.0\powershell.exe'
[Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier($app).Show([Windows.UI.Notifications.ToastNotification]::new($t))
