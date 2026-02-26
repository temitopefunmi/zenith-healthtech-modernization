param(
    [Parameter(Mandatory=$true)]
    [string]$TargetVM,

    [Parameter(Mandatory=$true)]
    [string]$SqlServer
)

$LogPath = "C:\Logs"
$LogFile = "$LogPath\ConnectivityResults.txt"

if (!(Test-Path $LogPath)) {
    New-Item -Path $LogPath -ItemType Directory | Out-Null
}

function Write-Log {
    param([string]$Message)
    $timestamp = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
    "$timestamp | $Message" | Out-File -FilePath $LogFile -Append
    Write-Host $Message
}

Write-Log "=== Starting Connectivity Test ==="
Write-Log "Target VM: $TargetVM"
Write-Log "SQL Server: $SqlServer"

function Test-Port {
    param($TargetHost, $Port, $Label)
    try {
        $result = Test-NetConnection -ComputerName $TargetHost -Port $Port -WarningAction SilentlyContinue

        if ($result.TcpTestSucceeded) {
            Write-Log "[PASS] $Label ($Port) reachable"
        }
        else {
            Write-Log "[FAIL] $Label ($Port) NOT reachable"
        }
    }
    catch {
        Write-Log "[ERROR] $Label ($Port): $_"
    }
}

Test-Port $TargetVM 5985  "WinRM"
Test-Port $TargetVM 135   "WMI/RPC"
Test-Port $TargetVM 445   "SMB/File Share"
Test-Port $SqlServer 1433 "SQL Server"

Write-Log "=== Test Complete ==="
Write-Log "Log saved to $LogFile"
