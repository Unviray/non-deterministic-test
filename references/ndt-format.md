# Creating and editing `.ndt` files

A good `.ndt` file lets someone else (a technical or non-technical human, or an agent months later) verify the same thing and reach the same verdict. Most of the craft is in how each line is worded.

## Principles

- **Depth sets the audience.** A line at indentation 0 must be understandable by non-technical readers. As indentation deepens, the wording can get more technical.
- **A top-level line may have no children, but it must be verifiable.** If it is too broad ("the login page should work"), nobody can say what evidence would prove it. Split it into smaller checks, each on its own line.
- **Each check is a claim someone can find evidence for.** Write what can be observed, not what is hoped for.
- **The user is the source of truth.** A `.ndt` file is how the user and an agent check they understand the same thing, as in TDD. Write what the user meant, not what the implementation currently does.
- **A human validates.** Anyone can write a `.ndt` file, but when an agent writes or edits one, the user reviews and validates it before it is final or run.

## File format

Plain text saved as `<name>.ndt`, written in English.

- Indent with 4 spaces per level. Never use tabs.
- There is no depth limit. A file can be all indent 0, or go ten levels deep or more. Indent 0 lines can be plain checks.
- A `#` line with children (lines indented deeper under it) is a **context head**, at any indentation. It gives context to all its children and is not tested.
- A `#` line with no children is a note for the tester, for example `# the next behavior is specific to device type`. It is not tested either.
- Every line that does not start with `#` is tested. A line with children may be a stem, and each child completes it. The innermost lines are the checks, each read together with all its parents.

```
# Main Page Login Test
    There should be
        an input field for username
        a login button
    password input field should
        be of type "password" to hide the input
        # the next behavior is specific to device type
        be responsive
```

This reads as: "There should be an input field for username", "There should be a login button", "password input field should be of type "password" to hide the input", "password input field should be responsive".

### Conditions

A condition is a context head that starts with `if`, `else if` or `else`. It is plain English, not code: no colon is needed, and any natural way of saying "otherwise" counts (`else not that but ...`). Its children are its branch.

- A condition may sit at any indentation.
- An `else` or `else if` head belongs to the nearest earlier condition at the same indentation.
- Only the branch of the first condition that holds is tested. An `else` branch is tested when none of the earlier conditions held.
- A condition is only context. To verify the condition itself, write it as a separate check (a line that does not start with `#`).

```
# Account page
    # if the user is logged out
        the page redirects to the login page
    # else
        the page shows the username
```

## Creating a file

1. Find out what the user wants verified and against what (a page, an agent, the codebase). If that is unclear, ask a short question. Otherwise draft the file first and let the user correct it, instead of interviewing them before writing. Base every line on what the user said they need. Flag each line that is a guess about their intent so they can confirm it, rather than presenting guesses as settled.
2. Name the file after its subject (`login_page.ndt`), one subject per file, and put it with the other `.ndt` files (`list-tests.sh` shows where they are) or next to the thing it tests.
3. Write the indent-0 lines first, in plain language anyone can understand. Then go deeper where technical detail is needed.
4. Read every innermost line together with its parents. If it does not read as a full sentence or cannot stand alone, reword it.
5. Re-read the file to confirm it reads as intended.
6. Give the file to the user to review and validate. Do not run it until they have.

## Writing good checks

- **One claim per line.** "has a login button and a signup link" is two checks. If only one holds, a single line cannot report that.
- **Be observable and specific.** "shows an error when the password is empty" beats "handles bad input well". Avoid vague words like "nice", "good", "properly" and "works".
- **Say where and how when it matters.** Name the page, the component, the input given to the agent, or the folders in scope ("in `src/`, excluding tests").
- **Quote only what must match exactly.** `the button says "Log in"` is an exact check. Otherwise describe the meaning, because checks are judged on meaning.
- **Scope negative checks.** `There shouldn't be "any" keyword in the codebase` is fine, as long as "the codebase" is searchable.
- **Cover what the user sees or gets, and also implementation** such as code structure and conventions. Put the plain-language expectation at indent 0, and the implementation detail deeper.
- **For agent responses, give the input and the expectation together.**

### Too broad, then split

Not verifiable:

```
# Login
    The login page should work
```

Verifiable:

```
# Login
    A visitor can log in
        entering a valid username and password and pressing the login button opens the dashboard
        entering a wrong password shows an error message and stays on the login page
    The password field
        is of type "password" so the input is hidden
```

## Editing a file

- Change only what the user asked for. Read the file first and edit in place. Keep the wording, order, comments and indentation of every other line.
- Do not add extra checks the user did not request. Offer them in one line instead.
- When a check fails, only the user decides whether the code or the wording should change. Never reword a check to make it pass.
- After an edit, earlier results are out of date. Compare the `source-sha256` in a result's metadata with the file's current hash, and re-run the tests to get a new result.
- Re-read the edited file to confirm its structure still reads correctly, then give it to the user to validate.

## Examples

### UI behavior

```
# Checkout
    A customer can pay for the cart
        the cart page shows each item with its price and a total
        pressing "Pay" with a valid card shows an order confirmation
    The payment form
        card number field masks all but the last 4 digits after leaving the field
        # needs a browser; report WARNING if only the source code can be read
        shows an error under the field when the card number is invalid
```

### Codebase conventions

```
# Code conventions
    There shouldn't be "any" keyword in the TypeScript files in src/
    Every API route handler
        validates its input before using it
        returns errors in the shape { "error": string }
```

### Deep nesting, a condition and an agent response

Indent 0 stays readable for anyone. The detail gets more technical as it goes deeper.

```
# Support chat
    When a customer asks for a refund
        # if the order is older than 30 days
            the agent replies
                explains the 30-day refund window in plain language
                offers to open a support ticket
                does not promise a refund
                    # the promise may be implicit
                    does not use words like "guaranteed" or "we will refund"
        # else
            the agent replies
                offers to start the refund
                    asks for the order number
```
