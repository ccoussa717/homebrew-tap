# Chris's Homebrew tap

Pulse monitors CPU, RAM, local agent runtimes and Ollama from a terminal.
After the first stable release passes the tap checks, install with:

```sh
brew install ccoussa717/tap/pulse
pulse
```

Supported builds: Apple Silicon on macOS 15+ and x86-64 Linux
(Ubuntu 24.04 or newer). No Blood compiler is required on the user's machine.
For background history, quit the interface and run `brew services start pulse`.
To upgrade, run `brew update` and `brew upgrade pulse`. If running as a
service, restart it with `brew services restart pulse`.

## Maintainers

The Refresh Pulse workflow checks the latest stable release of
`ccoussa717/pulse` every six hours or on manual dispatch. It requires both
archives and their GitHub SHA-256 digests. It rejects rollbacks and changed
assets for a published version. To change an existing formula, cut a new
version. No nightly release or second repository write token is needed.

The candidate is installed and tested on Linux and macOS before the write
job commits `Formula/pulse.rb` on main. Repository rules must permit this
workflow to update main. The first successful run creates the formula.
Use `python3 test_sync.py` to test the importer.
