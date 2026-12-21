using DemoApp003.Specs.Screenplay.Support;
using DemoApp003.Sudoku;

namespace DemoApp003.Specs.Screenplay.Abilities;

public sealed class UseSudokuSolver : IAbility
{
    private SudokuSolver _solver = new("test");
    private bool _auditEnabled;

    public bool AlgorithmMadeProgress { get; private set; }
    public string Result { get; private set; } = "";
    public CellPosition TargetCell { get; private set; } = new(0, 0);
    public int TargetValue { get; private set; }
    public int[][] GridSnapshot { get; private set; } = [];
    public string ValidationResult { get; private set; } = "";
    public IReadOnlyList<SudokuSolver> MultipleSolvers { get; private set; } = [];
    public IReadOnlyList<Puzzle> FilteredPuzzles { get; private set; } = [];
    public Exception? SolverError { get; private set; }
    public AuditTrail? LastAuditTrail { get; private set; }

    // SUD-22 / BACKLOG-061: attempt evidence is independent from the opt-in audit response. A
    // plain solve can prove unchanged invocations while LastAuditTrail remains null.
    public IReadOnlyList<AttemptEvent> LastAttemptEvents { get; private set; } = [];
    public int LastAttemptIterations => LastAttemptEvents.Select(e => e.Iteration).Distinct().Count();

    public void Initialise(string name, IReadOnlyList<IReadOnlyList<int>>? grid = null)
    {
        _solver = new SudokuSolver(name, grid);
        LastAuditTrail = null;
        LastAttemptEvents = [];
    }

    public SudokuSolver GetSolver() => _solver;

    public void ApplyUnitCompletion() => AlgorithmMadeProgress = _solver.UnitCompletion();

    public void ApplyHiddenSingles(int target) => AlgorithmMadeProgress = _solver.HiddenSingles(target);

    public void ApplyNakedSingles() => AlgorithmMadeProgress = _solver.NakedSingles();

    public void ApplyNakedPairs() => AlgorithmMadeProgress = _solver.NakedPairs();

    public void ApplyXWing() => AlgorithmMadeProgress = _solver.XWing();

    public void SolvePuzzle()
    {
        var events = new List<AttemptEvent>();
        var orchestrator = new SudokuOrchestrator(_solver, attemptObserver: events.Add);
        Result = orchestrator.Solve();
        LastAttemptEvents = Array.AsReadOnly(events.ToArray());
        LastAuditTrail = null;
    }

    public void SolvePuzzleWithAudit()
    {
        var events = new List<AttemptEvent>();
        var orchestrator = new SudokuOrchestrator(
            _solver,
            new AuditConfig(Enabled: _auditEnabled),
            events.Add);
        Result = orchestrator.Solve();
        LastAttemptEvents = Array.AsReadOnly(events.ToArray());
        LastAuditTrail = orchestrator.GetAuditTrail();
    }

    public bool IsGridFull() => new SudokuOrchestrator(_solver).IsGridFull();

    public void EnableAudit() => _auditEnabled = true;

    /// <summary>
    /// Backward-compatible SUD-20 entry point, now backed by SUD-22 attempt events.
    /// </summary>
    public void SolvePuzzleTrackingOrder()
    {
        SolvePuzzle();
    }

    public void SetTargetCell(int row, int col) => TargetCell = new CellPosition(row, col);

    public void SetTargetValue(int value) => TargetValue = value;

    public void TakeSnapshot() => GridSnapshot = _solver.GetGrid();

    public void StoreSnapshot(IReadOnlyList<IReadOnlyList<int>> grid) => GridSnapshot = GridHelpers.DeepCopy(grid);

    public void ReinitialiseFromSnapshot() => Initialise(_solver.Name, GridSnapshot);

    public void ValidateAndStore(int row, int col, int value)
    {
        ValidationResult = _solver.IsValidPlacement(row, col, value) ? "VALID" : "INVALID";
    }

    public void SetMultipleSolvers(IReadOnlyList<SudokuSolver> solvers) => MultipleSolvers = solvers;

    public void SetFilteredPuzzles(IReadOnlyList<Puzzle> puzzles) => FilteredPuzzles = puzzles;

    public void SetSolverError(Exception? error) => SolverError = error;
}
