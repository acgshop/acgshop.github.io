# acgshop.github.io

Official signer page of the blockchain wallet plugin, served by GitHub Pages.

| Path | SHA-256 of index.html |
|---|---|
| `/signer/v3/` (3.0.0) | `d0b3bc08bbad106859955f7b4bde803ce540948ad4ebe055110ca2788c672649` |

The page is one self-contained HTML file: its script and style are inline and pinned by hash in a meta CSP that
blocks every network connection (`connect-src 'none'`). Passwords and passkeys never leave it.
