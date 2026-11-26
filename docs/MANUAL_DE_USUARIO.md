# Manual de usuario · FIX PROTOCOL — CU206

**Versión del documento:** 1.0
**Juego:** FIX PROTOCOL · Protocol Shift 3D
**Autora:** Aideé Vanessa Casillas Tapia (IDGS1002)
**Motor:** Godot 4.7.2

---

## 1. Presentación

En el mainframe de una supercomputadora, el **Virus T** está borrando los sectores de memoria. El jugador controla a **CU-206**, un paquete de datos autónomo con núcleo cúbico, que debe recorrer los sectores infectados, reconectar las dimensiones de procesamiento y alcanzar el **Núcleo del Sistema** antes de la purga total.

FIX PROTOCOL es un *runner* 3D de carriles con puzzles dimensionales: la velocidad es constante, pero el color de CU-206 decide qué obstáculos puede atravesar.

---

## 2. Requisitos

| Elemento | Mínimo |
|---|---|
| Sistema operativo | Windows 10 / 11 de 64 bits |
| Procesador | Dual core 2.0 GHz |
| Memoria RAM | 4 GB |
| Gráficos | Vulkan, Direct3D 12 u OpenGL 3.3 compatible |
| Espacio en disco | 200 MB |
| Entrada | Teclado (ratón opcional para menús) |

Para abrir el proyecto en el editor se requiere **Godot 4.7.2**.

---

## 3. Instalación y arranque

### 3.1 Ejecutable

1. Localizar `build/Cubix_Protocol_Shift_3D.exe`.
2. Hacer doble clic.
3. El juego abre directamente en el menú principal.

### 3.2 Desde Godot

1. Abrir Godot 4.7.2.
2. **Importar** → seleccionar `project.godot`.
3. Pulsar **F5**.

### 3.3 Primer arranque

El menú muestra **INICIAR PROTOCOLO**, cuatro botones de sector y **SALIR**. Al comenzar una partida nueva, los sectores 2 a 4 aparecen bloqueados hasta completar el anterior.

---

## 4. Controles

| Acción | Tecla |
|---|---|
| Carril izquierdo | `A` o `←` |
| Carril derecho | `D` o `→` |
| Saltar | `Espacio`, `W` o `↑` |
| Overclock (acelerar) | `Shift` (mantener) |
| Fase NORMAL | `1` (cancela la fase activa) |
| Fase STDIN | `2` |
| Fase STDOUT | `3` |
| Fase STDERR | `4` |
| Pulso EMP | `E` (requiere barra al 100 %) |
| Pausa / reanudar | `Esc` |

Los botones del menú y de las pantallas de resultado también responden a `Enter` y al ratón. Al abrir una pantalla, el botón principal recibe el foco automáticamente.

---

## 5. Interfaz (HUD)

| Elemento | Ubicación | Significado |
|---|---|---|
| **INTEGRIDAD** | Superior izquierda | Vidas restantes (3 por defecto). |
| **SECTOR** | Superior centro | Número y nombre del sector actual. |
| **PUNTOS** | Superior derecha | Puntuación del sector. |
| **OVERCLOCK** | Superior centro (barra naranja) | Estamina del boost. |
| **PULSO EMP** | Superior centro (barra cian) | Energía acumulada del EMP. |
| **FASE** | Inferior izquierda | Fase dimensional activa y su color. |
| **Barra de fase** | Bajo `FASE` | Tiempo restante de la fase; roja en el último segundo y gris durante la recarga. |
| **PURGA A X m** | Inferior derecha | Solo en el Sector 4. Distancia al Muro de Purga. |
| **Avisos** | Centro | Mensajes como `MURO STDOUT · PULSA 3`. |

Cuando la barra EMP está llena, brilla más: es el momento de pulsar `E`.

---

## 6. Mecánicas

### 6.1 Carriles y salto

La pista tiene tres carriles fijos: izquierdo, central y derecho. El avance es automático hacia el fondo. El salto permite esquivar pirámides, pero **no** sirve para cruzar muros de ancho completo.

### 6.2 Fases dimensionales

CU-206 cambia de color y de máscara de colisión. La fase correcta permite atravesar el muro de su color:

| Fase | Tecla | Color | Atraviesa | Extra |
|---|---|---|---|---|
| NORMAL | 1 | Azul | Nada | Estado base |
| STDIN | 2 | Verde | Muros verdes | — |
| STDOUT | 3 | Magenta | Muros magenta | Planeo (caída lenta) |
| STDERR | 4 | Naranja | Muros naranja | Destruye pirámides al tocarlas |

Si el jugador llega a un muro con la fase equivocada, el muro lo detiene y pierde una vida. Los avisos del HUD indican qué tecla pulsar cuando un muro se aproxima.

**Las fases son temporales.** Duran **5 segundos** y vuelven solas a **NORMAL (azul)**. Después hay **1 segundo de recarga** en el que no se puede activar otra fase; la barra de fase se muestra gris. Si el tiempo expira justo dentro de un muro compatible, la fase se mantiene hasta salir (máximo 1.5 s extra). Pulsar `1` cancela la fase al instante, y cambiar directamente de una fase a otra reinicia el contador a 5 s sin recarga.

**Disponibilidad por sector:**

- Sector 1: NORMAL, STDIN.
- Sector 2: NORMAL, STDIN, STDOUT.
- Sectores 3 y 4: las cuatro fases.

### 6.3 Overclock

Mantener `Shift` acelera a CU-206. La barra naranja se vacía a 45 puntos por segundo y se recarga a 22 por segundo al soltar. Sin estamina no hay boost. La cámara aumenta su campo de visión para reforzar la sensación de velocidad.

### 6.4 RAM Bits y pulso EMP

- Cada **RAM Bit** otorga **10 puntos** y **10 % de energía EMP**. Hacen falta **diez** para llenar la barra.
- Al llenar la barra, `E` libera una onda expansiva cian de 28 m de radio.
- La onda destruye todas las pirámides de malware cercanas y reinicia la energía.

Consejo: guarda el EMP para tramos con varias pirámides; no lo gastes en una sola.

### 6.5 Obstáculos

| Obstáculo | Aspecto | Comportamiento |
|---|---|---|
| **Muro verde / magenta / naranja** | Pared luminosa de ancho completo | Solo se atraviesa con su fase. Bloquea y daña si se falla. |
| **Pirámide de malware** | Prisma naranja giratorio | Ocupa un carril. Se esquiva cambiando de carril, saltando o se destruye en STDERR. |
| **Muro de Purga** | Marea naranja que avanza por el suelo | Solo en el Sector 4. Si alcanza a CU-206, consume toda la integridad restante (3 → 2 → 1 → 0) y termina la partida. |

### 6.6 Integridad y derrota

CU-206 tiene 3 puntos de integridad. Tras recibir daño obtiene **1.2 segundos de invulnerabilidad** y parpadea; durante ese tiempo los impactos no cuentan. Al llegar a 0 se muestra **FALLO CRÍTICO** y se puede reintentar el sector.

**La integridad se conserva entre sectores.** Si completas un sector con 2/3, el siguiente empieza con 2/3. La pantalla de sector completado indica la integridad con la que pasarás. La integridad vuelve a 3 cuando empiezas una partida nueva, reintentas tras un game over o entras directamente a un sector desde la selección.

### 6.7 Núcleo del Sistema

Al final de cada sector hay un anillo cian con la etiqueta `NUCLEO DEL SISTEMA`. Cruzarlo completa el sector, suma la puntuación, guarda tu integridad y desbloquea el siguiente.

---

## 7. Progresión

| Sector | Nombre | Duración aproximada | Reto |
|---|---|---|---|
| 1 | Sector de Arranque | ~30 s | Aprender movimiento y STDIN |
| 2 | Puente de Memoria | ~35 s | Alternar verde y magenta |
| 3 | Desbalance | ~36 s | Usar las tres fases y el planeo |
| 4 | El Muro de Purga | ~40 s + persecución | Gestionar el boost y huir |

Cada sector incluye un tutorial en pantalla antes de comenzar. La duración corresponde a una partida sin errores; con reintentos la sesión completa ronda los 5–8 minutos.

La integridad que conserves al cruzar el Núcleo pasa al siguiente sector; planifica el boost y los muros pensando también en el sector siguiente.

---

## 8. Estrategia

1. **Cambia de fase antes de llegar al muro**, no cuando ya estás encima. El aviso del HUD aparece a 26 m y la fase dura 5 s.
2. **Aprende el código de colores:** verde = 2, magenta = 3, naranja = 4.
3. **Usa STDERR contra las pirámides** en lugar de esquivarlas cuando haya varias en el carril central.
4. **El boost es un recurso.** En los sectores 1–3 úsalo para recuperar tiempo; en el Sector 4 es obligatorio para sobrevivir.
5. **Salta las pirámides** si no puedes cambiar de carril; el salto alcanza 3.2 m de altura.
6. **El planeo de STDOUT** ayuda a corregir un salto largo, pero no protege de los muros magenta si no estás en esa fase.
7. **Cuida la integridad:** las vidas que pierdas en un sector no se recuperan al pasar al siguiente.

---

## 9. Guardado

El progreso se guarda automáticamente al completar un sector y al perder una partida:

```text
%APPDATA%\Godot\app_userdata\Cubix_Protocol_Shift_3D\cubix_protocol_save.cfg
```

Guarda los sectores desbloqueados y el récord de puntuación. Borrar ese archivo reinicia la progresión.

---

## 10. Solución de problemas

| Problema | Solución |
|---|---|
| No hay sonido | Verificar el volumen del sistema y del juego. El audio se genera al iniciar, puede tardar menos de un segundo. |
| Rendimiento bajo | Reducir la resolución de la ventana o ejecutar en un equipo con GPU dedicada. El proyecto usa Forward+ y sombras dinámicas. |
| La ventana no ocupa la pantalla completa | El juego se abre en 1280×720; se puede redimensionar libremente y la interfaz se adapta. |
| El progreso no aparece | Comprobar que el archivo `cubix_protocol_save.cfg` exista en la ruta indicada. |
| Se pulsa `1–4` y la fase no cambia | El sector actual no tiene esa fase desbloqueada; el HUD muestra `FASE BLOQUEADA EN ESTE SECTOR`. |
| `E` no hace nada | La barra EMP no está al 100 %. Recoge diez RAM Bits. |

---

## 11. Créditos

Diseño, programación, arte y documentación: **Aideé Vanessa Casillas Tapia**.
Motor gráfico: **Godot Engine 4.7.2**.
Efectos de sonido y ambiente: síntesis procedural generada por `sistemas/audio_manager.gd`; no se utilizan recursos de terceros.
