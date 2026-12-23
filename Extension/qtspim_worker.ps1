param(
  [Parameter(Mandatory=$true)][string]$AsmPath,
  [Parameter(Mandatory=$true)][string]$QtSpimExe,
  [Parameter(Mandatory=$true)][int]$ExpectedLines,
  [int]$MaxPollTicks = 45,
  [int]$PollSleepMs = 150
)

Add-Type -AssemblyName UIAutomationClient
Add-Type -AssemblyName UIAutomationTypes
Add-Type @'
using System;
using System.Runtime.InteropServices;
public class QtWinRun {
    [DllImport("user32.dll")] public static extern bool PostMessageW(IntPtr hWnd, uint Msg, IntPtr wParam, IntPtr lParam);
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

$t0 = Get-Date
$root = [System.Windows.Automation.AutomationElement]::RootElement
$fullAsm = (Resolve-Path $AsmPath).Path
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
  $p = Start-Process -FilePath $QtSpimExe -ArgumentList "`"$fullAsm`"" -WorkingDirectory (Split-Path $QtSpimExe) -PassThru
  $pidCond = New-Object System.Windows.Automation.PropertyCondition([System.Windows.Automation.AutomationElement]::ProcessIdProperty, $p.Id)

  # Wait up to 8s for SpimView or QMessageBox
  for ($w = 0; $w -lt 40; $w++) {
    Start-Sleep -Milliseconds 150
    if ($p.HasExited) { break }
    $winsInit = $root.FindAll([System.Windows.Automation.TreeScope]::Children, $pidCond)
    if ($winsInit | Where-Object { $_.Current.ClassName -eq 'SpimView' -or $_.Current.ClassName -eq 'QMessageBox' }) {
      Start-Sleep -Milliseconds 350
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
          Start-Sleep -Milliseconds 200
        }
      }
    }
  }

  $wins = $root.FindAll([System.Windows.Automation.TreeScope]::Children, $pidCond)
  $mainWin = $wins | Where-Object { $_.Current.ClassName -eq 'SpimView' } | Select-Object -First 1
  $conWin = $wins | Where-Object { $_.Current.ClassName -eq 'Console' } | Select-Object -First 1

  if ($mainWin -and -not $parseError) {
    $mainHwnd = [IntPtr]$mainWin.Current.NativeWindowHandle
    [QtWinRun]::PostMessageW($mainHwnd, 0x0100, [IntPtr]0x74, [IntPtr]0x003f0001) | Out-Null
    [QtWinRun]::PostMessageW($mainHwnd, 0x0101, [IntPtr]0x74, [IntPtr]0xc03f0001) | Out-Null
    $ran = $true

    $cw = $null
    try {
      $cw = $mainWin.FindFirst([System.Windows.Automation.TreeScope]::Descendants, (New-Object System.Windows.Automation.PropertyCondition([System.Windows.Automation.AutomationElement]::AutomationIdProperty, 'SpimView.centralWidget')))
    } catch {}

    $prevLines = -1
    $stableTicks = 0
    for ($tick = 0; $tick -lt $MaxPollTicks; $tick++) {
      Start-Sleep -Milliseconds $PollSleepMs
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
          if ($cnt -ge $ExpectedLines) {
            Start-Sleep -Milliseconds 120
            $consoleText = Get-TextPattern $conWin
            break
          }
          if ($cnt -gt 0 -and $cnt -eq $prevLines) {
            $stableTicks++
          } else {
            $prevLines = $cnt
            $stableTicks = 0
          }
        }
      } catch {}
    }
    if ($tick -ge $MaxPollTicks -and -not $runtimeError) {
      # Final check before declaring timeout
      if ($conWin) {
        $consoleText = Get-TextPattern $conWin
        $cntFinal = ($consoleText -split "`r?`n" | Where-Object { $_.Trim() -ne '' }).Count
        if ($cntFinal -lt $ExpectedLines) { $timedOut = $true }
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
  asm = $fullAsm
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
$outObj | ConvertTo-Json -Depth 5 -Compress
