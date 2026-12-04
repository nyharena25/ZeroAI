# One command for every check of ZeroAI (OS-102); CI calls the same targets.
# Run inside the zeroos-dev box (../ZeroOS/tools/dev/distrobox.ini).
set shell := ["bash", "-euo", "pipefail", "-c"]

# Base commit for the checks that compare with it; CI passes the pull request's base.
base := env("BASE", "origin/main")

export PATH := env("HOME") / ".cargo/bin:" + env("PATH")
export RUSTDOCFLAGS := "-D warnings"

# Shell test: true when at least one crate exists (cargo refuses an empty workspace).
has_crates := 'compgen -G "crates/*/Cargo.toml" > /dev/null || compgen -G "ui/*/Cargo.toml" > /dev/null'
skip := 'echo "SKIPPED: no crate in crates/ or ui/ yet"'

# Run every check, in order; stops at the first failure.
check: fmt clippy test doc deny language diff-check files secrets

# Formatting (rustfmt).
fmt:
    if {{has_crates}}; then cargo fmt --all --check; else {{skip}}; fi

# Lints, warnings as errors.
clippy:
    if {{has_crates}}; then cargo clippy --workspace --all-targets --all-features -- -D warnings; else {{skip}}; fi

# Unit, integration and documentation tests.
test:
    if {{has_crates}}; then cargo test --workspace --all-features; else {{skip}}; fi

# Documentation gate: missing_docs is denied in the workspace lints; rustdoc warnings fail.
doc:
    if {{has_crates}}; then cargo doc --workspace --no-deps --all-features; else {{skip}}; fi

# Dependency licences (OS-55, AG-176).
deny:
    if {{has_crates}}; then cargo deny check licenses; else {{skip}}; fi

# No Python outside workers/ (OS-55).
language:
    ci/check-language.sh

# Trailing spaces and conflict markers since the base commit (OS-99).
diff-check:
    git diff --check {{base}}

# Forbidden files since the base commit (OS-98).
files:
    ci/check-files.sh {{base}}

# Secrets in the commits since the base commit (OS-98).
secrets:
    gitleaks git --config .gitleaks.toml --log-opts="{{base}}..HEAD" .

# Tests that need the laptop (GPU, camera, audio), run by the owner.
hardware:
    @echo "No hardware tests yet (tests/hardware/)."
