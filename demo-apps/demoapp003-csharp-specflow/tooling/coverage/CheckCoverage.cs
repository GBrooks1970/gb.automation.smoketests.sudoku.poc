using System;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Xml.Linq;

if (args.Length != 3)
{
    Console.Error.WriteLine("Usage: dotnet run tooling/coverage/CheckCoverage.cs -- <coverageDirectory> <minimumLinePercent> <minimumBranchPercent>");
    return 1;
}

var coverageDirectory = args[0];
if (!double.TryParse(args[1], NumberStyles.Float, CultureInfo.InvariantCulture, out var minLinePercent) ||
    minLinePercent < 0 || minLinePercent > 100)
{
    Console.Error.WriteLine($"Invalid minimumLinePercent: {args[1]}");
    return 1;
}

if (!double.TryParse(args[2], NumberStyles.Float, CultureInfo.InvariantCulture, out var minBranchPercent) ||
    minBranchPercent < 0 || minBranchPercent > 100)
{
    Console.Error.WriteLine($"Invalid minimumBranchPercent: {args[2]}");
    return 1;
}

if (!Directory.Exists(coverageDirectory))
{
    Console.Error.WriteLine($"Coverage directory not found: {coverageDirectory}");
    return 1;
}

var report = Directory
    .EnumerateFiles(coverageDirectory, "coverage.cobertura.xml", SearchOption.AllDirectories)
    .Select(path => new FileInfo(path))
    .OrderBy(info => info.LastWriteTimeUtc)
    .LastOrDefault();

if (report is null)
{
    Console.Error.WriteLine($"No coverage.cobertura.xml report found under {Path.GetFullPath(coverageDirectory)}");
    return 1;
}

if (report.Length == 0)
{
    Console.Error.WriteLine($"Empty coverage.cobertura.xml report: {report.FullName}");
    return 1;
}

XDocument document;
try
{
    document = XDocument.Load(report.FullName);
}
catch (Exception ex)
{
    Console.Error.WriteLine($"Malformed coverage.cobertura.xml report ({report.FullName}): {ex.Message}");
    return 1;
}

var summary = document.Root;
if (summary is null || !string.Equals(summary.Name.LocalName, "coverage", StringComparison.Ordinal))
{
    Console.Error.WriteLine($"Invalid Cobertura root element in {report.FullName}");
    return 1;
}

static bool TryReadNonNegativeInt(XElement element, string attributeName, out int value)
{
    value = 0;
    var attr = element.Attribute(attributeName);
    return attr is not null
        && int.TryParse(attr.Value, NumberStyles.Integer, CultureInfo.InvariantCulture, out value)
        && value >= 0;
}

if (!TryReadNonNegativeInt(summary, "lines-covered", out var linesCovered) ||
    !TryReadNonNegativeInt(summary, "lines-valid", out var linesValid) ||
    !TryReadNonNegativeInt(summary, "branches-covered", out var branchesCovered) ||
    !TryReadNonNegativeInt(summary, "branches-valid", out var branchesValid) ||
    linesValid == 0)
{
    Console.Error.WriteLine($"Missing or invalid Cobertura coverage summary attributes in {report.FullName}");
    return 1;
}

var linePercent = 100.0 * linesCovered / linesValid;
var branchPercent = branchesValid == 0 ? 0.0 : 100.0 * branchesCovered / branchesValid;

Console.WriteLine("DEMOAPP003 component coverage policy");
Console.WriteLine(string.Create(CultureInfo.InvariantCulture, $"Lines: {linesCovered}/{linesValid} ({linePercent:F2}%)"));
Console.WriteLine(string.Create(CultureInfo.InvariantCulture, $"Branches: {branchesCovered}/{branchesValid} ({branchPercent:F2}%)"));
Console.WriteLine($"Cobertura: {report.FullName}");

if (linePercent < minLinePercent)
{
    Console.Error.WriteLine(string.Create(CultureInfo.InvariantCulture, $"Line coverage {linePercent:F2}% is below the required {minLinePercent:F2}% floor"));
    return 1;
}

if (branchPercent < minBranchPercent)
{
    Console.Error.WriteLine(string.Create(CultureInfo.InvariantCulture, $"Branch coverage {branchPercent:F2}% is below the required {minBranchPercent:F2}% floor"));
    return 1;
}

Console.WriteLine(string.Create(CultureInfo.InvariantCulture, $"Coverage floors satisfied: lines >= {minLinePercent:F2}%, branches >= {minBranchPercent:F2}%"));
return 0;
