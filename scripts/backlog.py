"""Read-only sprint selector. Run with Python 3.9+ from any directory."""
from pathlib import Path
import re
import sys

ACTIVE = {"EN_CURSO", "REVISION", "BLOQUEADA"}


def select(folder):
    tasks = {}
    for path in sorted(folder.glob("*.md")):
        count = len(tasks)
        for line in path.read_text(encoding="utf-8").splitlines():
            if not line.startswith("## "):
                continue
            key, priority, state, deps, title = map(str.strip, line[3:].split("|"))
            requires = [] if deps == "-" else [s.strip() for s in deps.split(",")]
            if (not re.fullmatch(r"[A-Z]+-[0-9]+", key) or key in tasks
                    or priority not in {"P0", "P1", "P2"} or not title
                    or state not in ACTIVE | {"LISTA", "HECHA"}):
                raise ValueError(f"{path.name}: ficha inválida o duplicada: {line}")
            tasks[key] = (path, priority, state, requires, title)
        if count == len(tasks):
            raise ValueError(f"{path.name}: sprint vacío")
    if not tasks:
        raise ValueError("No hay fichas")
    done = {k for k, t in tasks.items() if t[2] == "HECHA"}
    for key, (_, _, state, deps, _) in tasks.items():
        if not set(deps) <= tasks.keys() or key in deps:
            raise ValueError(f"{key}: dependencia desconocida o propia")
        if state != "LISTA" and not set(deps) <= done:
            raise ValueError(f"{key}: dependencia pendiente")
    pending = [k for k in tasks if k not in done]
    if not pending:
        return "CICLO COMPLETO"
    sprint = tasks[pending[0]][0]
    active = [k for k in pending if tasks[k][2] in ACTIVE]
    if len(active) > 1 or (active and tasks[active[0]][0] != sprint):
        raise ValueError("Reconciliar tareas activas antes de continuar")
    ready = [k for k in pending if tasks[k][0] == sprint and set(tasks[k][3]) <= done]
    if not ready:
        raise ValueError("Sin tareas elegibles. Revisar dependencias")
    key = active[0] if active else min(ready, key=lambda k: tasks[k][1])
    path, priority, state, _, title = tasks[key]
    return f"{key} | {state} | {priority} | {title} | {path.name}"


if __name__ == "__main__":
    try:
        print(select(Path(__file__).resolve().parents[1] / "backlog/sprints"))
    except (OSError, ValueError) as error:
        sys.exit(f"STOP: {error}")
