from pathlib import Path
from tempfile import TemporaryDirectory
import unittest
from backlog import select


class QueueTests(unittest.TestCase):
    def run_queue(self, *sprints):
        with TemporaryDirectory() as folder:
            for index, content in enumerate(sprints):
                Path(folder, f"{index}.md").write_text(content, encoding="utf-8")
            return select(Path(folder))

    def test_priority_and_dependencies(self):
        board = """## A-1 | P2 | LISTA | - | uno
## A-2 | P0 | LISTA | A-1 | dos
## A-3 | P1 | LISTA | - | tres"""
        self.assertTrue(self.run_queue(board).startswith("A-3 "))

    def test_continuity(self):
        for state in ("EN_CURSO", "BLOQUEADA", "REVISION"):
            board = f"## A-1 | P2 | {state} | - | uno\n## A-2 | P0 | LISTA | - | dos"
            self.assertTrue(self.run_queue(board).startswith(f"A-1 | {state}"))

    def test_sprints(self):
        first = "## A-1 | P2 | LISTA | - | uno"
        second = "## A-2 | P0 | LISTA | - | dos"
        self.assertTrue(self.run_queue(first, second).startswith("A-1 "))
        self.assertTrue(self.run_queue(first.replace("LISTA", "HECHA"), second).startswith("A-2 "))
        self.assertEqual(self.run_queue(first.replace("LISTA", "HECHA")), "CICLO COMPLETO")

    def test_stop(self):
        row = "## A-1 | P1 | REVISION | - | uno"
        for board in ("", row + "\n" + row, row + "\n" + row.replace("A-1", "A-2"),
                      row.replace(" - ", " A-9 "), row.replace("REVISION", "ERR"),
                      "## A-1 | P0 | LISTA | A-2 | a\n## A-2 | P0 | LISTA | A-1 | b"):
            with self.assertRaises(ValueError):
                self.run_queue(board)


if __name__ == "__main__":
    unittest.main()
