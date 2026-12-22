# acgshop.github.io

Official signer page of the blockchain wallet plugin, served by GitHub Pages.

| Path | SHA-256 of index.html |
|---|---|
| `/signer/v3/` (3.0.3) | `73c01426dd10e8d3d1158a0685159bf5c7e6cb7674b4c789db32cfc7216aff1a` |

The page is one self-contained HTML file: its script and style are inline and pinned by hash in a meta CSP that
blocks every network connection (`connect-src 'none'`). Passwords and passkeys never leave it.
