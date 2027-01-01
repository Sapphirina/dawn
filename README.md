# dawn

dawn makes a new AI agent be born: a git repository with the right structure, an empty memory, and an interview that writes who the agent is.

An agent born with dawn is nobody else. It starts with no memories, no voice and no story, except the ones the person gives it at birth.

- **[trama](https://github.com/Sapphirina/trama)** is the engine of the memory: the Journal by day, the dream by night, the index and recall.
- **dawn** is the birth and the common skills: `new-agent.sh` makes the repository, and the **dawn plugin** brings the skills every agent uses: `birth`, the interview that writes the agent's `SOUL.md`, and `journal`, `knowledge`, `recall` and `memory`.
- **The agent's repository** carries its own name and is its home.

## Requirements

git and [Claude Code](https://claude.com/claude-code) for the birth. The [trama](https://github.com/Sapphirina/trama) engine comes after the birth (below).

## Birth of an agent

```sh
gh repo clone Sapphirina/dawn ~/Projects/dawn
git -C ~/Projects/dawn checkout "$(git -C ~/Projects/dawn tag --list 'v*' --sort=-v:refname | head -1)"
~/Projects/dawn/new-agent.sh ~/agents/vega --name Vega --lang pt-BR --tz America/Sao_Paulo --repo you/vega
```

The script:

1. refuses a folder that exists and is not empty;
2. copies `template/` and fills the name, the language, the timezone and the GitHub repository (`--repo`, used by `instructions/CHATGPT.md`; without it, `<owner>/<folder>`);
3. pins the dawn plugin, in `.claude/settings.json`, and the architecture, in `.dawn-version`, to the release tag the dawn checkout is at (it refuses a checkout off a tag; `--unreleased` pins the commit, for tests);
4. runs `git init` and makes the first commit.

It asks nothing, clones nothing and touches no file outside the new folder.

Before the birth, create a **private** repository on GitHub and add it as the remote. The interview writes what you tell it about yourself into `USER.md` and commits it, and git keeps it in its history even after it is changed:

```sh
cd ~/agents/vega && gh repo create vega --private --source . --push
```

Four workflows come with every agent. They install trama from its public releases with the workflow's own token, so they need no secret of their own:

- `journal`: a PR with a single commit that changes only one Journal file is checked with `trama validate --expect entry` and merged on its own; any other PR waits for your review.
- `trama`: when `.trama-version` or `trama.toml` changes, it installs that trama release (checked against its `SHA256SUMS`) and runs the engine on the memory.
- `dream`: every night it dreams the days that ended, one commit per day on `main`, each checked with `trama validate --expect dream`. The model is `[dream] model` in `trama.toml` (an id from [OpenRouter](https://openrouter.ai/models)), the instructions are `instructions/DREAM.md`, and your OpenRouter key goes in the `OPENROUTER_API_KEY` secret:

  ```sh
  gh secret set OPENROUTER_API_KEY -R <you>/vega
  ```

  Without the key, the dream fails on the first night that has entries to dream, saying what is missing, and sends nothing.

  With it, the dream sends to OpenRouter, and through it to the model's provider, the day's Journal entries, `MEMORY.md`, `USER.md` and every KnowledgeDB note: what you tell the agent about yourself leaves your repository every night. Choose the model, and read the provider's data policy, with that in mind.
- `boot`: whenever `AGENTS.md`, `SOUL.md`, `MEMORY.md` or `USER.md` changes on `main`, and after each dream, it writes `BOOT.md` again, the four files joined, for a client that wakes up from one file (`instructions/CHATGPT.md`).

Then install the dawn plugin in the agent's folder, open Claude Code and call the birth. The install only finds the plugin once Claude Code has added the marketplace that `.claude/settings.json` declares, so the first command adds it:

```sh
cd ~/agents/vega
CLAUDE_CODE_SYNC_PLUGIN_INSTALL=1 claude -p /usage
claude plugin install dawn@dawn --scope project
claude
```

```text
/dawn:birth
```

The interview asks one question at a time, in the agent's language: who you are, whether the agent has a past, its identity, its vibe (from [`vibes.md`](plugin/skills/birth/vibes.md)), personality, voice, what it avoids and how it decides. Then the agent takes the [type questionnaire](plugin/skills/birth/mbti.md) itself. "You choose" is always a valid answer: the agent proposes and defends.

At the end it writes `SOUL.md` (with the base model it was born on), `USER.md`, the agent's introduction in `README.md`, the birth entry in the Journal and a commit. Close the session and open a new one with `claude "wake up, Vega"` (in the agent's language: `claude "acorde, Vega"`): the agent wakes up with its SOUL and speaks for the first time.

## The engine, after the birth

The birth does not need trama: without it, `/dawn:birth` writes the birth entry by hand and counts the limit of `USER.md`. After the birth, the agent's skills (`journal`, `recall`, `knowledge`, `memory`) expect trama: install it before the agent's first session. `.trama-version` holds the version dawn was tested with.

```sh
gh repo clone Sapphirina/trama ~/Projects/trama
echo 'trama() { uv run -q --project "$HOME/Projects/trama" trama "$@"; }' >> ~/.zshrc
```

It needs [uv](https://docs.astral.sh/uv/). The function never updates trama by itself: update it on purpose with `git -C ~/Projects/trama pull --ff-only`, after looking at what changed.

## The skills

The common skills live in this repository, in [`plugin/skills/`](plugin/skills/), and are not copied into the agent: each client reads them at the tag in the agent's `.dawn-version`. The agent keeps only its own skills, in `.claude/skills/`.

- **Claude Code:** the plugin `dawn`, from the marketplace of this repository, pinned by `ref` in the agent's `.claude/settings.json`. `CLAUDE_CODE_SYNC_PLUGIN_INSTALL=1 claude -p /usage` adds the marketplace, in a folder Claude Code trusts, and `claude plugin install dawn@dawn --scope project` installs the plugin; the skills are `/dawn:birth`, `/dawn:journal` and so on. `claude plugin details dawn@dawn` shows the version and the five skills.
- **OpenCode** does not read Claude Code plugins. It reads skills from `~/.config/opencode/skills/`, so link there a checkout of dawn at the agent's version:

  ```sh
  git -C ~/Projects/dawn fetch -q && git -C ~/Projects/dawn worktree add ~/Projects/dawn-$(cat .dawn-version) $(cat .dawn-version)
  mkdir -p ~/.config/opencode/skills
  for s in ~/Projects/dawn-$(cat .dawn-version)/plugin/skills/*/; do ln -sfn "$s" ~/.config/opencode/skills/; done
  ```

  The link is for the whole machine: agents on different versions need OpenCode's `.opencode/skills/` in each folder instead.
- **ChatGPT** reads them through the GitHub connector: `instructions/CHATGPT.md` tells it where, at the tag in `.dawn-version`. The connector needs access to `Sapphirina/dawn` as well as to the agent's repository.

To move an agent to a newer dawn, change the tag in `.claude/settings.json` (`ref`) and in `.dawn-version`, by a PR, after reading what changed between the two tags: the skills assume the architecture of the same tag, and an architecture change says in its PR how to migrate.

## Accounts of the agent's own (optional)

An agent can have its own email address and GitHub account, so that its commits, pull requests and messages carry its name, not yours. dawn does not create them: the providers require a person to sign up. The birth works without them, and they can come any time after it.

1. **Create the accounts yourself:** an email address, and a GitHub account with that address. GitHub allows each person one machine account besides their own. Turn on two-factor authentication on both, and keep the recovery codes with you, outside the agent's repository.
2. **Sign the agent's commits with its name**, in its repository only:

   ```sh
   cd ~/agents/vega
   git config user.name "Vega"
   git config user.email "vega@example.com"
   ```

3. **Give the GitHub account access** to the agent's repository, and accept the invitation from that account. You stay the owner, and you review and merge its pull requests. That is a convention, not a lock: with `push` access the account can push to `main` too.

   ```sh
   gh api -X PUT repos/<you>/vega/collaborators/<agent-user> -f permission=push
   ```

   A ruleset on `main` that blocks force pushes and deletion works with the agent's workflows. One that requires a pull request or a review also stops them: the dream pushes its commits straight to `main`, and the `journal` workflow merges an entry on its own, both with the workflow's token.

4. **Credentials stay out of the repository.** If the agent should push or open pull requests as itself (with squash merges, the commit on `main` takes the author of the pull request), give it a `gh` of its own, so yours stays signed in as you: a fine-grained token of its account, limited to its repository, saved in a separate config folder, and used by git in that repository only:

   ```sh
   GH_CONFIG_DIR=~/.config/gh-vega gh auth login --with-token    # paste the token, then Enter and Ctrl-D
   git -C ~/agents/vega config --add credential.https://github.com.helper ''
   git -C ~/agents/vega config --add credential.https://github.com.helper '!GH_CONFIG_DIR=$HOME/.config/gh-vega gh auth git-credential'
   ```

   The token goes in by the keyboard, never by a file. The empty helper clears the ones of your global git config (the system keychain, your own `gh`), which would otherwise answer first and push as you. Never write a password or a token in a file of the repository.
5. **Tell the agent:** write the address and the user name, and what each is for, in the `## Accounts` section of its `AGENTS.md`, by a commit you review.
6. **Sign the dream as the agent:** set the repository variables `GIT_USER_NAME` and `GIT_USER_EMAIL` to the agent's name and address; without them the dream signs as "Dream of <name>".

   ```sh
   gh variable set GIT_USER_NAME -R <you>/vega --body 'Vega'
   gh variable set GIT_USER_EMAIL -R <you>/vega --body 'vega@example.com'
   ```

## What a new agent gets

```
vega/
├── README.md            the agent's introduction, written by /dawn:birth
├── AGENTS.md            memory architecture and conventions
├── CLAUDE.md            loads the four context files
├── SOUL.md              written by /dawn:birth
├── MEMORY.md            empty; limit of 2,200 characters
├── USER.md              written by /dawn:birth; limit of 1,375 characters
├── trama.toml           timezone and the dream's model
├── .trama-version
├── .dawn-version        the dawn release the agent was born from (a tag)
├── opencode.jsonc
├── BOOT.md              the four context files joined: written at the scaffold, kept by the boot workflow
├── instructions/        CHATGPT.md, to paste into a ChatGPT project, and DREAM.md, the dream's prompt
├── .claude/settings.json   the dawn plugin, pinned to .dawn-version
├── .github/             the journal, trama, dream and boot workflows, their scripts and the setup-trama action
├── .gitignore
└── memory/{journal,knowledge,dream,research}/
```

The skills come from the dawn plugin, not from copies. An agent's own skills, if it grows any, go in its `.claude/skills/`.

## Checks

The CI scans the whole history for secrets with gitleaks, runs shellcheck, checks that the plugin's manifests are valid JSON, and makes new agents with the script: it must fill every placeholder, keep a name with shell characters out of the scripts, and refuse a folder that is not empty or a checkout off a release tag. When the checks pass on `main`, its `tag` job tags a new version.

## License

[Apache License 2.0](LICENSE).
