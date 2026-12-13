# Acciones con la E y barra de selección: plan

> **For agentic workers:** REQUIRED SUB-SKILL: superpowers:executing-plans.

**Objetivo:** E como tecla única de acción, barra de acciones abajo y salto a pie.
**Diseño:** `docs/superpowers/specs/2026-12-13-acciones-con-e-design.md`
**Restricciones:** sin commits ni push (decide el autor). Textos en español.

## Tareas
- [x] 1. Tests primero en `tests/unit/test_actions.gd` (teclas, barra, E a pie, salto, E en la nave) y ver que fallan.
- [x] 2. `scripts/controls.gd`: `interactuar`=E, alabeo=Z/C, `saltar`=Espacio, `barra_anterior`/`barra_siguiente`=rueda; fuera `modo_laser` y `dormir`.
- [x] 3. `scripts/ui/action_bar.gd`: `show_slots(labels: Array, selected: int)`; no captura ratón ni foco.
- [x] 4. A pie: `character.gd` (salto, rueda, `slot_labels()`, `selected_slot()`), `plot.interact` usa la herramienta o cosecha, avisos con E; `base.gd` usa la barra.
- [x] 5. Nave: `player.gd` (`slot`, `select_slot(i)`), `space.gd` (`do_action()`), `space_hud.gd` (barra y aviso de dormir).
- [x] 6. `controls_help.gd`, textos de aviso y `README.md`.
- [x] 7. Todos los tests, arranque sin errores y capturas reales de la base y la nave.

## Vigilar
E que cierra la carta no debe actuar a la vez; la rueda no debe capturar el ratón; no saltar con una ventana abierta.
