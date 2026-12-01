# Source control inventory

This is a literal declaration inventory, **not a count of missing features** or proof of parity. Same-name/flag candidates require manual behavior review; no-exact-candidate rows can be implemented under another name, dynamically generated, deliberately excluded, or genuinely missing. Duplicates and settings are counted separately. Dynamic declarations and feature behavior without a UI declaration are not exhaustively counted.

Scope: the three requested feature scripts (Pin.Reta, Backtrack and Tomboy). Gamesense/UI/Draw/Library and the modular Targeting/Visuals/Util/UidBackend files provide UI or support code and are not separately counted as standalone feature-control sets. The experimental UI is not the current build. Source paths are shown in the CSV; row line numbers refer to the supplied original text files. The uploaded copies were available under `/tmp/arena-coding-uploads/` for this reopened review and are not checked into Git; the hashes below identify the reviewed files.

| Source | Literal declarations | Same flag candidate | Same name candidate | No exact candidate |
| --- | ---: | ---: | ---: | ---: |
| Pin.Reta | 250 | 36 | 45 | 169 |
| Backtrack | 531 | 47 | 68 | 416 |
| Tomboy | 203 | 22 | 41 | 140 |
| **Total** | **984** | **105** | **154** | **725** |

Current build: 654 literal controls indexed. Matching ignores punctuation/case and deliberately excludes generic name-only matches. At most six candidates per row are displayed; multiple matches require manual disambiguation.

Full list: [source-control-inventory.csv](source-control-inventory.csv). Filter `match_status` to inspect each category. Entries without a literal name or ID, controls built through other APIs, computed names/flags, source code without UI controls, and malformed/unusual syntax are outside this automated count. The parser stops metadata extraction at the callback field and may miss fields after it. Rows should not be interpreted as confirmed missing or working. Counts across sources are not unique features.

## Source checksums

- pin.reta.txt: SHA-256 `a6a91853532ddd2ab6e291818e388be323e6f8b7aab8d72a59329c9d25634767`
- backtrack_v1.7c.txt: SHA-256 `7b3feb3d949b33032410378f3646c3c7cce6af8fc92eab8eab2c428d90686e95`
- tomboy_hook_2.txt: SHA-256 `c9481e7fff8741cc25b526e67b92b1bb3b0e5556ead9b4730eb8371507e9d279`
