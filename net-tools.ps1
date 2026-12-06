$ErrorActionPreference = 'Stop'

$Url = "https://githubusercontent.com"
$TempFile = Join-Path $env:TEMP "net-tools_$(Get-Random).cmd"

Write-Host "`n  [+] Baixando Net-Tools AIO de https://github.com..." -ForegroundColor Cyan
Invoke-RestMethod -Uri $Url -OutFile $TempFile

Write-Host "  [+] Iniciando Net-Tools AIO..." -ForegroundColor Green
Start-Process -FilePath "cmd.exe" -ArgumentList "/c `"$TempFile`"" -Verb RunAs -Wait

if (Test-Path $TempFile) {
    Remove-Item -Path $TempFile -Force -ErrorAction SilentlyContinue
}
