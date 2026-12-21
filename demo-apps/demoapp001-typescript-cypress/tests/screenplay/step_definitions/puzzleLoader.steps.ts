import { Given, When, Then } from '@cucumber/cucumber';
import { actorCalled } from '@serenity-js/core';
import { SOLVER_ACTOR } from '../support/actors';
import * as assert from 'assert';
import { LoadPuzzleByName } from '../tasks/LoadPuzzleByName';
import { LoadPuzzleByIndex } from '../tasks/LoadPuzzleByIndex';
import { LoadPuzzlesByDifficulty } from '../tasks/LoadPuzzlesByDifficulty';
import { LoadPuzzleFile } from '../tasks/LoadPuzzleFile';
import { LoadedPuzzleCount } from '../questions/LoadedPuzzleCount';
import { ErrorThrown } from '../questions/ErrorThrown';
import { LoadedPuzzles } from '../questions/LoadedPuzzles';
import { CurrentSolver } from '../questions/CurrentSolver';
import { MultipleSolvers } from '../questions/MultipleSolvers';
import { GRID_SIZE } from '../../../app_src/constants';

// ---------------------------------------------------------------------------
// PuzzleLoader - Given steps
// ---------------------------------------------------------------------------

Given('a puzzles.json file exists with {int} puzzles', (_count: number) => {
  // Context only — file exists on disk
});

Given('a puzzle with an 8x9 grid in the JSON file', async () => {
  await actorCalled(SOLVER_ACTOR).attemptsTo(LoadPuzzleFile.withInvalidRowCount(8));
});

Given('a puzzle with a cell value of {int} in the JSON file', async (value: number) => {
  await actorCalled(SOLVER_ACTOR).attemptsTo(LoadPuzzleFile.withInvalidCellValue(value));
});

Given('a puzzle with a JSON boolean cell value of {string}', async (value: string) => {
  assert.match(value, /^(true|false)$/);
  await actorCalled(SOLVER_ACTOR).attemptsTo(LoadPuzzleFile.withBooleanCellValue(value === 'true'));
});

Given('puzzles are loaded from JSON', () => {
  // The LoadPuzzles ability is always pre-loaded by the Cast via puzzles.json
});

Given('the puzzles.json file does not exist', async () => {
  await actorCalled(SOLVER_ACTOR).attemptsTo(
    LoadPuzzleFile.fromMissingPath('nonexistent_puzzles.json')
  );
});

// ---------------------------------------------------------------------------
// PuzzleLoader - When steps
// ---------------------------------------------------------------------------

When('the PuzzleLoader is initialized with {string}', async (filePath: string) => {
  await actorCalled(SOLVER_ACTOR).attemptsTo(LoadPuzzleFile.fromPath(filePath));
});

When('the PuzzleLoader attempts to load the file', async () => {
  const error = await actorCalled(SOLVER_ACTOR).answer(ErrorThrown.last());
  assert.ok(
    error,
    'Expected an error to be captured when attempting to load an invalid puzzle file'
  );
});

When('requesting a puzzle by name {string}', async (name: string) => {
  await actorCalled(SOLVER_ACTOR).attemptsTo(LoadPuzzleByName.andInitialiseOrDefault(name));
});

When('requesting puzzles with difficulty {string}', async (difficulty: string) => {
  await actorCalled(SOLVER_ACTOR).attemptsTo(LoadPuzzlesByDifficulty.andStore(difficulty));
});

When('requesting puzzle at index {int}', async (index: number) => {
  await actorCalled(SOLVER_ACTOR).attemptsTo(LoadPuzzleByIndex.andInitialise(index));
});

When('the PuzzleLoader is initialized', async () => {
  const error = await actorCalled(SOLVER_ACTOR).answer(ErrorThrown.last());
  assert.ok(error, 'Expected PuzzleLoader to encounter an error for missing file');
});

// ---------------------------------------------------------------------------
// PuzzleLoader - Then steps
// ---------------------------------------------------------------------------

Then('{int} puzzles should be successfully loaded', async (count: number) => {
  const actual = await actorCalled(SOLVER_ACTOR).answer(LoadedPuzzleCount.current());
  assert.strictEqual(actual, count);
});

Then('each puzzle should have a name, difficulty, description, and grid', async () => {
  const puzzles = await actorCalled(SOLVER_ACTOR).answer(LoadedPuzzles.all());
  for (const p of puzzles) {
    assert.ok(p.name, 'Missing name');
    assert.ok(p.difficulty, 'Missing difficulty');
    assert.ok(p.description, 'Missing description');
    assert.ok(Array.isArray(p.grid) && p.grid.length === GRID_SIZE, 'Invalid grid');
  }
});

Then('a validation error should be thrown', async () => {
  const error = await actorCalled(SOLVER_ACTOR).answer(ErrorThrown.last());
  assert.ok(error, 'Expected an error to be thrown');
});

Then('the error message should indicate {string}', async (msg: string) => {
  const error = await actorCalled(SOLVER_ACTOR).answer(ErrorThrown.last());
  assert.ok(
    error!.message.includes(msg),
    `Expected error to contain "${msg}", got: ${error?.message}`
  );
});

Then('the correct puzzle should be returned', async () => {
  const name = await actorCalled(SOLVER_ACTOR).answer(CurrentSolver.name());
  assert.strictEqual(name, 'Easy Scan Grid');
});

Then('the puzzle grid should be a 9x9 array', async () => {
  const valid = await actorCalled(SOLVER_ACTOR).answer(CurrentSolver.hasValidGrid());
  assert.ok(valid, 'Expected a 9x9 origGrid');
});

Then('only puzzles marked as {string} should be returned', async (difficulty: string) => {
  const count = await actorCalled(SOLVER_ACTOR).answer(MultipleSolvers.count());
  const difficulties = await actorCalled(SOLVER_ACTOR).answer(MultipleSolvers.difficulties());
  assert.ok(count > 0, `Expected at least one puzzle with difficulty ${difficulty}`);
  assert.strictEqual(
    difficulties.length,
    count,
    `Expected filtered puzzle metadata count (${difficulties.length}) to match solver count (${count})`
  );
  for (const actualDifficulty of difficulties) {
    assert.strictEqual(
      actualDifficulty.toLowerCase(),
      difficulty.toLowerCase(),
      `Expected every returned puzzle difficulty to be "${difficulty}", got "${actualDifficulty}"`
    );
  }
});

Then('the result should be an array of matching puzzles', async () => {
  const count = await actorCalled(SOLVER_ACTOR).answer(MultipleSolvers.count());
  assert.strictEqual(count, 1, `Expected exactly 1 matching puzzle, got ${count}`);
});

Then('the first puzzle in the collection should be returned', async () => {
  const name = await actorCalled(SOLVER_ACTOR).answer(CurrentSolver.name());
  assert.strictEqual(name, 'Easy Scan Grid');
});

Then('an error should be thrown', async () => {
  const error = await actorCalled(SOLVER_ACTOR).answer(ErrorThrown.last());
  assert.ok(error, 'Expected PuzzleLoader to throw an error');
});

Then('the error message should contain {string}', async (msg: string) => {
  const error = await actorCalled(SOLVER_ACTOR).answer(ErrorThrown.last());
  assert.ok(error!.message.includes(msg), `Expected "${msg}" in: ${error?.message}`);
});
