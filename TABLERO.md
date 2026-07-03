# 🎮 Tablero — Tecnocumbia Survivors (Godot 4.7)

Clon de Vampire Survivors. Arquitectura por componentes (ver `scripts/info.txt`):
**Managers** = autoloads · **Components** = escenas reutilizables (Health, Hurtbox, Hitbox, Movement) · **Systems** = XP, level up, stats.

## Columnas sugeridas en Trello
`📦 Backlog` → `🎯 Sprint actual` → `🔨 Haciendo` → `🧪 A probar` → `✅ Hecho`

## Etiquetas (labels)
🟦 Setup · 🟩 Player · 🟥 Enemigos · 🟨 Combate · 🟪 Progresión · ⬜ UI/HUD · 🟧 Managers · 🟫 Contenido/Flavor

## Orden recomendado (vertical slice jugable primero)
0 → 1 → 2 → 3 → 4 → 6 → 5 → 7. Con las cards 0 a 4 ya tenés un juego jugable mínimo.

---

# EPIC 0 — Cimientos del proyecto 🟦

### Card: Estructura de carpetas y autoloads base
- [ ] Crear carpetas: `scenes/`, `scripts/`, `scenes/components/`, `scenes/entities/`, `scenes/ui/`, `data/`, `assets/`
- [ ] Crear autoload `GameManager.gd` (Node) → registrar en Project Settings > Autoload
- [ ] `GameManager` guarda estado global: `game_time`, `is_paused`, `player` (referencia), señales `game_over`, `game_started`
- [ ] Crear escena `Main` (Node2D raíz) con nodos hijos: `World` (Node2D), `UILayer` (CanvasLayer)
- [ ] Configurar `project.godot`: ventana base 1280x720, stretch `canvas_items`/`expand` (ya está)

### Card: Sistema de capas de física (collision layers)
- [ ] Definir layers en Project Settings > Layer Names > 2D Physics:
  - 1 = `player`, 2 = `enemy`, 3 = `player_hurtbox`, 4 = `enemy_hurtbox`, 5 = `pickups`, 6 = `world`
- [ ] Documentar quién colisiona con quién (player no choca con player, enemy sí choca entre sí o no, etc.)

---

# EPIC 1 — Player 🟩

### Card: Crear al Player ⭐ (ejemplo detallado)
**Escena `scenes/entities/player.tscn`** — Nodo raíz `CharacterBody2D` (no RigidBody, control directo).
- [ ] Nodo raíz `CharacterBody2D` llamado `Player` (collision layer = `player`, mask = `enemy`/`world`)
- [ ] Hijo `AnimatedSprite2D` (o `Sprite2D` si todavía no hay anim) para el personaje
- [ ] Hijo `CollisionShape2D` → `CapsuleShape2D` o `CircleShape2D` chico para los pies
- [ ] Hijo `Camera2D` con `position_smoothing` activado (que siga al player con suavidad)
- [ ] Instanciar component `Health` (ver EPIC 2 → componentes) como hijo
- [ ] Instanciar component `Hurtbox` (Area2D, layer `player_hurtbox`) como hijo
- [ ] Hijo `Area2D` `PickupRange` con `CollisionShape2D` grande (CircleShape2D) → detecta gemas de XP (mask = `pickups`)
- [ ] Hijo `Marker2D` `WeaponHolder` → donde se cuelgan las armas
- [ ] Script `player.gd`:
  - [ ] Leer input con `Input.get_vector("move_left","move_right","move_up","move_down")`
  - [ ] `velocity = dir * speed` y `move_and_slide()` en `_physics_process`
  - [ ] Flip del sprite según dirección horizontal
  - [ ] Conectar señal `Health.died` → emite `GameManager.game_over`
  - [ ] Exportar `@export var stats: PlayerStats` (Resource, ver EPIC 4)
- [ ] Definir las acciones de input en Project Settings > Input Map: `move_left/right/up/down` (WASD + flechas)
- [ ] Registrarse en `GameManager.player` al entrar al árbol (`_ready`)

### Card: Stats del Player como Resource
- [ ] Crear `data/player_stats.gd` extends `Resource` (class_name `PlayerStats`)
- [ ] Campos `@export`: `max_health`, `move_speed`, `pickup_radius`, `damage_mult`, `cooldown_mult`, `xp_mult`, `armor`
- [ ] Guardar `.tres` por defecto en `data/player_default.tres`
- [ ] El player lee de este resource (no hardcodear números en el script)

---

# EPIC 2 — Componentes reutilizables 🟩🟥

### Card: Component Health
**`scenes/components/health.gd` (extends Node) + opcional `health.tscn`**
- [ ] `@export var max_health: float`
- [ ] `current_health`, métodos `take_damage(amount)`, `heal(amount)`
- [ ] Señales: `health_changed(current, max)`, `died`
- [ ] Invulnerabilidad temporal (i-frames) con `Timer` interno tras recibir daño
- [ ] Reutilizable: lo usan Player y Enemigos por igual

### Card: Component Hurtbox (recibe daño)
**`scenes/components/hurtbox.tscn` — Area2D**
- [ ] `Area2D` + `CollisionShape2D`
- [ ] `@export var health: Health` (a quién avisarle)
- [ ] En `area_entered`: si el área es un `Hitbox` enemigo → `health.take_damage(hitbox.damage)`
- [ ] Configurar layer/mask según sea player_hurtbox o enemy_hurtbox

### Card: Component Hitbox (hace daño)
**`scenes/components/hitbox.tscn` — Area2D**
- [ ] `Area2D` + `CollisionShape2D`
- [ ] `@export var damage: float`
- [ ] `@export var knockback: float` (opcional)
- [ ] Lo usan: cuerpo del enemigo (toca al player) y proyectiles de armas (tocan enemigos)

### Card: Component Movement (chase / follow) — opcional
- [ ] Lógica reutilizable de "perseguir un target" para enemigos
- [ ] `@export var speed`, método que devuelve `velocity` hacia `GameManager.player`

---

# EPIC 3 — Enemigos 🟥

### Card: Crear Enemigo base
**`scenes/entities/enemy.tscn` — raíz `CharacterBody2D`**
- [ ] Raíz `CharacterBody2D` `Enemy` (layer `enemy`, mask `enemy`/`world`)
- [ ] `AnimatedSprite2D` + `CollisionShape2D`
- [ ] Component `Health` (hijo)
- [ ] Component `Hurtbox` (Area2D, layer `enemy_hurtbox`) → recibe daño de armas
- [ ] Component `Hitbox` (Area2D, layer que pega al `player_hurtbox`) → daña al player al tocarlo
- [ ] Script `enemy.gd`:
  - [ ] En `_physics_process`: moverse hacia `GameManager.player.global_position`
  - [ ] `move_and_slide()`
  - [ ] Conectar `Health.died` → soltar gema XP (instanciar `xp_gem.tscn`) + `queue_free()`
  - [ ] Flash blanco / parpadeo al recibir daño (feedback)
- [ ] Stats del enemigo como Resource `data/enemy_stats.gd` (class_name `EnemyStats`): `max_health`, `speed`, `damage`, `xp_value`

### Card: SpawnManager (autoload)
- [ ] Autoload `SpawnManager.gd`
- [ ] `Timer` que spawnea enemigos en intervalos
- [ ] Spawnear en un anillo **fuera de la pantalla**, alrededor del player
- [ ] Dificultad escalable: más enemigos / más vida según `GameManager.game_time`
- [ ] (Opcional) sistema de oleadas leído desde `data/waves.tres`

### Card: Variantes de enemigo (data-driven)
- [ ] Crear 2-3 `.tres` de `EnemyStats`: rápido y débil, lento y tanque, normal
- [ ] El SpawnManager elige variante según el tiempo de partida

---

# EPIC 4 — Combate / Armas y Progresión 🟨🟪

### Card: Arma base con auto-fire
**`scenes/entities/weapon_*.tscn` — Node2D**
- [ ] `Node2D` arma + `Timer` (cooldown de disparo)
- [ ] Al disparar: instanciar proyectil que apunta al enemigo más cercano (o dirección del player)
- [ ] Proyectil = `Area2D` con `Hitbox`, se mueve y se autodestruye por tiempo/distancia
- [ ] `@export` stats del arma: `damage`, `cooldown`, `projectile_count`, `area`, `speed`
- [ ] Primera arma temática: "Parlante" / "Bocina de cumbia" (onda de sonido)

### Card: Sistema de XP y gemas
- [ ] `scenes/entities/xp_gem.tscn` — `Area2D` + `Sprite2D` + `CollisionShape2D` (layer `pickups`)
- [ ] Al entrar en el `PickupRange` del player → volar hacia el player (lerp) y al tocarlo sumar XP
- [ ] Autoload o System `XpSystem`: `current_xp`, `level`, `xp_to_next_level(level)` (curva creciente)
- [ ] Señal `leveled_up(new_level)`

### Card: Level Up + selección de mejora
- [ ] Al `leveled_up` → pausar juego (`get_tree().paused = true`) y mostrar UI de 3 opciones
- [ ] `data/upgrade.gd` (class_name `Upgrade`, Resource): `nombre`, `descripcion`, `icono`, efecto
- [ ] Pool de upgrades en `.tres`: arma nueva, +daño, +velocidad, +pickup, +vida
- [ ] Aplicar el upgrade elegido a los stats del player / armas y despausar

---

# EPIC 5 — UI / HUD ⬜

### Card: HUD en partida
**`scenes/ui/hud.tscn` — dentro del `CanvasLayer`**
- [ ] Barra de vida (`ProgressBar` o `TextureProgressBar`) conectada a `Health.health_changed`
- [ ] Barra de XP arriba conectada a `XpSystem`
- [ ] Label de nivel
- [ ] Cronómetro de supervivencia (mm:ss) leyendo `GameManager.game_time`
- [ ] Contador de kills (opcional)

### Card: Pantallas de menú
- [ ] `main_menu.tscn`: botón Jugar / Salir
- [ ] `game_over.tscn`: tiempo sobrevivido, nivel alcanzado, botón reintentar
- [ ] `pause_menu.tscn` con `Esc`

### Card: UI de selección de Level Up
- [ ] Panel con 3 `Button`/tarjetas mostrando `Upgrade` (icono + nombre + desc)
- [ ] Navegable con mouse y teclado

---

# EPIC 6 — Managers y game loop 🟧

### Card: GameManager — ciclo de partida
- [ ] Estados: `MENU`, `PLAYING`, `PAUSED`, `GAME_OVER`
- [ ] Contar `game_time` en `_process` solo si `PLAYING`
- [ ] Manejar pausa global (`get_tree().paused`)
- [ ] Reiniciar partida limpiando el `World`

### Card: AudioManager (autoload)
- [ ] Reproducir música de fondo (loop) y SFX
- [ ] Buses: Master / Music / SFX
- [ ] Métodos `play_sfx(stream)`, `play_music(stream)`

---

# EPIC 7 — Contenido / Flavor tecnocumbia 🟫

### Card: Identidad visual y sonora
- [ ] Música tecnocumbia de fondo (placeholder libre de derechos por ahora)
- [ ] Sprite del player (personaje con onda cumbiera)
- [ ] Enemigos temáticos (definir 3 conceptos)
- [ ] Armas temáticas: parlante, vinilo que rebota, luces de boliche
- [ ] Paleta de colores y fuente

### Card: Balance y pulido (al final)
- [ ] Tunear curva de XP, daño, spawns
- [ ] Juice: screen shake, partículas al matar, números de daño flotantes
- [ ] Guardar high score (tiempo máximo) en `user://`

---

## ✅ Definición de "Hecho" (para todas las cards)
- Funciona en runtime sin errores en consola
- Sin números mágicos hardcodeados (usar Resources/`@export`)
- Escena guardada en su carpeta correcta
- Commiteado a git
