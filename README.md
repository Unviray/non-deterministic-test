# non-deterministic-test

I can't fully externalize what I mean to a coding agent, so it guesses my intent from what I said — and writes both the code and the tests from that guess. The tests then pass against the guess, not necessarily against what I needed. The problem isn't unit tests themselves; it's an unaligned agent authoring them, which is a repeated frustration with agent output generally, not only its tests.

A `.ndt` file is a shared statement I can read and correct alongside the agent — like TDD, I'm the source of truth, we agree the expectation first, and a mismatch means revising the code or my wording. It won't reach 100% shared understanding, but it makes what we *do* share visible, line by line, and the agent's verdict has to show its evidence against that wording.

This only partly touches the deeper frustration behind it: models are trained toward results verifiable right now, while scalability reveals itself over time, so there's no clean signal to get better at it. Non-deterministic tests don't directly fix that — it's an early experiment, and a promising step toward working on it.

## What it does

Runs plain-language tests written in `.ndt` files. Instead of asserting exact output, each check states a user-approved expectation in English, and the agent judges whether it holds from evidence (a browser, code search, an agent's output), leaving `INFO:`/`WARNING:` reasons so the verdict can be audited. Results are written to a timestamped `.ndtr` file next to the test.

## Example

`login_page.ndt`:

```
# Main Page Login Test
    There should be
        an input field for username
        a login button
    password input field should
        be of type "password" to hide the input
        be responsive
```

The run is reported in `.nd-test/login_page.2026-12-30.10.55.49.ndtr`:

```
META: format: ndtr 1
META: source: login_page.ndt
META: source-sha256: 3fa9c1
META: run-at: 2026-12-30T10:55:49+03:00
META: agent: pi (opus-5-5)
META: tools: browser, code search
META: totals: SUCCESS 3, FAIL 1, ERROR 0, WARNING 0, SKIPPED 0

# Main Page Login Test
    FAIL: There should be
        SUCCESS: an input field for username
        FAIL: a login button
            INFO: src/Login.tsx:24 renders only a link, no button
    SUCCESS: password input field should
        SUCCESS: be of type "password" to hide the input
        SUCCESS: be responsive
```

## Install

Copy this folder into your skills directory, e.g.:

```sh
cp -r non-deterministic-test ~/.agents/skills/
```

## What's inside

- `SKILL.md` — the instructions the agent follows: format, running, and reporting.
- `references/ndt-format.md` — details on writing and editing `.ndt` files.
- `scripts/list-tests.sh` — prints the tree of folders holding `.ndt` files.
