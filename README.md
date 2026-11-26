# FIX PROTOCOL · CU206

**Protocol Shift 3D** — 3D runner de acción y puzzles dimensionales desarrollado en Godot 4.7.

> El Virus T está borrando los sectores de memoria del mainframe. Controla a **CU-206**, un paquete de datos con núcleo cúbico, reconecta las dimensiones de procesamiento y alcanza el Núcleo del Sistema antes de la purga total.

**Autora:** Aideé Vanessa Casillas Tapia · IDGS1002
**Versión:** 1.0 (entregable final)
**Motor:** Godot 4.7.2 · Forward+ · Jolt Physics

---

## Estado del proyecto

La versión 1.0 es jugable de principio a fin: menú, cuatro sectores encadenados, progresión de fases, jefe de persecución, victoria, derrota, pausa y guardado de progreso.

| Sistema | Estado |
|---|---|
| Movimiento por carriles + salto | ✅ Implementado |
| Pista finita con meta por sector | ✅ Implementado |
| Cuatro fases dimensionales con colisión por capas | ✅ Implementado |
| Fases dimensionales temporales (5 s + recarga) | ✅ Implementado |
| Overclock con estamina | ✅ Implementado |
| Pulso EMP cargado por RAM Bits (10 por bit) | ✅ Implementado |
| Cuatro sectores con dificultad progresiva y tutoriales | ✅ Implementado |
| Integridad persistente entre sectores | ✅ Implementado |
| Muro de Purga con persecución, viñeta y drenaje de vidas | ✅ Implementado |
| Menú, pausa, derrota, sector completado y victoria | ✅ Implementado |
| SFX chiptune y música retro procedurales | ✅ Implementado |
| Guardado de progreso y récord | ✅ Implementado |
| Pruebas automatizadas (67 aserciones) | ✅ 67/67 |
| Export ejecutable de Windows | ✅ `build/Cubix_Protocol_Shift_3D.exe` |

---

## Capturas

Las capturas de referencia se generan localmente con `tools/screenshot.gd` y se guardan en `capturas/`; esa carpeta no se versiona en el repositorio. Ejecuta el proyecto con **F5** para ver el resultado en vivo.

---

## Cómo ejecutar

### Opción A — Ejecutable

```text
build/Cubix_Protocol_Shift_3D.exe
```

No requiere instalar Godot.

### Opción B — Desde el editor

1. Abrir Godot **4.7.2**.
2. Importar `project.godot`.
3. Ejecutar con **F5**.

La escena principal es `escenas/MenuPrincipal.tscn`.

---

## Controles

| Acción | Tecla |
|---|---|
| Cambiar de carril | `A` / `D` o `←` / `→` |
| Saltar | `Espacio` (o `W` / `↑`) |
| Overclock (boost) | `Shift` |
| Fase NORMAL (azul) | `1` (cancela la fase activa) |
| Fase STDIN (verde) | `2` |
| Fase STDOUT (magenta) | `3` |
| Fase STDERR (naranja) | `4` |
| Pulso EMP (con energía al 100 %) | `E` |
| Pausa | `Esc` |

---

## Mecánicas

### Fases dimensionales

| Fase | Tecla | Capa | Efecto |
|---|---|---|---|
| **NORMAL [AZUL]** | 1 | 1 | Estado base. Colisiona con todo. |
| **STDIN [VERDE]** | 2 | 2 | Atraviesa los **muros verdes**. |
| **STDOUT [MAGENTA]** | 3 | 3 | Atraviesa los **muros magenta** y reduce la gravedad (planeo). |
| **STDERR [NARANJA]** | 4 | 4 | Atraviesa los **muros naranja** y destruye pirámides de malware al tocarlas. |

Cada sector desbloquea un subconjunto: 2 fases en el Sector 1, 3 en el Sector 2 y las 4 desde el Sector 3. Si intentas usar una fase bloqueada aparece el aviso correspondiente.

**Las fases son temporales:** duran **5 segundos** y vuelven solas a NORMAL. Después hay **1 segundo de recarga** (barra gris) antes de poder activar otra. Si el tiempo expira dentro de un muro compatible, la fase se mantiene hasta salir (máx. 1.5 s). Pulsar `1` cancela al instante; cambiar de una fase a otra reinicia el contador.

### Overclock y EMP

- **Overclock (Shift):** acelera de 12–14 m/s a 22–23 m/s. Consume la barra naranja; se recarga sola al soltar.
- **RAM Bits:** cada esfera suma 10 puntos y **10 % de energía EMP**. Con **diez** se llena la barra.
- **Pulso EMP (E):** onda expansiva que destruye las pirámides de malware en 28 m a la redonda.

### Muro de Purga

Solo aparece en el Sector 4. Avanza detrás del jugador a la velocidad base + 2.5 m/s. El HUD muestra la distancia (`PURGA A X m`) y una viñeta roja que se intensifica cuando se acerca. El Overclock es obligatorio para mantener la distancia. Si te alcanza, consume **toda la integridad restante** vida a vida (3 → 2 → 1 → 0) y termina la partida.

---

## Sectores

| # | Nombre | Longitud | Velocidad | Fases | Mecánica nueva |
|---|---|---|---|---|---|
| 1 | Sector de Arranque | 350 m | 12 m/s | 2 | Movimiento, salto y STDIN |
| 2 | Puente de Memoria | 450 m | 13 m/s | 3 | Alternancia STDIN / STDOUT |
| 3 | Desbalance | 500 m | 14 m/s | 4 | STDERR, destrucción y planeo |
| 4 | El Muro de Purga | 550 m | 14 m/s | 4 | Persecución y gestión del boost |

Cada muro didáctico está garantizado por el generador, incluso si el azar no lo produce.

**La integridad se conserva entre sectores:** si terminas un sector con 2/3, el siguiente empieza con 2/3. Se reinicia a 3 al comenzar una partida nueva, al reintentar tras un game over o al entrar directo a un sector desde la selección. La pantalla de sector completado muestra la integridad con la que pasarás al siguiente.

---

## Arquitectura

```text
proyecto/
├── escenas/
│   ├── MenuPrincipal.tscn      Menú y selección de sectores
│   ├── Nivel.tscn              Escena de juego (se reutiliza en los 4 sectores)
│   ├── OverlayUI.tscn          Inicio, pausa, resultados y victoria
│   ├── CU206.tscn              Jugador, cámara y HUD
│   ├── BloquePista.tscn        Bloque de 25 m con suelo, carriles y cuadrícula
│   ├── Meta.tscn               Núcleo del Sistema
│   ├── MuroVerde/Magenta/Naranja.tscn
│   ├── MuroPurga.tscn
│   ├── GlitchPyramid.tscn
│   └── DataBit.tscn
├── sistemas/
│   ├── game_manager.gd         Autoload: flujo de niveles, récord y guardado
│   ├── audio_manager.gd        Autoload: SFX y ambiente sintetizados
│   ├── level_data.gd           Resource con la configuración de cada sector
│   └── patrones.gd             Biblioteca de patrones de obstáculos
├── niveles/
│   └── nivel_1..4.tres         Datos de dificultad, tutorial y ambiente
├── shaders/
│   ├── tron_suelo.gdshader     Cuadrícula animada de la pista
│   ├── tron_bit.gdshader       Energía de los RAM Bits
│   └── tron_cielo.gdshader     Cielo con horizonte neón
├── materiales/
├── tools/
│   ├── smoke_test.gd           Pruebas automatizadas headless
│   └── screenshot.gd           Generación de capturas (no versionadas)
└── docs/
	├── MANUAL_DE_USUARIO.md
	└── REPORTE_DE_PRUEBAS.md
```

El flujo del juego vive en `GameManager` (autoload) y la configuración de cada sector en recursos `LevelData`, de modo que el generador y el HUD no contienen valores hardcodeados de nivel.

---

## Pruebas

El proyecto incluye una suite automatizada que se ejecuta sin interfaz:

```powershell
& "C:\ruta\a\Godot_v4.7.2.exe" --headless --path . --script res://tools/smoke_test.gd
```

Resultado actual: **67/67 aserciones aprobadas**, incluyendo colisión real contra muros, invulnerabilidad, fases temporales, recarga, EMP, meta, persistencia de integridad, detección real de la purga, derrota y victoria.

Detalle completo en [docs/REPORTE_DE_PRUEBAS.md](docs/REPORTE_DE_PRUEBAS.md).

---

## Documentación

- [Manual de usuario](docs/MANUAL_DE_USUARIO.md)
- [Reporte de pruebas](docs/REPORTE_DE_PRUEBAS.md)

---

## Créditos

Diseño, programación, arte procedural y documentación: **Aideé Vanessa Casillas Tapia**.
Motor: [Godot Engine](https://godotengine.org) (MIT).
Todo el audio se sintetiza en tiempo de ejecución; no se usan recursos externos con licencia.
