#!/usr/bin/env bash
# Tools a custom EAS job needs before `bun exact.mjs` can build this app.
# Clones public expo/exact beside the repo (../vendor/exact), not inside it.
# Does not clone a private snapshot and does not read a GitHub token.
set -euo pipefail

HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
# shellcheck disable=SC1091
source "$HERE/eas-paths.sh"
locate_app

echo "repo: $REPO_ROOT"
echo "exact app: $EXACT_APP"
echo "expo/exact pin: $EXACT_REV"

if [ ! -d "$EXACT/.git" ]; then
  GIT_TERMINAL_PROMPT=0 git clone --filter=blob:none "$EXACT_URL" "$EXACT"
fi
GIT_TERMINAL_PROMPT=0 git -C "$EXACT" fetch --depth 1 origin "$EXACT_REV"
GIT_TERMINAL_PROMPT=0 git -C "$EXACT" checkout --detach "$EXACT_REV"

mkdir -p "$EXACT_APP/.exact"
ln -sfn "$EXACT" "$EXACT_APP/.exact/checkout"

if ! command -v bun >/dev/null 2>&1 || [ "$(bun --version)" != "1.4.2" ]; then
  curl -fsSL https://bun.sh/install | bash -s -- bun-v1.4.2
  export PATH="$HOME/.bun/bin:$PATH"
fi
echo "bun $(bun --version)"

if ! command -v rustup >/dev/null 2>&1; then
  curl --proto '=https' --tlsv1.2 -fsSL https://sh.rustup.rs | sh -s -- -y --default-toolchain none
  if [ -n "${CARGO_HOME:-}" ] && [ -f "$CARGO_HOME/env" ]; then
    # shellcheck disable=SC1091
    source "$CARGO_HOME/env"
  fi
  export PATH="${CARGO_HOME:-$HOME/.cargo}/bin:$PATH"
fi

RUST_STABLE=$(sed -n 's/^channel = "\(.*\)"/\1/p' "$EXACT/rust-toolchain.toml" | head -1)
NIGHTLY=$(sed -n 's/.*WEB_TOOLCHAIN = .\(nightly-[0-9-]*\).*/\1/p' "$EXACT/scripts/cargo-check.mjs" | head -1)
if [ -z "$RUST_STABLE" ] || [ -z "$NIGHTLY" ]; then
  echo "could not read the Rust pins from the Exact checkout" >&2
  exit 1
fi
echo "rust stable $RUST_STABLE, nightly $NIGHTLY"
rustup toolchain install "$RUST_STABLE" --profile minimal --component rustfmt,clippy,llvm-tools --target wasm32-unknown-unknown
rustup toolchain install "$NIGHTLY" --profile minimal --component rust-src,clippy --target wasm32-unknown-unknown

(cd "$EXACT" && cargo +"$RUST_STABLE" fetch --locked --manifest-path Cargo.toml)

HERMES_INSTALLER="$EXACT/vendor/ibex/crates/hermes-lean-sys-installer/Cargo.toml"
HERMES_SUPPORT="$EXACT/vendor/ibex/crates/hermes-lean-sys/build_support.rs"
if [ ! -f "$HERMES_INSTALLER" ] || [ ! -f "$HERMES_SUPPORT" ]; then
  echo "no Hermes installer at $HERMES_INSTALLER" >&2
  exit 1
fi
# The installer includes build_support.rs. Print the compiler's own stderr
# when `hermesc -version` fails, so the next failure names the missing library.
python3 - "$HERMES_SUPPORT" <<'PY'
import pathlib, sys
path = pathlib.Path(sys.argv[1])
text = path.read_text()
old = """    if !output.status.success() {
        return Err(format!(
            "{} -version failed with {}",
            hermesc.display(),
            output.status
        ));
    }"""
new = """    if !output.status.success() {
        let stderr = String::from_utf8_lossy(&output.stderr);
        let stdout = String::from_utf8_lossy(&output.stdout);
        let detail = if stderr.trim().is_empty() { stdout } else { stderr };
        return Err(format!(
            "{} -version failed with {}\\n{detail}",
            hermesc.display(),
            output.status
        ));
    }"""
if new in text:
    sys.exit(0)
if old not in text:
    sys.stderr.write("hermesc version check in build_support.rs changed; not patching blindly\\n")
    sys.exit(1)
path.write_text(text.replace(old, new, 1))
PY
cargo +"$RUST_STABLE" run --locked --manifest-path "$HERMES_INSTALLER" --

(cd "$EXACT" && bun install --frozen-lockfile)

if [ -f "$EXACT_APP/bun.lock" ]; then
  (cd "$EXACT_APP" && bun install --frozen-lockfile)
fi

echo "prepare done"
