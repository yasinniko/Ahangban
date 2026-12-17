# R003 integration report

The branch starts at agent baseline `cde42f75f11093de3bdf14e7ab9ba8cc99020615`. The independent engineering tip was `1acac96a6afc0ea30cb2e01a142c7b13756781cd`. Their common ancestor is `4e8861a383c148cef19b98f8a8da5f47f994fd10`. The branches had 36 and 3 unique commits respectively.

| Input | Resolution |
| --- | --- |
| R001 `325629e` | Ported backup protection, MP3 routing, audit, and tests. Resolved the add/add README conflict by retaining baseline commands, features, status, and license statement and adding privacy and audit links. |
| R002 `78f2eb7` | Ported no-clobber moves, snapshot validation, fingerprint gating, audits, and tests. The duplicate resolver conflict retained the baseline duration/bitrate guard and R002 validation of unique IDs and the retained member. Later R003 work restored automatic queueing for exact candidates, with independent byte-level verification at execution. |
| CI `1acac96` | Imported the separate desktop workflow. Extended it with pinned language toolchains, native FFI build, package smoke steps and artifact checksums. |
| Flutter Rust Bridge | Kept the existing Dart/Rust interfaces and the baseline exact 2.12.0 pin. Native tests and the Flutter FFI suite exercise the integrated library. Updated the imported test double to return the asynchronous signatures used by the baseline. |

The R003 follow-up regenerated both sides of the bridge with 2.12.0 after changing tag calls to asynchronous Rust Result APIs and returning explicit fingerprint errors. The native FFI test confirms that a missing file returns a recoverable error.
