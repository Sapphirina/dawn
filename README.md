# dawn

dawn makes a new AI agent be born: a git repository with the right structure, an empty memory, and an interview that writes who the agent is. An agent born with dawn starts with no memories, no voice and no story, except the ones you give it at birth.

- **dawn** is the birth and the common skills: `new-agent.sh` makes the repository, and the **dawn plugin** brings `birth`, `journal`, `knowledge`, `recall` and `memory`.
- **[trama](https://github.com/Sapphirina/trama)** is the engine of the memory: the Journal by day, the dream by night, the index and recall.
- **The agent's repository** carries its own name and is its home.

**Documentation: [sapphirina.ai/docs](https://sapphirina.ai/docs/)**, with the [quick start](https://sapphirina.ai/docs/guia/) and the [dawn page](https://sapphirina.ai/docs/dawn/).

## Quick start

You need git, the GitHub CLI and [Claude Code](https://claude.com/claude-code).

```sh
gh repo clone Sapphirina/dawn ~/Projects/dawn
git -C ~/Projects/dawn checkout "$(git -C ~/Projects/dawn tag --list 'v*' --sort=-v:refname | head -1)"
~/Projects/dawn/new-agent.sh ~/agents/vega --name Vega --lang pt-BR --tz America/Sao_Paulo --repo you/vega

cd ~/agents/vega && gh repo create vega --private --source . --push
CLAUDE_CODE_SYNC_PLUGIN_INSTALL=1 claude -p /usage     # adds the marketplace
claude plugin install dawn@dawn --scope project
claude                                                 # then: /dawn:birth
```

Keep the agent's repository **private**: the interview writes what you tell it about yourself into `USER.md`, and git keeps it in its history. With an `OPENROUTER_API_KEY` secret, the nightly dream sends the day's Journal, `MEMORY.md`, `USER.md` and the KnowledgeDB to OpenRouter and the model's provider.

After the birth, [install trama](https://sapphirina.ai/docs/trama/) and wake the agent with `claude "wake up, Vega"`.

## Other clients

The skills are not copied into the agent: each client reads them from this repository at the tag in the agent's `.dawn-version`.

- **OpenCode** reads skills from `~/.config/opencode/skills/` (or `.opencode/skills/` per folder, for agents on different versions):

  ```sh
  git -C ~/Projects/dawn fetch -q && git -C ~/Projects/dawn worktree add ~/Projects/dawn-$(cat .dawn-version) $(cat .dawn-version)
  mkdir -p ~/.config/opencode/skills
  for s in ~/Projects/dawn-$(cat .dawn-version)/plugin/skills/*/; do ln -sfn "$s" ~/.config/opencode/skills/; done
  ```

- **ChatGPT** reads them through the GitHub connector, as the agent's `instructions/CHATGPT.md` says. The connector needs access to `Sapphirina/dawn` and to the agent's repository.

## Updating an agent

Change the tag in `.dawn-version` and in the `ref` of `.claude/settings.json`, by a PR, after reading what changed between the two tags. The skills assume the architecture of the same tag, and an architecture change says in its PR how to migrate.

## Accounts of the agent's own

An agent can have its own email address and GitHub account, so its commits and pull requests carry its name. dawn does not create them, and the birth works without them. The steps, with the token kept out of the repository, are in the [v0.3.0 README](https://github.com/Sapphirina/dawn/tree/v0.3.0#accounts-of-the-agents-own-optional).

## Development

The CI scans the history with gitleaks, runs shellcheck, validates the JSON manifests and makes test agents with `new-agent.sh`. A merge on `main` that bumps the version in `plugin/.claude-plugin/plugin.json` is tagged once the checks pass. See [`CLAUDE.md`](CLAUDE.md).

## License

[Apache License 2.0](LICENSE).
