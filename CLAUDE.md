# tz-skills

This repo is the source of the `tz` plugin marketplace. A skill change is not finished when the file is edited. It is
finished when the marketplace has it. Do these steps for every change in `skills/`, without being asked:

1. Work on `main`: `git pull --ff-only` first.
2. Keep each `SKILL.md` `description` at 1024 characters or less. Reason: a longer one stopped the plugin from
   syncing (fixed in 2.4.1).
3. Raise `version` in `.claude-plugin/plugin.json` in the same commit: patch for a fix, minor for something new.
   Reason: Claude Code keeps the old copy while the version is the same.
4. If you added a skill or a script, update its row in `README.md`.
5. Commit and push to `main`.
6. Check that the "Skill zips" run passed (`gh run list --limit 1`) and that `gh release view latest` shows the new
   version.
7. Tell the user the new version number. If their Claude account still has the old one, they open Customize >
   Plugins > `tz-skills` and select **Check for updates**. **Sync automatically** is in the same place. You cannot
   open that page for them.
