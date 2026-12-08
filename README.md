# onlook gold trace examples

<!-- cover:start -->
## The issues in this repository

Each issue has its own folder with its own README and `reproduce.sh`. Pick one, open its folder, and follow "Reproduce it". The pictures are drawn from the recordings in that folder.

### [Onlook: Any signed in user could edit anyone's project](controls/onlook-partial-authorization-check/)

A security fix (PR 3062) added a membership check to five project procedures. About forty others still trusted the project id from the browser, so any signed-in stranger could still read and change another person's project. **Access control, web requests, SQL.** Control case: upstream fixed it seven months later (PR 3129).

[![What goes wrong](controls/onlook-partial-authorization-check/diagrams/issue-flow.svg)](controls/onlook-partial-authorization-check/)

<details><summary>Show the before and after traces</summary>

**Before the change** (BASE `cb97e0127`): a stranger calls `member.remove` on someone else's project. 200 OK, and the owner's membership row is deleted.

![sequence-base](controls/onlook-partial-authorization-check/diagrams/sequence-base.png)

**After the change** (HEAD `57ce1ccfa`, PR 3062): the same recording, unchanged. The new check was never wired into `member.remove`, so the owner is still removed.

![sequence-head](controls/onlook-partial-authorization-check/diagrams/sequence-head.png)

</details>

Reproduce: [controls/onlook-partial-authorization-check/](controls/onlook-partial-authorization-check/) (see its README).
<!-- cover:end -->

AppMap gold trace review cases for onlook: each case folder holds the setup files Devin wrote (appmap.yml, the gold trace manifest, focused tests, setup scripts), the recordings, the review, and a `reproduce.sh` that rebuilds it.

How every case is built is in [PROTOCOL.md](PROTOCOL.md). Folder layout is the same as the original `evlawler/goldtrace-examples` repository, so relative paths in the scripts still work.

## Cases

- [`controls/onlook-partial-authorization-check`](controls/onlook-partial-authorization-check) — from `main`

Copied from `evlawler/goldtrace-examples` on 2026-11-23. That repository is unchanged and still holds the full history and Devin's original branches.
