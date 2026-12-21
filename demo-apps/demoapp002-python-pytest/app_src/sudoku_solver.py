from __future__ import annotations

from copy import deepcopy
from typing import Any

from .audit import AuditLogger
from .constants import BLOCK_SIZE, EMPTY_CELL, GRID_SIZE


class SudokuSolver:
    def __init__(self, name: str, orig_grid: list[list[int]] | None = None):
        self.name = name
        self.orig_grid = deepcopy(orig_grid) if orig_grid is not None else [
            [EMPTY_CELL for _ in range(GRID_SIZE)] for _ in range(GRID_SIZE)
        ]
        self.grid = deepcopy(self.orig_grid)
        self._audit_logger: AuditLogger | None = None

    def set_audit_logger(self, logger: AuditLogger) -> None:
        self._audit_logger = logger

    def get_grid(self) -> list[list[int]]:
        """Return a deep-copy snapshot of the current working grid (v1.0 ``getGrid``).

        Mutating the returned list never affects solver state. Prefer this over
        reading ``grid`` directly wherever access is read-only. The public
        ``grid`` attribute is retained for compatibility, but mutating it
        directly from outside the solver is deprecated -- external mutation
        bypasses the solving algorithms and the audit trail.
        """
        return deepcopy(self.grid)

    def unit_completion(self) -> bool:
        changed = False
        changes: list[dict[str, Any]] = []

        for row in range(GRID_SIZE):
            if self.grid[row].count(EMPTY_CELL) == 1:
                col = self.grid[row].index(EMPTY_CELL)
                missing = self._find_missing_digit(self.grid[row])
                changes.append({
                    "cell": {"row": row, "col": col},
                    "oldValue": EMPTY_CELL,
                    "newValue": missing,
                    "reason": f"Last empty cell in row {row}",
                })
                self.grid[row][col] = missing
                changed = True

        for col in range(GRID_SIZE):
            column = [self.grid[row][col] for row in range(GRID_SIZE)]
            if column.count(EMPTY_CELL) == 1:
                row = column.index(EMPTY_CELL)
                missing = self._find_missing_digit(column)
                changes.append({
                    "cell": {"row": row, "col": col},
                    "oldValue": EMPTY_CELL,
                    "newValue": missing,
                    "reason": f"Last empty cell in column {col}",
                })
                self.grid[row][col] = missing
                changed = True

        for block_row in range(BLOCK_SIZE):
            for block_col in range(BLOCK_SIZE):
                empty_cells = self._get_block_empty_cells(block_row, block_col)
                if len(empty_cells) == 1:
                    missing = self._find_missing_digit(self._get_block_values(block_row, block_col))
                    cell = empty_cells[0]
                    changes.append({
                        "cell": cell,
                        "oldValue": EMPTY_CELL,
                        "newValue": missing,
                        "reason": f"Last empty cell in block ({block_row},{block_col})",
                    })
                    self.grid[cell["row"]][cell["col"]] = missing
                    changed = True

        if self._audit_logger and self._audit_logger.is_enabled() and changes:
            self._audit_logger.log_change("UnitCompletion", changes)
        return changed

    def hidden_singles(self, target: int) -> bool:
        changed = False
        changes: list[dict[str, Any]] = []

        for row in range(GRID_SIZE):
            if self._is_in_row(target, row):
                continue
            candidates: list[dict[str, int]] = []
            for col in range(GRID_SIZE):
                if self.grid[row][col] != EMPTY_CELL:
                    continue
                block_row = row // BLOCK_SIZE
                block_col = col // BLOCK_SIZE
                if not self._is_in_col(target, col) and not self._is_number_in_block(target, block_row, block_col):
                    candidates.append({"row": row, "col": col})
            if len(candidates) == 1:
                cell = candidates[0]
                changes.append({
                    "cell": cell,
                    "oldValue": EMPTY_CELL,
                    "newValue": target,
                    "reason": f"Only valid location for {target} in row {row}",
                })
                self.grid[cell["row"]][cell["col"]] = target
                changed = True

        for col in range(GRID_SIZE):
            if self._is_in_col(target, col):
                continue
            candidates = []
            for row in range(GRID_SIZE):
                if self.grid[row][col] != EMPTY_CELL:
                    continue
                block_row = row // BLOCK_SIZE
                block_col = col // BLOCK_SIZE
                if not self._is_in_row(target, row) and not self._is_number_in_block(target, block_row, block_col):
                    candidates.append({"row": row, "col": col})
            if len(candidates) == 1:
                cell = candidates[0]
                changes.append({
                    "cell": cell,
                    "oldValue": EMPTY_CELL,
                    "newValue": target,
                    "reason": f"Only valid location for {target} in column {col}",
                })
                self.grid[cell["row"]][cell["col"]] = target
                changed = True

        for block_row in range(BLOCK_SIZE):
            for block_col in range(BLOCK_SIZE):
                if self._is_number_in_block(target, block_row, block_col):
                    continue
                candidates = [
                    cell
                    for cell in self._get_block_empty_cells(block_row, block_col)
                    if not self._is_in_row(target, cell["row"]) and not self._is_in_col(target, cell["col"])
                ]
                if len(candidates) == 1:
                    cell = candidates[0]
                    changes.append({
                        "cell": cell,
                        "oldValue": EMPTY_CELL,
                        "newValue": target,
                        "reason": f"Only valid location for {target} in block ({block_row},{block_col})",
                    })
                    self.grid[cell["row"]][cell["col"]] = target
                    changed = True

        if self._audit_logger and self._audit_logger.is_enabled() and changes:
            self._audit_logger.log_change("HiddenSingles", changes, target)
        return changed

    def naked_singles(self) -> bool:
        changed = False
        changes: list[dict[str, Any]] = []
        for row in range(GRID_SIZE):
            for col in range(GRID_SIZE):
                if self.grid[row][col] != EMPTY_CELL:
                    continue
                possible = self._get_cell_candidates(row, col)
                if len(possible) == 1:
                    value = next(iter(possible))
                    changes.append({
                        "cell": {"row": row, "col": col},
                        "oldValue": EMPTY_CELL,
                        "newValue": value,
                        "reason": f"Only candidate remaining in cell [{row},{col}]",
                    })
                    self.grid[row][col] = value
                    changed = True

        if self._audit_logger and self._audit_logger.is_enabled() and changes:
            self._audit_logger.log_change("NakedSingles", changes)
        return changed

    def naked_pairs(self) -> bool:
        changed = False
        changes: list[dict[str, Any]] = []

        def process_unit(unit_cells: list[tuple[int, int]], unit_desc: str) -> None:
            nonlocal changed
            empty_cells = [(r, c) for r, c in unit_cells if self.grid[r][c] == EMPTY_CELL]
            if len(empty_cells) < 2:
                return

            cell_candidates = {(r, c): self._get_cell_candidates(r, c) for r, c in empty_cells}
            pair_cells = [(r, c) for (r, c), cands in cell_candidates.items() if len(cands) == 2]

            found_pairs: list[tuple[tuple[int, int], tuple[int, int], int, int]] = []
            for i in range(len(pair_cells)):
                c1 = pair_cells[i]
                s1 = cell_candidates[c1]
                for j in range(i + 1, len(pair_cells)):
                    c2 = pair_cells[j]
                    s2 = cell_candidates[c2]
                    if s1 == s2:
                        d1, d2 = sorted(s1)
                        found_pairs.append((c1, c2, d1, d2))

            for (r1, c1), (r2, c2), d1, d2 in found_pairs:
                s1 = cell_candidates.get((r1, c1))
                s2 = cell_candidates.get((r2, c2))
                if (
                    self.grid[r1][c1] != EMPTY_CELL
                    or self.grid[r2][c2] != EMPTY_CELL
                    or not s1
                    or not s2
                    or len(s1) != 2
                    or len(s2) != 2
                    or d1 not in s1
                    or d2 not in s1
                    or d1 not in s2
                    or d2 not in s2
                ):
                    continue
                for r, c in empty_cells:
                    if (
                        (r == r1 and c == c1)
                        or (r == r2 and c == c2)
                        or self.grid[r][c] != EMPTY_CELL
                    ):
                        continue
                    cands = cell_candidates.get((r, c))
                    if not cands:
                        continue

                    eliminated = False
                    if d1 in cands:
                        cands.remove(d1)
                        eliminated = True
                    if d2 in cands:
                        cands.remove(d2)
                        eliminated = True

                    if eliminated and len(cands) == 1:
                        val = next(iter(cands))
                        if not self.is_valid_placement(r, c, val):
                            continue
                        changes.append({
                            "cell": {"row": r, "col": c},
                            "oldValue": EMPTY_CELL,
                            "newValue": val,
                            "reason": f"Naked Pair [{d1},{d2}] in {unit_desc} eliminated candidates, leaving {val}",
                        })
                        self.grid[r][c] = val
                        cell_candidates.pop((r, c), None)
                        for peer_cands in cell_candidates.values():
                            peer_cands.discard(val)
                        changed = True

        for row in range(GRID_SIZE):
            unit = [(row, col) for col in range(GRID_SIZE)]
            process_unit(unit, f"row {row}")

        for col in range(GRID_SIZE):
            unit = [(row, col) for row in range(GRID_SIZE)]
            process_unit(unit, f"column {col}")

        for br in range(BLOCK_SIZE):
            for bc in range(BLOCK_SIZE):
                unit = [
                    (r, c)
                    for r in range(br * BLOCK_SIZE, (br + 1) * BLOCK_SIZE)
                    for c in range(bc * BLOCK_SIZE, (bc + 1) * BLOCK_SIZE)
                ]
                process_unit(unit, f"block ({br},{bc})")

        if self._audit_logger and self._audit_logger.is_enabled() and changes:
            self._audit_logger.log_change("NakedPairs", changes)
        return changed

    def apply_naked_pairs(self) -> bool:
        return self.naked_pairs()

    def x_wing(self) -> bool:
        """X-Wing Algorithm.

        Eliminates candidate digit d from parallel lines using a 2x2 rectangular intersection pattern.
        """
        changed = False
        changes: list[dict[str, Any]] = []

        cell_candidates: dict[tuple[int, int], set[int]] = {}
        for r in range(GRID_SIZE):
            for c in range(GRID_SIZE):
                if self.grid[r][c] == EMPTY_CELL:
                    cell_candidates[(r, c)] = self._get_cell_candidates(r, c)

        def eliminate_and_place(r: int, c: int, digit: int, pattern_desc: str) -> None:
            nonlocal changed
            if self.grid[r][c] != EMPTY_CELL:
                return
            cands = cell_candidates.get((r, c))
            if not cands or digit not in cands:
                return

            cands.remove(digit)
            if len(cands) == 1:
                val = next(iter(cands))
                if not self.is_valid_placement(r, c, val):
                    return
                changes.append({
                    "cell": {"row": r, "col": c},
                    "oldValue": EMPTY_CELL,
                    "newValue": val,
                    "reason": f"X-Wing {pattern_desc} eliminated {digit}, leaving {val}",
                })
                self.grid[r][c] = val
                self._invalidate_peer_candidates(cell_candidates, r, c, val)
                changed = True

        def has_active_corners(r1: int, r2: int, c1: int, c2: int, digit: int) -> bool:
            return all(
                self.grid[r][c] == EMPTY_CELL and digit in cell_candidates.get((r, c), set())
                for r, c in ((r1, c1), (r1, c2), (r2, c1), (r2, c2))
            )

        for digit in range(1, GRID_SIZE + 1):
            # 1. Row-based X-Wing
            row_candidates: dict[int, list[int]] = {}
            for r in range(GRID_SIZE):
                if self._is_in_row(digit, r):
                    continue
                cols = [
                    c
                    for c in range(GRID_SIZE)
                    if self.grid[r][c] == EMPTY_CELL and digit in cell_candidates.get((r, c), set())
                ]
                if len(cols) == 2:
                    row_candidates[r] = cols

            row_keys = list(row_candidates.keys())
            for i in range(len(row_keys)):
                r1 = row_keys[i]
                c1a, c2a = row_candidates[r1]
                for j in range(i + 1, len(row_keys)):
                    r2 = row_keys[j]
                    c1b, c2b = row_candidates[r2]
                    if c1a == c1b and c2a == c2b:
                        c1, c2 = c1a, c2a
                        if (
                            self._is_in_row(digit, r1)
                            or self._is_in_row(digit, r2)
                            or not has_active_corners(r1, r2, c1, c2, digit)
                        ):
                            continue
                        for r in range(GRID_SIZE):
                            if r == r1 or r == r2:
                                continue
                            if not has_active_corners(r1, r2, c1, c2, digit):
                                break
                            if self.grid[r][c1] == EMPTY_CELL:
                                eliminate_and_place(
                                    r,
                                    c1,
                                    digit,
                                    f"for digit {digit} in rows {r1},{r2} columns {c1},{c2}",
                                )
                            if not has_active_corners(r1, r2, c1, c2, digit):
                                break
                            if self.grid[r][c2] == EMPTY_CELL:
                                eliminate_and_place(
                                    r,
                                    c2,
                                    digit,
                                    f"for digit {digit} in rows {r1},{r2} columns {c1},{c2}",
                                )

            # 2. Column-based X-Wing
            col_candidates: dict[int, list[int]] = {}
            for c in range(GRID_SIZE):
                if self._is_in_col(digit, c):
                    continue
                rows = [
                    r
                    for r in range(GRID_SIZE)
                    if self.grid[r][c] == EMPTY_CELL and digit in cell_candidates.get((r, c), set())
                ]
                if len(rows) == 2:
                    col_candidates[c] = rows

            col_keys = list(col_candidates.keys())
            for i in range(len(col_keys)):
                c1 = col_keys[i]
                r1a, r2a = col_candidates[c1]
                for j in range(i + 1, len(col_keys)):
                    c2 = col_keys[j]
                    r1b, r2b = col_candidates[c2]
                    if r1a == r1b and r2a == r2b:
                        r1, r2 = r1a, r2a
                        if (
                            self._is_in_col(digit, c1)
                            or self._is_in_col(digit, c2)
                            or not has_active_corners(r1, r2, c1, c2, digit)
                        ):
                            continue
                        for c in range(GRID_SIZE):
                            if c == c1 or c == c2:
                                continue
                            if not has_active_corners(r1, r2, c1, c2, digit):
                                break
                            if self.grid[r1][c] == EMPTY_CELL:
                                eliminate_and_place(
                                    r1,
                                    c,
                                    digit,
                                    f"for digit {digit} in columns {c1},{c2} rows {r1},{r2}",
                                )
                            if not has_active_corners(r1, r2, c1, c2, digit):
                                break
                            if self.grid[r2][c] == EMPTY_CELL:
                                eliminate_and_place(
                                    r2,
                                    c,
                                    digit,
                                    f"for digit {digit} in columns {c1},{c2} rows {r1},{r2}",
                                )

        if self._audit_logger and self._audit_logger.is_enabled() and changes:
            self._audit_logger.log_change("XWing", changes)
        return changed

    def apply_x_wing(self) -> bool:
        return self.x_wing()

    def is_valid_placement(self, row: int, col: int, value: int) -> bool:
        for c in range(GRID_SIZE):
            if c != col and self.grid[row][c] == value:
                return False
        for r in range(GRID_SIZE):
            if r != row and self.grid[r][col] == value:
                return False
        block_row = (row // BLOCK_SIZE) * BLOCK_SIZE
        block_col = (col // BLOCK_SIZE) * BLOCK_SIZE
        for r in range(block_row, block_row + BLOCK_SIZE):
            for c in range(block_col, block_col + BLOCK_SIZE):
                if (r != row or c != col) and self.grid[r][c] == value:
                    return False
        return True

    def no_constraint_violations(self) -> bool:
        for row in range(GRID_SIZE):
            for col in range(GRID_SIZE):
                value = self.grid[row][col]
                if value != EMPTY_CELL and not self.is_valid_placement(row, col, value):
                    return False
        return True

    def is_valid_solution(self) -> bool:
        digits = set(range(1, GRID_SIZE + 1))
        for index in range(GRID_SIZE):
            if set(self.grid[index]) != digits:
                return False
            if {self.grid[row][index] for row in range(GRID_SIZE)} != digits:
                return False
        for block_row in range(BLOCK_SIZE):
            for block_col in range(BLOCK_SIZE):
                if set(self._get_block_values(block_row, block_col)) != digits:
                    return False
        return True

    def _is_in_row(self, value: int, row: int) -> bool:
        return value in self.grid[row]

    def _is_in_col(self, value: int, col: int) -> bool:
        return any(row[col] == value for row in self.grid)

    def _is_number_in_block(self, value: int, block_row: int, block_col: int) -> bool:
        start_row = block_row * BLOCK_SIZE
        start_col = block_col * BLOCK_SIZE
        for row in range(start_row, start_row + BLOCK_SIZE):
            for col in range(start_col, start_col + BLOCK_SIZE):
                if self.grid[row][col] == value:
                    return True
        return False

    def _get_block_empty_cells(self, block_row: int, block_col: int) -> list[dict[str, int]]:
        start_row = block_row * BLOCK_SIZE
        start_col = block_col * BLOCK_SIZE
        cells: list[dict[str, int]] = []
        for row in range(start_row, start_row + BLOCK_SIZE):
            for col in range(start_col, start_col + BLOCK_SIZE):
                if self.grid[row][col] == EMPTY_CELL:
                    cells.append({"row": row, "col": col})
        return cells

    def _get_block_values(self, block_row: int, block_col: int) -> list[int]:
        start_row = block_row * BLOCK_SIZE
        start_col = block_col * BLOCK_SIZE
        values: list[int] = []
        for row in range(start_row, start_row + BLOCK_SIZE):
            for col in range(start_col, start_col + BLOCK_SIZE):
                values.append(self.grid[row][col])
        return values

    def get_cell_candidates(self, row: int, col: int) -> set[int]:
        if self.grid[row][col] != EMPTY_CELL:
            return set()
        candidates = set(range(1, GRID_SIZE + 1))
        candidates.difference_update(self.grid[row])
        candidates.difference_update(self.grid[r][col] for r in range(GRID_SIZE))

        block_row = (row // BLOCK_SIZE) * BLOCK_SIZE
        block_col = (col // BLOCK_SIZE) * BLOCK_SIZE
        for r in range(block_row, block_row + BLOCK_SIZE):
            for c in range(block_col, block_col + BLOCK_SIZE):
                candidates.discard(self.grid[r][c])
        candidates.discard(EMPTY_CELL)
        return candidates

    _get_cell_candidates = get_cell_candidates

    @staticmethod
    def _invalidate_peer_candidates(
        cell_candidates: dict[tuple[int, int], set[int]],
        row: int,
        col: int,
        placed_value: int,
    ) -> None:
        cell_candidates.pop((row, col), None)
        for c in range(GRID_SIZE):
            peer = cell_candidates.get((row, c))
            if peer is not None:
                peer.discard(placed_value)
        for r in range(GRID_SIZE):
            peer = cell_candidates.get((r, col))
            if peer is not None:
                peer.discard(placed_value)
        start_row = (row // BLOCK_SIZE) * BLOCK_SIZE
        start_col = (col // BLOCK_SIZE) * BLOCK_SIZE
        for r in range(start_row, start_row + BLOCK_SIZE):
            for c in range(start_col, start_col + BLOCK_SIZE):
                peer = cell_candidates.get((r, c))
                if peer is not None:
                    peer.discard(placed_value)

    def _find_missing_digit(self, values: list[int]) -> int:
        present = {value for value in values if value != EMPTY_CELL}
        for digit in range(1, GRID_SIZE + 1):
            if digit not in present:
                return digit
        raise ValueError("No missing digit found - invalid sudoku state")
