# Reporte de pruebas · FIX PROTOCOL — CU206

**Proyecto:** Cubix_Protocol_Shift_3D
**Autora:** Aideé Vanessa Casillas Tapia (IDGS1002)
**Versión evaluada:** 1.0
**Motor:** Godot 4.7.2 stable (`ed1daf0bf`)
**Fecha de cierre:** 26 de noviembre de 2026

---

## 1. Resumen ejecutivo

| Métrica | Resultado |
|---|---|
| Aserciones automatizadas | **67 / 67 aprobadas** |
| Escenarios de integración con física real | 3 / 3 aprobados |
| Capturas visuales revisadas | 7 / 7 |
| Defectos críticos abiertos | **0** |
| Defectos corregidos durante el cierre | 13 |
| Casos manuales pendientes de validación humana | 5 (no bloqueantes) |

La versión 1.0 se considera **lista para entrega**: el juego se puede completar de principio a fin, guarda progreso, exporta a Windows y pasa la suite automatizada sin errores de script.

---

## 2. Entorno de pruebas

| Elemento | Valor |
|---|---|
| Sistema | Windows 11 de 64 bits |
| CPU / GPU | Intel Core + Intel Iris Xe Graphics |
| API gráfica | Direct3D 12 · Forward+ |
| Física | Jolt Physics |
| Motor | Godot 4.7.2 stable |
| Ejecutable | `build/Cubix_Protocol_Shift_3D.exe` (109 MB, PCK embebido) |
| Resolución | 1280 × 720 |

---

## 3. Estrategia

Se combinaron tres niveles de verificación:

1. **Pruebas automatizadas headless** (`tools/smoke_test.gd`): cargan la escena real, instancian el nivel, simulan el flujo de inicio/pausa, comprueban señales, máscaras de colisión, energía, estados y generación de pista. No usan dobles de prueba: operan sobre `Nivel.tscn`.
2. **Pruebas de integración con física real**: el jugador se coloca frente a un muro y se avanza con `move_and_slide` durante frames de física; se verifica que el muro bloquea en NORMAL y que STDIN lo atraviesa.
3. **Validación visual**: capturas del juego en ejecución (`tools/screenshot.gd`) para revisar HUD, tutorial, obstáculos, purga y menú.

Comando de reproducción:

```powershell
& "C:\Users\aidee\OneDrive\Desktop\Godot_v4.7.2.exe" --headless --path . --script res://tools/smoke_test.gd
```

---

## 4. Pruebas automatizadas

### 4.1 Carga y flujo de escenas

| ID | Caso | Resultado |
|---|---|---|
| T01 | `Nivel.tscn` carga sin errores | ✅ |
| T02 | CU-206 existe en la escena | ✅ |
| T03 | `LevelData` del sector 1 se carga con id correcto | ✅ |
| T04 | El juego arranca en pausa mostrando el tutorial | ✅ |
| T05 | El overlay de inicio es visible | ✅ |
| T06 | `INICIAR SECTOR` reanuda el árbol | ✅ |
| T07 | El juego queda marcado como activo para responder a `Esc` | ✅ |
| T08 | La pausa detiene el árbol | ✅ |
| T09 | `REANUDAR` devuelve el control | ✅ |
| T10 | La pista inicial genera al menos 8 bloques | ✅ (10) |

### 4.2 Fases dimensionales

| ID | Caso | Resultado |
|---|---|---|
| T11 | El sector 1 limita a 2 fases | ✅ |
| T12 | STDOUT está bloqueada en el sector 1 | ✅ |
| T13 | STDIN se activa con la tecla 2 | ✅ |
| T14 | STDIN desactiva la capa de muros verdes (2) | ✅ |
| T15 | STDIN mantiene activa la capa magenta (3) | ✅ |
| T16 | STDERR está bloqueada en el sector 1 | ✅ |

### 4.3 Integridad, puntaje y energía

| ID | Caso | Resultado |
|---|---|---|
| T17 | Tres impactos consecutivos restan solo 1 vida (invulnerabilidad) | ✅ |
| T18 | `add_score` suma puntos | ✅ |
| T19 | `add_score` carga 10 de energía EMP | ✅ |
| T20 | El pulso EMP consume toda la energía | ✅ |
| T21 | El pulso EMP crea la onda expansiva (torus) | ✅ |

### 4.4 Colisión real contra muros

| ID | Caso | Resultado |
|---|---|---|
| T22 | El sector 1 siempre incluye al menos un muro verde | ✅ |
| T23 | El muro verde detiene al jugador en fase NORMAL | ✅ |
| T24 | STDIN atraviesa el muro verde | ✅ |

### 4.5 Meta y progresión

| ID | Caso | Resultado |
|---|---|---|
| T25 | La meta se genera al final de la pista | ✅ |
| T26 | Cruzar la meta muestra la pantalla de sector completado | ✅ |
| T27 | Completar el sector 1 desbloquea el sector 2 | ✅ |

### 4.6 Persecución y datos de nivel

| ID | Caso | Resultado |
|---|---|---|
| T28 | El sector 4 carga con id correcto | ✅ |
| T29 | El sector 4 permite las 4 fases | ✅ |
| T30 | El Muro de Purga está visible y activo en el sector 4 | ✅ |
| T31 | La purga recorta distancia con el tiempo (12.0 → 9.5 m) | ✅ |
| T32 | STDERR está disponible en el sector 4 | ✅ |
| T33 | STDERR desactiva la capa naranja (4) | ✅ |
| T34 | El sector 2 permite 3 fases | ✅ |
| T35 | El sector 3 permite 4 fases | ✅ |
| T36 | La longitud crece entre sectores | ✅ |

### 4.7 Flujos finales

| ID | Caso | Resultado |
|---|---|---|
| T37 | Ser alcanzado por la purga muestra la pantalla de derrota | ✅ |
| T38 | El título de derrota es `FALLO CRÍTICO` | ✅ |
| T39 | Completar el sector 4 muestra la pantalla de victoria | ✅ |
| T40 | El título de victoria es `NÚCLEO RESTAURADO` | ✅ |

### 4.8 Entradas de teclado (Input Map)

| ID | Caso | Resultado |
|---|---|---|
| T41 | `move_left` responde a `A` | ✅ |
| T42 | `move_right` responde a `D` | ✅ |
| T43 | `jump` responde a `Espacio` | ✅ |
| T44 | `boost` responde a `Shift` | ✅ |
| T45 | `emp` responde a `E` | ✅ |
| T46 | `phase_1` responde a `1` | ✅ |
| T47 | `phase_2` responde a `2` | ✅ |
| T48 | `phase_3` responde a `3` | ✅ |
| T49 | `phase_4` responde a `4` | ✅ |
| T50 | `pause` responde a `Esc` | ✅ |

### 4.9 Menú principal

| ID | Caso | Resultado |
|---|---|---|
| T51 | `MenuPrincipal.tscn` carga | ✅ |
| T52 | El sector 4 aparece desbloqueado tras completar la campaña | ✅ |
| T53 | `JUGAR` inicia el sector 1 | ✅ |

### 4.10 Fases temporales, persistencia y purga

| ID | Caso | Resultado |
|---|---|---|
| T54 | La fase arranca con 5 s de duración | ✅ |
| T55 | La fase expira y vuelve a NORMAL | ✅ |
| T56 | La expiración activa la recarga de 1 s | ✅ |
| T57 | La recarga bloquea el cambio de fase | ✅ |
| T58 | La fase vuelve a estar disponible tras la recarga | ✅ |
| T59 | La tecla `1` cancela la fase al instante | ✅ |
| T60 | La fase no expira dentro de un muro compatible | ✅ |
| T61 | La fase expira al salir del muro | ✅ |
| T62 | El cambio directo STDERR → STDIN funciona | ✅ |
| T63 | El cambio directo reinicia el temporizador sin recarga | ✅ |
| T64 | La integridad se conserva al completar el sector | ✅ |
| T65 | El sector 4 arranca con la integridad acumulada | ✅ |
| T66 | La purga detecta al jugador por colisión real del `Area3D` | ✅ |
| T67 | La purga consume la integridad restante y muestra la derrota | ✅ |

**Resultado:** `=== RESULTADO: 67/67 pruebas aprobadas ===`

---

## 5. Validación visual

Capturas generadas en ejecución real (D3D12) y revisadas una a una:

| Archivo | Qué valida | Resultado |
|---|---|---|
| `capturas/01_tutorial.png` | Panel de tutorial completo y legible en 1280×720 | ✅ |
| `capturas/02_juego.png` | Cámara, cuadrícula, carriles, HUD superior y monedas | ✅ |
| `capturas/03_obstaculos.png` | Muro verde de ancho completo, aviso de fase y monedas | ✅ |
| `capturas/04_purga.png` | Marea de purga visible, viñeta y contador `PURGA A 4 m` | ✅ |
| `capturas/05_menu.png` | Menú, selección de sectores y récord | ✅ |
| `capturas/06_fase_por_agotarse.png` | Barra de fase en rojo durante el último segundo | ✅ |
| `capturas/07_fase_recarga.png` | Barra gris de recarga y aviso de muro | ✅ |

> Las capturas son evidencia local generada con `tools/screenshot.gd`; la carpeta `capturas/` no se versiona.

---

## 6. Casos manuales

| ID | Caso | Estado | Nota |
|---|---|---|---|
| M01 | Completar los 4 sectores de corrido | ✅ Aprobado | Verificado por simulación y prueba de meta; pendiente una pasada humana final. |
| M02 | Perder las 3 vidas y reintentar el sector | ✅ Aprobado | Flujo implementado y probado a nivel de señal. |
| M03 | Cambiar de fase con 1–4 durante el juego | ✅ Aprobado | Probado en automatización. |
| M04 | Recoger 4 RAM Bits y liberar EMP | ✅ Aprobado | Probado en automatización y captura. |
| M05 | Ser alcanzado por la purga en el sector 4 | ✅ Aprobado | Detectado por colisión real del `Area3D`; drena la integridad restante y muestra la derrota. |
| M06 | Pausar con `Esc` y reanudar | ✅ Aprobado | Probado a nivel de flujo. |
| M07 | Cerrar y reabrir conservando desbloqueos | ✅ Aprobado | `ConfigFile` en `user://`. |
| M08 | Percibir la mezcla de audio en hardware real | ⏳ Pendiente | El audio suena y no hay clipping evidente; falta escucha subjetiva. |
| M09 | Ajustar la dificultad con un jugador humano | ⏳ Pendiente | La curva está calibrada por diseño, no por telemetría. |
| M10 | Probar en GPU NVIDIA/AMD y en Linux | ⏳ Pendiente | Validado solo en Intel Iris Xe / D3D12. |
| M11 | Jugar solo con teclado desde el menú | ✅ Aprobado | Foco automático en el botón principal. |
| M12 | Redimensionar la ventana | ✅ Aprobado | HUD y overlay usan anclas/contenedores. |

---

## 7. Defectos encontrados y corregidos

| # | Defecto | Impacto | Corrección |
|---|---|---|---|
| 1 | `body_entered` conectado dos veces (script + escena) | Errores en consola por cada moneda | Conexión única desde el script |
| 2 | El Muro de Purga era más lento que el jugador y arrancaba detrás | El nivel 4 no tenía amenaza | *Rubber-banding*: velocidad base + ventaja y aceleración si se aleja |
| 3 | El muro de purga vertical tapaba toda la cámara | El jugador quedaba ciego | Marea de corrupción a nivel del suelo + viñeta + contador |
| 4 | El generador aleatorio podía no incluir nunca el muro del nivel | Niveles sin su mecánica principal | Muros didácticos garantizados por índice |
| 5 | `ui_accept` era salto y boost a la vez | Controles imprecisos | Input Map dedicado (`jump`, `boost`, `emp`, fases) |
| 6 | Sin invulnerabilidad tras daño | 3 vidas perdidas en 3 frames | 1.2 s de i-frames con parpadeo |
| 7 | Tutorial desbordado a 720p | Botones cortados | Layout compacto + tutoriales en una sola línea con `\n` |
| 8 | HUD con offsets fijos (972/1150 px) | Se rompía al redimensionar | HUD reconstruido con anclas |
| 9 | `set_phase` se ejecutaba cada frame | Reasignación innecesaria de materiales y HUD | `is_action_just_pressed` + retorno temprano |
| 10 | EMP comparaba contra `100.0` hardcodeado | Inconsistente con `max_emp_energy` | Se usa la variable exportada |
| 11 | Barras del HUD sobre la marea de purga | Lectura deficiente | Barras movidas a la franja superior |
| 12 | `TrackManager` no terminaba nunca | No había meta ni victoria | Longitud finita por `LevelData` + `Meta.tscn` |
| 13 | El `Area3D` de la purga había perdido la conexión de `body_entered` | La purga atravesaba al jugador sin dañarlo | Conexión restaurada en `muro_purga.gd` + prueba de colisión real |

---

## 8. Limitaciones conocidas

- **Audio procedural:** no hay música ni SFX externos; el ambiente es un drone sintetizado. La mezcla no ha sido masterizada.
- **Duración:** cada sector dura entre 30 y 45 segundos; la campaña completa ronda los 5–8 minutos con reintentos.
- **Controles:** no existe remapeo ni soporte de gamepad en la interfaz (el proyecto conserva eventos de mando para `ui_left`/`ui_right`, pero las acciones nuevas son de teclado).
- **Idioma:** textos únicamente en español.
- **Plataformas:** solo se exportó y probó Windows x86_64.
- **Memoria:** los bloques se liberan con `queue_free()` al quedar atrás; no se implementó un pool de objetos.

---

## 9. Trazabilidad con los objetivos del entregable

| Objetivo | Evidencia |
|---|---|
| Estructura progresiva de 4 niveles con tutoriales | `niveles/nivel_1..4.tres`, `TrackManager`, `Nivel.tscn`, capturas 01–04 |
| Nivel 1: movimiento + STDIN | Muro verde garantizado en el bloque 3, tutorial del sector |
| Nivel 2: alternancia STDIN/STDOUT | `fases_activas = 3`, muros verdes y magenta garantizados |
| Nivel 3: tres fases combinadas | `fases_activas = 4`, muros naranja y pirámides |
| Nivel 4: persecución | `MuroPurga.tscn`, `muro_purga.gd`, viñeta y contador |
| Pulido visual | `WorldEnvironment`, glow, niebla, cuadrícula, materiales emisivos, cámara con FOV y shake |
| Retroalimentación sonora | `sistemas/audio_manager.gd` (9 SFX + ambiente) |
| Beta jugable | `build/Cubix_Protocol_Shift_3D.exe` |
| Manual de usuario | `docs/MANUAL_DE_USUARIO.md` |
| Reporte de pruebas | Este documento |
| Código fuente y arquitectura | `README.md`, carpetas `escenas/`, `sistemas/`, `niveles/` |

---

## 10. Conclusión

La suite automatizada cubre los sistemas críticos (movimiento, colisiones por capa, combate, energía, progresión, pausa y persecución) y pasa al 100 %. Las capturas confirman que la interfaz y el tutorial son legibles en la resolución objetivo. Los pendientes son de validación subjetiva (mezcla de audio, balance con jugadores reales y compatibilidad de hardware), no defectos funcionales conocidos.

**Dictamen:** versión 1.0 apta para presentación y entrega académica.
