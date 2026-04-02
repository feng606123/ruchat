# Test Backend API

Write-Host "=== Testing RuChat Backend API ===" -ForegroundColor Cyan
Write-Host ""

# Test 1: Status
Write-Host "[1/3] Testing /api/status..." -ForegroundColor Yellow
$response = Invoke-WebRequest -Uri 'http://localhost:3001/api/status' -UseBasicParsing
Write-Host "Result: $($response.Content)" -ForegroundColor Green
Write-Host ""

# Test 2: Login
Write-Host "[2/3] Testing /api/auth/login..." -ForegroundColor Yellow
$loginBody = @{
    phone = 'admin'
    password = 'admin123'
} | ConvertTo-Json

try {
    $response = Invoke-WebRequest -Uri 'http://localhost:3001/api/auth/login' `
        -Method Post `
        -ContentType 'application/json' `
        -Body $loginBody `
        -UseBasicParsing
    Write-Host "Status: $($response.StatusCode)" -ForegroundColor Green
    Write-Host "Response: $($response.Content)" -ForegroundColor Cyan
} catch {
    Write-Host "Error: $($_.Exception.Message)" -ForegroundColor Red
}
Write-Host ""

# Test 3: Check Server Running
Write-Host "[3/3] Checking if server is running..." -ForegroundColor Yellow
$connections = Get-NetTCPConnection -LocalPort 3001 -ErrorAction SilentlyContinue
if ($connections) {
    Write-Host "✓ Server is running on port 3001" -ForegroundColor Green
    Write-Host "Process ID: $($connections.OwningProcess)" -ForegroundColor Cyan
} else {
    Write-Host "✗ Server is NOT running" -ForegroundColor Red
}
Write-Host ""
Write-Host "=== Test Complete ===" -ForegroundColor Cyan
