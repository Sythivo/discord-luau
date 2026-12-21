--> Task to typecheck packages using luau-lsp

local zuneFs = require("@zune/fs")

local task = require("./task")

local runtimeDirectory = zune.fs.path.dirname(zune.process.getExePath()) or "."
local runtimeDefs = zune.fs.path.join(runtimeDirectory, "types", "zune.d.luau")
local zuneDefs = if zuneFs.stat(runtimeDefs).kind == "file" then runtimeDefs else ".zune/zune.d.luau"

task.new("luau-lsp")
	:addArgument("analyze")
	:addArgument("--settings=.vscode/settings.json")
	:addArgument(`--defs={zuneDefs}`)
	:addArgument("--defs=globalTypes.d.luau")
	:addArgument("--ignore=**/luau_packages/**")
	:addArgument("--ignore=**/lune_packages/**")
	:addArgument("--ignore=packages/example/**")
	:addArgument("--ignore=**/.zune**")
	:addArgument("--ignore=packages/*/scripts/**")
	:addArgument("--ignore=**/bundled.luau")
	:addArgument("packages")
	:execute()
