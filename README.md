# pass-conceal

Keep passwords copied with [pass](https://www.passwordstore.org/) out of macOS clipboard history.

On macOS, `pass -c` copies with plain `pbcopy`, so every password you copy ends up in
Spotlight's clipboard history (Cmd+Space+4) and in any other clipboard manager.
pass-conceal gives pass its own `pbcopy` that marks the copy as concealed.
Clipboard history skips it, and Cmd+V pastes as usual.

## How it works

Password managers mark sensitive copies with the pasteboard type
`org.nspasteboard.ConcealedType`, a convention from [nspasteboard.org](http://nspasteboard.org/).
Clipboard managers that follow it, Spotlight included, don't record those copies.

pass-conceal has two parts:

1. **`pbcopy`**: a small Swift program that copies stdin with that type added.
   It's installed outside your `PATH`, so other programs keep using the system `pbcopy`.
2. **`pass-conceal.sh`**: a shell function, `pass()`, that runs pass with the concealing
   `pbcopy` first on its `PATH`. Extensions run inside pass, so they're covered too.

## Install

Needs macOS, pass and the Xcode command line tools (`xcode-select --install`).

```sh
git clone https://github.com/chuvikovd/pass-conceal.git
cd pass-conceal
make install PREFIX=/opt/homebrew   # or /usr/local, or ~/.local
```

Then add this to `~/.zshrc` or `~/.bashrc` (with your `PREFIX`), and open a new shell:

```sh
source /opt/homebrew/share/pass-conceal/pass-conceal.sh
```

Remove any `alias pass=...` you have, because the function replaces it.
If you used the alias to set `PASSWORD_STORE_ENABLE_EXTENSIONS=true`, export that variable instead.

To uninstall, run `make uninstall` with the same `PREFIX`.

## Usage

Use pass as before:

```sh
pass -c email/work        # concealed
pass otp -c email/work    # concealed, extensions too
```

To check it, copy a password, press Cmd+Space+4 and make sure it isn't in the list.
Then press Cmd+V somewhere to make sure it pastes.

### Keep some copies visible

Usernames and URLs are handy to have in clipboard history.
List the subcommands whose copies should stay visible:

```sh
PASS_CONCEAL_VISIBLE=(meta)   # e.g. pass-extension-meta: pass meta -u -c entry
```

Everything not listed is concealed. That includes extensions you add later.

## Limits

- **Interactive shells only.** Scripts, cron jobs and launchers that run `pass`
  directly don't load the function, so their copies are recorded.
- **Not a documented Apple API.** Spotlight respects the concealed type today
  (tested on macOS 26), but Apple could change that. Check again after major updates.
- **Screen sharing.** Clipboard history may show items unredacted while you share
  your screen. Don't open it then.
- **Old copies stay.** Passwords copied before you installed this may still be in history.
  Clear them with System Settings → Spotlight → Clear Clipboard History.
- **Restored clipboard is concealed too.** After 45 seconds pass puts your previous
  clipboard back. It does that with the same `pbcopy`, so the restored item is
  concealed as well. It still pastes normally.

## Prior art

[pbsecret](https://github.com/roosto/pbsecret) is a standalone CLI that does the same
tagging. It's available from MacPorts. pass-conceal adds the pass integration and doesn't
need MacPorts.

## License

MIT
