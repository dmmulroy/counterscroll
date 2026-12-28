# The permission

**Is there something narrower than Accessibility? Yes in name, and the app asks for it. On macOS 27.3 the
owner still sees the full warning.**

| | Can it turn a wheel around? |
|---|---|
| Input Monitoring (`ListenEvent`) | No. It allows a tap that only listens. |
| `PostEvent` | Yes. This is what the app asks for, with `CGRequestPostEventAccess`. |
| Accessibility | Yes, but it also lets an app read and press what is on the screen. Not needed. |
| macOS 27.3's Accessibility list | No. It is for assistive technology, by an entitlement from Apple. |

## Evidence

- `CGEvent.h` (macOS 26.5 SDK) has separate checks for listening (`CGPreflightListenEventAccess`) and
  "event synthesizing" (`CGPreflightPostEventAccess`). It does not say which one a tap that changes events needs.
- macOS 26.7.3 itself does, in SkyLight's machine code: `CGEventTapCreate` asks for `PostEvent` when the tap may change
  events and for `ListenEvent` when it only listens, and WindowServer checks `PostEvent` again as it places the tap.
- Others measured the same on 27.2: Input Monitoring alone gave a listening tap and no changing one
  ([note.com/jprabadi](https://note.com/jprabadi/n/nf7c9e1140b07?hl=en)).
- System Settings shows `PostEvent` on the same page as Accessibility, so the two look alike to the owner.

## macOS 27.3

Apple [split that page](https://developer.apple.com/news/?id=oqng0zjk) and warns that an app on the "System & App
Protection Override" list can control everything ([support article](https://support.apple.com/en-us/149699)). The sheet
is the same for every app. Two choices matter:

- **Choose Apps** is not enough. Developers report that the tap exists and hears nothing
  ([Rectangle](https://github.com/rxhanson/Rectangle/pull/2022)), and that it can slow down the whole Mac
  ([Siracusa](https://github.com/siracusa/EventTapSlowness/)). The app detects this and holds no tap.
- **Override System Protections** is needed.

Not known: whether 27.3 grants an app that asks for `PostEvent` only that, or everything on the sheet. Assume everything.
Nothing here was tried on 27.3.

## When the permission is taken away

WindowServer is [reported](https://github.com/vorssaint/vorssaint-utils/pull/5128) to go on sending events to a tap whose
permission is gone and to drop what comes back, so that nothing scrolls. `CGPreflightPostEventAccess` remembers its first
answer and would not notice. The app therefore asks `IOHIDCheckAccess`, which asks macOS each time: when macOS announces a
change, at most once a second while someone scrolls, and every 30 s. `scroll/guard.blood` holds the rule "no permission, no tap",
and a test proves it for every state it can reach.
