import * as assert from 'node:assert/strict';
import { test } from 'node:test';
import { SudokuSolver } from '../../app_src/SudokuSolver';
import { UniquenessOracle } from '../../app_src/generator/uniqueness-oracle';

const SOLVED_EXCEPT_ONE = [
  [5, 3, 4, 6, 7, 8, 9, 1, 0],
  [6, 7, 2, 1, 9, 5, 3, 4, 8],
  [1, 9, 8, 3, 4, 2, 5, 6, 7],
  [8, 5, 9, 7, 6, 1, 4, 2, 3],
  [4, 2, 6, 8, 5, 3, 7, 9, 1],
  [7, 1, 3, 9, 2, 4, 8, 5, 6],
  [9, 6, 1, 5, 3, 7, 2, 8, 4],
  [2, 8, 7, 4, 1, 9, 6, 3, 5],
  [3, 4, 5, 2, 8, 6, 1, 7, 9],
];

test('Unit Completion fills a single missing cell', () => {
  const solver = new SudokuSolver('unit completion', SOLVED_EXCEPT_ONE);

  assert.equal(solver.unitCompletion(), true);
  assert.equal(solver.getGrid()[0][8], 2);
});

test('Hidden Singles places a digit at its only row candidate', () => {
  const grid = emptyGrid();
  grid[3] = [1, 2, 3, 4, 0, 5, 7, 8, 9];
  const solver = new SudokuSolver('hidden single', grid);

  assert.equal(solver.hiddenSingles(6), true);
  assert.equal(solver.getGrid()[3][4], 6);
});

test('Naked Singles fills a cell with one remaining candidate', () => {
  const grid = emptyGrid();
  grid[4][0] = 1;
  grid[4][1] = 2;
  grid[4][2] = 3;
  grid[0][4] = 4;
  grid[1][4] = 5;
  grid[2][4] = 6;
  grid[3][3] = 7;
  grid[3][5] = 8;
  const solver = new SudokuSolver('naked single', grid);

  assert.equal(solver.nakedSingles(), true);
  assert.equal(solver.getGrid()[4][4], 9);
});

test('Naked Pairs eliminates candidates in a row to place a single', () => {
  const grid = emptyGrid();
  grid[0] = [0, 0, 0, 1, 3, 5, 6, 8, 9];
  grid[4][0] = 4;
  grid[5][1] = 4;
  const solver = new SudokuSolver('naked pair row', grid);

  assert.equal(solver.nakedPairs(), true);
  assert.equal(solver.getGrid()[0][2], 4);
});

test('Naked Pairs returns false when no naked pairs exist', () => {
  const grid = emptyGrid();
  const solver = new SudokuSolver('no naked pairs', grid);

  assert.equal(solver.nakedPairs(), false);
});

test('X-Wing eliminates candidates in columns to place a single', () => {
  const grid = emptyGrid();
  const digits = [1, 2, 3, 4, 5, 6, 8];
  const cols = [0, 2, 3, 4, 6, 7, 8];
  for (let i = 0; i < digits.length; i++) {
    grid[1][cols[i]] = digits[i];
    grid[4][cols[i]] = digits[i];
  }
  const r7Digits = [1, 2, 4, 5, 6, 8];
  const r7Cols = [0, 2, 3, 4, 5, 6];
  for (let i = 0; i < r7Digits.length; i++) {
    grid[7][r7Cols[i]] = r7Digits[i];
  }
  grid[8][1] = 9;

  const solver = new SudokuSolver('x-wing row', grid);
  assert.equal(solver.xWing(), true);
  assert.equal(solver.getGrid()[7][1], 3);
});

test('X-Wing returns false when no X-Wing patterns exist', () => {
  const grid = emptyGrid();
  const solver = new SudokuSolver('no x-wing', grid);

  assert.equal(solver.xWing(), false);
});

test('X-Wing invalidates peer candidates after placement and preserves unique solution', () => {
  const grid = [
    [0, 3, 4, 0, 7, 8, 9, 0, 2],
    [6, 7, 2, 1, 9, 0, 3, 4, 8],
    [0, 9, 8, 3, 4, 2, 0, 6, 0],
    [8, 5, 9, 7, 6, 1, 4, 2, 3],
    [0, 2, 6, 8, 0, 3, 7, 9, 0],
    [7, 0, 3, 0, 2, 4, 8, 0, 6],
    [0, 6, 1, 0, 3, 7, 2, 8, 4],
    [2, 8, 7, 4, 1, 0, 6, 3, 5],
    [3, 4, 5, 2, 8, 6, 1, 7, 9],
  ];
  const expectedSolution = [
    [5, 3, 4, 6, 7, 8, 9, 1, 2],
    [6, 7, 2, 1, 9, 5, 3, 4, 8],
    [1, 9, 8, 3, 4, 2, 5, 6, 7],
    [8, 5, 9, 7, 6, 1, 4, 2, 3],
    [4, 2, 6, 8, 5, 3, 7, 9, 1],
    [7, 1, 3, 9, 2, 4, 8, 5, 6],
    [9, 6, 1, 5, 3, 7, 2, 8, 4],
    [2, 8, 7, 4, 1, 9, 6, 3, 5],
    [3, 4, 5, 2, 8, 6, 1, 7, 9],
  ];

  assert.equal(UniquenessOracle.countSolutions(grid, 2), 1);

  const solver = new SudokuSolver('phantom x-wing regression', grid);
  assert.equal(solver.xWing(), true);

  const after = solver.getGrid();
  assert.equal(after[0][0], 5);
  assert.notEqual(after[6][3], 9);
  assert.equal(solver.noConstraintViolations(), true);
  assert.equal(UniquenessOracle.countSolutions(after, 2), 1);
  for (let r = 0; r < 9; r++) {
    for (let c = 0; c < 9; c++) {
      if (after[r][c] !== 0) {
        assert.equal(after[r][c], expectedSolution[r][c]);
      }
    }
  }
});

test('Naked Pairs invalidates placed digit from remaining peers before later pairs in same unit', () => {
  const grid = emptyGrid();
  grid[0][4] = 6;
  grid[0][5] = 7;
  grid[0][8] = 8;
  grid[1][0] = 4;
  grid[1][1] = 5;
  grid[1][2] = 9;
  grid[1][3] = 1;
  grid[1][4] = 2;
  grid[2][3] = 3;
  grid[2][4] = 9;
  grid[2][6] = 1;
  grid[2][7] = 2;
  grid[3][0] = 3;
  grid[4][6] = 3;
  grid[5][6] = 9;
  grid[6][1] = 3;

  const solver = new SudokuSolver('multi-pair same unit regression', grid);
  assert.equal(solver.noConstraintViolations(), true);
  assert.equal(solver.nakedPairs(), true);

  const after = solver.getGrid();
  assert.equal(after[0][2], 3);
  assert.equal(after[0][7], 9);
  assert.equal(solver.noConstraintViolations(), true);
});

function emptyGrid(): number[][] {
  return Array.from({ length: 9 }, () => Array(9).fill(0));
}
