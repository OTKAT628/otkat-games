using System.Globalization;

namespace Otkat.Engine.Scripting;

public enum OslTokenKind
{
    EndOfFile, Identifier, Integer, Float, String,
    Module, Component, Var, Let, Fn, Return, If, Else, While, True, False,
    LeftBrace, RightBrace, LeftParen, RightParen, Colon, Semicolon, Comma, Dot,
    Plus, Minus, Star, Slash, Equal, PlusEqual, MinusEqual, EqualEqual, BangEqual,
    Less, LessEqual, Greater, GreaterEqual, Arrow, Bang
}

public readonly record struct OslPosition(int Offset, int Line, int Column);
public readonly record struct OslToken(OslTokenKind Kind, string Lexeme, object? Value, OslPosition Position);
public sealed record OslDiagnostic(string Message, OslPosition Position);
public sealed record OslLexResult(IReadOnlyList<OslToken> Tokens, IReadOnlyList<OslDiagnostic> Diagnostics);

/// <summary>Deterministic, allocation-conscious first-pass lexer for OSL source.</summary>
public sealed class OslLexer(string source)
{
    private readonly string _source = source ?? throw new ArgumentNullException(nameof(source));
    private readonly List<OslToken> _tokens = [];
    private readonly List<OslDiagnostic> _diagnostics = [];
    private int _start, _current, _line = 1, _column = 1, _startLine, _startColumn;

    private static readonly Dictionary<string, OslTokenKind> Keywords = new(StringComparer.Ordinal)
    {
        ["module"] = OslTokenKind.Module, ["component"] = OslTokenKind.Component,
        ["var"] = OslTokenKind.Var, ["let"] = OslTokenKind.Let, ["fn"] = OslTokenKind.Fn,
        ["return"] = OslTokenKind.Return, ["if"] = OslTokenKind.If, ["else"] = OslTokenKind.Else,
        ["while"] = OslTokenKind.While, ["true"] = OslTokenKind.True, ["false"] = OslTokenKind.False
    };

    public OslLexResult Scan()
    {
        while (!AtEnd)
        {
            _start = _current; _startLine = _line; _startColumn = _column;
            ScanToken();
        }
        _tokens.Add(new(OslTokenKind.EndOfFile, "", null, new(_current, _line, _column)));
        return new(_tokens, _diagnostics);
    }

    private bool AtEnd => _current >= _source.Length;
    private char Advance() { var c = _source[_current++]; if (c == '\n') { _line++; _column = 1; } else _column++; return c; }
    private bool Match(char expected) { if (AtEnd || _source[_current] != expected) return false; Advance(); return true; }
    private char Peek => AtEnd ? '\0' : _source[_current];
    private char PeekNext => _current + 1 >= _source.Length ? '\0' : _source[_current + 1];
    private OslPosition Position => new(_start, _startLine, _startColumn);
    private void Add(OslTokenKind kind, object? value = null) => _tokens.Add(new(kind, _source[_start.._current], value, Position));
    private void Error(string message) => _diagnostics.Add(new(message, Position));

    private void ScanToken()
    {
        var c = Advance();
        switch (c)
        {
            case ' ': case '\r': case '\t': case '\n': return;
            case '/':
                if (Match('/')) { while (Peek != '\n' && !AtEnd) Advance(); }
                else Add(OslTokenKind.Slash);
                return;
            case '{': Add(OslTokenKind.LeftBrace); return; case '}': Add(OslTokenKind.RightBrace); return;
            case '(': Add(OslTokenKind.LeftParen); return; case ')': Add(OslTokenKind.RightParen); return;
            case ':': Add(OslTokenKind.Colon); return; case ';': Add(OslTokenKind.Semicolon); return;
            case ',': Add(OslTokenKind.Comma); return; case '.': Add(OslTokenKind.Dot); return;
            case '+': Add(Match('=') ? OslTokenKind.PlusEqual : OslTokenKind.Plus); return;
            case '-': Add(Match('=') ? OslTokenKind.MinusEqual : Match('>') ? OslTokenKind.Arrow : OslTokenKind.Minus); return;
            case '*': Add(OslTokenKind.Star); return;
            case '=': Add(Match('=') ? OslTokenKind.EqualEqual : OslTokenKind.Equal); return;
            case '!': Add(Match('=') ? OslTokenKind.BangEqual : OslTokenKind.Bang); return;
            case '<': Add(Match('=') ? OslTokenKind.LessEqual : OslTokenKind.Less); return;
            case '>': Add(Match('=') ? OslTokenKind.GreaterEqual : OslTokenKind.Greater); return;
            case '"': ScanString(); return;
        }
        if (char.IsAsciiDigit(c)) { ScanNumber(); return; }
        if (char.IsAsciiLetter(c) || c == '_') { ScanIdentifier(); return; }
        Error($"Unexpected character '{c}'.");
    }

    private void ScanIdentifier()
    {
        while (char.IsAsciiLetterOrDigit(Peek) || Peek == '_') Advance();
        var text = _source[_start.._current];
        Add(Keywords.TryGetValue(text, out var kind) ? kind : OslTokenKind.Identifier);
    }

    private void ScanNumber()
    {
        while (char.IsAsciiDigit(Peek)) Advance();
        var isFloat = Peek == '.' && char.IsAsciiDigit(PeekNext);
        if (isFloat) { Advance(); while (char.IsAsciiDigit(Peek)) Advance(); }
        var text = _source[_start.._current];
        if (isFloat && float.TryParse(text, NumberStyles.Float, CultureInfo.InvariantCulture, out var f)) Add(OslTokenKind.Float, f);
        else if (!isFloat && int.TryParse(text, NumberStyles.Integer, CultureInfo.InvariantCulture, out var i)) Add(OslTokenKind.Integer, i);
        else Error($"Invalid numeric literal '{text}'.");
    }

    private void ScanString()
    {
        var value = new System.Text.StringBuilder();
        while (!AtEnd && Peek != '"')
        {
            if (Peek == '\n') { Error("String literal cannot contain a newline."); return; }
            var c = Advance();
            if (c == '\\')
            {
                if (AtEnd) break;
                c = Advance();
                value.Append(c switch { 'n' => '\n', 'r' => '\r', 't' => '\t', '"' => '"', '\\' => '\\', _ => c });
            }
            else value.Append(c);
        }
        if (AtEnd) { Error("Unterminated string literal."); return; }
        Advance();
        Add(OslTokenKind.String, value.ToString());
    }
}
