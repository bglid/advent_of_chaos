# Advent of Chaos

### Advent of Code 2026, but in a different language each day.

---

### Background

I always thought it AoC in a new daily language would make for a fun challenge after watching [Tsoding](https://github.com/tsoding/aoc-2020) do it. This year, [elnaske](https://github.com/elnaske) and I have decided to give it a shot (different languages). Each day, I'll be spinning a wheel and choosing whatever language it lands on and removing it from the wheel.

### Languages

I'll be choosing from the following list of languages (not in order):
OCaml, Rust, C, C++, Python, Lua, Zig, Go, Common Lisp, Elixir, Haskell, & Verilog.

---

| Day | Language   | Used before? | Pt1 | Pt2 |
| :-: | ---------- | :----------: | :-: | :-: |
|  1  | [Verilog](./day_1_verilog/) |     No     | Y | Y | 
|  2  | [C++](./day_2_cpp/)           |     Yes     | Y | Y |
|  3  | [Zig](./day_3_zig/)          |     No     | Y | Y |
|  4  | [Lua](./day_4_lua/)            |     Yes | Y | Y |
|  5  |  [C](./day_5_c/)          |     Yes     | Y | Y |
|  6  |  [Go](./day_6_go/)        |     No     | Y | Y |
|  7  |  [Elixir](./day_7_elixir/)       |  No   | Y | N |
|  8  |  [Python](./day_8_python/)          |     Yes     | Y | N |
|  9  |  [Common Lisp](./day_9_lisp/)        |     No | FAILED |
| 10 |    [OCaml](./day_10_ocaml/)        |     Yes!     | Y | N |
| 11 | [Haskell](./day_11_haskell/)           |     No     | Y | N |
| 12 |            |     ???     | | |

- - - 
> [!NOTE]
> I've included a little writeup of my experience with the problem & language (especially if it's new). These writeups can be found in the README.md located in each day's directory. 

---

### Setup

I'll be also using this as an opportunity to try out Nix flakes.

The setup in [flake.nix](./flake.nix) allows for quickly dropping into language-specific Nix dev shells.

If you're not familiar, each Nix dev shell is essentially an isolated environment. Each of these dev shells contain the tools required to compile/run code in that language, all without downloading the toolchain to your device.

##### Example

```zsh
# example loading OCaml dev shell to do day x in OCaml
$ nix develop .#ocaml
(nix:ocaml-env) $
```

In certain cases here, such as `Go`, the devshell even contains LSP, formatting, & linting tools that can be exposed to a Neovim config to pick up without downloading them.
