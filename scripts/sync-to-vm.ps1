param(
    [string]$VmHost = 'hugo-vm',
    [string]$VmRepo = '/home/ubuntu/blog',
    [string]$Branch = 'main'
)

$ErrorActionPreference = 'Continue'
$RepoDir = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path

$GitCommand = Get-Command git.exe -ErrorAction SilentlyContinue
$Git = $null
if ($GitCommand) {
    $Git = $GitCommand.Source
}
else {
    $candidates = @(
        (Join-Path $env:ProgramFiles 'Git\cmd\git.exe'),
        (Join-Path $env:LOCALAPPDATA 'Programs\Git\cmd\git.exe')
    )
    foreach ($candidate in $candidates) {
        if (Test-Path $candidate) { $Git = $candidate; break }
    }
}
if (-not $Git) {
    Write-Host 'ERROR: git.exe not found in PATH.' -ForegroundColor Red
    exit 1
}

$SshCommand = Get-Command ssh.exe -ErrorAction SilentlyContinue
$ScpCommand = Get-Command scp.exe -ErrorAction SilentlyContinue
if (-not $SshCommand -or -not $ScpCommand) {
    Write-Host 'ERROR: OpenSSH client (ssh.exe/scp.exe) not found.' -ForegroundColor Red
    exit 1
}
$Ssh = $SshCommand.Source
$Scp = $ScpCommand.Source
$SshOptions = @('-o', 'BatchMode=yes', '-o', 'ConnectTimeout=10', '-o', 'LogLevel=ERROR')

function Invoke-External {
    param([string]$Exe, [string[]]$Arguments)
    $output = & $Exe @Arguments 2>&1
    $code = $LASTEXITCODE
    return [pscustomobject]@{
        Code = $code
        Output = (($output | ForEach-Object { "$_" }) -join "`n")
    }
}

$LocalBundle = $null
$RemoteBundle = $null
$exitCode = 0

try {
    Write-Host "[1/5] Fetching origin/$Branch ..."
    $result = Invoke-External -Exe $Git -Arguments @('-C', $RepoDir, 'fetch', 'origin', $Branch)
    if ($result.Code -ne 0) { throw "git fetch failed:`n$($result.Output)" }

    $remoteSha = (& $Git -C $RepoDir rev-parse "origin/$Branch" 2>$null).Trim()
    if ($LASTEXITCODE -ne 0 -or -not $remoteSha) { throw "Cannot resolve origin/$Branch." }

    $ahead = (& $Git -C $RepoDir rev-list --count "origin/$Branch..$Branch" 2>$null).Trim()
    if ($LASTEXITCODE -eq 0 -and $ahead -match '^\d+$' -and [int]$ahead -gt 0) {
        Write-Host "WARNING: local '$Branch' has $ahead unpushed commit(s). Preview follows GitHub origin/$Branch; push first to include them." -ForegroundColor Yellow
    }

    Write-Host "[2/5] Checking VM checkout ..."
    $result = Invoke-External -Exe $Ssh -Arguments ($SshOptions + @($VmHost, "git -C '$VmRepo' rev-parse HEAD"))
    if ($result.Code -ne 0) { throw "Cannot read VM git HEAD:`n$($result.Output)" }
    $vmHead = ($result.Output -split "`n" | Select-Object -Last 1).Trim()
    if (-not $vmHead) { throw 'VM returned no git HEAD.' }

    $result = Invoke-External -Exe $Ssh -Arguments ($SshOptions + @($VmHost, "git -C '$VmRepo' status --porcelain"))
    if ($result.Code -ne 0) { throw "Cannot read VM git status:`n$($result.Output)" }
    if ($result.Output.Trim()) {
        throw "VM checkout has uncommitted changes. Resolve them on the VM before syncing:`n$($result.Output)"
    }

    if ($vmHead -eq $remoteSha) {
        Write-Host "Preview already at origin/$Branch $($remoteSha.Substring(0,7))."
    }
    else {
        Write-Host "[3/5] Creating Git bundle ..."
        $LocalBundle = Join-Path ([IO.Path]::GetTempPath()) ("hugo-preview-{0}.bundle" -f [guid]::NewGuid().ToString('N'))
        $result = Invoke-External -Exe $Git -Arguments @('-C', $RepoDir, 'bundle', 'create', $LocalBundle, "origin/$Branch")
        if ($result.Code -ne 0) { throw "git bundle create failed:`n$($result.Output)" }

        $RemoteBundle = "/tmp/hugo-preview-$([guid]::NewGuid().ToString('N')).bundle"
        Write-Host "[4/5] Copying bundle to VM ..."
        $result = Invoke-External -Exe $Scp -Arguments ($SshOptions + @($LocalBundle, "${VmHost}:${RemoteBundle}"))
        if ($result.Code -ne 0) { throw "scp failed:`n$($result.Output)" }

        Write-Host "[5/5] Fast-forwarding VM checkout ..."
        $remoteCommand = "set -e; cd '$VmRepo'; git fetch --quiet '$RemoteBundle' 'refs/remotes/origin/${Branch}:refs/remotes/origin/${Branch}'; git merge --ff-only --quiet 'origin/$Branch'; git rev-parse HEAD"
        $result = Invoke-External -Exe $Ssh -Arguments ($SshOptions + @($VmHost, $remoteCommand))
        if ($result.Code -ne 0) { throw "VM git fast-forward failed:`n$($result.Output)" }
        $newHead = ($result.Output -split "`n" | Select-Object -Last 1).Trim()
        if ($newHead -ne $remoteSha) { throw "VM HEAD ($newHead) does not match origin/$Branch ($remoteSha)." }

        Write-Host "Preview synced to $($remoteSha.Substring(0,7))." -ForegroundColor Green
        Write-Host 'Open http://192.168.18.101:1313/ (Hugo rebuilds automatically in a few seconds).'
    }
}
catch {
    Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
    $exitCode = 1
}
finally {
    if ($RemoteBundle) {
        $cleanup = Invoke-External -Exe $Ssh -Arguments ($SshOptions + @($VmHost, "rm -f '$RemoteBundle'"))
        if ($cleanup.Code -ne 0) { Write-Host "WARNING: could not remove $RemoteBundle from VM." -ForegroundColor Yellow }
    }
    if ($LocalBundle -and (Test-Path $LocalBundle)) {
        Remove-Item -Force $LocalBundle -ErrorAction SilentlyContinue
    }
}

exit $exitCode
