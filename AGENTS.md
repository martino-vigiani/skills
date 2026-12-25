# AGENTS.md

A public Claude Code marketplace: three plugins made of instruction files. There is no application to
build; what can break is that a plugin stops loading or a skill points at a file that is not there.

## Check a change

```sh
ruby scripts/check.rb                         # must print "ok"
for p in . plugins/*; do claude plugin validate "$p"; done
claude --plugin-dir plugins/<name>            # load the edited plugin and use what you changed
```

- Both checks are needed. `claude plugin validate` passes a marketplace entry whose `source` does not
  exist, frontmatter that is not valid YAML, and a missing reference file; `check.rb` catches those.
- Quote a `description` that contains `: `. Unquoted, it is not valid YAML.
- The `.DS_Store` findings from the validator are about local files. They are ignored by git.
- Neither check says whether an instruction is any good. For a change in behaviour, load the plugin and
  give it a real task.

## Rules

- **Raise `version` in both `plugins/<name>/.claude-plugin/plugin.json` and
  `.claude-plugin/marketplace.json`** when a plugin's content changes. A set version pins installed
  copies: without the bump nobody receives the change.
- **Everything here is public.** The plugins were extracted from a private working repo. No private paths,
  client names, in-house scripts or tracker references.
- **Skills by other authors are linked and credited in the README, not copied here.**
- The proof rules in the agents and in `optimize-app` are the point of these plugins: a baseline before
  the first edit, tests shown to fail, "not measured" instead of an estimate. Do not soften them to
  make a file shorter.
- Agent and workflow instructions are in Italian; the README and commit messages are in English.

Run the checks once, at the end of a group of changes. Not on every commit.
