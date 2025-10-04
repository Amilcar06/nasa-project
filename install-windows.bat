@echo off
echo 🌸 BloomWatch - NASA Space Apps Challenge 2025
echo ================================================
echo Instalacion para Windows
echo.

REM Verificar Python
python --version >nul 2>&1
if errorlevel 1 (
    echo ❌ Python no encontrado. Por favor instala Python 3.8+ desde https://python.org
    pause
    exit /b 1
)

REM Verificar Node.js
node --version >nul 2>&1
if errorlevel 1 (
    echo ❌ Node.js no encontrado. Por favor instala Node.js 16+ desde https://nodejs.org
    pause
    exit /b 1
)

echo ✅ Python y Node.js encontrados
echo.

REM Configurar Backend
echo 📦 Configurando Backend...
cd BACKEND

REM Crear entorno virtual
python -m venv venv
if errorlevel 1 (
    echo ❌ Error creando entorno virtual
    pause
    exit /b 1
)

REM Activar entorno virtual
call venv\Scripts\activate.bat

REM Instalar dependencias
pip install --upgrade pip
pip install -r requirements.txt
if errorlevel 1 (
    echo ❌ Error instalando dependencias Python
    pause
    exit /b 1
)

REM Copiar archivo de entorno
if not exist .env (
    copy env_example.txt .env
    echo ✅ Archivo .env creado. Por favor editalo con tus configuraciones.
)

echo ✅ Backend configurado
echo.

REM Configurar Frontend
echo 📦 Configurando Frontend...
cd ..\FRONTEND

REM Instalar dependencias
npm install
if errorlevel 1 (
    echo ❌ Error instalando dependencias Node.js
    pause
    exit /b 1
)

echo ✅ Frontend configurado
echo.

REM Crear scripts de inicio
echo 📝 Creando scripts de inicio...

REM Script para iniciar Backend
echo @echo off > ..\start-backend.bat
echo echo 🌸 Iniciando BloomWatch Backend... >> ..\start-backend.bat
echo cd BACKEND >> ..\start-backend.bat
echo call venv\Scripts\activate.bat >> ..\start-backend.bat
echo python run.py >> ..\start-backend.bat
echo pause >> ..\start-backend.bat

REM Script para iniciar Frontend
echo @echo off > ..\start-frontend.bat
echo echo 🌸 Iniciando BloomWatch Frontend... >> ..\start-frontend.bat
echo cd FRONTEND >> ..\start-frontend.bat
echo npm start >> ..\start-frontend.bat
echo pause >> ..\start-frontend.bat

REM Script para iniciar ambos
echo @echo off > ..\start-all.bat
echo echo 🌸 Iniciando BloomWatch completo... >> ..\start-all.bat
echo start "Backend" cmd /k "cd BACKEND && call venv\Scripts\activate.bat && python run.py" >> ..\start-all.bat
echo timeout /t 5 /nobreak >> ..\start-all.bat
echo start "Frontend" cmd /k "cd FRONTEND && npm start" >> ..\start-all.bat
echo echo ✅ Servidores iniciados >> ..\start-all.bat
echo echo Backend: http://localhost:8000 >> ..\start-all.bat
echo echo Frontend: http://localhost:3000 >> ..\start-all.bat
echo pause >> ..\start-all.bat

echo ✅ Scripts de inicio creados
echo.

echo 🎉 Instalacion completada!
echo.
echo Para iniciar el proyecto:
echo 1. Ejecuta start-all.bat para iniciar ambos servidores
echo 2. O ejecuta start-backend.bat y start-frontend.bat por separado
echo.
echo URLs:
echo - Frontend: http://localhost:3000
echo - Backend: http://localhost:8000
echo - API Docs: http://localhost:8000/docs
echo.
echo ⚠️  IMPORTANTE: Configura Google Earth Engine siguiendo las instrucciones en README.md
echo.
pause
