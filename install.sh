#!/bin/bash

echo "🌸 BloomWatch - NASA Space Apps Challenge 2025"
echo "================================================"
echo "Instalación para macOS/Linux"
echo

# Verificar Python
if ! command -v python3 &> /dev/null; then
    echo "❌ Python3 no encontrado. Por favor instala Python 3.8+"
    exit 1
fi

# Verificar Node.js
if ! command -v node &> /dev/null; then
    echo "❌ Node.js no encontrado. Por favor instala Node.js 16+"
    exit 1
fi

echo "✅ Python y Node.js encontrados"
echo

# Configurar Backend
echo "📦 Configurando Backend..."
cd BACKEND

# Crear entorno virtual
python3 -m venv venv
if [ $? -ne 0 ]; then
    echo "❌ Error creando entorno virtual"
    exit 1
fi

# Activar entorno virtual
source venv/bin/activate

# Instalar dependencias
pip install --upgrade pip
pip install -r requirements.txt
if [ $? -ne 0 ]; then
    echo "❌ Error instalando dependencias Python"
    exit 1
fi

# Copiar archivo de entorno
if [ ! -f .env ]; then
    cp env_example.txt .env
    echo "✅ Archivo .env creado. Por favor edítalo con tus configuraciones."
fi

echo "✅ Backend configurado"
echo

# Configurar Frontend
echo "📦 Configurando Frontend..."
cd ../FRONTEND

# Instalar dependencias
npm install
if [ $? -ne 0 ]; then
    echo "❌ Error instalando dependencias Node.js"
    exit 1
fi

echo "✅ Frontend configurado"
echo

# Crear scripts de inicio
echo "📝 Creando scripts de inicio..."

# Script para iniciar Backend
cat > ../start-backend.sh << 'EOF'
#!/bin/bash
echo "🌸 Iniciando BloomWatch Backend..."
cd BACKEND
source venv/bin/activate
python run.py
EOF

# Script para iniciar Frontend
cat > ../start-frontend.sh << 'EOF'
#!/bin/bash
echo "🌸 Iniciando BloomWatch Frontend..."
cd FRONTEND
npm start
EOF

# Script para iniciar ambos
cat > ../start-all.sh << 'EOF'
#!/bin/bash
echo "🌸 Iniciando BloomWatch completo..."

# Iniciar Backend en background
cd BACKEND
source venv/bin/activate
python run.py &
BACKEND_PID=$!

# Esperar un poco
sleep 5

# Iniciar Frontend en background
cd ../FRONTEND
npm start &
FRONTEND_PID=$!

echo "✅ Servidores iniciados"
echo "Backend PID: $BACKEND_PID"
echo "Frontend PID: $FRONTEND_PID"
echo "Backend: http://localhost:8000"
echo "Frontend: http://localhost:3000"
echo
echo "Presiona Ctrl+C para detener ambos servidores"

# Función para limpiar procesos al salir
cleanup() {
    echo "🛑 Deteniendo servidores..."
    kill $BACKEND_PID 2>/dev/null
    kill $FRONTEND_PID 2>/dev/null
    exit 0
}

# Capturar Ctrl+C
trap cleanup SIGINT

# Esperar
wait
EOF

# Hacer ejecutables
chmod +x ../start-backend.sh
chmod +x ../start-frontend.sh
chmod +x ../start-all.sh

echo "✅ Scripts de inicio creados"
echo

echo "🎉 Instalación completada!"
echo
echo "Para iniciar el proyecto:"
echo "1. Ejecuta ./start-all.sh para iniciar ambos servidores"
echo "2. O ejecuta ./start-backend.sh y ./start-frontend.sh por separado"
echo
echo "URLs:"
echo "- Frontend: http://localhost:3000"
echo "- Backend: http://localhost:8000"
echo "- API Docs: http://localhost:8000/docs"
echo
echo "⚠️  IMPORTANTE: Configura Google Earth Engine siguiendo las instrucciones en README.md"
echo
