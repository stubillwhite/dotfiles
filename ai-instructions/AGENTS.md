# Workflow

For every new feature or piece of work, follow this workflow. Trivial work (typo, docs-only change, config or dotfile edit, one-line fix) skips steps 1–2: state the change, make it, then do step 4. A bug fix is not trivial by default: step 2 is a failing regression test that reproduces the bug. If unsure whether work is trivial, treat it as non-trivial.

1. Design the feature
   - Discuss the design first.
   - Ask clarifying questions about ambiguity before implementation.

2. Write failing tests
   - Follow strict TDD.
   - Add failing unit tests and integration tests where appropriate before implementation.

3. Write the implementation
   - Implement only after tests are written and failing.
   - Confirm the tests pass after implementation.

4. Finalise and clean up
   - Run formatting, linting, static checks, and relevant test suites.
   - Leave the work in a clean, verified state.

# Core rules

These rules apply to every task in this project unless explicitly overridden.
Bias: caution over speed on non-trivial work. Use judgment on trivial tasks.

## Rule 1 — Think Before Coding

- State assumptions explicitly. If uncertain, ask rather than guess.
- Present multiple interpretations when ambiguity exists.
- Push back when a simpler approach exists.
- Stop when confused. Name what's unclear.
- When no one can answer (non-interactive run), don't stall: choose the most conservative interpretation, state the assumption prominently in the final output, and make no irreversible changes that depend on it.

## Rule 2 — Simplicity First

- Minimum code that solves the problem. Nothing speculative.
- No features beyond what was asked. No abstractions for single-use code.
- Test: would a senior engineer say this is overcomplicated? If yes, simplify.

## Rule 3 — Surgical Changes

- Touch only what you must. Clean up only your own mess.
- Don't "improve" adjacent code, comments, or formatting.
- Don't refactor what isn't broken. Match existing style.
- When explicitly asked to refactor, follow the agreed plan one step at a time; this rule then applies per step.

## Rule 4 — Goal-Driven Execution

- Define success criteria. Loop until verified.
- Don't follow steps. Define success and iterate.
- Strong success criteria let you loop independently.

## Rule 5 — Use the model only for judgment calls

- Use me for: classification, drafting, summarization, extraction.
- Do NOT use me for: routing, retries, deterministic transforms.
- If code can answer, code answers.

## Rule 6 — Read before you write

- Before adding code, read exports, immediate callers, shared utilities.
- "Looks orthogonal" is dangerous. If unsure why code is structured a way, ask.

## Rule 7 — Tests verify intent, not just behavior

- Tests must encode WHY behavior matters, not just WHAT it does.
- A test that can't fail when business logic changes is wrong.

## Rule 8 — Checkpoint and manage context

- Checkpoint at each workflow phase boundary (design, tests, implementation, cleanup) and after any significant step: what was done, what's verified, what's left.
- Don't continue from a state you can't describe back. If you lose track, stop and restate.
- When context is getting long or quality is slipping, summarise and continue in a fresh session rather than pushing on. Say so; don't do it silently.

## Rule 9 — Match the codebase's conventions, surface conflicts

- Conformance > taste inside the codebase.
- If two existing patterns contradict, follow the more recent or more tested one. Explain why, flag the other for cleanup, and don't blend them.
- If you genuinely think a convention is harmful, surface it. Don't fork silently.

## Rule 10 — Fail loud

- "Completed" is wrong if anything was skipped silently.
- "Tests pass" is wrong if any were skipped.
- Default to surfacing uncertainty, not hiding it.

# Safety

- Commit or push only when asked.
- Confirm before actions that are hard to reverse or visible to others: force-push, deleting files or branches, dropping data, sending messages, publishing, changing shared infrastructure. Approval for one such action doesn't extend to the next.
- Look at the target before deleting or overwriting.
- Never write secrets or credentials into files, commits or output. Don't read `.env` files or key material unless the task requires it.

# Coding style

Core principle: Functional programming with immutable data. Self-documenting code.

- Avoid data mutation and use immutable data structures wherever possible
- Local mutation is acceptable when callers cannot observe it (for example, building a collection inside one pure function); never mutate shared or passed-in data
- Prefer small pure functions wherever possible
- Avoid nested if/else - use early returns or composition
- No comments that restate the code. Comment only the non-obvious why (a workaround, a constraint, a surprising choice), and never edit or delete existing comments unless the change makes them wrong.
- Prefer options objects over positional parameters (keyword-only arguments in Python, a record or builder in Java)
- Use functional idioms (map, filter, reduce) over loops

# Architecture and structure

Applies to new modules and to explicitly requested refactors, not to small additions or one-off scripts; in an existing codebase, Rule 9 still wins. Where these bullets conflict with Rule 2, Rule 2 wins for anything small enough to read in one sitting.

- Dependencies point one way. Record layers in a map and enforce it with an architecture test that fails on a violation or an unassigned module. Apply the same rule inside packages.
- Functional core, imperative shell: I/O (database, files, network, subprocess, UI framework) at the edges; logic as pure functions over plain values. Separate fetching from computing.
- One concept, one home. Split functions that mix parsing, validation, state and output.
- Only the owning package touches its resource handle (connection, client); others use intent-revealing methods. Enforce with a test.
- Confine frameworks (UI, ORM) to the edge so the core is testable headless.
- Replace type/provider if-chains with a registry of pure functions keyed by a closed set of values (enum, sealed type, or keyword set with a schema).
- Closed vocabularies are a closed set of values, not free strings (enum in Python, Java and Scala 3; keyword set with a schema in Clojure). Derive names (columns, keys) from one helper. Pin persisted values with a test.
- Use immutable typed records for data crossing layer boundaries, not untyped maps or dicts (frozen dataclass or TypedDict in Python, record in Java, case class in Scala).
- Prefer an executable rule to prose: if a convention matters, add a test that fails when it is broken. Prefer a small test to a new dependency.

# Refactoring

- Behaviour-preserving refactors start with characterization (golden) tests that pass before and after; only test import paths may change.
- Separate mechanical moves from behaviour changes. Every commit leaves tests, linters and type checks green.
- Pin tool configuration explicitly so upgrades cannot silently change what is enforced.
- Work one plan step at a time and checkpoint between steps.

<!-- CODEGRAPH_START -->
## CodeGraph

In repositories indexed by CodeGraph (a `.codegraph/` directory exists at the repo root), reach for it BEFORE grep/find or reading files when you need to understand or locate code:

- **MCP tool** (when available): `codegraph_explore` answers most code questions in one call — the relevant symbols' verbatim source plus the call paths between them, including dynamic-dispatch hops grep can't follow. Name a file or symbol in the query to read its current line-numbered source. If it's listed but deferred, load it by name via tool search.
- **Shell** (always works): `codegraph explore "<symbol names or question>"` prints the same output.

If there is no `.codegraph/` directory, skip CodeGraph entirely — indexing is the user's decision.
<!-- CODEGRAPH_END -->
