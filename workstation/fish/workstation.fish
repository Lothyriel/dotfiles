# Rust, mise and the kache compiler cache for fish (linked to
# ~/.config/fish/conf.d/workstation.fish by workstation/install.sh).

# Rust (~/.cargo/env)
fish_add_path -g $HOME/.cargo/bin

# mise: shims for non-interactive tools, full activation in interactive shells
fish_add_path -g $HOME/.local/share/mise/shims
if status is-interactive
    $HOME/.local/bin/mise activate fish | source
end

# kache compiler cache and test runner
fish_add_path -g $HOME/.local/lib/kache/shims
set -q CARGO_TARGET_X86_64_UNKNOWN_LINUX_GNU_RUNNER
or set -gx CARGO_TARGET_X86_64_UNKNOWN_LINUX_GNU_RUNNER 'kache test-runner'
# The real Cargo behind kache's shim. Without it, in a folder where mise does not manage Rust,
# kache's shim and mise's shim call each other until kache gives up. rustup's proxy still
# follows each project's rust-toolchain.toml.
set -q KACHE_REAL_CARGO
or set -gx KACHE_REAL_CARGO $HOME/.cargo/bin/cargo
