# Homebrew tap for Offlane

[Offlane](https://github.com/vkhq/offlane-app) is a set of offline file tools
for macOS: PDF, image, video, audio and more. It needs a Mac with Apple
silicon and macOS 13 (Ventura) or newer. There is no build for Intel Macs.

Install it:

```sh
brew tap vkhq/tap
brew trust --cask vkhq/tap/offlane
brew install --cask offlane
```

Homebrew asks you to trust a cask that comes from a tap other than its own
before it loads it. `brew trust --cask` trusts this one cask only; `brew untrust
--cask vkhq/tap/offlane` takes that back.

Upgrade it with `brew upgrade --cask offlane`. Remove it with
`brew uninstall --cask offlane`, or with `brew uninstall --zap --cask offlane`
to delete its data and settings too.

The cask follows each full release of Offlane within minutes: Offlane's
release starts the Bump workflow here, which reads the release and commits
its version and checksum. Bump also runs every hour, in case a release
couldn't start it. Pre-releases are left out.

To commit here by hand, run this once after cloning, so each commit is checked
for secrets with [gitleaks](https://github.com/gitleaks/gitleaks):

```sh
git config core.hooksPath .githooks
```
