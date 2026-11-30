# AGENTS.md — emacs-buffer-url

## Purpose

`buffer-url.el`: Emacs Lisp package that returns the URL of the current buffer.
Emacs 30.1 or newer. License: AGPL-3.0-or-later. The user documentation lives in
`README.org`.

## Layout

- `buffer-url.el` — providers, commands and the mode-line printer.
- `test/buffer-url-test.el` — ERT suite for the pure helpers.
- `flake.nix` — `nagy.emacs` config of `github:nagy/common`, which supplies
  `melpaBuild`, the ERT run, the lint gate and the dev shell. It restates
  nothing about the package: version, description, licence, homepage and
  maintainers come from the header of `buffer-url.el`, and the date suffix from
  the flake's source info.
- `README.org` — user documentation.

## Build and test

`nix flake check` builds `checks.buffer-url` (the package, whose `doCheck` runs
`test/*-test.el`), `checks.lint` (package-lint and checkdoc) and
`checks.treefmt`.

- `nix flake check` — the gate. Run it before you finish.
- `nix build` — the package only; `melpaBuild` runs the ERT suite.
- `nix fmt` — treefmt and nixfmt. Do not run the formatters standalone.
- `nix develop` — Emacs, Magit, browse-at-remote and git for interactive
  testing.
- Ad-hoc run: `emacs --batch -L . -L test -l test/buffer-url-test.el -f
  ert-run-tests-batch-and-exit`.

## Rules

- Do not silence byte-compilation warnings. Fix them.
- Load an optional runtime dependency (Magit, browse-at-remote, the `git`
  executable) through `require ... nil t` plus `declare-function`. Do not add it
  to `Package-Requires`.
- Keep the full AGPL-3.0-or-later header in every `.el` file, the
  `;; SPDX-License-Identifier: AGPL-3.0-or-later` line in `buffer-url.el`
  included: `meta.license` is read from it, and evaluation stops if the value
  matches no SPDX id.
- Keep `Version:`, the `;;; buffer-url.el --- <summary>` line, `URL:` and
  `Author:` accurate. `nagy.emacs` reads the package metadata from that header,
  not from `flake.nix`, and fails evaluation when a field it needs is missing.
- Never restate the version in `flake.nix`. The `Version:` header holds the next
  release number; the build appends `-unstable-<date of the last commit>` to it.
- Keep `pkgs.git` in `nagy.emacs.checkInputs`, and keep it out of a shell-only
  entry: one ERT test creates a throwaway repository, and nothing else puts git
  on the build's `PATH`.
- Keep `magit` and `browse-at-remote` in `nagy.emacs.devShell.extraPackages`.
  They are optional providers, so the build must not see them.
- Tests live in `test/`, one file per source unit, named `<unit>-test.el`.
  Shared fixtures go in `buffer-url-test-helper.el` and must not match
  `*-test.el`. Prefix every `ert-deftest` with `buffer-url-`.
- The shared ERT phase globs `test/*-test.el`, so a new test file needs no flake
  edit. Do not hardcode test file names there. The lint check covers `*.el` and
  `test/*.el`.
- Keep the `flake.nix` comments that explain a non-obvious Nix line.

## Conventions

- Prefix public names with `buffer-url-` and private names with `buffer-url--`.
- Declare `(declare (side-effect-free t))` in a pure helper.
