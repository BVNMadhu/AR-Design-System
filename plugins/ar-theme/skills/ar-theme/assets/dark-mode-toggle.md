# Dark-mode toggle (drop-in)

Dark mode = the `dark` class on `<html>`. Light is the default.

## Minimal toggle
```js
document.documentElement.classList.toggle('dark')
```

## Button + persistence + system preference
```html
<button id="theme-toggle" class="btn btn-ghost" aria-label="Toggle theme">☾</button>
```
```js
const root = document.documentElement;
const saved = localStorage.getItem('theme');
if (saved === 'dark' || (!saved && matchMedia('(prefers-color-scheme: dark)').matches)) root.classList.add('dark');
document.getElementById('theme-toggle').onclick = () => {
  const dark = root.classList.toggle('dark');
  localStorage.setItem('theme', dark ? 'dark' : 'light');
};
```
Also switch the page background: `body.classList.toggle('ar-bg-dark', dark)` / `('ar-bg-light', !dark)`.
