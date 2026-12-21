using DemoApp003.Sudoku;

namespace DemoApp003.ComponentTests;

[TestFixture]
public sealed class SolverTechniqueContractTests
{
    private static readonly int[][] SolvedExceptOne =
    [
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

    [Test]
    public void UnitCompletionFillsASingleMissingCell()
    {
        var solver = new SudokuSolver("unit completion", SolvedExceptOne);

        Assert.That(solver.UnitCompletion(), Is.True);
        Assert.That(solver.GetGrid()[0][8], Is.EqualTo(2));
    }

    [Test]
    public void HiddenSinglesPlacesADigitAtItsOnlyRowCandidate()
    {
        var grid = EmptyGrid();
        grid[3] = [1, 2, 3, 4, 0, 5, 7, 8, 9];
        var solver = new SudokuSolver("hidden single", grid);

        Assert.That(solver.HiddenSingles(6), Is.True);
        Assert.That(solver.GetGrid()[3][4], Is.EqualTo(6));
    }

    [Test]
    public void NakedSinglesFillsACellWithOneRemainingCandidate()
    {
        var grid = EmptyGrid();
        grid[4][0] = 1;
        grid[4][1] = 2;
        grid[4][2] = 3;
        grid[0][4] = 4;
        grid[1][4] = 5;
        grid[2][4] = 6;
        grid[3][3] = 7;
        grid[3][5] = 8;
        var solver = new SudokuSolver("naked single", grid);

        Assert.That(solver.NakedSingles(), Is.True);
        Assert.That(solver.GetGrid()[4][4], Is.EqualTo(9));
    }

    [Test]
    public void NakedPairsEliminatesCandidatesInARowToPlaceASingle()
    {
        var grid = EmptyGrid();
        grid[0] = [0, 0, 0, 1, 3, 5, 6, 8, 9];
        grid[4][0] = 4;
        grid[5][1] = 4;
        var solver = new SudokuSolver("naked pair row", grid);

        Assert.That(solver.NakedPairs(), Is.True);
        Assert.That(solver.GetGrid()[0][2], Is.EqualTo(4));
    }

    [Test]
    public void NakedPairsReturnsFalseWhenNoNakedPairsExist()
    {
        var grid = EmptyGrid();
        var solver = new SudokuSolver("no naked pairs", grid);

        Assert.That(solver.NakedPairs(), Is.False);
    }

    [Test]
    public void XWingEliminatesCandidatesInColumnsToPlaceASingle()
    {
        var grid = EmptyGrid();
        var digits = new[] { 1, 2, 3, 4, 5, 6, 8 };
        var cols = new[] { 0, 2, 3, 4, 6, 7, 8 };
        for (var i = 0; i < digits.Length; i++)
        {
            grid[1][cols[i]] = digits[i];
            grid[4][cols[i]] = digits[i];
        }
        var r7Digits = new[] { 1, 2, 4, 5, 6, 8 };
        var r7Cols = new[] { 0, 2, 3, 4, 5, 6 };
        for (var i = 0; i < r7Digits.Length; i++)
        {
            grid[7][r7Cols[i]] = r7Digits[i];
        }
        grid[8][1] = 9;

        var solver = new SudokuSolver("x-wing row", grid);
        Assert.That(solver.XWing(), Is.True);
        Assert.That(solver.GetGrid()[7][1], Is.EqualTo(3));
    }

    [Test]
    public void XWingReturnsFalseWhenNoXWingPatternsExist()
    {
        var grid = EmptyGrid();
        var solver = new SudokuSolver("no x-wing", grid);

        Assert.That(solver.XWing(), Is.False);
    }

    [Test]
    public void XWingInvalidatesPeerCandidatesAndAvoidsPhantomPlacement()
    {
        int[][] grid =
        [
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
        int[][] expectedSolution =
        [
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

        var solver = new SudokuSolver("phantom x-wing regression", grid);
        Assert.That(solver.XWing(), Is.True);

        var after = solver.GetGrid();
        Assert.That(after[0][0], Is.EqualTo(5));
        Assert.That(after[6][3], Is.Not.EqualTo(9));
        Assert.That(solver.NoConstraintViolations(), Is.True);
        for (var r = 0; r < Constants.GridSize; r++)
        {
            for (var c = 0; c < Constants.GridSize; c++)
            {
                if (after[r][c] != 0)
                {
                    Assert.That(after[r][c], Is.EqualTo(expectedSolution[r][c]));
                }
            }
        }
    }

    [Test]
    public void NakedPairsInvalidatesPlacedDigitBeforeLaterPairsInSameUnit()
    {
        var grid = EmptyGrid();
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

        var solver = new SudokuSolver("multi-pair same unit regression", grid);
        Assert.That(solver.NoConstraintViolations(), Is.True);
        Assert.That(solver.NakedPairs(), Is.True);

        var after = solver.GetGrid();
        Assert.That(after[0][2], Is.EqualTo(3));
        Assert.That(after[0][7], Is.EqualTo(9));
        Assert.That(solver.NoConstraintViolations(), Is.True);
    }

    private static int[][] EmptyGrid() =>
        Enumerable.Range(0, Constants.GridSize)
            .Select(_ => new int[Constants.GridSize])
            .ToArray();
}
