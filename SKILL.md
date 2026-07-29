---
name: animejs
description: >
  Anime.js v4 web animation expert. Use when implementing animate(), timelines, stagger,
  scroll-triggered motion, SVG morphing/drawing, draggable UI, spring physics, text split
  effects, layout transitions, or React integration with animejs. Triggers on: anime.js,
  animejs, animate elements, timeline animation, stagger animation, SVG morphing, motion path,
  scroll animation, draggable, spring animation, keyframe animation, FLIP layout.
---

# Anime.js v4

Lightweight JavaScript animation library for CSS properties, SVG, DOM attributes, and JS objects.

## When to use this skill

Use when the user asks for web animations with Anime.js v4 (not CSS-only or GSAP unless they ask otherwise).

**Use for:** basic tweens, timelines, stagger, scroll sync, SVG draw/morph/path, drag + spring release, text reveal, layout enter/exit, React `createScope`.

**Do not use for:** Anime.js v3 API (`anime({...})` global) — v4 uses named imports (`animate`, `createTimeline`, etc.).

## Workflow

1. Confirm v4 imports and install method (`npm install animejs` or CDN).
2. Pick the smallest module set (tree-shake unused features).
3. Implement with `animate()` or `createTimeline()`; add `stagger`, `onScroll`, or SVG helpers only when needed.
4. In React/Vue/Svelte, scope animations with `createScope` and call `.revert()` on cleanup.
5. For parameter details or recipes, read bundled references (progressive disclosure):
   - `references/api-reference.md` — full API parameters
   - `references/examples.md` — copy-paste patterns

## v4 rules (common mistakes)

- Import named exports: `import { animate, createTimeline, stagger } from 'animejs'`
- v3 `anime({ targets, ... })` → v4 `animate(targets, { ... })`
- v3 `anime.timeline()` → v4 `createTimeline()`
- v3 `anime.stagger()` → v4 `stagger()` from `'animejs'`
- v3 `anime.random()` → v4 `random()` from `'animejs'`
- Timeline offsets: `'<'` with previous, `'+=200'` / `'-=200'` for relative ms, labels for named positions
- Always `.revert()` or `.cancel()` scoped animations on component unmount / route change
- Prefer transform props (`translateX`, `rotate`, `scale`) over layout props when possible

## Installation

```bash
npm install animejs
```

```javascript
// ESM (full)
import { animate, createTimeline, stagger, createDraggable, onScroll, createScope } from 'animejs';

// Tree-shake (standalone modules)
import { animate } from 'animejs/animation';
import { createTimeline } from 'animejs/timeline';

// CDN
import { animate } from 'https://esm.sh/animejs';
```

## Quick reference

### Basic animation

```javascript
import { animate } from 'animejs';

animate('.element', {
  translateX: 250,
  rotate: '1turn',
  duration: 800,
  ease: 'outExpo'
});
```

### Timeline

```javascript
import { createTimeline } from 'animejs';

const tl = createTimeline({ defaults: { duration: 500 } });
tl.add('.box1', { x: 100 })
  .add('.box2', { x: 100 }, '<')
  .add('.box3', { x: 100 }, '-=200');
```

### Stagger

```javascript
import { animate, stagger } from 'animejs';

animate('.item', {
  translateY: [-20, 0],
  opacity: [0, 1],
  delay: stagger(100, { from: 'center' }),
  duration: 600
});
```

### Scroll-linked

```javascript
import { animate, onScroll } from 'animejs';

animate('.element', {
  translateX: [0, 500],
  autoplay: onScroll({ target: '.element', sync: true })
});
```

### SVG line draw

```javascript
import { animate, createDrawable } from 'animejs';

animate(createDrawable('path'), {
  draw: ['0 0', '0 1'],
  duration: 2000,
  ease: 'inOutQuad'
});
```

### Draggable + spring

```javascript
import { createDraggable, createSpring } from 'animejs';

createDraggable('.draggable', {
  container: '.container',
  releaseEase: createSpring({ stiffness: 200, damping: 20 })
});
```

### Function-based values

```javascript
import { animate, random } from 'animejs';

animate('.element', {
  translateX: (el, i) => i * 50,
  rotate: () => random(-180, 180),
  delay: (el, i) => i * 100
});
```

### Keyframes

```javascript
animate('.element', {
  translateX: [
    { to: 100, duration: 500 },
    { to: 0, duration: 500, delay: 200 }
  ],
  rotate: ['0turn', '1turn', '0turn']
});
```

### React (`createScope`)

```jsx
import { useRef, useEffect } from 'react';
import { animate, createScope } from 'animejs';

function AnimatedComponent() {
  const root = useRef(null);
  const scope = useRef(null);

  useEffect(() => {
    scope.current = createScope({ root: root.current }).add(() => {
      animate('.box', { rotate: 360 });
    });
    return () => scope.current?.revert();
  }, []);

  return (
    <div ref={root}>
      <div className="box" />
    </div>
  );
}
```

## Module map

| Need | Import |
|------|--------|
| Single tween | `animate` from `animejs/animation` |
| Sequence | `createTimeline` from `animejs/timeline` |
| Delay spread | `stagger` from `animejs` |
| Scroll trigger | `onScroll` from `animejs` |
| Drag UI | `createDraggable`, `createSpring` |
| SVG | `createDrawable`, `createMotionPath`, `morphTo` |
| Text split | `splitText` |
| Layout FLIP | `createLayout` |
| Framework scope | `createScope` |
| Reactive props | `createAnimatable` |

## Bundle guidance

- With a modern bundler, import named exports from `animejs` and let tree shaking remove unused modules.
- Without effective tree shaking, import only the needed subpaths, such as `animejs/animation`, `animejs/timeline`, `animejs/draggable`, `animejs/layout`, `animejs/scope`, `animejs/svg`, or `animejs/text`.
- Measure the production bundle in the target application instead of relying on fixed size estimates, which vary by Anime.js version and build tooling.

## External links

- Docs: https://animejs.com/documentation
- Easing editor: https://animejs.com/easing-editor
- Examples: https://codepen.io/collection/Poerqa
- Source: https://github.com/juliangarnier/anime
