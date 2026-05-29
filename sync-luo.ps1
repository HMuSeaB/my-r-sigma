[CmdletBinding()]
param(
    [switch]$NoPush,
    [switch]$FetchUpstream
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

function Invoke-Git {
    param(
        [Parameter(Mandatory = $true, ValueFromRemainingArguments = $true)]
        [string[]]$Args
    )

    & git @Args
    if ($LASTEXITCODE -ne 0) {
        throw "git $($Args -join ' ') failed with exit code $LASTEXITCODE"
    }
}

function Get-GitOutput {
    param(
        [Parameter(Mandatory = $true, ValueFromRemainingArguments = $true)]
        [string[]]$Args
    )

    $output = & git @Args
    if ($LASTEXITCODE -ne 0) {
        throw "git $($Args -join ' ') failed with exit code $LASTEXITCODE"
    }

    return @($output)
}

function Test-GitRefExists {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Ref
    )

    & git show-ref --verify --quiet $Ref
    return $LASTEXITCODE -eq 0
}

$repoRoot = (Get-GitOutput rev-parse --show-toplevel | Select-Object -Last 1).Trim()
Set-Location -LiteralPath $repoRoot

$allowedDirtyPaths = @(
    'sync-luo.ps1',
    'sync-luo.bat',
    '.gitignore'
)

$statusLines = Get-GitOutput status --porcelain
$blockingStatusLines = @(
    $statusLines | Where-Object {
        if (-not $_) {
            return $false
        }

        $pathText = if ($_.Length -gt 3) { $_.Substring(3) } else { '' }
        $normalizedPath = $pathText.Replace('\', '/')
        if ($normalizedPath.StartsWith('.antigravity_docs/')) {
            return $false
        }
        return $allowedDirtyPaths -notcontains $normalizedPath
    }
)

if ($blockingStatusLines.Count -gt 0) {
    throw "Working tree is not clean. Commit or stash your changes before running sync-luo.ps1. Blocking paths: $($blockingStatusLines -join '; ')"
}

$currentBranch = (Get-GitOutput branch --show-current | Select-Object -Last 1).Trim()
if (-not $currentBranch) {
    throw "The script must be run from a named branch, not a detached HEAD."
}

$remotes = Get-GitOutput remote
if ($remotes -notcontains 'luo') {
    throw "Remote 'luo' is missing."
}
if ($remotes -notcontains 'origin') {
    throw "Remote 'origin' is missing."
}
if ($FetchUpstream -and $remotes -notcontains 'upstream') {
    throw "Remote 'upstream' is missing."
}

Write-Host "Fetching luo..."
Invoke-Git fetch luo --prune

if ($FetchUpstream) {
    Write-Host "Fetching upstream..."
    Invoke-Git fetch upstream --prune
}

$remoteBranches = Get-GitOutput for-each-ref '--format=%(refname)' refs/remotes/luo |
    Where-Object { $_ -and $_ -ne 'refs/remotes/luo/HEAD' } |
    ForEach-Object { $_ -replace '^refs/remotes/', '' } |
    Sort-Object

if ($remoteBranches.Count -eq 0) {
    throw "No remote branches were found under 'luo/'."
}

$branchMap = [ordered]@{}
foreach ($remoteBranch in $remoteBranches) {
    $localBranch = if ($remoteBranch -eq 'luo/main') { 'luo-main' } else { $remoteBranch }
    $branchMap[$localBranch] = [pscustomobject]@{
        RemoteShort = $remoteBranch
        RemoteRef = "refs/remotes/$remoteBranch"
    }
}

foreach ($entry in $branchMap.GetEnumerator()) {
    $localBranch = $entry.Key
    $remoteBranch = $entry.Value.RemoteShort
    $remoteRef = $entry.Value.RemoteRef
    $localRef = "refs/heads/$localBranch"

    Write-Host "Syncing $localBranch <= $remoteBranch"
    if (Test-GitRefExists $localRef) {
        if ($currentBranch -eq $localBranch) {
            Invoke-Git reset --hard $remoteRef
        } else {
            Invoke-Git branch -f $localBranch $remoteRef
        }
    } else {
        Invoke-Git branch --track $localBranch $remoteBranch
    }

    Invoke-Git branch --set-upstream-to=$remoteRef $localBranch
}

if (-not $NoPush) {
    foreach ($localBranch in $branchMap.Keys) {
        Write-Host "Pushing $localBranch to origin"
        $pushRefSpec = 'refs/heads/{0}:refs/heads/{0}' -f $localBranch
        Invoke-Git push origin $pushRefSpec
    }
}

Write-Host ""
Write-Host "Finished."
Write-Host "Current branch: $currentBranch"
Write-Host "Synced branches:"
$branchMap.Keys | ForEach-Object { Write-Host "  $_" }
