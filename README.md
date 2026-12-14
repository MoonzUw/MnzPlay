# MnzPlay

A single-file web gaming and emulation portal (`index.html`) built with vanilla HTML, CSS, and JavaScript, featuring an interactive catalog, 3D physical media cards, main-menu controller support, a Steam-style friends list, chat, and optional Supabase cloud integration.

---

## ✨ Features

* **Catalog & Navigation:** *Games*, *Favorites*, *Recent*, *Friends*, *Achievements*, and *Settings* tabs, with instant search and system filtering (`N64`, `SNES`, `GBA`, `WEB`).
* **3D Physical Media:** Front-and-back card flip view showing game details, launch actions, and custom front/back cover art saved locally in the browser.
* **In-Browser Emulation:** Powered by **EmulatorJS** (`n64`, `snes` and `gba`) with local ROM loading directly inside the player, plus links/shortcuts for external `WEB` titles.
* **Controller & Input Support:** Gamepad API support with D-pad/analog navigation, adjustable deadzone, button shortcuts, and keyboard controls.
* **Friends & Chat:** Friends list grouped by status (*In-Game*, *Online*, *Offline*), live/current game display, profile photo & nickname customization, and cloud-synced chat when signed in.
* **Language Detection:** Automatic initial locale detection with support for `pt-BR`, `en`, and `es`.

---

## 🏗️ Architecture & Backend

* **Frontend:** Self-contained `index.html` (HTML, CSS, and JavaScript with no build step required).
* **Local Storage:** Favorites, recents, settings, custom covers/backs, profile photo, and local session state persist in `localStorage` (loaded ROMs stay in browser memory for the active session only). Friends and chat require a signed-in account.
* **Cloud (Supabase):** Authentication plus three tables:
  * `perfis` – private per user (favorites, recents, friend list).
  * `presenca` – what friends can see (tag, display name, photo, current game, status, last seen).
  * `chat_mensagens` – direct messages, readable only by sender and recipient.

  Friends are linked by user ID and found by their **tag** (e.g. `@moonz`, shown at the top of the Friends tab). Run [`supabase/mnzplay-supabase.sql`](supabase/mnzplay-supabase.sql) once in the Supabase SQL Editor to create the tables, RLS policies and Realtime publication.

---

## 🚀 Hosting

* **GitHub Pages:** Published from the main branch at the repository root (`/`).
* **Cloudflare Pages:** Connected static deployment mirror for redundancy.

---

## ⚠️ ROM Notice

ROMs are **not** included in this repository. Use the **ROM** button inside the player to load your own compatible ROM files (`.z64`, `.n64`, `.v64`, `.sfc`, `.smc`, `.gba`) directly in the browser.

## Support / Ko-fi

If you enjoy **MnzPlay** and want to help keep the portal online, fund cloud sync resources, and support new features, you can buy me a coffee on Ko-fi:

[![Ko-fi](https://img.shields.io/badge/Ko--fi-Support%20MoonzUw-ff5e5b?style=for-the-badge&logo=ko-fi&logoColor=white)](https://ko-fi.com/moonzuw)

Direct link: [https://ko-fi.com/moonzuw](https://ko-fi.com/moonzuw)
