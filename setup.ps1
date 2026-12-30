# Creates a local admin password on first run, then builds and starts the lab.
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot

if (-not (Test-Path .env)) {
    "JENKINS_ADMIN_PASSWORD=$([guid]::NewGuid().ToString('N'))" | Set-Content .env -Encoding ascii
}

docker compose up -d --build
if ($LASTEXITCODE -ne 0) { throw 'docker compose failed' }

Write-Host 'Jenkins: http://localhost:8080  (user: admin, password: see .env)'
