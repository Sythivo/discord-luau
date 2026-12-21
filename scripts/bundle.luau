--> Task to typecheck packages using luau-lsp

local task = require("./task")

task.new("zune"):addArgument("package"):addArgument("install"):execute()
task.new("zune"):addArgument("run"):addArgument("scripts/bundle.luau"):setcwd("packages/api_types"):execute()
