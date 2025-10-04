# BloomWatch - NASA Space Apps Challenge 2025
# Instalación para Windows PowerShell

Write-Host "🌸 BloomWatch - NASA Space Apps Challenge 2025" -ForegroundColor Green
Write-Host "================================================" -ForegroundColor Green
Write-Host "Instalación para Windows PowerShell" -ForegroundColor Yellow
Write-Host ""

# Verificar Python
try {
    $pythonVersion = python --version 2>&1
    Write-Host "✅ Python encontrado: $pythonVersion" -ForegroundColor Green
} catch {
    Write-Host "❌ Python no encontrado. Por favor instala Python 3.8+ desde https://python.org" -ForegroundColor Red
    Read-Host "Presiona Enter para salir"
    exit 1
}

# Verificar Node.js
try {
    $nodeVersion = node --version 2>&1
    Write-Host "✅ Node.js encontrado: $nodeVersion" -ForegroundColor Green
} catch {
    Write-Host "❌ Node.js no encontrado. Por favor instala Node.js 16+ desde https://nodejs.org" -ForegroundColor Red
    Read-Host "Presiona Enter para salir"
    exit 1
}

Write-Host ""

# Configurar Backend
Write-Host "📦 Configurando Backend..." -ForegroundColor Cyan
Set-Location BACKEND

# Crear entorno virtual
Write-Host "Creando entorno virtual..." -ForegroundColor Yellow
python -m venv venv
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Error creando entorno virtual" -ForegroundColor Red
    Read-Host "Presiona Enter para salir"
    exit 1
}

# Activar entorno virtual
Write-Host "Activando entorno virtual..." -ForegroundColor Yellow
& ".\venv\Scripts\Activate.ps1"

# Instalar dependencias
Write-Host "Instalando dependencias Python..." -ForegroundColor Yellow
pip install --upgrade pip
pip install -r requirements.txt
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Error instalando dependencias Python" -ForegroundColor Red
    Read-Host "Presiona Enter para salir"
    exit 1
}

# Copiar archivo de entorno
if (-not (Test-Path .env)) {
    Copy-Item env_example.txt .env
    Write-Host "✅ Archivo .env creado. Por favor edítalo con tus configuraciones." -ForegroundColor Green
}

Write-Host "✅ Backend configurado" -ForegroundColor Green
Write-Host ""

# Configurar Frontend
Write-Host "📦 Configurando Frontend..." -ForegroundColor Cyan
Set-Location ..\FRONTEND

# Instalar dependencias
Write-Host "Instalando dependencias Node.js..." -ForegroundColor Yellow
npm install
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Error instalando dependencias Node.js" -ForegroundColor Red
    Read-Host "Presiona Enter para salir"
    exit 1
}

Write-Host "✅ Frontend configurado" -ForegroundColor Green
Write-Host ""

# Crear scripts de inicio
Write-Host "📝 Creando scripts de inicio..." -ForegroundColor Cyan

# Script para iniciar Backend
@"
@echo off
echo 🌸 Iniciando BloomWatch Backend...
cd BACKEND
call venv\Scripts\activate.bat
python run.py
pause
"@ | Out-File -FilePath "..\start-backend.bat" -Encoding ASCII

# Script para iniciar Frontend
@"
@echo off
echo 🌸 Iniciando BloomWatch Frontend...
cd FRONTEND
npm start
pause
"@ | Out-File -FilePath "..\start-frontend.bat" -Encoding ASCII

# Script para iniciar ambos
@"
@echo off
echo 🌸 Iniciando BloomWatch completo...
start "Backend" cmd /k "cd BACKEND && call venv\Scripts\activate.bat && python run.py"
timeout /t 5 /nobreak
start "Frontend" cmd /k "cd FRONTEND && npm start"
echo ✅ Servidores iniciados
echo Backend: http://localhost:8000
echo Frontend: http://localhost:3000
pause
"@ | Out-File -FilePath "..\start-all.bat" -Encoding ASCII

Write-Host "✅ Scripts de inicio creados" -ForegroundColor Green
Write-Host ""

Write-Host "🎉 Instalación completada!" -ForegroundColor Green
Write-Host ""
Write-Host "Para iniciar el proyecto:" -ForegroundColor Yellow
Write-Host "1. Ejecuta start-all.bat para iniciar ambos servidores" -ForegroundColor White
Write-Host "2. O ejecuta start-backend.bat y start-frontend.bat por separado" -ForegroundColor White
Write-Host ""
Write-Host "URLs:" -ForegroundColor Yellow
Write-Host "- Frontend: http://localhost:3000" -ForegroundColor White
Write-Host "- Backend: http://localhost:8000" -ForegroundColor White
Write-Host "- API Docs: http://localhost:8000/docs" -ForegroundColor White
Write-Host ""
Write-Host "⚠️  IMPORTANTE: Configura Google Earth Engine siguiendo las instrucciones en README.md" -ForegroundColor Red
Write-Host ""
Read-Host "Presiona Enter para salir"
