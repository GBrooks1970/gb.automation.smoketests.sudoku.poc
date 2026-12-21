import * as fs from 'fs';
import * as os from 'os';
import * as path from 'path';
import { Interaction, notes } from '@serenity-js/core';
import { GRID_SIZE } from '../../../app_src/constants';
import { LoadPuzzles } from '../abilities/LoadPuzzles';
import { UseSudokuSolver } from '../abilities/UseSudokuSolver';
import { LAST_ERROR, SudokuNotes } from '../support/memory-keys';

function resolveDefaultFixturePath(filePath: string): string {
  if (filePath === '../puzzles.json') {
    return path.resolve(__dirname, '../../../puzzles.json');
  }
  return filePath;
}

async function loadTemporaryPuzzle(
  actor: Parameters<Parameters<typeof Interaction.where>[1]>[0],
  prefix: string,
  puzzle: { name: string; difficulty: string; description: string; grid: unknown[][] }
): Promise<void> {
  const tempDirectory = fs.mkdtempSync(path.join(os.tmpdir(), prefix));
  const filePath = path.join(tempDirectory, 'puzzles.json');

  try {
    fs.writeFileSync(filePath, JSON.stringify({ puzzles: [puzzle] }), 'utf-8');
    const loader = LoadPuzzles.as(actor);
    loader.reload(filePath);
    const error = loader.getError();
    UseSudokuSolver.as(actor).setSolverError(error);
    await notes<SudokuNotes>().set(LAST_ERROR, error).performAs(actor);
  } finally {
    fs.rmSync(tempDirectory, { recursive: true, force: true });
  }
}

/**
 * Task: LoadPuzzleFile
 *
 * Loads real puzzle JSON files (valid fixtures, missing paths, or temporary
 * malformed JSON files) through the production PuzzleLoader via LoadPuzzles
 * and records any captured real loader error into Actor Memory LAST_ERROR.
 */
export const LoadPuzzleFile = {
  withInvalidRowCount: (rows: number) =>
    Interaction.where(
      `#actor loads a temporary puzzle file with ${rows} rows via PuzzleLoader`,
      async (actor) => {
        const grid = Array.from({ length: rows }, () => Array(GRID_SIZE).fill(0));
        await loadTemporaryPuzzle(actor, 'sudoku-invalid-rows-', {
          name: 'Invalid Dimensions',
          difficulty: 'invalid',
          description: `A malformed puzzle containing ${rows} rows`,
          grid,
        });
      }
    ),

  withInvalidCellValue: (value: number) =>
    Interaction.where(
      `#actor loads a temporary puzzle file with cell value ${value} via PuzzleLoader`,
      async (actor) => {
        const grid: unknown[][] = Array.from({ length: GRID_SIZE }, () => Array(GRID_SIZE).fill(0));
        grid[0][0] = value;
        await loadTemporaryPuzzle(actor, 'sudoku-invalid-cell-', {
          name: 'Invalid Cell Value',
          difficulty: 'invalid',
          description: `A malformed puzzle containing cell value ${value}`,
          grid,
        });
      }
    ),

  withBooleanCellValue: (booleanValue: boolean) =>
    Interaction.where(
      `#actor loads a temporary puzzle file with JSON boolean cell value ${booleanValue} via PuzzleLoader`,
      async (actor) => {
        const grid: unknown[][] = Array.from({ length: GRID_SIZE }, () => Array(GRID_SIZE).fill(0));
        grid[0][0] = booleanValue;
        await loadTemporaryPuzzle(actor, 'sudoku-boolean-cell-', {
          name: 'Boolean Cell Boundary',
          difficulty: 'invalid',
          description: 'A malformed puzzle containing a JSON boolean cell',
          grid,
        });
      }
    ),

  fromMissingPath: (filePath: string) =>
    Interaction.where(
      `#actor attempts to load missing puzzle file "${filePath}" via PuzzleLoader`,
      async (actor) => {
        const loader = LoadPuzzles.as(actor);
        loader.reload(filePath);
        const error = loader.getError();
        UseSudokuSolver.as(actor).setSolverError(error);
        await notes<SudokuNotes>().set(LAST_ERROR, error).performAs(actor);
      }
    ),

  fromPath: (filePath: string) =>
    Interaction.where(`#actor loads puzzle file "${filePath}" via PuzzleLoader`, async (actor) => {
      const loader = LoadPuzzles.as(actor);
      loader.reload(resolveDefaultFixturePath(filePath));
      const error = loader.getError();
      UseSudokuSolver.as(actor).setSolverError(error);
      await notes<SudokuNotes>().set(LAST_ERROR, error).performAs(actor);
    }),
};
