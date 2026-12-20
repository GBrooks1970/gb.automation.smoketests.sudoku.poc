import { SudokuSolver } from './SudokuSolver';
import { AuditLogger } from './audit/AuditLogger';
import { AuditConfig, AuditTrail } from './audit/AuditTypes';
import { GRID_SIZE, EMPTY_CELL } from './constants';
import {
  AttemptCellChange,
  AttemptEvent,
  AttemptObserver,
  AttemptTechnique,
} from './orchestration/AttemptTypes';

/**
 * Main Controller for Sudoku Logic.
 * Orchestrates the application of five deterministic Sudoku solving techniques.
 *
 * This class implements the deterministic solving pipeline defined in
 * `DOCS/.algorithm/sudoku-basic-solver.md`, `DOCS/.algorithm/naked-pairs.md`,
 * and `DOCS/.algorithm/x-wing.md` (DR-041), coordinating five techniques in
 * order of cost:
 *
 * 1. Unit Completion - O(n) per unit, fills obvious single-empty-cell situations
 * 2. Hidden Singles - Scans digits 1-9 for the only valid cell per unit
 * 3. Naked Singles - Examines each cell's remaining candidates
 * 4. Naked Pairs - Eliminates pair digits from peer cells in rows, columns, and blocks
 * 5. X-Wing - Eliminates parallel-line candidates across rows and columns
 *
 * The orchestrator repeats this cycle until either the puzzle is solved or no
 * further progress can be made (without backtracking or brute-force search).
 */
export class SudokuOrchestrator {
  private auditLogger?: AuditLogger;
  private attemptSequence = 0;

  constructor(
    private solver: SudokuSolver,
    auditConfig?: Partial<AuditConfig>,
    private readonly attemptObserver?: AttemptObserver
  ) {
    if (auditConfig?.enabled) {
      this.auditLogger = new AuditLogger(solver.name, solver.origGrid, auditConfig);
      solver.setAuditLogger(this.auditLogger);
    }
  }

  /**
   * Solves the Sudoku puzzle using the five deterministic techniques.
   *
   * @returns "SOLVED" if the puzzle is complete, "STUCK_ON_ADVANCED_LOGIC" if none of the five techniques makes further progress
   */
  public solve(): string {
    this.attemptSequence = 0;

    // Already-solved inputs return SOLVED immediately without executing any
    // algorithms (v1.0 edge case; shared Gherkin contract "Stop execution when
    // puzzle is completely solved").
    if (this.isGridFull()) {
      return 'SOLVED';
    }

    let isProgressing = true;
    let iteration = 0;

    while (isProgressing) {
      iteration += 1;
      let changedThisPass = false;

      this.auditLogger?.startIteration();

      // Step 1: Unit Completion (simplest technique - O(n) per unit)
      // Fills cells in rows/columns/blocks that have only one empty cell
      if (this.runAttempt(iteration, 'UnitCompletion', () => this.solver.unitCompletion())) {
        changedThisPass = true;
      }

      // Step 2: Hidden Singles (medium complexity - scan per digit)
      // For each digit 1-9, find units where that digit can only go in one place
      for (let digit = 1; digit <= GRID_SIZE; digit++) {
        if (
          this.runAttempt(iteration, 'HiddenSingles', () => this.solver.hiddenSingles(digit), digit)
        ) {
          changedThisPass = true;
        }
      }

      // Step 3: Naked Singles (most complex - O(n²) cell examination)
      // Find cells that can only contain one digit after eliminating all "seen" values
      if (this.runAttempt(iteration, 'NakedSingles', () => this.solver.nakedSingles())) {
        changedThisPass = true;
      }

      // Step 4: Naked Pairs (advanced subset elimination across rows, columns, blocks)
      if (this.runAttempt(iteration, 'NakedPairs', () => this.solver.nakedPairs())) {
        changedThisPass = true;
      }

      // Step 5: X-Wing (advanced 2D fish elimination across rows and columns)
      if (this.runAttempt(iteration, 'XWing', () => this.solver.xWing())) {
        changedThisPass = true;
      }

      // Exit loop if no technique made any progress (puzzle stuck or complete)
      isProgressing = changedThisPass;
    }

    return this.isGridFull() ? 'SOLVED' : 'STUCK_ON_ADVANCED_LOGIC';
  }

  /**
   * Checks if the grid is completely filled.
   * @returns true if all cells contain non-zero values
   */
  public isGridFull(): boolean {
    return this.solver.grid.every((row) => row.every((cell) => cell !== EMPTY_CELL));
  }

  /**
   * Returns the audit trail for this solve run, or undefined if audit logging was not enabled.
   */
  public getAuditTrail(): AuditTrail | undefined {
    if (!this.auditLogger) return undefined;
    const status = this.isGridFull() ? 'SOLVED' : 'STUCK_ON_ADVANCED_LOGIC';
    return this.auditLogger.getTrail(this.solver.grid, status);
  }

  private runAttempt(
    iteration: number,
    technique: AttemptTechnique,
    invoke: () => boolean,
    parameter?: number
  ): boolean {
    if (!this.attemptObserver) {
      return invoke();
    }

    const before = this.solver.getGrid();
    const changed = invoke();
    const changes = this.diffGrid(before, this.solver.getGrid());

    if (changed !== changes.length > 0) {
      throw new Error(
        `${technique} returned changed=${changed} but produced ${changes.length} cell changes`
      );
    }

    this.attemptSequence += 1;
    const immutableChanges = Object.freeze(
      changes.map((change) =>
        Object.freeze({
          ...change,
          cell: Object.freeze({ ...change.cell }),
        })
      )
    );
    const event: AttemptEvent = Object.freeze({
      iteration,
      sequence: this.attemptSequence,
      technique,
      ...(parameter === undefined ? {} : { parameter }),
      changed,
      changes: immutableChanges,
    });

    this.attemptObserver(event);
    return changed;
  }

  private diffGrid(before: number[][], after: number[][]): AttemptCellChange[] {
    const changes: AttemptCellChange[] = [];
    for (let row = 0; row < GRID_SIZE; row++) {
      for (let col = 0; col < GRID_SIZE; col++) {
        if (before[row][col] !== after[row][col]) {
          changes.push({
            cell: { row, col },
            oldValue: before[row][col],
            newValue: after[row][col],
          });
        }
      }
    }
    return changes;
  }
}
