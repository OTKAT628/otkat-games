# OSL — OTKAT Script Language (proposal 0.1)

**Purpose:** a small, readable, deterministic scripting language designed for gameplay and tools inside OTKAT Engine. It is an original language specification, not a fork or rebrand of C#, GDScript, Lua or another language.

## Design decisions

- Human-readable syntax with braces and explicit statements.
- Static types in the first version; inference may be added later.
- Deterministic game-update API; scripts cannot access arbitrary operating-system APIs.
- Sandboxed execution, instruction/time budgets, and explicit capabilities for file/network access.
- Hot reload in the editor is a later milestone, not a v0.1 promise.
- C# remains the engine implementation language. OSL is the intended game-logic language.

## Example

```osl
module Demo;

component Mover {
    var speed: Float = 140.0;

    fn update(dt: Float) {
        let direction: Vec2 = input.axis2("move");
        transform.position += direction * speed * dt;
    }
}
```

## Initial grammar sketch

```ebnf
program      = { declaration } ;
declaration  = "module" identifier ";"
             | component_decl
             | function_decl ;
component_decl = "component" identifier "{", { member }, "}" ;
member       = variable_decl | function_decl ;
variable_decl = "var" identifier ":" type [ "=" expression ] ";" ;
function_decl = "fn" identifier "(" [ parameters ] ")" [ "->" type ] block ;
parameters   = parameter { "," parameter } ;
parameter    = identifier ":" type ;
block        = "{" { statement } "}" ;
statement    = variable_decl | "let" identifier ":" type "=" expression ";"
             | expression ";" | "return" [ expression ] ";"
             | "if" "(" expression ")" block [ "else" block ]
             | "while" "(" expression ")" block ;
type         = "Bool" | "Int" | "Float" | "String" | "Vec2" | identifier ;
```

This is a grammar sketch; parser edge cases and operator precedence must be formalized before compatibility is promised.

## Built-in API (planned)

- `input.axis2(name)`, `input.is_pressed(action)`
- `transform.position`, `transform.rotation`, `transform.scale`
- `time.delta`, `time.elapsed`
- `scene.find(name)`, `entity.add(component)`
- `log.info(value)`

All APIs are engine-owned interfaces. No direct process, reflection, arbitrary disk, or raw network access in sandboxed game scripts.

## Runtime architecture

1. Lexer produces source-spanned tokens.
2. Parser builds a typed abstract syntax tree.
3. Semantic checker validates names, types, component lifecycle and API permissions.
4. Bytecode compiler emits versioned OSL bytecode.
5. Sandboxed VM executes bytecode with a per-frame instruction budget.
6. Engine bindings expose only approved gameplay APIs.

Initial implementation target: interpreter first for correctness and debuggability; bytecode VM after the language tests stabilize. Native compilation is not an MVP requirement.

## Milestones and acceptance gates

- **L0 — specification:** grammar, types, errors, lifecycle and security model reviewed.
- **L1 — lexer/parser:** source locations, comments, literals, declarations and diagnostics; automated unit tests.
- **L2 — evaluator:** arithmetic, variables, functions, control flow and deterministic tests.
- **L3 — engine bindings:** component lifecycle and Transform2D/input/time APIs.
- **L4 — editor integration:** script asset, diagnostics and safe reload.
- **L5 — production gate:** fuzzing, sandbox escape review, performance budgets, versioned bytecode and cross-platform tests.

## Current status

Specification started. No lexer, parser, VM, editor integration or game-language support is claimed complete yet. The engine's existing C# runtime remains the only implementation currently present in the foundation branch.
