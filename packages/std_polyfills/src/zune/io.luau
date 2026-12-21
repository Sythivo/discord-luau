-- selene: allow(undefined_variable)
local zuneIo = require("@zune/io")

local DEFAULT_STDIN_READ_BYTES = 4096

local stdoutWriter = zuneIo.createWriter(zune.io.stdout)
local stderrWriter = zuneIo.createWriter(zune.io.stderr)

local io = {}

io.terminal = {
	enableRawMode = zune.io.terminal.enableRawMode,
	restoreMode = zune.io.terminal.restoreMode,
	getSize = function(): (number?, number?)
		local ok, width, height = pcall(zune.io.terminal.getSize)

		if not ok then
			return nil, nil
		end

		return width, height
	end,
}

function io.stdoutWrite(data: string)
	local err = stdoutWriter:writeAll(data)

	if err then
		error(err, 0)
	end
end

function io.stderrWrite(data: string)
	local err = stderrWriter:writeAll(data)

	if err then
		error(err, 0)
	end
end

function io.stdinRead(amount: number?): string
	local size = amount or DEFAULT_STDIN_READ_BYTES
	local chunk = buffer.create(size)
	local bytesRead, err = zune.io.stdin:read(chunk, 0, size)

	if err then
		error(err, 0)
	end

	return if bytesRead > 0 then buffer.readstring(chunk, 0, bytesRead) else ""
end

return io
