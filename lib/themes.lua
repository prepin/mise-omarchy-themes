local cmd = require("cmd")
local M = {}

-- Keep values out of the shell program. Only public GitHub HTTPS sources.
local script = [=[bash -euc '
root="${HOME:?}/.config/omarchy/themes"
dest="$root/$THEME_ID"
if [[ -L $root || -e ${OMARCHY_PATH:-/usr/share/omarchy}/themes/$THEME_ID ]]; then
    echo "Unsafe theme root or bundled theme collision: $THEME_ID" >&2
    exit 1
fi
check() {
    [[ ! -L $1 && -d $1/.git && ! -L $1/.git && -f $1/colors.toml && ! -L $1/colors.toml ]] &&
    [[ $(git -C "$1" config --local --get remote.origin.url) == "$THEME_URL" ]] &&
    python3 -I -c "import sys,tomllib; tomllib.load(open(sys.argv[1], \"rb\"))" "$1/colors.toml"
}
if [[ -e $dest || -L $dest ]]; then
    check "$dest" || { echo "Conflicting or invalid theme: $THEME_ID" >&2; exit 1; }
elif [[ $THEME_ACTION == install ]]; then
    # Omarchy theme install would remove the old directory and switch themes.
    mkdir -p -- "$root"
    stage=$(mktemp -d -- "$root/../.mise-theme.XXXXXXXX")
    cleanup() { rm -rf -- "$stage"; }
    trap cleanup EXIT
    git clone -q -- "$THEME_URL" "$stage/repo"
    check "$stage/repo" || { echo "Invalid theme: $THEME_ID" >&2; exit 1; }
    mv -nT -- "$stage/repo" "$dest"
    [[ ! -e $stage/repo ]] || exit 1
else
    echo missing
    exit 0
fi
echo installed
']=]

function M.inspect(packages)
    local seen, rows = {}, {}
    for _, pkg in ipairs(packages) do
        local id, url = pkg.name:match("^([a-z0-9][a-z0-9_-]*)=(https://github%.com/[a-zA-Z0-9_-]+/[a-zA-Z0-9_-]+%.git)$")
        if not id or pkg.version then error("Expected slug=https://github.com/owner/repo.git at latest") end
        if seen[id] then error("Duplicate theme: " .. id) end
        seen[id] = true
        local env = { THEME_ID = id, THEME_URL = url, THEME_ACTION = "status" }
        local state = cmd.exec(script, { env = env }):match("^(%a+)%s*$")
        if state ~= "installed" and state ~= "missing" then error("Cannot inspect " .. id) end
        rows[#rows + 1] = { name = pkg.name, state = state, env = env }
    end
    return rows
end

function M.install(row)
    row.env.THEME_ACTION = "install"
    cmd.exec(script, { env = row.env })
end
return M
