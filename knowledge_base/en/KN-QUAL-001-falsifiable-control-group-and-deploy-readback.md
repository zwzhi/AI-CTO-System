> **Language / 语言**: [简体中文](../KN-QUAL-001-falsifiable-control-group-and-deploy-readback.md) | English

# KN-QUAL-001: Control-Group Falsification & 4-Item Post-Deploy Readback

- **Status:** `VERIFIED`
- **Category:** `QUAL`
- **Applicability:** All frontend/backend bugfixes, feature iterations, and server deployments
- **Distilled From:** Production postmortems on "deploy script finished while old process stayed running" and "post-test comment edits" (sanitized)

## 1. Real Pain Point & Anti-Pattern

- Writing a new test and running it only on new code when it also passes on unpatched code (never tested the real root cause);
- "Quickly tweaking a comment or formatting line" after tests pass and shipping without rebuilding or re-testing;
- Deploy scripts exiting 0 while the new process crashed or the port remained held by the old process.

## 2. Deterministic Engineering Solution

1. **Control-Group Falsification**: Run new assertions against the old build/code first and confirm **expected failure** before passing on the new build;
2. **Two-Tier Final-Artifact Discipline**: Any source edit (including comments) invalidates prior evidence and requires a fresh rebuild—run **targeted verification on affected modules (+ `ai-cto gate --stage delivery`)** on routine commits/PRs, and **full repository regression** on final build artifacts before deploy/release;
3. **4-Item Post-Deploy Readback**: Verify ① service `active` with **rotated new PID**; ② live artifact MD5/hash matches local build; ③ health & read-only routes pass (zero temp-session residue); ④ restart logs show zero new errors.

## 3. Verification Checklist

- [ ] Did the new regression test fail on the pre-fix control group?
- [ ] Were PID, artifact hash, health check, and error logs all read back post-deploy?
