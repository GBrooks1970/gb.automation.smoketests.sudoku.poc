from app_src import SudokuSolver


SOLVED_EXCEPT_ONE = [
    [5, 3, 4, 6, 7, 8, 9, 1, 0],
    [6, 7, 2, 1, 9, 5, 3, 4, 8],
    [1, 9, 8, 3, 4, 2, 5, 6, 7],
    [8, 5, 9, 7, 6, 1, 4, 2, 3],
    [4, 2, 6, 8, 5, 3, 7, 9, 1],
    [7, 1, 3, 9, 2, 4, 8, 5, 6],
    [9, 6, 1, 5, 3, 7, 2, 8, 4],
    [2, 8, 7, 4, 1, 9, 6, 3, 5],
    [3, 4, 5, 2, 8, 6, 1, 7, 9],
]


def test_unit_completion_fills_a_single_missing_cell() -> None:
    solver = SudokuSolver("unit completion", SOLVED_EXCEPT_ONE)

    assert solver.unit_completion()
    assert solver.get_grid()[0][8] == 2


def test_hidden_singles_places_a_digit_at_its_only_row_candidate() -> None:
    grid = empty_grid()
    grid[3] = [1, 2, 3, 4, 0, 5, 7, 8, 9]
    solver = SudokuSolver("hidden single", grid)

    assert solver.hidden_singles(6)
    assert solver.get_grid()[3][4] == 6


def test_naked_singles_fills_a_cell_with_one_remaining_candidate() -> None:
    grid = empty_grid()
    grid[4][0:3] = [1, 2, 3]
    grid[0][4] = 4
    grid[1][4] = 5
    grid[2][4] = 6
    grid[3][3] = 7
    grid[3][5] = 8
    solver = SudokuSolver("naked single", grid)

    assert solver.naked_singles()
    assert solver.get_grid()[4][4] == 9


def test_naked_pairs_eliminates_candidates_in_a_row_to_place_a_single() -> None:
    grid = empty_grid()
    grid[0] = [0, 0, 0, 1, 3, 5, 6, 8, 9]
    grid[4][0] = 4
    grid[5][1] = 4
    solver = SudokuSolver("naked pair row", grid)

    assert solver.naked_pairs()
    assert solver.get_grid()[0][2] == 4


def test_naked_pairs_returns_false_when_no_naked_pairs_exist() -> None:
    grid = empty_grid()
    solver = SudokuSolver("no naked pairs", grid)

    assert not solver.naked_pairs()


def test_x_wing_eliminates_candidates_in_columns_to_place_a_single() -> None:
    grid = empty_grid()
    digits = [1, 2, 3, 4, 5, 6, 8]
    cols = [0, 2, 3, 4, 6, 7, 8]
    for i in range(len(digits)):
        grid[1][cols[i]] = digits[i]
        grid[4][cols[i]] = digits[i]
    r7_digits = [1, 2, 4, 5, 6, 8]
    r7_cols = [0, 2, 3, 4, 5, 6]
    for i in range(len(r7_digits)):
        grid[7][r7_cols[i]] = r7_digits[i]
    grid[8][1] = 9

    solver = SudokuSolver("x-wing row", grid)
    assert solver.x_wing()
    assert solver.get_grid()[7][1] == 3


def test_x_wing_returns_false_when_no_x_wing_patterns_exist() -> None:
    grid = empty_grid()
    solver = SudokuSolver("no x-wing", grid)

    assert not solver.x_wing()


def test_x_wing_invalidates_peer_candidates_and_avoids_phantom_placement() -> None:
    grid = [
        [0, 3, 4, 0, 7, 8, 9, 0, 2],
        [6, 7, 2, 1, 9, 0, 3, 4, 8],
        [0, 9, 8, 3, 4, 2, 0, 6, 0],
        [8, 5, 9, 7, 6, 1, 4, 2, 3],
        [0, 2, 6, 8, 0, 3, 7, 9, 0],
        [7, 0, 3, 0, 2, 4, 8, 0, 6],
        [0, 6, 1, 0, 3, 7, 2, 8, 4],
        [2, 8, 7, 4, 1, 0, 6, 3, 5],
        [3, 4, 5, 2, 8, 6, 1, 7, 9],
    ]
    expected_solution = [
        [5, 3, 4, 6, 7, 8, 9, 1, 2],
        [6, 7, 2, 1, 9, 5, 3, 4, 8],
        [1, 9, 8, 3, 4, 2, 5, 6, 7],
        [8, 5, 9, 7, 6, 1, 4, 2, 3],
        [4, 2, 6, 8, 5, 3, 7, 9, 1],
        [7, 1, 3, 9, 2, 4, 8, 5, 6],
        [9, 6, 1, 5, 3, 7, 2, 8, 4],
        [2, 8, 7, 4, 1, 9, 6, 3, 5],
        [3, 4, 5, 2, 8, 6, 1, 7, 9],
    ]

    solver = SudokuSolver("phantom x-wing regression", grid)
    assert solver.x_wing()

    after = solver.get_grid()
    assert after[0][0] == 5
    assert after[6][3] != 9
    assert solver.no_constraint_violations()
    for r in range(9):
        for c in range(9):
            if after[r][c] != 0:
                assert after[r][c] == expected_solution[r][c]


def test_naked_pairs_invalidates_placed_digit_before_later_pairs_in_same_unit() -> None:
    grid = empty_grid()
    grid[0][4] = 6
    grid[0][5] = 7
    grid[0][8] = 8
    grid[1][0] = 4
    grid[1][1] = 5
    grid[1][2] = 9
    grid[1][3] = 1
    grid[1][4] = 2
    grid[2][3] = 3
    grid[2][4] = 9
    grid[2][6] = 1
    grid[2][7] = 2
    grid[3][0] = 3
    grid[4][6] = 3
    grid[5][6] = 9
    grid[6][1] = 3

    solver = SudokuSolver("multi-pair same unit regression", grid)
    assert solver.no_constraint_violations()
    assert solver.naked_pairs()

    after = solver.get_grid()
    assert after[0][2] == 3
    assert after[0][7] == 9
    assert solver.no_constraint_violations()


def empty_grid() -> list[list[int]]:
    return [[0 for _ in range(9)] for _ in range(9)]
