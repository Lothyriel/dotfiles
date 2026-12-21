# Build workstation

Setup for a machine that runs many Rust builds at once (several terminals or coding agents in
parallel) without running out of memory or disk.

```sh
mise use -g github:kunobi-ninja/kache   # the kache compiler cache
./workstation/install.sh
```

The script links or writes the files below and keeps any file it replaces as
`<file>.bak-<timestamp>`. Run it again after pulling changes.

| File | Installed as | What it does |
| --- | --- | --- |
| `bin/rbuild` | `~/.local/bin/rbuild` | Build gate: at most 2 heavy builds at a time, 10 jobs each |
| `systemd/rbuild.slice` | `~/.config/systemd/user/rbuild.slice` | Shared memory limit and low priority for those builds |
| `systemd/kache.service` | `~/.config/systemd/user/kache.service` | kache daemon |
| `kache/config.toml` | `~/.config/kache/config.toml` | Cache store, size and cleanup |
| `cargo/config.toml` | `~/.cargo/config.toml` | Sends rustc, rustdoc and C/C++ compiles through kache |
| `fish/workstation.fish` | `~/.config/fish/conf.d/workstation.fish` | Cargo, mise and kache on `PATH`; kache as the test runner |

## rbuild

Prefix heavy commands: `rbuild cargo test -p my-crate`. When both slots are taken it exits
with code 75 at once and names who holds them; `rbuild --wait=1800 <command>` waits instead.
`rbuild --status` shows the slots and free RAM and disk, and `rbuild --clean` waits for every
slot and then cleans the kache store. Cleanup also runs on its own when free disk drops below
40 GB.

Every build runs in `rbuild.slice`. All builds together get at most 22 GB of RAM and 2 GB of
swap, so the desktop and apps keep about 8 GB on a 32 GB machine, and the desktop wins CPU and
disk time when they compete. When the builds reach the limit, the kernel stops a build process
and rbuild prints `rbuild: OUT OF MEMORY ... This is not a code error`: run it again once the
other build has finished. There is deliberately no soft limit (`MemoryHigh`): throttling builds
near it made them re-read their files from disk until the whole desktop stalled.

`RBUILD_MEM_MAX=14G rbuild ...` also caps a single build. See `rbuild --help` for the other
settings.
