<!-- markdownlint-disable MD013 -->
# GitHub Copilot CLI in Actions

## What it is

[Copilot CLI](https://docs.github.com/en/copilot/how-tos/copilot-cli) is GitHub Copilot's agent in the terminal. Interactively it chats; with `--prompt` it runs one task and exits, which is how a workflow uses it. The agent works through tools: reading files, writing files, running shell commands, and fetching URLs. Each tool needs permission. In a non-interactive run nothing can be approved by hand, so the command line grants exactly what it needs (`--allow-tool=read`, `--allow-tool=url`, `--allow-all-urls`) and every other request is denied. `--yolo` grants everything and is only for disposable environments.

It authenticates from `COPILOT_GITHUB_TOKEN`, `GH_TOKEN`, or `GITHUB_TOKEN`, in that order. In Actions, `GITHUB_TOKEN` works when the job declares `permissions: copilot-requests: write`; GitHub's docs describe this path for organization-owned repositories, but it also works on this personal one (first confirmed on 2026-12-17). A fine-grained personal access token with only the "Copilot Requests" permission is the alternative, billed to its owner's Copilot plan.

Anything the agent reads can steer it, including a web page it fetches (prompt injection). Its output should be treated as untrusted, and the job running it should hold no write permissions.

## How this repo uses it

The `summarize` job in [`release.yml`](../../.github/workflows/release.yml) gives Copilot the package diff since the last release and a checkout of the repository. It asks for a short summary of what matters, checked against upstream release notes. A separate job posts the result on the release pull request, and the release copies it into its notes. It authenticates with `GITHUB_TOKEN`; a `COPILOT_GITHUB_TOKEN` secret, if one is ever added, takes precedence. Rationale and safeguards: [ADR 0021](../adr/0021-copilot-release-summaries.md).

To try the prompt locally, from a checkout with a `package-diff.md` in it:

```sh
copilot --prompt "$(nix run nixpkgs#yq-go -- '.jobs.summarize.steps[4].env.PROMPT' .github/workflows/release.yml)" \
  -s --no-ask-user --allow-tool=read --allow-tool=url --allow-all-urls
```

## Further reading

- [Automating tasks with Copilot CLI and GitHub Actions](https://docs.github.com/en/copilot/how-tos/copilot-cli/automate-copilot-cli/automate-with-actions): the official workflow walkthrough.
- [Copilot CLI programmatic reference](https://docs.github.com/en/copilot/reference/copilot-cli-reference/cli-programmatic-reference): every flag and environment variable.
- [Copilot CLI no longer needs a personal access token in GitHub Actions](https://github.blog/changelog/2026-07-02-copilot-cli-no-longer-needs-a-personal-access-token-in-github-actions/): the `copilot-requests` permission.
