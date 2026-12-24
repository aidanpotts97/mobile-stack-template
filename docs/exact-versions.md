# Which Exact this template uses

**Use Exact 2 at `exact2-final` for a new app today.** That is commit `6c5aa5ea7ce7436deecdc363df92dac5e390a3f2` of the public [expo/exact](https://github.com/expo/exact), from December 15, 2026. It is in `pins.env` and `exact.mjs`.

The `main` branch of the same repository is **Exact 3**. It is a new version with its own commands and app files. An Exact 2 app does not run on it, and an Exact 3 app does not run here.

| | Exact 2 (`exact2-final`) | Exact 3 (`main`) |
|---|---|---|
| iPhone, web and Mac | Yes, all three. Built from this template on December 24, 2026 | Its docs call these three its most complete platforms |
| Exact Build | Yes. This template asks for it by commit | Yes. It is Exact Build's default now |
| Observe | Has a recipe (`docs/recipes/observe.md`) | Its docs list no Observe support yet |
| TestFlight | Has a recipe that its docs say has reached TestFlight (`docs/recipes/expo-build-ios.md`) | Its docs list this as not ready |
| Snapback data | Works with the client files named in [backend/README.md](../backend/README.md) | Not in its docs |

Read from both versions' docs on December 24, 2026. Check them again before you start: Exact 3 changes quickly.

**When to choose Exact 3:** a small app with no Observe, no TestFlight and no shared data, when the person wants the newest version. Start it from Exact 3's own starter, not from this template. When Exact 3 has Observe, TestFlight and Snapback, this template should move to it.

**Never** move `pins.env` to `main`, and never mix the two in one app.
