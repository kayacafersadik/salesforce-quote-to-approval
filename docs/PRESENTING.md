# Presenting a sample project

The checklist this project follows, to reuse for the next one.

## Repository

- README in this order: one-line value, badge, "sample, made-up data", version, screenshot, who it is for, problem, how it works, what is inside, setup, use, known limits, next.
- `CHANGELOG.md`, a version in `package.json`, a git tag and a GitHub release with the same number.
- Screenshots in `docs/images`, numbered in the order of the flow.

## Screenshots

- Taken from a real org with made-up records. No drawn or edited user interface.
- Cropped to the part that matters; no browser bars.
- A step that cannot be shown is listed under known limits.

## Portfolio page

- One page per project, with a step demo (`demo.css`, `demo.js`): each step has a screenshot, a focus point (`--x`, `--y`, `--z`), a title and one sentence.
- New text gets translations in `i18n.js`.
- Version in the footer, `CHANGELOG.md` entry, tagged commit.

## Before publishing

- Run the tests again and copy the figures from that run.
- Every claim on the page must be something that was run or can be seen in the code.
