# non-deterministic-test

AI agents don't write good unit tests. They write them the way they think the code should behave, not the way I need it to behave. So the tests end up passing by describing the implementation, and I still don't know if the thing does what I want. Writing the expectation in plain English, and having the agent check it against the real app, keeps the test on my side of the problem.

## What it does

Runs plain-language tests written in `.ndt` files. Instead of asserting exact output, each check states an expectation in English, and the agent judges whether it holds from evidence (a browser, code search, an agent's output). Results are written to a timestamped `.ndtr` file next to the test.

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
