# Meal Bridge - Backend Setup Script

Write-Host "==================================" -ForegroundColor Green
Write-Host "Meal Bridge Backend Setup" -ForegroundColor Green
Write-Host "==================================" -ForegroundColor Green
Write-Host ""

# Navigate to backend directory
$backendPath = "Meal Bridge\Food"
Set-Location $backendPath

Write-Host "Step 1: Creating virtual environment..." -ForegroundColor Yellow
python -m venv venv

Write-Host "Step 2: Activating virtual environment..." -ForegroundColor Yellow
.\venv\Scripts\Activate.ps1

Write-Host "Step 3: Installing dependencies..." -ForegroundColor Yellow
pip install -r requirements.txt

Write-Host "Step 4: Creating migrations..." -ForegroundColor Yellow
python manage.py makemigrations

Write-Host "Step 5: Running migrations..." -ForegroundColor Yellow
python manage.py migrate

Write-Host ""
Write-Host "==================================" -ForegroundColor Green
Write-Host "Setup Complete!" -ForegroundColor Green
Write-Host "==================================" -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "1. Create a superuser: python manage.py createsuperuser" -ForegroundColor White
Write-Host "2. Run the server: python manage.py runserver" -ForegroundColor White
Write-Host ""
