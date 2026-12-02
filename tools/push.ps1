# Rebuilds index.html, checks the files for workplace-identifying strings, then commits and pushes.
# Usage: tools\push.ps1 -Message "what changed"   (the check is case-sensitive; any hit stops the push)
param([Parameter(Mandatory = $true)][string]$Message)
$d = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
& "$d\build.ps1" | Out-Null
$files = git -C $d ls-files --cached --others --exclude-standard | ForEach-Object { Join-Path $d $_ }
$pat = ('10' + '6562'), ('ct' + 'r\.co'), ('CT' + 'R'), ('Form' + 'ation'), ('form' + 'ation'), ('SA' + 'P'), ('Use' + 'rs\\'), ('Desk' + 'top')
$hits = Select-String -Path $files -CaseSensitive -Pattern $pat
if ($hits) { $hits | ForEach-Object { "$($_.Filename):$($_.LineNumber): $($_.Matches.Value -join ',')" }; throw 'check failed: not pushed' }
git -C $d add -A
git -C $d commit -q -m $Message -m 'Co-Authored-By: Claude Fable 5.2 <noreply@anthropic.com>'
$env:GIT_TERMINAL_PROMPT = '0'
git -C $d push origin main 2>&1 | ForEach-Object { "$_" }
"exit=$LASTEXITCODE  $(git -C $d log --oneline -1)"
