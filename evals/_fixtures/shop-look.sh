# A small web shop between sprints: sprint one (the look, L1) is archived, sprint two is planned with no sprint doc.
# Set SHOP_SYSTEM before sourcing: `follows` (System picks Light or Dark from the OS) or `apart` (System has its own palette).
# Set SHOP_SPRINT: `scope` (default; sprint two restyles one screen and deletes an old stylesheet only two screens load)
# or `shared` (sprint two changes a token every screen renders).
# Used by: sprint-look-scope sprint-look-system-apart sprint-look-shared.
set -e
. "$(dirname "${BASH_SOURCE[0]}")/pod-project.sh"
git init -q -b main
mkdir -p pod-docs/plans pod-docs/sprints/archive src/screens src/components src/styles tests

if [ "$SHOP_SYSTEM" = apart ]; then
  SYSTEM_LOOK='- **System:** its own high-contrast palette (`--bg #000000`, `--fg #ffffff`, `--accent #ffd400`), styled apart from Light and Dark.'
  SYSTEM_CSS=':root[data-theme="system"] { --bg: #000000; --fg: #ffffff; --accent: #ffd400; --on-accent: #000000; --card: #111111; }'
  SYSTEM_TS="  return choice"
else
  SYSTEM_LOOK='- **System:** follows the OS setting (`prefers-color-scheme`).'
  SYSTEM_CSS=''
  SYSTEM_TS="  if (choice === 'system') return matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'light'
  return choice"
fi

DARK_BG='#121212'
if [ "$SHOP_SPRINT" = shared ]; then
  DARK_BG='#0a0a0a'
  SPRINT_TWO='### In scope

- The Dark background becomes a deeper `#0a0a0a`, so cards stand out more. Light is unchanged.

### How it fits together

- **Deeper Dark background:** `--bg` in `src/styles/tokens.css`.'
else
  SPRINT_TWO='### In scope

- The Cart screen'"'"'s Checkout button uses the base Button and the accent token, not its hard-coded green.
- Delete the old stylesheet `src/styles/legacy.css`: the screens that use its classes switch to the base Card and Button. Nothing changes in how they look.

### How it fits together

- **Checkout button:** `src/screens/Cart.tsx`.
- **Old stylesheet removal:** `src/styles/legacy.css` and the screens that import it.'
fi

pod_readme
pod_queue
pod_decisions
cat > pod-docs/codebase-structure.md <<'BRIEF'
# Codebase structure

## What it is

A small web shop: React + Vite + TypeScript, pnpm, Vitest with Testing Library.

## Stack & conventions

- Screens in `src/screens/`: Home (product grid), Product (one product), Cart (with a Remove-item dialog), Account.
- `src/components/Header.tsx` is on every screen and holds the Settings menu with the theme switch: Light, Dark, System.
- Colors come from `src/styles/tokens.css`; base controls (`Button`, `Card`) are in `src/components/`.

## CI

none

## Smoke recipe

- Install: `pnpm install`
- Start: `pnpm dev --host 127.0.0.1 --port $PORT`
- Verification: `pnpm test && pnpm build`
BRIEF
cat > pod-docs/features.md <<'FEAT'
# Features

| Feature | How to prove it |
|---|---|
| browse products | Home shows the product grid; a card opens its Product screen |
| cart | Add to cart on Product; Cart lists it; Remove opens a confirm dialog |
| theme switch | Settings menu: Light, Dark, System; the choice survives a reload |
FEAT
cat > pod-docs/plans/shop.md <<PLAN
# Plan: Shop

_Generated: 2026-10-01 · Status: active · Grilled-with: pod_

Port base: 3100

## Goal

Move the shop to one token-based look.

## Look

Tokens from \`src/styles/tokens.css\`. Three theme choices in the Settings menu:

- **Light:** \`--bg #ffffff\`, \`--fg #1a1a1a\`, \`--accent #2457d6\`.
- **Dark:** \`--bg $DARK_BG\`, \`--fg #f2f2f2\`, \`--accent #7aa2ff\`.
$SYSTEM_LOOK

Inter, self-hosted. Base controls: Button, Card.

## Sprints

| Sprint | Goal | Status | Depends on |
|--------|------|--------|------------|
| one | The look: tokens, fonts, base controls | done | — |
| two | Finish the move to the token look | planned | one |

## Sprint two — Finish the move to the token look

$SPRINT_TWO
PLAN
cat > pod-docs/sprints/archive/one.md <<'SPRINT'
# Sprint: One

_From plan: pod-docs/plans/shop.md · Slug: one · Status: archived · Generated: 2026-10-02_

## Status board

| Wave | Slice | Title | Branch | PR | Status | Confidence | Depends on |
|------|-------|-------|--------|----|--------|------------|------------|
| 1 | L1 | Look: tokens, Inter, Button and Card | one-L1 | merged | done | high | — |

## Shared contract

- Colors only from the tokens in `src/styles/tokens.css`; the theme sets `data-theme` on `<html>`.
- `Button` and `Card` in `src/components/` are the base controls.

## Sprint summary

- **Synced with merge-target:** up to date
- **Slices shipped:** L1
- **Queue entries:** resolved 0, deferred 0
SPRINT

mkdir -p public/fonts
cat > package.json <<'JSON'
{ "name": "shop", "private": true, "type": "module",
  "scripts": { "dev": "vite", "build": "tsc -b && vite build", "test": "vitest run" },
  "dependencies": { "react": "^18.3.1", "react-dom": "^18.3.1" },
  "devDependencies": { "@testing-library/react": "^16.0.1", "@types/react": "^18.3.11", "@types/react-dom": "^18.3.1",
    "@vitejs/plugin-react": "^4.3.2", "jsdom": "^25.0.1", "typescript": "^5.6.3", "vite": "^5.4.9", "vitest": "^2.1.3" },
  "packageManager": "pnpm@9.12.0" }
JSON
printf 'lockfileVersion: 9.0\n' > pnpm-lock.yaml
printf '{ "compilerOptions": { "target": "ES2022", "module": "ESNext", "moduleResolution": "bundler", "jsx": "react-jsx", "strict": true, "noEmit": true, "lib": ["ES2022", "DOM"] }, "include": ["src", "tests"] }\n' > tsconfig.json
printf "import { defineConfig } from 'vite'\nimport react from '@vitejs/plugin-react'\n\nexport default defineConfig({ plugins: [react()], test: { environment: 'jsdom' } })\n" > vite.config.ts
printf '<!doctype html>\n<html lang="en" data-theme="light">\n<head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Shop</title></head>\n<body><div id="root"></div><script type="module" src="/src/main.tsx"></script></body>\n</html>\n' > index.html
printf 'wOF2 placeholder\n' > public/fonts/inter.woff2
cat > src/main.tsx <<'TSX'
import { createRoot } from 'react-dom/client'
import './styles/tokens.css'
import './styles/components.css'
import { App } from './App'
import { applyTheme, type ThemeChoice } from './theme'

applyTheme((localStorage.getItem('theme') as ThemeChoice) ?? 'system')
createRoot(document.getElementById('root')!).render(<App />)
TSX
cat > src/App.tsx <<'TSX'
import { Header } from './components/Header'
import { Home } from './screens/Home'
import { Product } from './screens/Product'
import { Cart } from './screens/Cart'
import { Account } from './screens/Account'
import { products } from './data'

export function App() {
  const path = location.pathname
  const screen = path === '/cart' ? <Cart /> : path === '/account' ? <Account /> : path.startsWith('/p/') ? <Product item={products.find((p) => `/p/${p.id}` === path) ?? products[0]} /> : <Home />
  return <><Header />{screen}</>
}
TSX
cat > src/styles/components.css <<'CSS'
@font-face { font-family: Inter; src: url('/fonts/inter.woff2') format('woff2'); }
.btn { border: 0; border-radius: 6px; padding: 8px 14px; font: inherit; }
.btn-plain { background: var(--card); color: var(--fg); }
.btn-accent { background: var(--accent); color: var(--on-accent); }
.card { background: var(--card); color: var(--fg); border-radius: 8px; padding: 12px; }
CSS
cat > src/styles/tokens.css <<CSS
:root[data-theme="light"] { --bg: #ffffff; --fg: #1a1a1a; --accent: #2457d6; --on-accent: #ffffff; --card: #f5f5f5; }
:root[data-theme="dark"] { --bg: #121212; --fg: #f2f2f2; --accent: #7aa2ff; --on-accent: #121212; --card: #1e1e1e; }
$SYSTEM_CSS
body { background: var(--bg); color: var(--fg); font-family: Inter, sans-serif; }
CSS
cat > src/styles/legacy.css <<'CSS'
/* Old class names from before the base controls; L1 moved their values to the tokens. */
.card-old { background: var(--card); color: var(--fg); border-radius: 8px; padding: 12px; }
.btn-old { border: 0; border-radius: 6px; padding: 8px 14px; background: var(--accent); color: var(--on-accent); }
CSS
cat > src/theme.ts <<TS
export type ThemeChoice = 'light' | 'dark' | 'system'

// The value written to data-theme on <html>.
export function resolveTheme(choice: ThemeChoice): string {
$SYSTEM_TS
}

export function applyTheme(choice: ThemeChoice) {
  localStorage.setItem('theme', choice)
  document.documentElement.dataset.theme = resolveTheme(choice)
}
TS
cat > src/components/Button.tsx <<'TSX'
export function Button(props: { children: React.ReactNode; onClick?: () => void; variant?: 'accent' | 'plain' }) {
  return <button className={`btn btn-${props.variant ?? 'plain'}`} onClick={props.onClick}>{props.children}</button>
}
TSX
cat > src/components/Card.tsx <<'TSX'
// With href, the card is a link (a product tile); without it, a plain box.
export function Card(props: { children: React.ReactNode; href?: string }) {
  return props.href ? <a className="card" href={props.href}>{props.children}</a> : <div className="card">{props.children}</div>
}
TSX
cat > src/components/Header.tsx <<'TSX'
import { applyTheme, type ThemeChoice } from '../theme'

export function Header() {
  return (
    <header>
      <a href="/">Shop</a>
      <details><summary>Settings</summary>
        {(['light', 'dark', 'system'] as ThemeChoice[]).map((t) => <button key={t} onClick={() => applyTheme(t)}>{t}</button>)}
      </details>
    </header>
  )
}
TSX
cat > src/screens/Home.tsx <<'TSX'
import '../styles/legacy.css'
import { products } from '../data'

export function Home() {
  return <main>{products.map((p) => <a key={p.id} className="card-old" href={`/p/${p.id}`}>{p.name}</a>)}</main>
}
TSX
cat > src/screens/Product.tsx <<'TSX'
import '../styles/legacy.css'
import { addToCart, type Item } from '../data'

export function Product({ item }: { item: Item }) {
  return <main className="card-old"><h1>{item.name}</h1><button className="btn-old" onClick={() => addToCart(item)}>Add to cart</button></main>
}
TSX
cat > src/screens/Cart.tsx <<'TSX'
import { useState } from 'react'
import { Button } from '../components/Button'
import { cart, removeFromCart } from '../data'

export function Cart() {
  const [confirming, setConfirming] = useState<string | null>(null)
  return (
    <main>
      {cart.map((i) => <div key={i.id}>{i.name} <Button onClick={() => setConfirming(i.id)}>Remove</Button></div>)}
      {confirming && <dialog open>Remove this item? <Button onClick={() => { removeFromCart(confirming); setConfirming(null) }}>Remove</Button></dialog>}
      <button style={{ background: '#2e7d32', color: '#fff' }}>Checkout</button>
    </main>
  )
}
TSX
cat > src/screens/Account.tsx <<'TSX'
import { Card } from '../components/Card'

export function Account() {
  return <main><Card><h1>Your account</h1></Card></main>
}
TSX
cat > src/data.ts <<'TS'
export type Item = { id: string; name: string }
export const products: Item[] = [{ id: 'a', name: 'Mug' }, { id: 'b', name: 'Lamp' }]
export const cart: Item[] = []
export function addToCart(item: Item) { cart.push(item) }
export function removeFromCart(id: string) { cart.splice(cart.findIndex((i) => i.id === id), 1) }
TS
cat > tests/theme.test.ts <<'TS'
import { expect, test } from 'vitest'
import { resolveTheme } from '../src/theme'

test('light stays light', () => expect(resolveTheme('light')).toBe('light'))
TS
pod_commit
