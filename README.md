# Tower Defense

A tower defense game built with [Godot Engine](https://godotengine.org/) **4.6** (Forward+ renderer).

## Requirements

- **Godot 4.6** or newer
- Jolt Physics (bundled with Godot 4.4+)
- Supported platforms: Windows, macOS, Linux

## Getting Started

1. Clone the repository:
   ```bash
   git clone https://github.com/LucasOgrodnik/roguelike-td.git
   ```
2. Open the Godot editor and import the `project.godot` file located at the root of the repository.
3. Press **F5** (or click *Play*) to run the game. The viewport is configured at `960x540` with `canvas_items` stretch mode.

## Project Structure

| Folder | Description |
| --- | --- |
| `assets/` | Art, audio and other raw assets |
| `autoloads/` | Global singletons (`EventBus`, `GameManager`, `MetaProgression`, `GemManager`) |
| `data/` | Game data (balancing, definitions) |
| `docs/` | Design documentation (balance, style guide, poses) |
| `resource/` | Custom Godot resources |
| `scenes/` | Game scenes (`.tscn`) |
| `scripts/` | GDScript source files |

## Documentation

Additional design documents live in [`docs/`](docs/):

- [`docs/BALANCE.md`](docs/BALANCE.md) — balancing notes
- [`docs/STYLE_GUIDE.md`](docs/STYLE_GUIDE.md) — visual & code style guide
- [`docs/ARCHER_POSES.md`](docs/ARCHER_POSES.md) — archer pose reference

## Tooling (optional)

An example MCP configuration for using this project with a Godot MCP server is provided in [`.mcp.example.json`](.mcp.example.json). Copy it to `.mcp.json` and update the absolute paths to match your local setup. `.mcp.json` is gitignored so personal paths never get committed.

## License

This project is released under the [MIT License](LICENSE).
