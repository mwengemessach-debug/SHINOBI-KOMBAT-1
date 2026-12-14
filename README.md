# Shinobi Kombat 1 • prototype
Import project.godot in Godot 4.4.1 and press F5. Choose a color slot then a mode. A/D walk, W jump, S guard, J light, K heavy, L long strike (35 energy), U assist (cycle menu selector, 5–15s), F fatal (under 30 HP once, blockable), B break during stun (100 super). Hold to repeat. Double tap A or D within 260 ms to dash. Duel is first to two, 99 seconds per round; draws replay. Waves reset health and boost every fifth rival. Not a faithful Storm port.

After confirming your own empty private destination, run in this folder:
```
gh auth login
gh auth status
git init -b main
git add project.godot export_presets.cfg README.md .gitignore scenes scripts docs
git diff --cached --stat
git commit -m 'First combat prototype'
gh repo create OWNER/REPO --private --source=. --remote=origin --push
```
