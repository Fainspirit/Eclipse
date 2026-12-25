# Conventions

How this project is organized, written, and worked on. It covers structure and style only; what the game is belongs in `DESIGN.md`.

## Ownership

- The project owner has the last word on every creative decision: mechanics, characters, items, enemies, names, lore, art direction, and balance numbers.
- Agents may make design decisions themselves when they are logical and make sense. Record each one in `DESIGN.md`; the owner corrects what they dislike later.
- Agents handle long tasks, consistency, behavior, and functionality. They point out gaps and conflicts, and may fill them sensibly.
- Ask when an answer would change the direction of the game or be expensive to undo. Until it is answered, list it under Open Questions in `DESIGN.md` with how the code behaves for now.
- Don't do work that wasn't requested. Propose it and wait for approval.

## Documents

Each fact lives in one place. The others link to it.

| File | Authority for |
| --- | --- |
| `CLAUDE.md` | What an agent needs in every session: commands, terms, key types, rules that shape code, what isn't implemented yet. Short enough to save scanning the project |
| `CONVENTIONS.md` | Structure, code style, and workflow (this file) |
| `INDEX.md` | Every directory and what belongs in it |
| `DESIGN.md` | Mechanics, rules, formulas, UI style guide, and decisions |

- If a directory gets too large to scan cheaply, give it its own `CLAUDE.md`.
- If entry data (items, enemies, ...) outgrows the documents, a spreadsheet can hold the details of individual entries. System-level rules and formulas stay in `DESIGN.md`.

### `INDEX.md`

A nested list with one line per directory, saying what belongs there. Mark directories with no files yet *(planned)*.

```markdown
- `feature/`: What the feature covers, including its scenes and base types.
  - `feature/data/`: Its instances, one per thing.
  - `feature/types/`: One script per behavior.
```

### `DESIGN.md`

Use these sections, in this order:

1. **Glossary**: one official word per concept. Code, UI, and documents all use it.
2. **Mechanics**: one numbered section per system.
3. **Style Guide**: text colors, icons, and menu behavior.
4. **Open Questions**: undecided things, each saying how the code behaves for now.
5. **TODO (Agentic)**: work agents may pick up.
6. **TODO (Manual)**: the owner's design work. Agents leave it alone.

Never delete the last three sections or their subheadings, even when they are empty.

## Project structure

- **Organize by purpose, never by file type.** Each feature keeps its scenes, scripts, and data together. The one exception is `assets/`, which groups art, audio, and fonts by type.
- No catch-all directories, such as `scripts/` or `misc/`.
- Data instances (`.tres`) go in the feature's `data/` directory, separate from the scripts that define them.
- When a feature has a base type with many behaviors, put them in a subdirectory, one script per behavior.
- `shared/` holds only what several features need. Something used by one feature stays in that feature.
- `debug/` holds tools and tests. Nothing the finished game depends on goes there.
- The root holds only files that must be there or that describe the whole project.
- Check `INDEX.md` before searching for or creating files. If no directory fits, propose one first.
- Get approval before restructuring, and update `INDEX.md` in the same commit.
- Name files and directories in `lowercase_with_underscores`. Root documents are the exception.
- Move a script with its `.uid` file and an asset with its `.import` file, and update every `res://` path to them.
- Keep empty directories in Git with `.gitkeep`, and delete it when the first real file arrives.

A typical feature:

```
feature/
  feature.gd        Base type or main script
  feature.tscn      Its scene
  data/             Instances (.tres)
  types/            One script per behavior
  ui/               Its interface, if it has one
```

## Architecture

- **Extensible first.** Write code primarily so that it is easy to extend, modify and adapt. When some code isn't, for whatever reason, consider rewriting that feature so that it is, instead of working around it.
- **Modular and self-contained.** A feature should grow without changes elsewhere.
- **Calls go down, signals go up.** Parents call their children directly; children report through signals and never reach for their parent.
- **Features don't touch each other's internals.** A parent scene connects them.
- **Extend, don't special-case.** New behavior is a child node, a resource, or a subclass that overrides a hook, never an `if` for one specific item or enemy in shared code.
- **Base types define hooks** with defaults that do nothing. Subclasses override only what they need.
- **Content is data.** A new item or enemy should be a new resource or scene, with a new script only if it behaves differently.
- **Resources are shared, so they hold no changing state.** Keep that on the node that uses the resource, or on a copy.
- **Logic runs without UI**, so tests can check it headless. UI shows state and reports requests; the owner of the state changes it.
- **Randomness that must be repeatable** uses a passed-in `RandomNumberGenerator`, never the global one.
- **Load a data folder rather than keeping a list by hand**, so adding a file is enough to add content.

### Saving

- Each feature provides its own `to_data()` and a loader that reads with `get()` and defaults, so old saves keep working.
- Saves are plain data. Refer to resources by UID, not path, so files can move.
- Player settings are stored apart from save slots.

## Code style

GDScript, with tabs, UTF-8, and LF line endings.

```gdscript
class_name Door extends Area2D

# A door between two rooms. It only reports being entered; the owner decides what that does

signal entered(door: Door)

const FADE_TIME = 0.3 # Seconds

@export var sprite: Sprite2D
@export var locked := false

var is_open: bool

var _time_left := 0.0


func _ready() -> void:
	body_entered.connect(_on_body_entered)


# Whether something could walk through right now
func can_enter() -> bool:
	return is_open and not locked


func open():
	if locked: return
	is_open = true
	sprite.hide()


func _on_body_entered(_body: Node2D):
	if can_enter(): entered.emit(self)
```

- **Order:** `class_name X extends Y` on one line, a comment saying what the type is for, signals, constants, exports, public variables, private variables, then functions with the public ones above their helpers.
- **Types:** Type parameters, exports, member variables, and return values. Locals may be inferred. Engine callbacks are written `-> void`; other functions that return nothing leave it out.
- **Shared scripts** have a `class_name`. Mark a base type `@abstract` when it can't be used alone.
- **References** to other nodes are `@export` variables set in the scene, not `$Path` or `%Name` lookups.
- **Signals** are connected in code.
- **Private** members start with `_`. Unused parameters do too.
- **Short guards** go on one line: `if not target: return`. Prefer returning early to nesting.
- **Spacing:** two blank lines between functions. Divide long scripts with `# --- Section ---`.
- **Names** are full words that say what the thing is. Booleans read as statements (`is_open`, `can_enter`). Constants are `UPPER_CASE`.
- **Comments** use `#` and plain sentences. They explain what a name can't: units, reasons, limits, and who is responsible for what. Don't restate the code.
- **Numbers** with meaning are constants or exports, with their unit in a comment. Mark ones that aren't final as placeholders.

## Interface

- Colors come from one place (a theme or a shared color class), never from values repeated in scenes.
- Build a reusable scene for anything shown in several places, and use it everywhere.
- Everything works with a controller, a keyboard, and a mouse. Details shown on hover also show on focus.
- Try big layout changes as mockups first. Keep the approved one as the reference.

## Placeholder and test content

- Name temporary content `placeholder_*` and test-only content `test_*`, so both are easy to find and replace.
- Game code that lists content skips `test_*` files.
- Mark unfinished entries in their own data, and list what isn't implemented in `CLAUDE.md`.

## Testing

- A headless script checks the rules in `DESIGN.md`. It prints each failure with the actual and expected values, then a result, and exits with 1 if anything failed.
- Every new rule gets a `test_*` function.
- Also check that every data file loads and is valid.
- Tests never touch the player's saves. Each run uses its own temporary `user://` folder and deletes it afterward.
- Main scenes should also run by themselves with test data.
- Run Godot with `--headless`. Taking screenshots opens a window, which takes the focus: only once the owner says it is a good time.
- Run Godot with `--import` after adding assets or a `class_name`, before testing.

## Workflow

- Commit after each separate change, once the tests pass. Push only when asked.
- Write commit messages as one sentence saying what changed, starting with a verb: "Keep long item names on screen".
- When reviewing code, also check that files match `INDEX.md`, and propose changes to the structure where they would help.
- Update `CLAUDE.md` when key types, rules, or terms change.
- Follow these rules strictly. Ask before deviating.
