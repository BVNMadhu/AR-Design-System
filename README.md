# AR Design System — Copper Glass Theme

Central design system for all Abhinava Rizel apps.

## Files

| File | Purpose |
|------|---------|
| `ar-theme.css` | The importable CSS — copy this into any new project |
| `ar-design-reference.html` | Visual reference — open in browser to see all components |

## How to use in a new project

### Option A — Copy the file (recommended)
Copy `ar-theme.css` into your new project's `src/` folder, then at the top of your `index.css`:
```css
@import './ar-theme.css';
```

### Option B — Reference by absolute path (local dev only)
```css
@import 'C:/Users/BVNMadhu/Documents/AR AI Projects/ar-design-system/ar-theme.css';
```

### Option C — Vite alias
In `vite.config.js`:
```js
resolve: {
  alias: { '@ar': 'C:/Users/BVNMadhu/Documents/AR AI Projects/ar-design-system' }
}
```
Then in CSS: `@import '@ar/ar-theme.css';`

## Dark mode toggle
Add/remove the `dark` class on `<html>` or `<body>`:
```js
document.documentElement.classList.toggle('dark')
```

## Key classes
- `.glass` — frosted glass card
- `.btn`, `.btn-copper`, `.btn-copper-live` — buttons
- `.tag`, `.tag-copper`, `.tag-green` etc — badges
- `.inp`, `.lbl` — form inputs
- `.navbtn`, `.navbtn.active` — sidebar nav links
- `.ar-bg-light` / `.ar-bg-dark` — mesh gradient backgrounds
- `.grad-copper` — animated copper gradient text
- `.h-display` — display heading style
- `.ar-veil` — hero image overlay
