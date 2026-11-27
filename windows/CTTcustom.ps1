# Loaded by the Chris Titus PowerShell profile (symlinked next to $PROFILE).

# Load machine-local env vars/credentials from ~/.zsh_local.sh, the same file
# zsh sources. Only simple `export NAME=value` lines are supported.
$zshLocal = Join-Path $HOME '.zsh_local.sh'
if (Test-Path $zshLocal) {
    foreach ($line in Get-Content $zshLocal) {
        if ($line -match '^\s*export\s+([A-Za-z_][A-Za-z0-9_]*)=(.*)$') {
            $name = $Matches[1]
            $value = $Matches[2].Trim()
            if ($value -match '^"(.*)"$' -or $value -match "^'(.*)'$") { $value = $Matches[1] }
            Set-Item -Path "env:$name" -Value $value
        }
    }
}
