# Cañón Parabólico en Docker
# Flores Marcos - Lógica de Programación (CESUN)

# Imagen base: Python ligero
FROM python:3.11-slim

# Librerías del sistema que Pygame (SDL) necesita para abrir la ventana (X11)
# y para mandar el sonido (PulseAudio / ALSA)
RUN apt-get update && apt-get install -y --no-install-recommends \
        libx11-6 libxext6 libxrender1 libxrandr2 libxcursor1 libxi6 \
        libxfixes3 libxss1 libxinerama1 \
        libpulse0 libasound2 libasound2-plugins \
        fontconfig fonts-dejavu-core \
    && rm -rf /var/lib/apt/lists/*

# Carpeta de trabajo dentro del contenedor
WORKDIR /app

# Primero las dependencias (así Docker las guarda en caché)
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Luego el juego con sus imágenes y su música
COPY main.py .
COPY Media/ ./Media/

# Que el audio salga por PulseAudio y no salga el mensaje de bienvenida de Pygame
ENV SDL_AUDIODRIVER=pulseaudio \
    PYGAME_HIDE_SUPPORT_PROMPT=1

# Comando que corre al iniciar el contenedor
CMD ["python", "main.py"]
