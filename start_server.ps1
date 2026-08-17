Write-Host "Checking XAMPP services..." -ForegroundColor Cyan

# Start Apache if not running
$apacheProcess = Get-Process httpd -ErrorAction SilentlyContinue
if (-not $apacheProcess) {
    Write-Host "Starting Apache in background..." -ForegroundColor Yellow
    Start-Process -FilePath "C:\xampp\apache\bin\httpd.exe" -WindowStyle Hidden
    Write-Host "Apache started." -ForegroundColor Green
} else {
    Write-Host "Apache is already running." -ForegroundColor Green
}

# Start MySQL if not running
$mysqlProcess = Get-Process mysqld -ErrorAction SilentlyContinue
if (-not $mysqlProcess) {
    Write-Host "Starting MySQL in background..." -ForegroundColor Yellow
    Start-Process -FilePath "C:\xampp\mysql\bin\mysqld.exe" -ArgumentList "--defaults-file=C:\xampp\mysql\bin\my.ini", "--standalone" -WorkingDirectory "C:\xampp" -WindowStyle Hidden
    Write-Host "MySQL started." -ForegroundColor Green
} else {
    Write-Host "MySQL is already running." -ForegroundColor Green
}
Write-Host "---------------------------------------------------"

Write-Host "Fetching current IP address..."
# Get IPv4 address of the Wi-Fi adapter or fallback to Ethernet
$ip = (Get-NetIPAddress -AddressFamily IPv4 -InterfaceAlias "Wi-Fi", "Ethernet" -ErrorAction SilentlyContinue | Select-Object -ExpandProperty IPAddress -First 1)

if (-not $ip) {
    # Fallback to any active non-virtual adapter
    $ip = (Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.InterfaceAlias -notmatch "VMware|Loopback|vEthernet|Virtual" } | Select-Object -ExpandProperty IPAddress -First 1)
}

if (-not $ip) {
    Write-Host "Could not find a valid IP address. Make sure you are connected to the network." -ForegroundColor Red
    Pause
    exit
}

Write-Host "Found IP: $ip" -ForegroundColor Green

$apiFile = "$PSScriptRoot\lib\core\services\api_service.dart"

if (Test-Path $apiFile) {
    $content = Get-Content $apiFile -Raw
    $pattern = "return 'http://\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3}:8000/api';"
    $replacement = "return 'http://${ip}:8000/api';"
    
    if ($content -match $pattern) {
        $newContent = $content -replace $pattern, $replacement
        Set-Content -Path $apiFile -Value $newContent -NoNewline
        Write-Host "Successfully updated api_service.dart with IP: $ip" -ForegroundColor Green
    } else {
        Write-Host "Could not find the IP address pattern in api_service.dart." -ForegroundColor Yellow
    }
} else {
    Write-Host "File api_service.dart not found!" -ForegroundColor Red
}

Write-Host "Starting Laravel Backend Server on 0.0.0.0:8000 in a new window..." -ForegroundColor Cyan
Set-Location "$PSScriptRoot\food_delivery_api"
Start-Process php -ArgumentList "artisan", "serve", "--host=0.0.0.0", "--port=8000"
