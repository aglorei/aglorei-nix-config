<!-- markdownlint-disable MD013 -->
# Reviewing flake updates

Dependabot opens one pull request per outdated `flake.lock` input each week, titled `deps: Bump <input> from <old> to <new>`. CI builds armin's full system (`nix-build-armin`), so a green check means the update builds; this guide checks that it also behaves on `armin` before merging. Background: [ADR 0017](../adr/0017-release-please-and-dependabot-flake-updates.md).

## Review an update

1. Check out the pull request:

   ```sh
   gh pr checkout <number>
   ```

2. Build without activating, and see which packages change:

   ```sh
   nixos-rebuild build --flake .#armin
   nix run nixpkgs#nvd -- diff /run/current-system result
   ```

3. If the changes look right, apply them and use the system for a while (see [Rebuild and rollback](rebuild-and-rollback.md) if something breaks):

   ```sh
   sudo nixos-rebuild switch --flake .#armin
   ```

4. Approve and merge, keeping the default squash body so the `deps:` line reaches the changelog. The ruleset requires a code-owner approval; Dependabot authored the pull request, so your approval counts and no admin bypass is needed:

   ```sh
   gh pr review <number> --approve
   gh pr merge <number> --squash
   ```

When several input pull requests are open, merge them one at a time; Dependabot rebases the rest onto the new `flake.lock`. Inputs that follow `nixpkgs` (home-manager, disko, nixos-hardware) are best tested after the `nixpkgs` bump lands.

## Cut a release

release-please keeps a pull request titled `chore(main): release <version>` open, listing everything merged since the last release. Merge it whenever a release point is useful (for example, after a batch of updates has been running fine for a few days).

release-please runs only after `build` succeeds on a push to `main` ([ADR 0019](../adr/0019-build-armin-in-ci-and-publish-from-workflow-run.md)), so the release pull request updates a while after each merge, and not at all while `main` is broken.

After each build of `main`, a comment on the release pull request summarizes what matters in the package changes since the last release, with the full package table collapsed below it ([ADR 0021](../adr/0021-copilot-release-summaries.md)). Copilot writes the summary from upstream release notes, so read it as a draft. Check the linked notes for anything that needs action before merging.

GitHub holds `build` runs on release-please's pull requests until someone approves them. Approve the latest one (**Approve and run** on the pull request, or from the command line), wait for it to pass, then approve and merge the pull request:

```sh
run=$(gh run list --workflow build.yml --branch release-please--branches--main --limit 1 --json databaseId --jq '.[0].databaseId')
gh api --method POST "repos/{owner}/{repo}/actions/runs/${run}/approve"
gh run watch "${run}" --exit-status
gh pr review <number> --approve
gh pr merge <number> --squash
```

Merging tags the commit, publishes a GitHub release, and updates `CHANGELOG.md`. Once `build` finishes on that commit, `release.yml` attaches `armin-closure-<version>.txt` (for example, `armin-closure-1.1.0.txt`), the list of every package in that release, and `armin-installer-<version>-x86_64-linux.iso` with its `.sha256` ([rescue guide](rescue-with-installer-iso.md)). It also appends the summary comment to the release notes.
