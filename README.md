<p dir="auto">
  <a href="./README.md"><img src="https://img.shields.io/badge/docs-English-blue" alt="English" /></a>
  <a href="./README.zh-TW.md"><img src="https://img.shields.io/badge/docs-%E7%B9%81%E9%AB%94%E4%B8%AD%E6%96%87-yellow" alt="繁體中文" /></a>
</p>

Personal AI agent skills and workflow instructions maintained by Ting-s515.

This repository is a public skill library for reusable agent behaviors such as requirement planning, BDD test generation, code review, documentation workflows, local knowledge-base lookup, and web-search capture.

## Related Workflow

This repository is the skill library. Each skill can be used on its own, but a stable AI-assisted development process usually needs more than isolated prompts.

If you want a more complete and reliable Specification-Driven Development (SDD) workflow, see my [SDD Workflow](https://github.com/Ting-s515/SDD-workflow) repository. It documents how `propose`, `apply`, and `propose-sync` work together, including the direct dependency skills they call.

## Repository Layout

- `*/SKILL.md` - the entrypoint for each skill.
- `*/scripts/` - optional helper scripts used by a skill.
- `*/references/`, `*/templates/`, `*/examples/` - optional supporting material loaded only when needed.
- `AGENTS.md` - Codex-facing project rules.
- `CLAUDE.md` - Claude-facing project rules.

## Skill Index

| Skill | Purpose | Use When |
| --- | --- | --- |
| [`ac-to-test`](ac-to-test/) | Converts acceptance criteria into red-test skeletons. | You have an `AC.md` or Given/When/Then criteria and want test boundaries before implementation. |
| [`agent-progress-check`](agent-progress-check/) | Checks whether an Orca bot or worker is still making progress or silently stuck, without waking or interrupting it. | An agent has been running for a long time and you want to know whether it is still working. |
| [`apply`](apply/) | Implements a prepared proposal with a test-first workflow. | You have a `docs/propose/...` feature folder and want to start or continue implementation. |
| [`bdd-unit-test`](bdd-unit-test/) | Adds BDD-style unit tests for existing code. | You need focused happy-path, edge-case, and error-case tests for target files. |
| [`clarify-flow`](clarify-flow/) | Rewrites messy business flows into precise structured steps. | Requirements contain unclear branches, loops, or mixed decision logic. |
| [`code-reviewer`](code-reviewer/) | Reviews code changes against business requirements. | You need to verify whether an implementation matches a spec or user story. |
| [`copilot-tdd-general`](copilot-tdd-general/) | Splits TDD work: Claude Code writes failing tests and dispatches implementation to GitHub Copilot CLI until they pass. | You want tests written first and implementation handed to Copilot CLI to save Claude Code tokens. |
| [`explaining-code`](explaining-code/) | Explains code, tools, or architecture with structured diagrams. | You need a clear walkthrough of how something works. |
| [`export-ac`](export-ac/) | Produces an `AC.md` acceptance-criteria document. | You explicitly want to create acceptance criteria before implementation. |
| [`export-feature-file`](export-feature-file/) | Converts behavior specs into executable `.feature` files. | You need framework-ready Gherkin for Cucumber, Behave, Reqnroll, or similar tools. |
| [`export-gherkin`](export-gherkin/) | Converts requirements or logic into human-readable Gherkin. | You need Given/When/Then specs for stakeholder alignment, not executable test files. |
| [`handoff`](handoff/) | Writes a handoff Markdown of the current conversation so another agent can take over. | You want to hand work to another agent or a new session without replaying the conversation. |
| [`plan-doc`](plan-doc/) | Creates implementation plan documents from code and requirements. | You need a `*.plan.md` spec that another agent can implement. |
| [`propose`](propose/) | Turns requirements into clarified specs, Gherkin, and tasks. | You want to plan a feature or route bug fixes before implementation. |
| [`propose-sync`](propose-sync/) | Syncs completed proposal status back to requirement documents. | You need completed `docs/propose/` work reflected in the source spec. |
| [`react-design`](react-design/) | Guides React component, hook, service, and state design. | You are building or refactoring React code and need architecture guardrails. |
| [`remove-nul`](remove-nul/) | Removes Windows reserved-name files that normal tools cannot delete. | `git status` shows files such as `nul`, `con`, or `aux`. |
| [`req-interview`](req-interview/) | Runs an interactive requirement or architecture interview. | You want edge cases, missing scenarios, or design options discussed to convergence. |
| [`search-local-skill`](search-local-skill/) | Searches local skill directories and descriptions. | You need to list, find, or browse available local skills. |
| [`slim-doc`](slim-doc/) | Compresses existing Markdown specs by removing implementation detail. | You need a shorter document that keeps APIs, diagrams, and key structures. |
| [`tdd-general`](tdd-general/) | Guides a framework-agnostic red-green TDD loop with seam, test-quality, and mocking rules. | You want to build a feature or fix a bug test-first and the project has no TDD skill of its own. |
| [`web-search`](web-search/) | Enforces up-to-date web research for time-sensitive questions. | A question involves current versions, news, prices, policies, or recent facts. |
| [`writing-blog-post`](writing-blog-post/) | Drafts structured Markdown blog posts. | You explicitly want content written or reorganized as a blog article. |
| [`writing-markdown`](writing-markdown/) | Produces structured Markdown technical documents. | You need technical notes, design docs, diagrams, or process documentation. |
| [`writing-training-doc`](writing-training-doc/) | Creates hands-on technical training material. | You explicitly ask for a 教學類文檔 or 教學文檔 (training doc). |

## Usage

Each skill is designed to be read from its own directory. Start with the target skill's `SKILL.md`, then load referenced files only when the skill asks for them.

When using these skills in another agent environment:

1. Copy the needed skill directory.
2. Keep the directory structure intact.
3. Preserve the `SKILL.md` frontmatter.
4. Review any scripts before running them in your environment.

## Cross-platform validation

After changing skill paths, entrypoint names, or bundled scripts, run the portability validator. It checks every skill for exact entrypoint casing, user-specific absolute paths, and fixed installation-directory assumptions:

```powershell
python -X utf8 scripts/validate_skill_portability.py
```

```bash
python3 scripts/validate_skill_portability.py
```

## License

This repository is licensed under the [MIT License](LICENSE).

You may use, copy, modify, distribute, and sublicense the content under the MIT terms. Keep the copyright notice and license text.
