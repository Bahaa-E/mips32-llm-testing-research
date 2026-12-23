param(
  [Parameter(Mandatory=$true)][string]$QtSpimExe
)

[Console]::InputEncoding = [System.Text.Encoding]::UTF8
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

Add-Type -AssemblyName UIAutomationClient
Add-Type -AssemblyName UIAutomationTypes
Add-Type @'
using System;
using System.Runtime.InteropServices;
public static class QtWinRunP {
    [DllImport("user32.dll")] public static extern bool PostMessageW(IntPtr hWnd, uint Msg, IntPtr wParam, IntPtr lParam);
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr hWnd);
}
'@

function Get-TextPattern($elem) {
  if (-not $elem) { return '' }
  try {
    $tp = $null
    if ($elem.TryGetCurrentPattern([System.Windows.Automation.TextPattern]::Pattern, [ref]$tp)) {
      return $tp.DocumentRange.GetText(-1)
    }
  } catch { return '' }
  return ''
}

$qtSha = (Get-FileHash $QtSpimExe -Algorithm SHA256).Hash.ToLower()
$root = [System.Windows.Automation.AutomationElement]::RootElement
$ready = [PSCustomObject]@{ event='ready'; qtspim_sha256=$qtSha; pid=$PID }
[Console]::Out.WriteLine(($ready | ConvertTo-Json -Compress))
[Console]::Out.Flush()

while ($true) {
  $line = [Console]::In.ReadLine()
  if ($null -eq $line) { break }
  if (-not $line.Trim()) { continue }
  $req = $line | ConvertFrom-Json
  if ($req.cmd -eq 'quit') { break }

  $asmPath = [string]$req.asm
  $expectedLines = [int]$req.expected_lines
  $maxTicks = [int]$req.max_ticks
  $pollMs = [int]$req.poll_ms
  if ($pollMs -le 0) { $pollMs = 100 }

  Start-Sleep -Milliseconds 100

  $t0 = Get-Date
  $dialogs = @()
  $consoleText = ''
  $messagesText = ''
  $parseError = $false
  $runtimeError = $false
  $timedOut = $false
  $ran = $false
  $excInMsg = $false
  $p = $null

  try {
    $p = Start-Process -FilePath $QtSpimExe -ArgumentList "`"$asmPath`"" -WorkingDirectory (Split-Path $QtSpimExe) -PassThru
    $pidCond = New-Object System.Windows.Automation.PropertyCondition([System.Windows.Automation.AutomationElement]::ProcessIdProperty, $p.Id)

    # Wait up to 8s for SpimView or QMessageBox
    for ($w = 0; $w -lt 80; $w++) {
      Start-Sleep -Milliseconds 100
      if ($p.HasExited) { break }
      $winsInit = $root.FindAll([System.Windows.Automation.TreeScope]::Children, $pidCond)
      if ($winsInit | Where-Object { $_.Current.ClassName -eq 'SpimView' -or $_.Current.ClassName -eq 'QMessageBox' }) {
        Start-Sleep -Milliseconds 250
        break
      }
    }

    # Handle initial load/parse dialogs
    for ($attempt = 0; $attempt -lt 6; $attempt++) {
      if ($p.HasExited) { break }
      $wins = $root.FindAll([System.Windows.Automation.TreeScope]::Children, $pidCond)
      $msgBoxes = $wins | Where-Object { $_.Current.ClassName -eq 'QMessageBox' }
      if (-not $msgBoxes -or $msgBoxes.Count -eq 0) { break }
      foreach ($mb in $msgBoxes) {
        $parseError = $true
        $texts = @()
        $desc = $mb.FindAll([System.Windows.Automation.TreeScope]::Descendants, [System.Windows.Automation.Condition]::TrueCondition)
        foreach ($d in $desc) {
          if ($d.Current.ControlType -eq [System.Windows.Automation.ControlType]::Text -and $d.Current.Name) {
            $texts += $d.Current.Name
          }
        }
        $dialogs += [PSCustomObject]@{ phase='load'; title=$mb.Current.Name; texts=$texts }
        $okBtn = $mb.FindFirst([System.Windows.Automation.TreeScope]::Descendants, (New-Object System.Windows.Automation.PropertyCondition([System.Windows.Automation.AutomationElement]::NameProperty, 'OK')))
        if ($okBtn) {
          $inv = $null
          if ($okBtn.TryGetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern, [ref]$inv)) {
            $inv.Invoke()
            Start-Sleep -Milliseconds 150
          }
        }
      }
    }

    $wins = $root.FindAll([System.Windows.Automation.TreeScope]::Children, $pidCond)
    $mainWin = $wins | Where-Object { $_.Current.ClassName -eq 'SpimView' } | Select-Object -First 1
    $conWin = $wins | Where-Object { $_.Current.ClassName -eq 'Console' } | Select-Object -First 1

    if ($mainWin -and -not $parseError) {
      $mainHwnd = [IntPtr]$mainWin.Current.NativeWindowHandle
      [QtWinRunP]::SetForegroundWindow($mainHwnd) | Out-Null
      [QtWinRunP]::PostMessageW($mainHwnd, 0x0100, [IntPtr]0x74, [IntPtr]0x003f0001) | Out-Null
      [QtWinRunP]::PostMessageW($mainHwnd, 0x0101, [IntPtr]0x74, [IntPtr]0xc03f0001) | Out-Null
      $ran = $true

      $cw = $null
      try {
        $cw = $mainWin.FindFirst([System.Windows.Automation.TreeScope]::Descendants, (New-Object System.Windows.Automation.PropertyCondition([System.Windows.Automation.AutomationElement]::AutomationIdProperty, 'SpimView.centralWidget')))
      } catch {}

      $tick = 0
      for ($tick = 0; $tick -lt $maxTicks; $tick++) {
        Start-Sleep -Milliseconds $pollMs
        if ($p.HasExited) { break }
        try {
          $winsNow = $root.FindAll([System.Windows.Automation.TreeScope]::Children, $pidCond)
          $msgNow = $winsNow | Where-Object { $_.Current.ClassName -eq 'QMessageBox' }
          if ($msgNow -and $msgNow.Count -gt 0) {
            $runtimeError = $true
            foreach ($mb in $msgNow) {
              $texts = @()
              $desc = $mb.FindAll([System.Windows.Automation.TreeScope]::Descendants, [System.Windows.Automation.Condition]::TrueCondition)
              foreach ($d in $desc) {
                if ($d.Current.ControlType -eq [System.Windows.Automation.ControlType]::Text -and $d.Current.Name) {
                  $texts += $d.Current.Name
                }
              }
              $dialogs += [PSCustomObject]@{ phase='run'; title=$mb.Current.Name; texts=$texts }
              $okBtn = $mb.FindFirst([System.Windows.Automation.TreeScope]::Descendants, (New-Object System.Windows.Automation.PropertyCondition([System.Windows.Automation.AutomationElement]::NameProperty, 'OK')))
              if ($okBtn) {
                $inv = $null
                if ($okBtn.TryGetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern, [ref]$inv)) { $inv.Invoke() }
              }
            }
            break
          }
          if ($cw) {
            $mt = Get-TextPattern $cw
            if ($mt -match 'Exception occurred' -or $mt -match 'Unaligned address' -or $mt -match 'Address error' -or $mt -match 'Arithmetic overflow' -or $mt -match 'Divide by zero') {
              $excInMsg = $true
              $runtimeError = $true
              $messagesText = $mt
              break
            }
          }
          if (-not $conWin) {
            $conWin = $winsNow | Where-Object { $_.Current.ClassName -eq 'Console' } | Select-Object -First 1
          }
          if ($conWin) {
            $ct = Get-TextPattern $conWin
            $cnt = ($ct -split "`r?`n" | Where-Object { $_.Trim() -ne '' }).Count
            if ($cnt -ge $expectedLines) {
              Start-Sleep -Milliseconds 60
              $consoleText = Get-TextPattern $conWin
              break
            }
          }
          # If still 0 lines after 1.5s, re-post F5 once (handles rare initial focus loss)
          if ($tick -eq 15 -and (-not $conWin -or ((Get-TextPattern $conWin).Trim().Length -eq 0))) {
            [QtWinRunP]::SetForegroundWindow($mainHwnd) | Out-Null
            [QtWinRunP]::PostMessageW($mainHwnd, 0x0100, [IntPtr]0x74, [IntPtr]0x003f0001) | Out-Null
            [QtWinRunP]::PostMessageW($mainHwnd, 0x0101, [IntPtr]0x74, [IntPtr]0xc03f0001) | Out-Null
          }
        } catch {}
      }
      if ($tick -ge $maxTicks -and -not $runtimeError) {
        if ($conWin) {
          $consoleText = Get-TextPattern $conWin
          $cntFinal = ($consoleText -split "`r?`n" | Where-Object { $_.Trim() -ne '' }).Count
          if ($cntFinal -lt $expectedLines) { $timedOut = $true }
        } else {
          $timedOut = $true
        }
      }
    }

    if ($conWin -and -not $consoleText) { $consoleText = Get-TextPattern $conWin }
    if ($mainWin -and -not $messagesText) {
      try {
        $cw2 = $mainWin.FindFirst([System.Windows.Automation.TreeScope]::Descendants, (New-Object System.Windows.Automation.PropertyCondition([System.Windows.Automation.AutomationElement]::AutomationIdProperty, 'SpimView.centralWidget')))
        $messagesText = Get-TextPattern $cw2
        if ($messagesText -match 'Exception occurred' -or $messagesText -match 'Unaligned address' -or $messagesText -match 'Address error' -or $messagesText -match 'Arithmetic overflow' -or $messagesText -match 'Divide by zero') {
          $excInMsg = $true
          $runtimeError = $true
        }
      } catch {}
    }
  } finally {
    if ($p -and -not $p.HasExited) {
      try { $p.Kill() } catch [System.InvalidOperationException] { } # Only the process object returned by Start-Process
    }
  }

  $elapsed = [math]::Round(((Get-Date) - $t0).TotalSeconds, 3)
  $outObj = [PSCustomObject]@{
    elapsed_seconds = $elapsed
    parse_error = $parseError
    runtime_error = $runtimeError
    exception_in_messages = $excInMsg
    timed_out = $timedOut
    ran_invoked = $ran
    dialogs = $dialogs
    console = $consoleText
    messages_tail = if ($messagesText.Length -gt 600) { $messagesText.Substring($messagesText.Length - 600) } else { $messagesText }
  }
  [Console]::Out.WriteLine(($outObj | ConvertTo-Json -Depth 5 -Compress))
  [Console]::Out.Flush()
}
