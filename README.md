# Anime.js Agent Skill

Cross-platform agent skill for [Anime.js v4](https://animejs.com/) — works with **OpenCode**, **Codex**, and **Claude Code**.

Follows the [Agent Skills open standard](https://agentskills.io): one `SKILL.md` per skill folder, loaded on demand via progressive disclosure.

## Supported agents

| Agent | User-level path | Project-level path |
|-------|-----------------|-------------------|
| **Claude Code** | `~/.claude/skills/animejs/` | `.claude/skills/animejs/` |
| **Codex** | `~/.codex/skills/animejs/` | `.codex/skills/animejs/` |
| **OpenCode** | `~/.config/opencode/skills/animejs/` | `.opencode/skills/animejs/` |

Codex also reads `~/.agents/skills/animejs/`. OpenCode also discovers `.claude/skills/` and `.agents/skills/` paths automatically.

## Installation

### Option 1: Install script (recommended)

**macOS / Linux:**

```bash
git clone <your-repo-url> animejs-skills
cd animejs-skills
./install.sh
```

**Windows (PowerShell):**

```powershell
git clone <your-repo-url> animejs-skills
cd animejs-skills
.\install.ps1
```

Installs to all three agent paths in one step. No network download — copies from the local repo.

### Option 2: Project-local (team / repo scoped)

Copy this folder into your project:

```bash
# Codex (recommended)
mkdir -p .codex/skills
cp -r /path/to/animejs-skills .codex/skills/animejs

# Or OpenCode / shared agent path
mkdir -p .agents/skills
cp -r /path/to/animejs-skills .agents/skills/animejs

# Or Claude Code only
mkdir -p .claude/skills
cp -r /path/to/animejs-skills .claude/skills/animejs

# Or OpenCode native
mkdir -p .opencode/skills
cp -r /path/to/animejs-skills .opencode/skills/animejs
```

**PowerShell:**

```powershell
Copy-Item -Recurse C:\path\to\animejs-skills .codex\skills\animejs
```

The skill folder must be named `animejs` (matches `name` in frontmatter).

### Option 3: Manual

Copy `SKILL.md` and `references/` into any supported path above.

## Skill structure

```
animejs/                          # folder name must match skill name
├── SKILL.md                      # Core instructions + quick reference
└── references/
    ├── api-reference.md          # Full API parameters
    └── examples.md               # Patterns and recipes
```

## What this skill provides

- Correct Anime.js **v4** imports and API (`animate`, not v3 `anime()`)
- Timelines, stagger, scroll sync, SVG utilities, draggable + spring
- React integration via `createScope` with proper cleanup
- Progressive disclosure: agent reads `references/` only when needed

## Trigger phrases

Activates when you mention:

- `anime.js`, `animejs`
- animate elements, timeline animation, stagger animation
- SVG morphing, motion path, line drawing
- scroll animation, scroll-triggered
- draggable, drag and drop
- spring animation, keyframe animation, FLIP layout

## Quick example

```javascript
import { animate, createTimeline, stagger } from 'animejs';

animate('.item', {
  translateY: [-20, 0],
  opacity: [0, 1],
  delay: stagger(100, { from: 'center' }),
  duration: 600,
  ease: 'outExpo'
});
```

## Agent-specific notes

### Claude Code

- Invoke with `/animejs` or let Claude auto-select from description
- Restart not required — skills reload on file change

### Codex

- Invoke with `$animejs` or `/skills`
- User-level: `~/.codex/skills/animejs/`
- Project-level: `.codex/skills/animejs/` (also scans `.agents/skills/` from CWD up to repo root)

### OpenCode

- Loaded via native `skill` tool: `skill({ name: "animejs" })`
- Permissions configurable in `opencode.json` under `permission.skill`

## Resources

- [Official Documentation](https://animejs.com/documentation)
- [Easing Editor](https://animejs.com/easing-editor)
- [CodePen Examples](https://codepen.io/collection/Poerqa)
- [GitHub Repository](https://github.com/juliangarnier/anime)

## License

MIT