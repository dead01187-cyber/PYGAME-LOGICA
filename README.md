# Cañón Parabólico 🎯 (Pygame + Docker)

Flores Marcos — Lógica de Programación (CESUN)

Es un simulador de tiro parabólico hecho con Pygame. Apuntas el cañón, le cambias la velocidad y disparas para pegarle al objetivo. Tiene fondo synthwave (imagen) y música de fondo (audio).

Aquí lo hice correr dentro de un contenedor de Docker usando un `Dockerfile` y un `docker-compose.yml`.

## Archivos del proyecto

| Archivo | Para qué sirve |
|---|---|
| `main.py` | El juego |
| `Media/` | Imágenes de fondo y la música (`musica.mp3`) |
| `requirements.txt` | La librería que se instala (pygame) |
| `Dockerfile` | Arma la imagen: Python + librerías de video y audio + el juego |
| `docker-compose.yml` | Levanta el contenedor y lo conecta a la pantalla y las bocinas de la compu |
| `.dockerignore` | Lo que no se copia a la imagen (.git, .venv) |

## ¿Cómo sale la ventana y el sonido si el juego está en un contenedor?

Un contenedor no tiene pantalla ni bocinas, entonces hay que prestárselas:

- **Ventana:** Pygame dibuja con X11. En la Mac eso lo hace **XQuartz**, y el contenedor se conecta a él con `DISPLAY=host.docker.internal:0`.
- **Sonido:** el contenedor manda el audio a **PulseAudio**, que corre en la Mac y escucha en el puerto 4713 (`PULSE_SERVER=tcp:host.docker.internal:4713`).

## Pasos para correrlo (Mac)

### 1. Instalar lo necesario (solo la primera vez)

- Docker Desktop
- XQuartz y PulseAudio:

```bash
brew install --cask xquartz
brew install pulseaudio
```

Abre XQuartz → **Ajustes → Seguridad** → activa **"Permitir conexiones de clientes de red"**. Luego cierra sesión en la Mac (o reiníciala) para que se aplique.

### 2. Prender la pantalla y el sonido

```bash
open -a XQuartz
xhost + 127.0.0.1
pulseaudio --load="module-native-protocol-tcp auth-ip-acl=127.0.0.1;192.168.0.0/16;172.16.0.0/12 auth-anonymous=1" --exit-idle-time=-1 --daemon
```

### 3. Correr el juego

```bash
docker compose up --build
```

Se abre la ventana del cañón con la música sonando.

### Controles

- Flecha arriba / abajo → ángulo
- Flecha derecha / izquierda → velocidad
- Espacio → disparar
- R → nuevo objetivo
- Botones Reproducir / Detener → prender o apagar la música
- Esc → salir

Para apagar todo: `docker compose down`

## En Linux

```bash
xhost +local:
DISPLAY_DOCKER=$DISPLAY PULSE_SERVER_DOCKER=unix:/run/user/1000/pulse/native docker compose run --rm \
  -v /tmp/.X11-unix:/tmp/.X11-unix -v /run/user/1000/pulse:/run/user/1000/pulse juego
```

## Si algo falla

- **"Couldn't open display"** → XQuartz no está abierto o falta `xhost + 127.0.0.1`.
- **La ventana sale cortada o fuera de la pantalla** → en Docker la ventana sale de 960×540 (el juego se escala). Si la quieres de otro tamaño: `VENTANA_ANCHO=1100 docker compose up`. Para el tamaño original: `VENTANA_ANCHO=1280`.
- **Se ve pero no suena** → PulseAudio no está corriendo. Revisa con `pulseaudio --check -v` y repite el paso 2.
