--# selene: allow(bad_string_escape)
-- selene: allow(undefined_variable)
local zuneIo = require("./io")

local stdio = {}

stdio.write = zuneIo.stdoutWrite

function stdio.prompt(message: string?): string
	zune.task.defer(function()
		zuneIo.stdoutWrite("\r\x1b[2K")

		if message then
			zuneIo.stdoutWrite(message)
		end
	end)

	local content = string.gsub(zuneIo.stdinRead(), "\r?\n$", "")

	zuneIo.stdoutWrite("\x1b[1A\x1b[2K")

	return content
end

return stdio
