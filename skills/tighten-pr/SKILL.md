---
name: tighten-pr
description: Iteratively shave a PR (or any code change) down to its minimal, justified form via repeated adversarial review passes. Use when the user says things like "do a critical review pass", "tighten this up", "review-edit-iterate", "shrink the diff", or wants the cleanest possible version of a change.
---

# Tighten-PR Loop

A repeated review-edit-commit loop that shaves a change to its floor: the point where one more pass finds nothing you'd defend cutting.

## When to invoke

User says variants of:
- "do a critical review pass" / "review with fresh eyes"
- "tighten this up" / "shrink the diff"
- "make it as minimal as possible" / "every character must justify itself"
- "review-edit-iterate loop" / "polish loop"

Not the same as `/code-review` for someone else's PR — this is for the user's own change, with iterative edits, until convergence.

## The loop

Repeat until a pass finds nothing worth cutting:

1. **Re-read the current diff fresh.** Don't trust your memory from earlier passes — re-Read the actual files. Things look different after each iteration.
2. **Write the review BEFORE editing.** Surface concrete cuts as prose first. This lets the user catch wrong assumptions before you spend tool calls on bad edits. Group by source vs tests, name files and lines.
3. **Apply edits.** Use Edit, not Write (this is incremental).
4. **Run tests.** Verify still green before committing.
5. **Commit with a 1-line message** ("Tighten X", "Collapse Y", "Drop dead Z"). One commit per pass keeps the history honest.
6. **Push.** Each pass is a real revision of the PR.
7. **Pass N+1.** Don't stop at pass 2 thinking you're done. The last shave often hides until pass 3+.

## Mindset

- **Adversarial, not admiring.** Each character must justify itself. If you'd remove it on a stranger's PR, remove it here.
- **Two-step gating → one expression.** `next nil if x.nil?; predicate ? x : nil` → `x if x && predicate`.
- **N assertions on a tuple → one array compare.** `assert_equal(a, r[0]); assert_nil(r[1]); assert_equal(b, r[2])` → `assert_equal([a, nil, b], r)`.
- **Indirect signals → direct.** `calls << true` + `assert_empty(calls)` is "this lambda must not run." That's what `flunk` is for. Put `flunk` in the lambda body and the absence of failure proves the contract.
- **Repeated test ceremony → helper.** If you have 4× ~7 lines of identical setup, extract. If you have 2×, leave it.
- **Defensive code with no real caller → delete.** A guard like `do X if block_given?` that's only protecting a hypothetical future caller fails confusingly later, when failing loudly now is better.
- **`_arg`-suffixed shadowing avoidance → just shadow.** Ruby block params shadow outer locals without warning. `->(record, gid, ctx) { ... }` is fine even when there's an outer `gid`.

## What's NOT worth shaving (false economies)

- **Multi-line over one-line when the one-liner doesn't read.** Density is not minimality.
- **N test cases → N-1 if the deleted one proves a contract property.** E.g., 3-element test for a `.map` proves positional preservation (middle drop). 2 elements only proves tail drop — `.compact` would also pass. Keep the 3.
- **Helpers when the cost (indirection, new concept) exceeds the lines saved.** Rule of thumb: 3+ uses justify a helper; 2 don't.
- **Bypassing `T.cast` / `T.unsafe` via `.send` to save a symbol.** `T.cast` documents the interface assumption; `.send` hides it.
- **Combining two assertions into one with `&&`.** Loses the per-failure message. Two `assert_*` lines are clearer.

## Termination

A pass terminates the loop when the review section honestly contains "everything else: at minimum" or equivalent. Quote a concrete floor reason: "4-line gated `.map` + 4-line gated `.then` + 1-line endless default" — say *why* it's the floor, not just that it is.

Final ritual: report the before/after stat. `+168 / -5 → +100 / -5` is the signal the user wants.

## Common friction (be ready for it)

- **Sorbet `T.cast` on anonymous classes that `extend` a module with setters.** Necessary — Sorbet can't see through `extend`. Don't try to remove the cast; accept the ugliness once.
- **Copy-pasted ceremony in existing tests.** When you copy a test pattern (like `pre_resolve_access(all_users_and_apps: true)`), verify it's actually needed for *your* test path before keeping it. The original test may have needed it for reasons your test doesn't.
- **Per-pass tests must pass before commit.** Don't batch multiple passes' worth of edits into one test run — if pass 3 broke something pass 2 introduced, you can't bisect.
- **Don't trust "I already reviewed this" instincts.** Re-Read the file. Pass 3 found a dead guard (`if loadable` in a helper) that passes 1 and 2 stepped right past because the surrounding code looked familiar.
- **The "passes args + returns record" combined test.** Sometimes folding two tests into one is the right call (when there's no separate happy-path coverage in the relevant path). Don't reflexively split — ask whether the contract is one statement or two.
- **Stopping after pass 2.** The temptation is real. The actual floor is usually pass 3 or 4. One more pass costs little; missing a final shave annoys the user more than a redundant pass.

## What good user-facing output looks like

For each pass, terse and structured:

```
## Pass N — review

**File X, lines A-B**: <specific problem>. <before snippet → after snippet>.
**File Y, test "Z"**: <specific problem>. <fix>.

Applying.
```

Then the Edit calls. Then a test run. Then commit + push.

Do not preface passes with "Let me think hard about this..." or "Doing a thorough review now." Just write the review.
