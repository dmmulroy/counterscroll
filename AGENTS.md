# Working on this repository

## Commands must not hang

- Give every shell call a time limit: the tool's own `timeout`, and `scripts/limit.sh SECONDS COMMAND...`
  for anything that could wait (builds, tests, the app itself, network, disassembly). macOS has no
  `timeout`. `limit.sh` gives the command no input and kills everything it started.
- Nothing interactive. `man` and other pagers may open an editor, which waits for keys for ever. Use
  `MANPAGER=cat PAGER=cat GIT_PAGER=cat`, `git --no-pager`, and never an editor.
- If a command reaches its limit, find out what it waited for before running it again.
- Before you finish, check that no process you started is left.

## The code

Everything above Apple's frameworks is Blood: no C, Objective-C or Swift, no third-party libraries. Read
`~/.blood/default/share/skill/SKILL.md` before writing any.

- `scroll/` decides: an event and the settings in, new deltas out (`decide.blood`); when to hold the tap
  (`guard.blood`). No I/O. Tested over every setting and edge value, and the guard over every state.
- `apple/` binds the frameworks. After changing a binding run `scripts/symbols.sh`, which lists the symbols in the manifest.
- `app/` is the app, all but its entry point. `state.blood` is its one record, owned by the main thread; `tap.blood` has the callback.
- `start/` is the program that ships: a `main` that calls `app.run`. Blood lets no `main` open `std.Unsafe` in a package
  others depend on, and `check` depends on `app`.
- `check/` measures the callback and draws the window to `out/pictures`; `icon/` draws the icon: by rule when large, by hand (`HAND`) at 64 pixels and less. Neither ships.
- The name and bundle identifier live in `scripts/name.sh`.

```sh
scripts/limit.sh 300 blood check && scripts/limit.sh 300 blood test
scripts/limit.sh 300 blood build check.main -o out/check && mkdir -p out/pictures && scripts/limit.sh 60 out/check out/pictures 10 "$PWD/out/Counterscroll.app/Contents/Resources/icon.icns"
scripts/build-app.sh
```

## Rules

- **An ad hoc rebuild that changes anything voids the permission.** macOS ties it to the build's hash, or with `SIGN_ID` set
  to the Developer ID certificate, to the team and bundle identifier. The switch in System Settings
  stays on for the old build, and the new one is refused. Before `scripts/build-app.sh`, tell the owner that the entry
  must be removed with − and allowed again, even if no tap was ever held: an entry may exist all the same.
- Never hold a tap without the permission: nothing on the Mac would scroll. Every change goes through `Guard.hear`.
- Never trust `IOHIDCheckAccess` after its first answer: macOS repeats it for the life of the process. Ask `can_tap_now`.
  Nor can such a process ask the owner again: `IOHIDRequestAccess` then sends nothing. Only a new process can (`on_allow`).
- The callback allocates nothing and waits for nothing. macOS may call it without an event.
- In a `CGEvent`, write the line delta first: macOS recomputes the other two from it.
- No network, no keyboard events, no posted events, nothing recorded.
- A program started from a terminal may inherit the terminal's permission. So never run the app itself in a test on a Mac
  someone is using. `check` keeps the app switched off, saves nothing and shows nothing.
- The red accent comes from `use_red_accent`, which leans on a preference Apple does not document. Without Xcode there
  is no asset catalog. If a macOS update ignores it, the controls fall back to the Mac's own accent.
- `CFFIXED_USER_HOME` does not redirect preferences: a test that saves writes to the real ones.

## Releasing

Run the `Release` workflow from `main` with a version: `gh workflow run release.yml -f version=0.2.0`. It tests, sets the
version in `scripts/name.sh`, tags, builds, makes a GitHub release and opens a pull request in `dmmulroy/homebrew-tap`,
which a person merges. It needs the secret `TAP_GITHUB_TOKEN`.
Releases are signed with a Developer ID and notarized (`scripts/import-certificate.sh`, `scripts/notarize.sh`), with the secrets
`CERTIFICATE_P12` (base64), `CERTIFICATE_PASSWORD`, `NOTARY_KEY` (the .p8 file's text), `NOTARY_KEY_ID` and `NOTARY_ISSUER`. The
certificate expires on 2028-01-27; released apps go on working, new ones need a new certificate. The originals are in 1Password,
`op://iac-local/counterscroll-signing`. CI installs Blood with `scripts/install-blood.sh`; change the
version and hash there together.
