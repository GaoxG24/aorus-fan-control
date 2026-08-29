# Control de Ventiladores para Gigabyte Aorus 15P / 15G (Linux - CachyOS)

Esta herramienta permite controlar los modos y velocidades de los ventiladores del Embedded Controller (EC) en laptops Gigabyte Aorus en Linux.

## Instalación en el sistema

Para instalar el comando `aorus-fan` globalmente en `/usr/local/bin`:

```bash
cd ~/aorus-fan-control
sudo ./install.sh
```

## Uso

Una vez instalado (o directamente dentro de esta carpeta):

### 1. Ver estado actual (Temperaturas, RPM, Modos):
```bash
sudo aorus-fan status
```

### 2. Cambiar Modos de Ventilador:
* **Silencioso (Quiet):**
  ```bash
  sudo aorus-fan quiet
  ```
* **Normal / Automático:**
  ```bash
  sudo aorus-fan normal
  ```
* **Gaming / Alto Rendimiento (Mayor enfriamiento):**
  ```bash
  sudo aorus-fan gaming
  ```
* **Control Profundo (Deep Control):**
  ```bash
  sudo aorus-fan deepcontrol
  ```

### 3. Fijar velocidad manual (%):
* **Fijar al 60%:**
  ```bash
  sudo aorus-fan fix 60
  ```
* **Fijar al 100% (Máxima potencia):**
  ```bash
  sudo aorus-fan fix 100
  ```

### 4. Modo automático con tope (AutoMax):
* **Límite máximo al 85%:**
  ```bash
  sudo aorus-fan automax 85
  ```

## Desinstalación
```bash
cd ~/aorus-fan-control
sudo ./uninstall.sh
```
