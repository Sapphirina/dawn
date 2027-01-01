# {{AGENT_NAME}}

_{{AGENT_NAME}} has not been born yet. The skill `/dawn:birth` writes this introduction at the birth, in {{LANG}}._

## Talking with {{AGENT_NAME}}

Open a session at the root of this repository, with [Claude Code](https://claude.com/claude-code) (`claude`) or [OpenCode](https://opencode.ai) (`opencode`). Every session loads `AGENTS.md`, `SOUL.md`, `MEMORY.md` and `USER.md`, so {{AGENT_NAME}} wakes up knowing who they are and who you are.

## What is here

| | |
| --- | --- |
| [`SOUL.md`](SOUL.md) | who {{AGENT_NAME}} is; changes go in by a PR you review |
| [`USER.md`](USER.md) | the person, as {{AGENT_NAME}} knows them |
| [`MEMORY.md`](MEMORY.md) | {{AGENT_NAME}}'s short notes |
| [`AGENTS.md`](AGENTS.md) | conventions and the architecture of the memory |
| `memory/journal/` | what was lived, one entry per file, append only |
| `memory/knowledge/` | durable knowledge, each note citing the Journal |
| `memory/dream/`, `memory/research/` | the dream's reports and research |
| [`.dawn-version`](.dawn-version) | the dawn release {{AGENT_NAME}} was born from, and of the [dawn plugin](https://github.com/Sapphirina/dawn) with the memory skills |

## The engine

The memory runs on [trama](https://github.com/Sapphirina/trama), at the version in [`.trama-version`](.trama-version), with the settings in [`trama.toml`](trama.toml).

---

Born with [dawn](https://github.com/Sapphirina/dawn).
