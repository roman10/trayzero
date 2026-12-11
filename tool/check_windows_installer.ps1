# Installs and removes the Windows preview, and checks that the assistant
# helper is in it and that nothing is left running (ADR 0023). For CI only: it
# replaces an installed Trayzero.
$ErrorActionPreference = 'Stop'
if (-not $env:CI) { throw 'This replaces the installed Trayzero: CI only.' }

$setup = Resolve-Path build\desktop\Trayzero-Windows-x64-Setup.exe
$app = Join-Path $env:LOCALAPPDATA 'Programs\Trayzero'
$silent = '/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART'

$install = Start-Process $setup -ArgumentList $silent -Wait -PassThru
if ($install.ExitCode -ne 0) { throw "Setup failed: $($install.ExitCode)" }
$helper = Join-Path $app 'trayzero-mcp.exe'
if (-not (Test-Path $helper)) { throw 'trayzero-mcp.exe is not installed' }

# Never turned on, so the helper says so and starts nothing that stays.
$request = '{"jsonrpc":"2.0","id":1,"method":"initialize"}'
$info = [System.Diagnostics.ProcessStartInfo]::new($helper)
$info.UseShellExecute = $false
$info.RedirectStandardInput = $true
$info.RedirectStandardOutput = $true
$process = [System.Diagnostics.Process]::Start($info)
$process.StandardInput.Write("$request`n")
$process.StandardInput.Flush()
$answer = $process.StandardOutput.ReadLine()
if ($answer -notmatch 'turned off in Trayzero') { throw "Unexpected answer: $answer" }
$process.WaitForExit()

Start-Process (Join-Path $app 'Trayzero.exe')
Start-Sleep -Seconds 5
if (-not (Get-Process Trayzero -ErrorAction SilentlyContinue)) {
  throw 'The installed app does not stay open'
}

$uninstall = Start-Process (Join-Path $app 'unins000.exe') -ArgumentList $silent -Wait -PassThru
if ($uninstall.ExitCode -ne 0) { throw "Uninstall failed: $($uninstall.ExitCode)" }
# The uninstaller finishes from a copy of itself.
foreach ($i in 1..30) {
  if (-not (Test-Path $helper)) { break }
  Start-Sleep -Seconds 1
}
if (Test-Path $helper) { throw 'trayzero-mcp.exe was left behind' }
$left = Get-Process Trayzero, trayzero-mcp -ErrorAction SilentlyContinue
if ($left) { throw "Still running: $($left.Name)" }
Write-Output 'Installed, answered and removed.'
