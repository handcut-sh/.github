# Handcut Organization Defaults & Shared Workflows

Shared GitHub Actions workflows for [Handcut](https://handcut-sh.github.io/) repositories.

## Adding a new Handcut product

1. **Product catalog:** Add the product to `src/lib/products.ts` in [`handcut-sh/site-kit`](https://github.com/handcut-sh/site-kit).
2. **Website:** Use `@handcut/site-kit` in `<repo>/site` (Astro + Tailwind v4), overriding `--primary`, `--link`, and `--dither`.
3. **Package managers:** Add a cask in [`handcut-sh/homebrew-tap`](https://github.com/handcut-sh/homebrew-tap) and a manifest in [`handcut-sh/scoop-bucket`](https://github.com/handcut-sh/scoop-bucket).
4. **Release automation:** Call `handcut-sh/.github/.github/workflows/update-homebrew.yml@main` and `update-scoop.yml@main` from the product's release workflow (using a fine-grained PAT stored as an org secret).
