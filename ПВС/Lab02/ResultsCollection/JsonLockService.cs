using System.Text.Json;

namespace BSTU.Results.Collection;

internal static class JsonLockService
{
    private static readonly object JsonFileLock = new();

    internal static List<ResultItem> ReadAll(string path)
    {
        lock (JsonFileLock)
        {
            return ReadDocument(path).Items;
        }
    }

    internal static T Modify<T>(string path, Func<ResultsDocument, T> mutation)
    {
        lock (JsonFileLock)
        {
            var document = ReadDocument(path);
            var result = mutation(document);
            WriteDocument(path, document);
            return result;
        }
    }

    private static ResultsDocument ReadDocument(string path)
    {
        if (!File.Exists(path))
            return new ResultsDocument();

        var json = File.ReadAllText(path);
        if (string.IsNullOrWhiteSpace(json))
            return new ResultsDocument();

        using var parsedJson = JsonDocument.Parse(json);
        if (parsedJson.RootElement.ValueKind == JsonValueKind.Array)
        {
            var items = JsonSerializer.Deserialize<List<ResultItem>>(json) ?? [];
            return new ResultsDocument
            {
                Items = items,
                LastId = items.Count == 0 ? 0 : items.Max(item => item.Id)
            };
        }

        var document = JsonSerializer.Deserialize<ResultsDocument>(json) ?? new ResultsDocument();
        document.Items ??= [];
        document.LastId = Math.Max(
            document.LastId,
            document.Items.Count == 0 ? 0 : document.Items.Max(item => item.Id));
        return document;
    }

    private static void WriteDocument(string path, ResultsDocument document)
    {
        var directory = Path.GetDirectoryName(Path.GetFullPath(path));
        if (!string.IsNullOrEmpty(directory))
            Directory.CreateDirectory(directory);

        var options = new JsonSerializerOptions { WriteIndented = true };
        var json = JsonSerializer.Serialize(document, options);
        File.WriteAllText(path, json);
    }
}

internal sealed class ResultsDocument
{
    public int LastId { get; set; }
    public List<ResultItem> Items { get; set; } = [];
}
