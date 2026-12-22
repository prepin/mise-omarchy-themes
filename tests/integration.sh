#!/usr/bin/env bash
# Network test on Omarchy with mise, isolated from user settings and themes.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
t=$(mktemp -d)
trap 'rm -rf -- "$t"' EXIT
cd "$t"
export TMPDIR="$t"
mkdir home project
cp -r "$root"/{lib,hooks,metadata.lua,mise.plugin.toml} project/
git init -q project
git -C project add .
git -C project -c user.name=Test -c user.email=test@example.org commit --no-gpg-sign -qm test
sed "s|https://github.com/prepin/mise-omarchy-themes#v0.1.0|file://$t/project|" "$root/example.linux.toml" > mise.toml
m() {
    env -i HOME="$t/home" PATH=/usr/bin:/bin OMARCHY_PATH=/usr/share/omarchy \
        MISE_CONFIG_DIR="$t/config" MISE_GLOBAL_CONFIG_FILE="$t/global.toml" \
        MISE_DATA_DIR="$t/data" MISE_CACHE_DIR="$t/cache" MISE_STATE_DIR="$t/state" \
        MISE_CEILING_PATHS="$(dirname "$t")" MISE_TRUSTED_CONFIG_PATHS="$t" MISE_SYSTEM_CONFIG_DIR="$t/system" \
        "$(command -v mise)" bootstrap "$@"
}
d="$t/home/.config/omarchy/themes"
m plugins apply
m packages status
m packages apply --dry-run
[[ ! -e $d ]]
m packages apply
for id in lotr narnia; do
    test -s "$d/$id/colors.toml"
    HOME="$t/home" omarchy theme list --folders | grep -Fx "$id"
    git -C "$d/$id" rev-parse HEAD
done
touch "$d/lotr/keep"
m packages apply
test -f "$d/lotr/keep"
test ! -e "$t/home/.config/omarchy/current"
m packages status
mv "$d/lotr" "$t/original"
ln -s "$t/original" "$d/lotr"
if m packages apply > log 2>&1; then exit 1; fi
grep -iE 'conflict|failed|error' log
test -f "$t/original/keep"
echo PASS
