---
name: non-deterministic-test
description: Run plain-language tests written in .ndt files and report results in .ndtr files. Forget unit tests, agent like you, such as agent responses, UI behavior and codebase conventions are handled poorly on unittest. Use whenever the user mentions .ndt or .ndtr files, asks to write, list, show or run non-deterministic tests, or wants plain-English expectations verified against an app, an agent's output or code, even if they don't name this skill.
---

# Non-deterministic tests

Unit tests expect exact output. These tests state expectations in plain language, and you judge whether each one holds, based on evidence.

The user is the source of truth, as in TDD. A `.ndt` file is how the user and an agent check that they understand the same thing: the agent's guess of the user's intent becomes plain lines that both can read, correct and approve. The goal is shared understanding that is good enough and visible, not perfect. A disagreement shows up as one line to discuss. Judging stays anchored to the wording the user approved and to cited evidence, so a wrong verdict can be spotted.

## Test files (`<name>.ndt`)

Plain text, written in English, indented with 4 spaces per level (no tabs). There is no depth limit: a file can be all indent 0, or go ten levels deep. For example `login_page.ndt`:

```
# Main Page Login Test
    There should be
        an input field for username
        a login button
    password input field should
        be of type "password" to hide the input
        # the next behavior is specific to device type
        be responsive

# Code test
    There shouldn't be "any" keyword in the codebase
```

- A `#` line with children (lines indented deeper under it) is a **context head**, at any depth. It gives context to all its children and is not tested.
- A `#` line with no children is a note for the tester. It is not tested either.
- Every line that does not start with `#` is tested. A line with children may be a stem: each child completes it. The innermost lines are the checks, each read together with its parent lines ("password input field should be responsive"). A plain line at indent 0 is a valid check or stem.
- A **condition** is a context head whose text starts with `if`, `else if` or `else` (plain-English equivalents of "otherwise" count too). Its children are its branch. See "Running tests".

## Creating and editing tests

Before writing or changing a `.ndt` file, read `references/ndt-format.md`. It covers the format in detail, how to word checks so they are verifiable, how to edit without breaking anything, and examples. When an agent drafts a `.ndt` file, it writes what the user asked for and meant, not what the implementation currently does, and flags every line that is a guess about the user's intent so the user can confirm it. Whoever writes or edits a `.ndt` file (an agent included) must hand it to the user to review and validate before it is treated as final or run.

## Finding and reading tests

`<skill_dir>/scripts/list-tests.sh [dir]` prints the tree of folders holding `.ndt` files. It runs nothing; you do the testing. Read each test file in full with your file-reading tool. Only use `.ndt` files inside the working directory, never one outside it.

## Running tests

A run always covers a whole `.ndt` file; to test a part, it belongs in its own file.

1. List the tests, then read those the user asked for (all of them if unspecified). If a file was written or edited by an agent and the user has not validated it, ask before running it.
2. Check every tested line against the real thing. Use a browser for UI behavior if one is available, search the whole codebase for code rules (skip dependencies and build output)
3. Judge meaning, not exact wording, unless the check quotes an exact string.
4. Evaluate conditions as you reach them, from evidence like any other check. In a chain of conditions at the same indentation, run only the branch of the first condition that holds; an `else` branch runs when none of the earlier ones held. The other branches are skipped. A condition is only context. To verify the condition itself, the test must contain it as a separate check.
5. Only report what you observed. Reading source code is not the same as seeing a page behave; if that is all you could do, say so with `WARNING:`. A false success is worse than an honest error.
6. Do not edit the `.ndt` file or fix the code while testing, unless asked. The result should describe the project as it is. When a check fails, report it and let the user decide what to do. Only the user changes the wording of a check; never reword one to make it pass.

## Result file (`<name>.<YYYY-MM-DD>.<HH>.<MM>.<SS>.ndtr`)

Write each run to a new file in the `.nd-test` folder of the working directory, mirroring the folder tree of the project. A test at `src/login/login_page.ndt` run on 2026-12-30 at 10:55:49 local time gives:

`.nd-test/src/login/login_page.2026-12-30.10.55.49.ndtr`

Take the time when the run starts, create missing folders, and never replace or delete earlier results.

### Metadata

Start the file with a `META:` block, then one blank line:

| Key | Value |
|---|---|
| `format` | `ndtr 1` |
| `source` | path of the `.ndt` file, relative to the working directory |
| `source-sha256` | first 6 characters of the SHA-256 of the `.ndt` file, computed when the run starts (`sha256sum <file> \| cut -c1-6`) |
| `run-at` | local date and time with UTC offset, e.g. `2026-12-30T10:55:49+03:00` |
| `agent` | name and model of the agent that ran the tests, if known |
| `tools` | how evidence was gathered, e.g. browser, code search, agent invoked |
| `totals` | count of checks (innermost tested lines) per status |

### Mirroring the test

Every line of the `.ndt` file appears in the result, in the same order, at the same indentation, with the same wording. Nothing is reworded, merged, reordered, added or removed, except the `META:` block and the `INFO:` lines.

Put a prefix in front of every line that does not start with `#`. `#` lines get none.

| Prefix | Meaning |
|---|---|
| `SUCCESS:` | verified and holds |
| `FAIL:` | the check ran and does not hold |
| `ERROR:` | the check could not be run |
| `WARNING:` | appears to hold, with a caveat (partial verification, ambiguous check) |
| `INFO:` | evidence or explanation for the line above |
| `SKIPPED:` | not tested because its branch did not run |

- A line with children takes the most serious status among them, in the order `FAIL`, `ERROR`, `WARNING`, `SUCCESS`. `SKIPPED` children are ignored, and a line whose children are all `SKIPPED` is `SKIPPED`.
- Follow every innermost `SUCCESS:`, `FAIL:`, `ERROR:` and `WARNING:` line with an `INFO:` line, one level deeper, citing the evidence: what you observed and, where possible, `file:line`. This lets the user audit every verdict. An innermost `SKIPPED:` line needs none, because its condition's `INFO:` line explains it.
- Under a condition, add an `INFO:` line saying whether it held and on what evidence. The children of a branch that did not run get `SKIPPED:`. If the condition cannot be determined (for example, no browser is available), say why in that `INFO:` line and give the children `ERROR:`.

```
META: format: ndtr 1
META: source: src/login/login_page.ndt
META: source-sha256: 3fa9c1
META: run-at: 2026-12-30T10:55:49+03:00
META: agent: example-agent (example-model)
META: tools: browser, code search
META: totals: SUCCESS 3, FAIL 1, ERROR 0, WARNING 0, SKIPPED 1

# Main Page Login Test
    FAIL: There should be
        SUCCESS: an input field for username
            INFO: src/Login.tsx:12 renders an input named "username"
        FAIL: a login button
            INFO: src/Login.tsx:24 renders only a link, no button
    SUCCESS: password input field should
        SUCCESS: be of type "password" to hide the input
            INFO: src/Login.tsx:18 sets type="password" on the password input
    # if the user is logged out
        INFO: the user was logged in, so this branch did not run
        SKIPPED: the page redirects to the login page
    # else
        INFO: no earlier condition held
        SUCCESS: the page shows the username
            INFO: the page header read "Hello, sample-user" in the browser
```

Finally, tell the user the count of each status and name the failures and errors.
