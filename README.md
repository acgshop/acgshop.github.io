# acgshop.github.io

Official signer page of the blockchain wallet plugin, served by GitHub Pages.

| Path | SHA-256 of index.html |
|---|---|
| `/signer/v3/` (3.0.1) | `5a916aba237fd70819ddfee14a0e0088568d11f2b67212f0dbcc49681af525c5` |

The page is one self-contained HTML file: its script and style are inline and pinned by hash in a meta CSP that
blocks every network connection (`connect-src 'none'`). Passwords and passkeys never leave it.
