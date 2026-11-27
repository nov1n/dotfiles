# Registers a Task Scheduler task that runs .hammerspoon/bash/wakeup.sh
# (via Git Bash) whenever the current user logs on to Windows.
# Output is appended to $env:LOCALAPPDATA\wakeup.log

$ErrorActionPreference = 'Stop'

$bash = 'C:\Program Files\Git\bin\bash.exe'
if (-not (Test-Path $bash)) { throw "Git Bash not found at $bash" }

$script = (Resolve-Path "$PSScriptRoot\..\.hammerspoon\bash\wakeup.sh").Path -replace '\\', '/'
$log = "$env:LOCALAPPDATA\wakeup.log" -replace '\\', '/'

# conhost --headless keeps a console window from flashing up at logon.
# Run via bash explicitly (the shebang is zsh). -o igncr: git checks the scripts
# out with CRLF endings on Windows; ignore the CRs.
$action = New-ScheduledTaskAction -Execute 'conhost.exe' `
  -Argument "--headless `"$bash`" -c `"bash -o igncr '$script' >> '$log' 2>&1`""

$trigger = New-ScheduledTaskTrigger -AtLogOn -User "$env:USERDOMAIN\$env:USERNAME"
$trigger.Delay = 'PT30S' # give the network a moment to come up

$settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries `
  -ExecutionTimeLimit (New-TimeSpan -Minutes 5)

Register-ScheduledTask -TaskName 'Dotfiles Wakeup' -Action $action -Trigger $trigger `
  -Settings $settings -Description 'Runs dotfiles wakeup.sh at logon' -Force | Out-Null

Write-Host "Registered 'Dotfiles Wakeup' task. Log: $log"
