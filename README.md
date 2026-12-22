# acgshop.github.io

Official signer page of the blockchain wallet plugin, served by GitHub Pages.

| Path | SHA-256 of index.html |
|---|---|
| `/signer/v3/` (3.0.2) | `230293ffabd75cca479df92e2c1d2414f0c635624de4c208c7b9e4513b2ec10a` |

The page is one self-contained HTML file: its script and style are inline and pinned by hash in a meta CSP that
blocks every network connection (`connect-src 'none'`). Passwords and passkeys never leave it.
