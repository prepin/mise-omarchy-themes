local themes = require("themes")
function PLUGIN:PackageInstalled(ctx)
    local results = {}
    for i, row in ipairs(themes.inspect(ctx.packages)) do
        results[i] = { name = row.name, state = row.state }
    end
    return { packages = results }
end
