# Handcut Organization Workflows & Standards

Shared reusable GitHub Actions workflows and onboarding standards for [**Handcut**](https://handcut-sh.github.io/) repositories.

## Reusable Workflows

### Update Homebrew Cask (`update-homebrew.yml`)

Updates `version` and `sha256` in [`handcut-sh/homebrew-tap`](https://github.com/handcut-sh/homebrew-tap):

```yaml
update-homebrew:
  uses: handcut-sh/.github/.github/workflows/update-homebrew.yml@main
  with:
    cask: shinku
    version: "0.3.2"
    sha256: "<dmg-sha256>"
  secrets:
    token: ${{ secrets.TAP_TOKEN }}
```

### Update Scoop Manifest (`update-scoop.yml`)

Updates `version`, `url`, and `hash` in [`handcut-sh/scoop-bucket`](https://github.com/handcut-sh/scoop-bucket):

```yaml
update-scoop:
  uses: handcut-sh/.github/.github/workflows/update-scoop.yml@main
  with:
    app: shinku
    version: "0.3.2"
    url: "https://github.com/handcut-sh/shinku/releases/download/v0.3.2/Shinku-0.3.2-windows-x64-portable.zip"
    sha256: "<zip-sha256>"
  secrets:
    token: ${{ secrets.TAP_TOKEN }}
```

Both workflows require a fine-grained PAT (`TAP_TOKEN`) stored as an organization secret with `Contents: Read and write` on `homebrew-tap` and `scoop-bucket`.

## Adding a New Handcut Product

1. **Product catalog:** Add the product to `src/lib/products.ts` in [`handcut-sh/site-kit`](https://github.com/handcut-sh/site-kit).
2. **Website:** Build `<repo>/site` on `@handcut/site-kit` (Astro + Tailwind v4), overriding only `--primary`, `--link`, and `--dither`, and enable GitHub Pages in workflow mode.
3. **Social preview:** Generate a 1280×640 `docs/social-preview.png` and upload it in GitHub Repo Settings → Social preview.
4. **Packages:** Add a cask in [`handcut-sh/homebrew-tap`](https://github.com/handcut-sh/homebrew-tap) and a manifest in [`handcut-sh/scoop-bucket`](https://github.com/handcut-sh/scoop-bucket).
5. **Discoverability:** Set description, homepage, topics (up to 20), labels, Discussions, `.github/ISSUE_TEMPLATE/`, `SECURITY.md`, and `.github/release.yml`.

## Agent Skill (`handcut-product`)

Install the Handcut product pipeline skill globally for Codex, Claude Code, and Antigravity on any machine:

```sh
npx skills add handcut-sh/.github -s handcut-product -g -y
```

## License

[MIT](LICENSE)
