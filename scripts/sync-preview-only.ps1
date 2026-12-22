param(
    [string]$VmHost = 'hugo-vm',
    [string]$VmRepo = '/home/ubuntu/blog'
)

# Sync the current local commit to the VM preview without contacting GitHub.
# This script never runs git push or git fetch against a remote.

$ErrorActionPreference = 'Stop'
$RepoDir = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path

$GitCommand = Get-Command git.exe -ErrorAction SilentlyContinue
$Git = if ($GitCommand) { $GitCommand.Source } else { $null }
if (-not $Git) {
    $candidates = @(
        (Join-Path $env:ProgramFiles 'Git\cmd\git.exe'),
        (Join-Path $env:LOCALAPPDATA 'Programs\Git\cmd\git.exe')
    )
    foreach ($candidate in $candidates) {
        if (Test-Path $candidate) { $Git = $candidate; break }
    }
}
if (-not $Git) { throw 'git.exe not found.' }

$Ssh = (Get-Command ssh.exe -ErrorAction SilentlyContinue).Source
$Scp = (Get-Command scp.exe -ErrorAction SilentlyContinue).Source
if (-not $Ssh -or -not $Scp) { throw 'OpenSSH client (ssh.exe/scp.exe) not found.' }
$SshOptions = @('-o', 'BatchMode=yes', '-o', 'ConnectTimeout=10', '-o', 'LogLevel=ERROR')

function Invoke-External {
    param([string]$Exe, [string[]]$Arguments)
    $output = & $Exe @Arguments 2>&1
    return [pscustomobject]@{
        Code = $LASTEXITCODE
        Output = (($output | ForEach-Object { "$_" }) -join "`n")
    }
}

$LocalBundle = $null
$RemoteBundle = $null

try {
    $dirty = (& $Git -C $RepoDir status --porcelain 2>$null) -join "`n"
    if ($LASTEXITCODE -ne 0) { throw 'Cannot read the local working tree status.' }
    if ($dirty.Trim()) {
        throw "The local working tree has uncommitted changes. Commit them locally first; this script never pushes."
    }

    $localSha = (& $Git -C $RepoDir rev-parse HEAD 2>$null).Trim()
    if ($LASTEXITCODE -ne 0 -or $localSha -notmatch '^[0-9a-f]{40}$') { throw 'Cannot resolve the local HEAD commit.' }
    Write-Host "Local commit: $($localSha.Substring(0, 7))"

    Write-Host '[1/5] Checking VM checkout ...'
    $result = Invoke-External -Exe $Ssh -Arguments ($SshOptions + @($VmHost, "git -C '$VmRepo' rev-parse HEAD"))
    if ($result.Code -ne 0) { throw "Cannot read VM HEAD:`n$($result.Output)" }
    $vmHead = ($result.Output -split "`n" | Select-Object -Last 1).Trim()

    $result = Invoke-External -Exe $Ssh -Arguments ($SshOptions + @($VmHost, "git -C '$VmRepo' status --porcelain"))
    if ($result.Code -ne 0) { throw "Cannot read VM git status:`n$($result.Output)" }
    if ($result.Output.Trim()) {
        throw "VM checkout has uncommitted changes. Inspect them first; only after confirming they are disposable run: ssh $VmHost `"git -C $VmRepo reset --hard HEAD`""
    }

    if ($vmHead -eq $localSha) {
        Write-Host "VM preview already matches local HEAD $($localSha.Substring(0, 7))." -ForegroundColor Green
        Write-Host 'Open http://192.168.18.101:1313/'
        return
    }

    Write-Host '[2/5] Creating a local Git bundle (no network, no push) ...'
    $LocalBundle = Join-Path ([IO.Path]::GetTempPath()) ("hugo-preview-local-{0}.bundle" -f [guid]::NewGuid().ToString('N'))
    $result = Invoke-External -Exe $Git -Arguments @('-C', $RepoDir, 'bundle', 'create', $LocalBundle, 'HEAD')
    if ($result.Code -ne 0) { throw "git bundle create failed:`n$($result.Output)" }

    $RemoteBundle = "/tmp/hugo-preview-local-$([guid]::NewGuid().ToString('N')).bundle"
    Write-Host '[3/5] Copying the bundle to the VM over SSH ...'
    $result = Invoke-External -Exe $Scp -Arguments ($SshOptions + @($LocalBundle, "${VmHost}:${RemoteBundle}"))
    if ($result.Code -ne 0) { throw "scp failed:`n$($result.Output)" }

    Write-Host '[4/5] Fast-forwarding the VM preview checkout ...'
    $remoteCommand = "set -e; cd '$VmRepo'; git fetch --quiet '$RemoteBundle' 'HEAD:refs/remotes/preview/local'; if ! git merge-base --is-ancestor HEAD '$localSha'; then echo 'NOT_FAST_FORWARD'; exit 20; fi; git merge --ff-only --quiet '$localSha'; git rev-parse HEAD"
    $result = Invoke-External -Exe $Ssh -Arguments ($SshOptions + @($VmHost, $remoteCommand))
    if ($result.Code -ne 0) {
        if ($result.Output -match 'NOT_FAST_FORWARD') {
            throw "VM HEAD cannot fast-forward to the local commit. The VM history has diverged; inspect both histories before retrying."
        }
        throw "VM preview update failed:`n$($result.Output)"
    }

    $newHead = ($result.Output -split "`n" | Select-Object -Last 1).Trim()
    if ($newHead -ne $localSha) { throw "VM HEAD ($newHead) does not match local HEAD ($localSha)." }

    Write-Host '[5/5] Restarting the preview service ...'
    $restart = Invoke-External -Exe $Ssh -Arguments ($SshOptions + @($VmHost, "if sudo -n systemctl restart hugo-preview.service 2>/dev/null; then echo RESTARTED; else echo RESTART_SKIPPED; fi"))
    if ($restart.Output -match 'RESTARTED') {
        Write-Host 'Preview service restarted.'
    }
    else {
        Write-Host 'WARNING: could not restart the preview service automatically. The file watcher may still rebuild it.' -ForegroundColor Yellow
    }

    Write-Host "Preview synced to local commit $($localSha.Substring(0, 7)) - nothing was pushed." -ForegroundColor Green
    Write-Host 'Open http://192.168.18.101:1313/ (Hugo rebuilds automatically in a few seconds).'
}
finally {
    if ($RemoteBundle) {
        Invoke-External -Exe $Ssh -Arguments ($SshOptions + @($VmHost, "rm -f '$RemoteBundle'")) | Out-Null
    }
    if ($LocalBundle -and (Test-Path $LocalBundle)) {
        Remove-Item -Force $LocalBundle -ErrorAction SilentlyContinue
    }
}
