# Hydrogen to Everything

An incremental game for desktop, Android and the web. You start from nucleosynthesis, the
first nuclei after the Big Bang, and build the known universe; later worlds will add life,
civilisation and technology. The scientific facts behind the game are checked against
authoritative sources (NASA, ESA, ESO, peer-reviewed papers) before they become rules.

This repository holds the source of the playable prototype, one commit per release. The game
is in its design phase: the current prototype covers the first world, the Cosmos.

## Play

Download the APK for Android from the [Releases](../../releases) page: it installs over the
previous version and keeps your game. What is new in each version is shown in the game itself,
after the update and under the gear.

Versions follow [Semantic Versioning](https://semver.org/): `1.0.0-alpha.N` while the game is a
prototype, then `1.0.0-beta.N`, `1.0.0-rc.N` and the first stable version, `1.0.0`. The private
prototype builds before the first public release were numbered from 0.1 to 2.23.0.

## Build from source

The project is made with [Godot](https://godotengine.org) 4.7 (GL Compatibility renderer).

- Open the folder in the Godot editor, or run it with `godot --path .`.
- Run the tests with `godot --headless --path . --script res://prove/prove.gd`. They print the
  passed and failed tests for each file, and the totals at the end.
- Exporting for Android needs your own signing key: the release APKs here are signed with the
  author's key, which is not part of the repository.

## Layout

- `logica/`: the rules and the calculations, without nodes or screen.
- `vista/`: the screens and the graphics. Every image in the game is drawn in code; there are
  no image files apart from the icon.
- `prove/`: the tests of the logic. `prove/casi_dal_simulatore.json` holds the expected numbers,
  written by the balancing simulator, which is not part of this repository.
- `caratteri/`: the fonts, Atkinson Hyperlegible Next and Mono.
- `scene/`, `icona/`: the main scene and the icon.

The code and its comments are in Italian. Codes like `R-COS-123` or `A-GEN-087` in the comments
point to the design documents, which are kept private.

## License

The code is released under the GNU General Public License, version 3: see
[LICENSE](LICENSE). The Atkinson Hyperlegible fonts in `caratteri/` keep their own license, the
SIL Open Font License 1.1, in the `OFL_*.txt` files next to them.
