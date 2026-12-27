# Handcut Templates & Reference

Canonical snippets for onboarding a new Handcut product.

## 1. `products.ts` Entry (`handcut-sh/site-kit/src/lib/products.ts`)

```ts
{
  id: "mytool",
  name: "MyTool",
  displayName: "MyTool",
  tagline: "Short punchy headline.",
  summary: "One crisp sentence covering what it does and why it is fast/native.",
  accent: "#2563eb", // distinct from Shinku (#b81128) and Tenon (#0f7a6f)
  repo: "https://github.com/handcut-sh/mytool",
  repoSlug: "handcut-sh/mytool",
  siteUrl: "https://handcut-sh.github.io/mytool/",
  homebrewCask: "handcut-sh/tap/mytool",
  scoopApp: "handcut/mytool",
  language: "Rust",
  license: "MIT",
  platforms: ["Windows 10+", "macOS 15+", "Linux", "WSL 2"],
  ditherScene: "mytool-mark",
}
```

## 2. Standard GitHub Labels

```sh
gh label create "windows"     --color "0078d4" --description "Windows-specific issue or enhancement" --force
gh label create "macos"       --color "555555" --description "macOS-specific issue or enhancement" --force
gh label create "linux"       --color "e95420" --description "Linux-specific issue or enhancement" --force
gh label create "wsl"         --color "2e7d32" --description "WSL-specific issue or enhancement" --force
gh label create "performance" --color "fbca04" --description "Speed, memory, or rendering performance" --force
gh label create "ui"          --color "c5def5" --description "Layout, visual design, or shaders" --force
gh label create "packaging"   --color "5319e7" --description "Installers, packages, Homebrew, Scoop, or auto-updater" --force
```

## 3. GitHub Pages Workflow (`.github/workflows/pages.yml`)

```yaml
name: Website

on:
  push:
    branches: [master]
    paths: [site/**, docs/**, assets/**, .github/workflows/pages.yml]
  workflow_dispatch:

permissions:
  contents: read
  pages: write
  id-token: write

concurrency:
  group: pages
  cancel-in-progress: true

jobs:
  build:
    runs-on: ubuntu-24.04
    defaults:
      run:
        working-directory: site
    steps:
      - uses: actions/checkout@v7.0.1
        with:
          persist-credentials: false
      - uses: oven-sh/setup-bun@v2
      - run: bun install --frozen-lockfile
      - run: bun run build
      - uses: actions/configure-pages@v6
      - uses: actions/upload-pages-artifact@v5
        with:
          path: site/dist

  deploy:
    needs: build
    runs-on: ubuntu-24.04
    environment:
      name: github-pages
      url: ${{ steps.deployment.outputs.page_url }}
    steps:
      - id: deployment
        uses: actions/deploy-pages@v5
```

## 4. Homebrew Cask Template (`handcut-sh/homebrew-tap/Casks/<id>.rb`)

```ruby
cask "<id>" do
  version "0.1.0"
  sha256 "<sha256-of-dmg>"

  url "https://github.com/handcut-sh/<id>/releases/download/v#{version}/<Asset>-#{version}-macos-universal.dmg"
  name "<Name>"
  desc "<Short description>"
  homepage "https://handcut-sh.github.io/<id>/"

  livecheck do
    url :url
    strategy :github_latest
  end

  app "<Name>.app"
  binary "#{appdir}/<Name>.app/Contents/MacOS/<bin>"

  caveats <<~EOS
    If macOS blocks the first launch of an unsigned build,
    open System Settings > Privacy & Security and click "Open Anyway".
  EOS
end
```

## 5. Scoop Manifest Template (`handcut-sh/scoop-bucket/bucket/<id>.json`)

```json
{
    "version": "0.1.0",
    "description": "<Short description>",
    "homepage": "https://handcut-sh.github.io/<id>/",
    "license": "MIT",
    "architecture": {
        "64bit": {
            "url": "https://github.com/handcut-sh/<id>/releases/download/v0.1.0/<Asset>-0.1.0-windows-x64-portable.zip",
            "hash": "<sha256>"
        }
    },
    "bin": [["<Name>.exe", "<id>"]],
    "shortcuts": [["<Name>.exe", "<Name>"]],
    "checkver": {
        "github": "https://github.com/handcut-sh/<id>"
    },
    "autoupdate": {
        "architecture": {
            "64bit": {
                "url": "https://github.com/handcut-sh/<id>/releases/download/v$version/<Asset>-$version-windows-x64-portable.zip",
                "hash": {
                    "url": "$baseurl/SHA256SUMS"
                }
            }
        }
    }
}
```

## 6. Social Preview Config (`site/social.json`)

```json
{
  "mode": "product",
  "slug": "mytool",
  "kicker": "HANDCUT  /  CATEGORY",
  "name": "MyTool",
  "headlineTop": "Short punchy line.",
  "headlineAccent": "Sharp payoff line.",
  "description": "One crisp sentence covering what it does and why it is fast and native.",
  "accent": "#2563eb",
  "accentSoft": "#60a5fa",
  "platforms": ["Windows", "WSL", "macOS", "Linux", "No Electron"],
  "footer": "handcut-sh.github.io/mytool",
  "icon": "../assets/mytool.png",
  "screenshot": "../docs/screenshot.png"
}
```

Run from `site/`: `bunx handcut-social --config social.json --out ../docs/social-preview.png`.
