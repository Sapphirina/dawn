# dawn

dawn makes a new agent be born (`new-agent.sh` and `template/`) and holds the skills every agent shares (the plugin in `plugin/`, listed by `.claude-plugin/marketplace.json`). `README.md` is the user's guide.

## Language

- Files (the template, the skills, the README) in English: an agent speaks its own language, set at birth in its `AGENTS.md`.
- Commits, pull request titles and descriptions, review comments and replies in English, as Conventional Commits. This repository is public.

## Two kinds of change

- **Skill**: a file under `plugin/`. An agent gets it when it moves to the tag that carries it.
- **Architecture**: anything under `template/` or in `new-agent.sh`: files and folders an agent has, its workflows, `AGENTS.md`, `trama.toml`. Agents already born keep theirs, so the pull request says how to migrate one: what to add, move or remove, in order.
- A change of both kinds says it. The skills assume the architecture of the same tag: a skill that needs a new architecture lands with it.

## Releases

- A release is a tag `v<version>`, the `version` in `plugin/.claude-plugin/plugin.json`: one version for the skills and the architecture. An agent pins it in `.dawn-version` and in the `ref` of its `.claude/settings.json`.
- To release, bump that `version` in the pull request: the `tag` job of `.github/workflows/ci.yml` tags the merge on `main` when the version has no tag yet, once the checks pass on it. Never move or delete a tag.
- SemVer, in 0.x while the structure still changes: a fix in a skill bumps the patch; an architecture change or a new behavior bumps the minor.

## Rules

- Skills have no placeholders: they speak of "the agent" and "this repository", and read what varies from the agent's files (`AGENTS.md`). Placeholders (`{{AGENT_NAME}}`, `{{LANG}}`, `{{TIMEZONE}}`, `{{REPO}}`, `{{DAWN_VERSION}}`) exist only in `template/`, filled by `new-agent.sh`.
- Nothing specific to one agent comes here: it stays in that agent's repository. No file, commit, pull request or comment names an agent that was born with dawn, or its private repository.
- Never a real person's data, a credential or an agent's memory in this repository.

## Checks

The CI (`.github/workflows/ci.yml`), the same to run before a push (the CI also checks what `new-agent.sh` must refuse):

```sh
gitleaks git --redact --no-banner .
shellcheck new-agent.sh
jq empty .claude-plugin/marketplace.json plugin/.claude-plugin/plugin.json template/.claude/settings.json
./new-agent.sh "$(mktemp -d)/vega" --name Vega --lang pt-BR --unreleased   # must leave no {{PLACEHOLDER}}
```
