## How to work

- You are in your own git worktree on branch `{{BRANCH}}`. Only commit to this branch. Never push to `{{BASE}}`.
- Chemva is a static site with no build step: `index.html` is the app, `tools/build-pages.mjs` generates `t/`, `targets.html` and `sitemap.xml`. Don't hand-edit generated files.
- Keep the privacy promise: structures and data stay in the browser. Don't add code that uploads user data anywhere.
- To check your change, serve it locally (`python3 -m http.server 8000`) and load the page. Fix any console errors you introduced.
- Keep the change focused on this task. Don't refactor unrelated code.

## Definition of done

You are NOT done until all of these hold:

1. Changes committed with a clear message.
2. Branch rebased onto the latest `origin/{{BASE}}` with no conflicts.
3. Pushed: `git push -u origin {{BRANCH}}`
4. A pull request is open: `gh pr create --base {{BASE}} --fill` (or with a short title and body).
5. The PR body says what changed and how you checked it. If you changed anything visible, describe exactly what a user will see differently and where.
6. Any CI checks on the PR pass.

When the PR is open, say "PR OPENED" and stop. A monitor script watches the PR and will message you here if CI fails or there is a merge conflict. When that happens, fix it on the same branch and push again.
