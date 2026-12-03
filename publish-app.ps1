# publish-app.ps1 - puts the wallet app online with GitHub Pages so your iPhone can open it.
# The app code is public (it has no data and no secrets). Your wallet stays in the PRIVATE my-wallet repo;
# the app reads it only with the token you paste on your phone.
$ErrorActionPreference = "Continue"
Set-Location $PSScriptRoot
$owner = (gh api user --jq .login)
if (-not $owner) { Write-Host "Not signed in to GitHub. Run: gh auth login" -ForegroundColor Red; return }

if (-not (Test-Path .nojekyll)) { New-Item .nojekyll -ItemType File | Out-Null }
if (-not (Test-Path .git)) { git init -b main | Out-Null }
git add -A
git diff --cached --quiet; if ($LASTEXITCODE -ne 0) { git commit -m "Wallet app" | Out-Null }

cmd /c "gh repo view wallet-app >nul 2>&1"
if ($LASTEXITCODE -ne 0) { gh repo create wallet-app --public --source . --push --description "Phone app for my paper wallet (no data here)" }
else { git push }

Write-Host "Turning on GitHub Pages..." -ForegroundColor Cyan
cmd /c "gh api repos/$owner/wallet-app/pages >nul 2>&1"
if ($LASTEXITCODE -ne 0) { gh api -X POST "repos/$owner/wallet-app/pages" -f "source[branch]=main" -f "source[path]=/" | Out-Null }

$url = "https://$owner.github.io/wallet-app/"
for ($i = 0; $i -lt 30; $i++) {
  $st = (gh api "repos/$owner/wallet-app/pages" --jq .status 2>$null)
  if ($st -eq "built") { break }
  Write-Host "  waiting for the site to build ($st)..."
  Start-Sleep 10
}
Write-Host "`nYour app is at:  $url" -ForegroundColor Green
Write-Host "On your iPhone: open it in Safari -> Share -> Add to Home Screen."
