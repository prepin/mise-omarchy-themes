# mise-omarchy-themes

Install extra themes on Linux with `mise bootstrap` and keep the active theme.
Requires Omarchy, mise with package plugins (tested on 2026.12.14), Bash,
Git, GNU coreutils and Python 3.11+.

Merge [the example](example.linux.toml) into your Linux mise configuration:

```toml
[bootstrap.plugins]
omarchy-theme = "https://github.com/prepin/mise-omarchy-themes#v0.1.0"

[bootstrap.packages]
"omarchy-theme:lotr=https://github.com/omacom/omarchy-lotr-theme.git" = "latest"
"omarchy-theme:narnia=https://github.com/bjarneo/omarchy-narnia-theme.git" = "latest"
```

To add a theme, give it a unique lowercase folder name and a trusted public
GitHub HTTPS clone URL ending in `.git`. `latest` clones the default branch
on first install. The plugin does not update, activate or remove themes.
Removing an entry only stops future installs. Manage updates in Omarchy.

```sh
mise bootstrap plugins apply
mise bootstrap packages apply --manager omarchy-theme --dry-run
mise bootstrap packages apply --manager omarchy-theme
mise bootstrap packages status --manager omarchy-theme
omarchy theme list
```

The plugin checks the origin and parses `colors.toml` before moving a staged
clone into `~/.config/omarchy/themes/<name>`. It refuses conflicting paths
rather than replacing them. A matching checkout keeps local edits. This is
not a security review of theme content. Activate themes only via Omarchy.

Run `bash tests/integration.sh` on Omarchy for a network test with a temporary
home, including dry-run, installation, repeat application and symlink refusal.
