local themes = require("themes")
function PLUGIN:PackageInstall(ctx)
    for _, row in ipairs(themes.inspect(ctx.packages)) do
        if row.state == "missing" then
            if ctx.dry_run then print("would install " .. row.name)
            else themes.install(row) end
        end
    end
end
