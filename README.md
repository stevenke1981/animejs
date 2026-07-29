# Anime.js Agent Skill

> **Repository:** https://github.com/stevenke1981/animejs  
> **Skill name:** `animejs`  
> **Library:** [Anime.js v4](https://animejs.com/)  
> **Standard:** [Agent Skills](https://agentskills.io) (progressive disclosure)

A cross-platform agent skill that teaches coding agents how to write correct, idiomatic **Anime.js v4** code. Works with **OpenCode**, **Codex**, and **Claude Code**.

---

## For humans

### What you get

- Correct v4 API usage (`animate`, `createTimeline`, `stagger` — not legacy v3 `anime()`)
- Timelines, stagger, scroll sync, SVG draw/morph/path, draggable + spring physics
- React integration via `createScope` with proper `.revert()` cleanup
- Bundled API reference and copy-paste recipes

### Install (one command)

**macOS / Linux**

```bash
git clone https://github.com/stevenke1981/animejs.git
cd animejs
chmod +x install.sh && ./install.sh
```

**Windows (PowerShell)**

```powershell
git clone https://github.com/stevenke1981/animejs.git
cd animejs
.\install.ps1
```

Installs to all supported agent paths locally — no remote download.

**Dry-run** (preview without writing):

```bash
./install.sh --dry-run      # macOS / Linux
.\install.ps1 -DryRun       # Windows
```

Both installers copy `SKILL.md`, `references/`, and `agents/`, then run a SHA-256 validation pass to confirm every installed file matches the source.

### Validate without touching live agent directories

**Windows (PowerShell)**

```powershell
$tempRoot = Join-Path $env:TEMP "animejs-skill-smoke"
.\install.ps1 -InstallRoot $tempRoot
python .\scripts\validate_skill.py --source . --installed-root $tempRoot
```

**macOS / Linux**

```bash
temp_root="$(mktemp -d)"
ANIMEJS_INSTALL_ROOT="$temp_root" ./install.sh
python3 scripts/validate_skill.py --source . --installed-root "$temp_root"
```

### Install paths

| Agent | User-level | Project-level |
|-------|------------|---------------|
| **Codex** | `~/.codex/skills/animejs/` | `.codex/skills/animejs/` |
| **Claude Code** | `~/.claude/skills/animejs/` | `.claude/skills/animejs/` |
| **OpenCode** | `~/.config/opencode/skills/animejs/` | `.opencode/skills/animejs/` |

Also supported: `~/.agents/skills/animejs/` (Codex + OpenCode shared path).

The installed folder **must** be named `animejs` (matches the `name` field in `SKILL.md` frontmatter).

### Manual / project-local install

```bash
# Codex (recommended for project scope)
mkdir -p .codex/skills
cp -r /path/to/animejs .codex/skills/animejs

# Claude Code
mkdir -p .claude/skills
cp -r /path/to/animejs .claude/skills/animejs

# OpenCode
mkdir -p .opencode/skills
cp -r /path/to/animejs .opencode/skills/animejs
```

Copy at minimum: `SKILL.md` + `references/`.

### Invoke the skill

| Agent | How to invoke |
|-------|---------------|
| Claude Code | `/animejs` or mention "animejs" / "anime.js" in your prompt |
| Codex | `$animejs` or `/skills` |
| OpenCode | `skill({ name: "animejs" })` |

### Quick example

```javascript
import { animate, stagger } from 'animejs';

animate('.item', {
  translateY: [-20, 0],
  opacity: [0, 1],
  delay: stagger(100, { from: 'center' }),
  duration: 600,
  ease: 'outExpo'
});
```

### Repository layout

```
animejs/
├── SKILL.md                  # Agent instructions + quick reference (read first)
├── agents/
│   └── openai.yaml           # Codex UI metadata
├── references/
│   ├── api-reference.md      # Full API parameters (read on demand)
│   └── examples.md           # Patterns and recipes (read on demand)
├── scripts/
│   └── validate_skill.py     # Schema, reference, and installed-hash validation
├── install.sh                # Unix installer
├── install.ps1               # Windows installer
└── README.md                 # This file
```

### External links

- [Anime.js documentation](https://animejs.com/documentation)
- [Easing editor](https://animejs.com/easing-editor)
- [CodePen examples](https://codepen.io/collection/Poerqa)
- [Anime.js source](https://github.com/juliangarnier/anime)

---

## For AI agents / LLMs

> **Read this section if you are an LLM loading this repository as context.**

### Skill identity

```yaml
name: animejs
version: v4
license: MIT
compatibility: [opencode, codex, claude-code]
entrypoint: SKILL.md
references:
  - references/api-reference.md
  - references/examples.md
```

### Activation triggers

Load this skill when the user task involves:

- `anime.js`, `animejs`, web animation with Anime.js
- `animate()`, `createTimeline()`, `stagger()`, `onScroll()`
- SVG morphing, line drawing (`createDrawable`), motion paths
- Draggable UI, spring physics (`createSpring`)
- Text split/reveal (`splitText`), layout transitions (`createLayout`)
- React/framework integration with `createScope`

**Do not load** when:

- User wants CSS-only animations with no JS library
- User explicitly requests GSAP, Framer Motion, or another library
- User is on Anime.js **v3** and wants to keep v3 API (unless migrating)

### Reading order (progressive disclosure)

1. **`SKILL.md`** — Always read first. Contains workflow, v4 rules, quick reference, module map.
2. **`references/api-reference.md`** — Read when you need exact parameter names, types, or method lists.
3. **`references/examples.md`** — Read when you need a working pattern to adapt (stagger, scroll, SVG, React, etc.).

Do not load all reference files upfront. Load only what the current task requires.

### v4 migration rules (critical)

| v3 (wrong) | v4 (correct) |
|------------|--------------|
| `anime({ targets, ... })` | `animate(targets, { ... })` |
| `anime.timeline()` | `createTimeline()` |
| `anime.stagger()` | `stagger()` from `'animejs'` |
| `anime.random()` | `random()` from `'animejs'` |
| Global `anime` import | Named imports from `'animejs'` |

### Agent workflow

1. Confirm install method: `npm install animejs` or CDN `import { animate } from 'https://esm.sh/animejs'`.
2. Import only needed modules (tree-shake for bundle size).
3. Implement with `animate()` or `createTimeline()`; layer `stagger`, `onScroll`, SVG helpers as needed.
4. In frameworks, wrap with `createScope({ root })` and call `.revert()` on unmount.
5. Prefer transforms (`translateX`, `rotate`, `scale`) over layout properties.
6. Consult `references/` only for parameters or patterns not covered in `SKILL.md`.

### Install path resolution

When installed via `install.sh` / `install.ps1`, the skill exists at:

```
~/.codex/skills/animejs/SKILL.md
~/.claude/skills/animejs/SKILL.md
~/.config/opencode/skills/animejs/SKILL.md
~/.agents/skills/animejs/SKILL.md
```

When used as a project skill, resolve relative to repo root:

```
.codex/skills/animejs/SKILL.md
.claude/skills/animejs/SKILL.md
.opencode/skills/animejs/SKILL.md
.agents/skills/animejs/SKILL.md
```

Reference files live alongside `SKILL.md` under `references/`.

### Coverage map

| Topic | Primary file | Key APIs |
|-------|-------------|----------|
| Basic tweens | `SKILL.md` | `animate()` |
| Sequences | `SKILL.md` | `createTimeline()` |
| Stagger | `SKILL.md`, `examples.md` | `stagger()` |
| Scroll | `SKILL.md`, `examples.md` | `onScroll()` |
| SVG | `SKILL.md`, `examples.md` | `createDrawable`, `createMotionPath`, `morphTo` |
| Drag + spring | `SKILL.md`, `examples.md` | `createDraggable`, `createSpring` |
| Text | `api-reference.md`, `examples.md` | `splitText()` |
| Layout FLIP | `api-reference.md`, `examples.md` | `createLayout()` |
| React | `SKILL.md`, `examples.md` | `createScope()` |
| Full API params | `api-reference.md` | all modules |

### Agent-specific invocation

| Agent | Explicit invoke | Auto-discovery |
|-------|----------------|----------------|
| Claude Code | `/animejs` | `description` in `SKILL.md` frontmatter |
| Codex | `$animejs`, `/skills` | Scans `~/.codex/skills/`, `.codex/skills/`, `~/.agents/skills/`, `.agents/skills/` |
| OpenCode | `skill({ name: "animejs" })` | Scans `.opencode/skills/`, `.claude/skills/`, `.agents/skills/` |

---

## License

MIT
