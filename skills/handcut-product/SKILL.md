---
name: handcut-product
description: >-
  End-to-end brand, website, packaging, and GitHub discoverability playbook for
  Handcut (handcut-sh) open-source desktop tools (Shinku, Tenon, and future
  products). Use this skill whenever onboarding a new repo to handcut-sh,
  building or updating a product website with @handcut/site-kit, adding a
  product to the Handcut portal (handcut-sh.github.io), publishing Homebrew
  casks (handcut-sh/homebrew-tap) or Scoop manifests (handcut-sh/scoop-bucket),
  configuring GitHub topics/labels/templates/release notes, encoding demo
  videos, or generating a 1280x640 Open Graph social preview card — even if
  the user just says "yeni ürünü yayına hazırla", "discoverability artır",
  "site kur", "brew/scoop ekle", or "markaya taşı".
---

# Handcut Product Pipeline

All public desktop tools built under **[Handcut](https://github.com/handcut-sh)** share one brand language, one website design system, and one package distribution pipeline so every new product ships looking cohesive from day one.

> **Language rule:** All public repository code, comments, commit messages, docs, and asset names under `handcut-sh` must be in **English** (never Turkish).

## Ecosystem Map

| Repository | Role | Live URL |
|---|---|---|
| `handcut-sh/brand` | Canonical logos (original + monochrome SVGs/PNGs), `tokens.json`, product icons, brand guide | — |
| `handcut-sh/site-kit` | Shared Astro + Tailwind v4 design system, Bayer 8×8 dither engine, components, and central `products.ts` catalog | — |
| `handcut-sh/handcut-sh.github.io` | Handcut brand portal (reads `products.ts` from `site-kit`) | `https://handcut-sh.github.io/` |
| `handcut-sh/homebrew-tap` | Shared macOS Homebrew casks (`brew install --cask handcut-sh/tap/<id>`) | — |
| `handcut-sh/scoop-bucket` | Shared Windows Scoop manifests (`scoop install handcut/<id>`) | — |
| `handcut-sh/.github` | Org-wide reusable GitHub Actions (`update-homebrew.yml`, `update-scoop.yml`) and this skill (`skills/handcut-product/`) | — |
| `handcut-sh/<product>` | Product repo (owns its own code, `site/`, screenshots/demos, and GitHub Pages at `/<product>/`) | `https://handcut-sh.github.io/<product>/` |

---

## Step-by-Step Playbook for a New or Existing Product

Use whichever sections apply to the user's request. Read [references/templates.md](references/templates.md) when you need exact YAML/Ruby/JSON templates.

### 1. Repository Ownership & Naming Conventions

- Transfer or create the repo under **`handcut-sh/<product>`** (`gh api -X POST repos/<old>/<product>/transfer -f new_owner=handcut-sh`).
- Update local git remote: `git remote set-url origin git@github.com:handcut-sh/<product>.git`.
- Platform packaging identifiers:
  - **macOS `CFBundleIdentifier`**: `io.github.handcut-sh.<product>` *(until a custom domain is attached)*
  - **Windows installer**: `AppPublisher=Handcut`, `AppPublisherURL=https://github.com/handcut-sh/<product>`
  - **Linux `.deb` / `.rpm`**: `Maintainer: Handcut <denizguzel@users.noreply.github.com>`, `Homepage: https://github.com/handcut-sh/<product>`
  - Update any auto-updater URLs and release scripts pointing to the old owner, then run tests.

### 2. GitHub Discoverability & Community Standards

1. **Repo metadata** via `gh repo edit handcut-sh/<product>`:
   - **Description** (~120–160 chars): lead with what it is, platforms (`Windows, macOS, Linux, WSL`), and its single sharpest differentiator.
   - **Homepage**: `https://handcut-sh.github.io/<product>/`
   - **Topics** (use up to 20 high-intent, honest tags — never tag a language the repo isn't written in; always include `cross-platform`, `desktop-app`, `developer-tools`, `windows`, `macos`, `linux`, `wsl` where applicable).
   - **Features**: `--enable-discussions=true --enable-wiki=false` (avoid empty Wiki tabs).
2. **Labels**: Keep the 10 GitHub defaults and add platform + domain labels (`windows`, `macos`, `linux`, `wsl`, `performance`, `ui`, `packaging`, plus product-specific ones like `safety` or `app-rule`). See [references/templates.md](references/templates.md).
3. **Community files**:
   - `.github/ISSUE_TEMPLATE/` (`bug-report.yml`, `feature-request.yml`, product-specific forms, `config.yml` linking to Discussions)
   - `.github/PULL_REQUEST_TEMPLATE.md`
   - `LICENSE`: every Handcut repo is **MIT** with the same text (`Copyright (c) <year> Handcut`), except `brand`, whose logos stay unlicensed. Keep the README, site, package metadata and `site-kit`'s `src/lib/products.ts` in line with it.
   - `SECURITY.md` pointing to `https://github.com/handcut-sh/<product>/security/advisories/new`
   - `.github/release.yml` for categorized release notes
4. **README.md**:
   - Include natural search keywords (e.g. "disk usage analyzer", "Git client", "treemap") without losing the author's crisp voice.
   - Link the website, latest release, Homebrew + Scoop install snippets, and a short `## More from Handcut` section linking sibling products.
   - **Note on Blood repos**: Do not add `.gitattributes` `linguist-detectable=false` hacks for Blood projects; the author prefers waiting for native Linguist support.

### 3. Product Website (`<product>/site/` on `@handcut/site-kit`)

Every Handcut site uses the same architectural frame (ruled `.page`, `+` registration crosshairs, Geist + Geist Mono, numbered `01 / KICKER` sections, Bayer 8×8 dither canvas, adaptive light/dark) and differentiates solely by **three ink tokens + its geometric dither mark**:

1. Pick a distinct signature ink color not used by existing products (`Tenon` = teal `#0f7a6f`, `Shinku` = crimson `#b81128`), and record it in **`handcut-sh/brand`** (`tokens.json`, `README.md`, and `products/<id>/` icons — always include original and monochrome ink variants when adding brand marks).
2. Add the product to **`handcut-sh/site-kit`** in `src/lib/products.ts` (and add its geometric dither mark to `src/scripts/dither.ts`), commit, and push `main`.
   - Adding it to `products.ts` automatically surfaces it on the Handcut portal (`handcut-sh.github.io`) and in sibling product footers once they update their lockfile.
3. In `<product>/site/`:
   - Depend on `"@handcut/site-kit": "github:handcut-sh/site-kit#main"`, `astro`, `tailwindcss`, `@tailwindcss/vite`.
   - **Critical Tailwind v4 detail**: In `site/src/styles/global.css`, ALWAYS include:
     ```css
     @import "@handcut/site-kit/styles/base.css";
     @source "../../node_modules/@handcut/site-kit/src";
     ```
     Without `@source`, Tailwind v4 ignores utility classes inside `node_modules/@handcut/site-kit/src`.
   - Override only `--primary`, `--primary-foreground`, `--link`, `--dither` in `:root` and `@media (prefers-color-scheme: dark)`.
   - Use `@handcut/site-kit/components/{Header,Footer,Section,Download,Icon,Crop}.astro` and call `initDither()` + `initDownload({ repoSlug, files })`.
   - Set `base: "/<product>"` in `astro.config.mjs`.
   - Add `.github/workflows/pages.yml` (Bun + `actions/deploy-pages@v5`) and enable Pages in workflow mode:
     `gh api -X POST repos/handcut-sh/<product>/pages -f build_type=workflow`.
4. Trigger a rebuild of `handcut-sh/handcut-sh.github.io` after bumping `bun.lock` there so the portal shows the new product card.

### 4. Demo Videos & 1280×640 Social Preview

- **Demo videos**: Use the Handcut standard (`public/media/<id>-demo.{webm,mp4}` + `*-poster.jpg`, muted autoplay loop with `prefers-reduced-motion` fallback). Encode any raw capture with the bundled `scripts/encode-demo.sh` inside this skill directory:
  ```sh
  bash <skill-dir>/scripts/encode-demo.sh input.mp4 site/public/media/<id>-demo
  ```
- **1280×640 Social Preview (Open Graph)**: Every Handcut repo (and the portal) uses the cross-platform **`handcut-social`** CLI bundled in `@handcut/site-kit` (`@resvg/resvg-js` + bundled Geist TTFs — works identically on Linux, macOS, Windows, and CI with zero PowerShell or browser dependencies).
  1. Add `site/social.json` (see `references/templates.md`) with `"mode": "product"` (or `"portal"`), product accent colors, icon path, and screenshot path.
  2. Add `"social": "bunx handcut-social --config social.json --out ../docs/social-preview.png"` to `site/package.json`.
  3. Run `cd site && bun run social` whenever screenshots or logos change, then visually inspect `docs/social-preview.png` with `read_file`. Remind the user to upload it in **Repo Settings → Social preview** (GitHub has no API for it).
- **Unified media refresh contract (`refresh-media.sh` + `bun run media` + CI `media.yml`)**: Every Handcut product exposes the same 4-step pipeline locally via `cd site && bun run media` (wired to `tools/pictures/refresh-media.sh` or `scripts/refresh-media.sh`, supporting `--skip-shots`), AND automates all of it in CI via `.github/workflows/media.yml` calling `handcut-sh/.github/.github/workflows/refresh-media.yml@main` (with `permissions: { contents: write, actions: write }`), plus `bun run social` before `bun run build` in `pages.yml`:
  1. Regenerate app icons (`.png`, `.ico`, `-dev.ico`, `.icns` with macOS rounded-square tile).
  2. Recapture deterministic app screenshots. In CI a job on `windows-2025` does it before `refresh-media.yml` runs (which gets `--skip-shots`): `media.yml` starts once CI passed on master (`workflow_run`), stops when the window's sources did not change, sets the display to 1920x1080 at 125% with `handcut-sh/.github/actions/display`, and passes the pictures on as an artifact (`pictures:`) whose files have their paths in the repo. Pictures that differ by fewer than 200 pixels are not committed. Shinku uses the exe that CI built; Tenon records in the runner's WSL2 (`scripts/ci/pictures.sh`), and its videos only for a new minor version. Alt texts must not name numbers that a new picture can change.
  3. Regenerate `social-preview.png` via `cd site && bun run social`.
  4. Copy assets and verify `cd site && bun run build`.

### 5. Package Managers (Homebrew & Scoop)

Once a GitHub Release with `SHA256SUMS` exists:
1. Fetch exact SHA256 hashes from the release (`gh release view v<ver> -R handcut-sh/<product>`).
2. Add `Casks/<product>.rb` to **`handcut-sh/homebrew-tap`** (macOS `.dmg` + `livecheck` + `binary` shim + unsigned `caveats` if not notarized).
3. Add `bucket/<product>.json` to **`handcut-sh/scoop-bucket`** (Windows portable `.zip` or `.exe#/<bin>.exe` + `bin` + `shortcuts` + `checkver` + `autoupdate`).
4. Update both repos' `README.md` tables.
5. For automated updates on future releases, call `handcut-sh/.github/.github/workflows/update-homebrew.yml@main` and `update-scoop.yml@main` from the product's release workflow.


### 5b. Standardized Release & Packaging Pipeline

All Handcut repos follow one shared release contract (hosted in **`handcut-sh/.github`**) with **zero backward-compatibility URLs** to personal accounts (`denizguzel`):

- **Release download URLs**: Always `https://github.com/handcut-sh/<product>/releases/...` in source code, in-app updaters, tests, installers, and packaging metadata (`Maintainer: Handcut <handcut-sh@users.noreply.github.com>`).
- **Windows Inno Setup (`.iss`)**: Follow `handcut-sh/.github/templates/handcut-windows.iss` (per-user `{userpf}\<AppName>`, `PrivilegesRequired=lowest`, `UsePreviousPrivileges=no`, `AppPublisher=Handcut`, `AppPublisherURL`/`AppSupportURL`/`AppUpdatesURL`, `Compression=lzma2`, `CloseApplications=yes`, English + Turkish languages, `[UninstallDelete]` for updater `.old`/`.new`/`.update-old`/`.update`, and `taskkill` on uninstall).
- **Reusable release workflows**: Use `handcut-sh/.github/.github/workflows/publish-release.yml@main`, `update-homebrew.yml@main`, and `update-scoop.yml@main` so `SHA256SUMS`, GitHub Releases, Homebrew casks, and Scoop manifests stay identical across products.

### 6. Personal Profile Sync

When a new Handcut product is launched, add it to the `README.md` of `denizguzel/denizguzel`, in the table under **Handcut**:

- One cell for each app, two to a row and four at most. The portal lists them all, and "All Handcut tools" links there.
- The cell holds the app's social preview card from its own repository (a `raw.githubusercontent.com/.../master/...` address, so it stays up to date), one sentence, and the links Website, Code and Download.
- Do not write how many apps there are.
- Side projects outside of Handcut are rows of the table under **Side projects**, four at most.
- Remind the owner to pin the new repository: GitHub has no API for pins, and shows six. Handcut apps go before side projects.
