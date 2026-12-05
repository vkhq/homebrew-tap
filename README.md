# Homebrew tap for Offlane

[Offlane](https://github.com/vkhq/offlane-app) is a set of offline file tools
for macOS: PDF, image, video, audio and more. It needs macOS 13 (Ventura) or
newer.

Install it:

```sh
brew install --cask vkhq/tap/offlane
```

Upgrade it with `brew upgrade --cask offlane`. Remove it with
`brew uninstall --cask offlane`, or with `brew uninstall --zap --cask offlane`
to delete its data and settings too.

The cask follows each full release of Offlane within an hour: a workflow here
reads the newest release every hour and commits its version and checksums.
Pre-releases are left out.

To commit here by hand, run this once after cloning, so each commit is checked
for secrets with [gitleaks](https://github.com/gitleaks/gitleaks):

```sh
git config core.hooksPath .githooks
```
