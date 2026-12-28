<p align="center"><img src="docs/icon.png" width="160" alt="A mouse in red pixels whose scroll wheel is a drop"></p>

# Counterscroll

macOS has one "natural scrolling" switch for every device. Counterscroll keeps natural scrolling on the
trackpad and turns the mouse wheel the other way. It is a small Mac app written in
[Blood](https://blood-lang.org), down to Apple's frameworks.

![The settings window](docs/window.png)

## Installation

You need an Apple silicon Mac with macOS 26 or later.

```sh
brew install --cask dmmulroy/tap/counterscroll
```

Or download the zip from [Releases](https://github.com/dmmulroy/counterscroll/releases) and move the app to
Applications.

**First start**

1. Open the app. It is signed with an Apple Developer ID and notarized, so macOS asks once whether to open it.
2. In the app's window, click **Open System Settings** and switch Counterscroll on. On macOS 27.3 or later, click **+**,
   pick the app and choose **Override System Protections**.
3. The window says "Permission granted. Everything is set." Leave natural scrolling on in System Settings.

**After an update** the permission stays. Only an update from 0.1.1 or older, which had no Apple certificate, needs it
again, even though the switch still looks on: select the app in that list, click **−**, and do step 2 again.

## What it does

By default it reverses a mouse wheel vertically and nothing else. Open the app again at any time to change that, also
when its menu bar icon is hidden.

| Device | What happens |
|---|---|
| Mouse with a notched wheel | Reversed |
| Trackpad, momentum included | Left alone; can be reversed, less thoroughly tested |
| Magic Mouse | Treated as a trackpad: no public field of a scroll event tells the two apart |
| Mouse whose driver makes it scroll smoothly | Left alone, unless its events carry phases like a trackpad's |
| Events posted by other programs | Left alone, as nobody knows which way they already go |

**Slow wheel step.** macOS makes one slow notch a very small movement. With a step of 3, an event of exactly
one line becomes three lines. Faster turns, which macOS has already accelerated, keep their size.

## What it can and cannot do

It needs a permission that covers far more than it uses: see [docs/permission.md](docs/permission.md). So:

- It listens for scroll events only. It has no code that reads keys, posts events or opens a connection.
- It runs in Apple's App Sandbox without the network entitlement, so macOS refuses it the network too.
- It writes nothing down but its eight settings and, for the moment it takes to restart itself, that it should ask for
  the permission.
- Without the permission it holds no event tap, and scrolling is macOS's own. The same goes for when it
  quits or crashes, because macOS removes a tap along with its process.

It costs about 83 ns for each scroll event (median of 200,000 calls on an Apple silicon MacBook), and next to nothing
when idle.

## Build from source

You need Apple's Command Line Tools and Blood 0.0.25.

```sh
git clone https://github.com/dmmulroy/counterscroll
cd counterscroll
scripts/build-app.sh          # out/Counterscroll.app
blood check && blood test
```

[AGENTS.md](AGENTS.md) explains the code.

## License

MIT. Not affiliated with Blood, Apple or Scroll Reverser. The icon is inspired by Blood's logo.
