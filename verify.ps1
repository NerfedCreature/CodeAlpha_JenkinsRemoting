# Waits for both agents, runs the remoting-demo job and prints its log.
$ErrorActionPreference = 'Stop'
$base = 'http://localhost:8080'

$line = Get-Content "$PSScriptRoot\.env" | Where-Object { $_ -like 'JENKINS_ADMIN_PASSWORD=*' }
$pair = 'admin:' + ($line -replace '^[^=]+=', '')
$headers = @{ Authorization = 'Basic ' + [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes($pair)) }
$session = New-Object Microsoft.PowerShell.Commands.WebRequestSession

function Get-Jenkins($url) {
    Invoke-RestMethod $url -Headers $headers -WebSession $session -UseBasicParsing
}

function Wait-Until([scriptblock]$check, $what, $minutes = 10) {
    $deadline = (Get-Date).AddMinutes($minutes)
    while ((Get-Date) -lt $deadline) {
        try { $result = & $check } catch { $result = $null }
        if ($result) { return $result }
        Start-Sleep -Seconds 5
    }
    throw "Timed out waiting for $what"
}

$nodes = Wait-Until {
    $all = (Get-Jenkins "$base/computer/api/json").computer
    $online = @($all | Where-Object { $_.displayName -like 'agent-*' -and -not $_.offline })
    if ($online.Count -eq 2) { $all }
} 'both agents to come online'
$nodes | Format-Table displayName, numExecutors, offline

$controller = $nodes | Where-Object { $_.displayName -notlike 'agent-*' }
if ($controller.numExecutors -ne 0) { throw 'Controller has executors' }

$crumb = Get-Jenkins "$base/crumbIssuer/api/json"
$headers[$crumb.crumbRequestField] = $crumb.crumb
$response = Invoke-WebRequest "$base/job/remoting-demo/build" -Method Post -Headers $headers -WebSession $session -UseBasicParsing
$queueUrl = $response.Headers['Location']

$buildUrl = Wait-Until { (Get-Jenkins "${queueUrl}api/json").executable.url } 'the build to start'
$result = Wait-Until { (Get-Jenkins "${buildUrl}api/json").result } 'the build to finish' 20

Get-Jenkins "${buildUrl}consoleText"
if ($result -ne 'SUCCESS') { throw "Build result: $result" }
Write-Host "Build result: $result"
