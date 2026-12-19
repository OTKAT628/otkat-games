using Otkat.Engine.Scripting;

static void Assert(bool condition, string message)
{
    if (!condition) throw new InvalidOperationException(message);
}

var source = """
// OSL lexer smoke test
module Demo;
component Mover {
  var speed: Float = 140.5;
  fn update(dt: Float) {
    let title: String = "hello\\nworld";
    if (true) { transform.position += direction * speed * dt; }
  }
}
""";
var result = new OslLexer(source).Scan();
Assert(result.Diagnostics.Count == 0, "valid sample produced lexer diagnostics");
Assert(result.Tokens.Any(t => t.Kind == OslTokenKind.Module), "module keyword missing");
Assert(result.Tokens.Any(t => t.Kind == OslTokenKind.Component), "component keyword missing");
Assert(result.Tokens.Any(t => t.Kind == OslTokenKind.Float && Equals(t.Value, 140.5f)), "float literal missing");
Assert(result.Tokens.Any(t => t.Kind == OslTokenKind.String && Equals(t.Value, "hello\nworld")), "escaped string missing");
Assert(result.Tokens[^1].Kind == OslTokenKind.EndOfFile, "EOF token missing");

var invalid = new OslLexer("module Demo; @").Scan();
Assert(invalid.Diagnostics.Count == 1, "unexpected character should produce one diagnostic");

Console.WriteLine($"PASS OSL lexer: {result.Tokens.Count} tokens, {result.Diagnostics.Count} diagnostics");
