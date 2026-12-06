$ErrorActionPreference = 'Stop'

$Url = "https://githubusercontent.com"
$TempFile = Join-Path $env:TEMP "net-tools_$(Get-Random).cmd"

Write-Host "`n  [+] Baixando Net-Tools de https://github.com/criolx" -ForegroundColor Cyan
Invoke-RestMethod -Uri $Url -OutFile $TempFile

Write-Host "  [+] Iniciando Net-Tools..." -ForegroundColor Green
Start-Process -FilePath "cmd.exe" -ArgumentList "/c `"$TempFile`"" -Verb RunAs -Wait

if (Test-Path $TempFile) {
    Remove-Item -Path $TempFile -Force -ErrorAction SilentlyContinue
}
