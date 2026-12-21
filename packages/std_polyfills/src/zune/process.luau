--[=[
	@class StdPolyfills.zune.process
	@private

	Zune's process adapter: the platform, arguments and environment, `run`, `spawn` and `onSignal`.
]=]

local zuneFs = require("@zune/fs")

local MAX_TAIL_BYTES = 4096
local STDERR_READ_BYTES = 1024

-- selene: allow(undefined_variable)
local process = {}

process.os = zune.platform.os
process.arch = zune.platform.cpu.arch
-- Zune includes the script path as args[1]; strip it to match Lune's convention
local rawArgs = zune.process.args
process.args = table.move(rawArgs, 2, #rawArgs, 1, {})
process.env = zune.process.env
process.cwd = zuneFs.realPath(".")

local function toText(value: (string | buffer)?): string
	if typeof(value) == "buffer" then
		return buffer.tostring(value)
	end

	return value or ""
end

local function resolveExecutable(exec: string, env: { [string]: string }?): string
	if string.find(exec, "/", 1, true) or string.find(exec, "\\", 1, true) then
		return exec
	end

	local searchEnv = env or zune.process.env
	local pathList = searchEnv.PATH or searchEnv.Path

	if not pathList or pathList == "" then
		return exec
	end

	local isWindows = process.os == "windows"
	local separator = if isWindows then ";" else ":"
	local extensions: { string } = if isWindows and not string.find(exec, ".", 1, true)
		then { "", ".exe", ".cmd", ".bat" }
		else { "" }

	for _, directory in string.split(pathList, separator) do
		if directory == "" then
			continue
		end

		for _, extension in extensions do
			local candidate = zuneFs.path.join(directory, exec .. extension)

			if zuneFs.stat(candidate).kind == "file" then
				return candidate
			end
		end
	end

	return exec
end

function process.run(exec: string, args: { string }?, opts: { cwd: string?, env: { [string]: string }? }?)
	local resolved = resolveExecutable(exec, if opts then opts.env else nil)
	local result = zune.process.run(resolved, args, opts :: any)

	return {
		ok = result.ok,
		code = result.code,
		stdout = toText(result.stdout),
		stderr = toText(result.stderr),
	}
end

--[=[
	@within StdPolyfills.zune.process
	@private

	Builds the `Process` handle around a running child. It exists so the specs can inject fake children, because
	`zune.process` is readonly and a real child cannot fail on demand.
]=]
function process.wrap(child: ZuneChild): ProcessHandle
	local exited = false
	local exitCode = 0
	local killed = false
	local errorEnded = false
	local tail = ""
	local failures: { string } = {}
	local waiters: { thread } = {}

	local function closeStream(stream: ZuneStream?, name: string)
		if not stream then
			return
		end

		local succeeded, failure = pcall(function()
			stream:close()
		end)

		if not succeeded then
			table.insert(failures, `closing {name} failed: {failure}`)
		end
	end

	zune.task.spawn(function()
		local succeeded, result = pcall(function()
			return child:wait()
		end)

		if succeeded then
			exitCode = result.code
		else
			exitCode = -1
			table.insert(failures, `exit watcher failed: {result}`)
		end

		exited = true

		for _, waiter in table.clone(waiters) do
			local woken, wakeFailure = pcall(zune.task.spawn, waiter)

			if not woken then
				table.insert(failures, `exit watcher could not wake a waiter: {wakeFailure}`)
			end
		end

		table.clear(waiters)
	end)

	zune.task.spawn(function()
		local stderrBuffer = buffer.create(STDERR_READ_BYTES)
		local succeeded, failure = pcall(function()
			while not killed and child.stderr do
				local bytesRead, readError = child.stderr:read(stderrBuffer, 0, STDERR_READ_BYTES)

				if readError then
					error(readError, 0)
				end

				if bytesRead == 0 then
					break
				end

				tail = string.sub(tail .. buffer.readstring(stderrBuffer, 0, bytesRead), -MAX_TAIL_BYTES)
				zune.task.wait()
			end
		end)

		if not succeeded and not killed then
			table.insert(failures, `stderr reader failed: {failure}`)
		end

		errorEnded = true
	end)

	local function stopChild()
		closeStream(child.stdout, "stdout")
		closeStream(child.stderr, "stderr")

		if exited then
			return
		end

		local succeeded, failure = pcall(function()
			child:kill("TERM")
		end)

		if not succeeded then
			table.insert(failures, `kill failed: {failure}`)
		end
	end

	local handle = {}

	function handle.read(count: number): buffer?
		if killed then
			error("file closed", 0)
		end

		if not child.stdout then
			return nil
		end

		local readBuffer = buffer.create(count)
		local succeeded, bytesRead, readError = pcall(child.stdout.read, child.stdout, readBuffer, 0, count)

		if killed then
			return nil
		elseif not succeeded then
			error(bytesRead, 0)
		elseif readError then
			error(readError, 0)
		end

		if (bytesRead :: number) <= 0 then
			return nil
		end

		if bytesRead == count then
			return readBuffer
		end

		local exact = buffer.create(bytesRead :: number)

		buffer.copy(exact, 0, readBuffer, 0, bytesRead :: number)

		return exact
	end

	function handle.wait(): number
		if not exited then
			table.insert(waiters, coroutine.running())
			coroutine.yield()
		end

		return exitCode
	end

	function handle.exited(): boolean
		return exited
	end

	function handle.kill(): boolean
		local first = not killed and not exited

		if first then
			killed = true
			zune.task.spawn(stopChild)
		end

		return not exited
	end

	function handle.errorTail(): string
		local text = tail

		for _, failure in failures do
			text ..= `{if text == "" then "" else "\n"}{failure}`
		end

		return text
	end

	function handle.errorEnded(): boolean
		return errorEnded
	end

	return handle
end

function process.spawn(command: string, arguments: { string })
	local resolved = resolveExecutable(command, nil)
	local created, child = pcall(
		zune.process.create,
		resolved,
		arguments,
		{
			stdout = "pipe",
			stderr = "pipe",
			stdin = "ignore",
		} :: any
	)

	if not created then
		error(`could not start {command}: {child}`, 0)
	end

	return process.wrap(child :: any)
end

function process.onSignal(signal: string, callback: () -> ())
	zune.process.onSignal(signal :: "INT", callback)
end

type ProcessHandle = {
	read: (count: number) -> buffer?,
	wait: () -> number,
	exited: () -> boolean,
	kill: () -> boolean,
	errorTail: () -> string,
	errorEnded: () -> boolean,
}

type ZuneStream = {
	read: (ZuneStream, dest: buffer, destOffset: number?, count: number?) -> (number, string?),
	close: (ZuneStream) -> (),
}

type ZuneChild = {
	stdout: ZuneStream?,
	stderr: ZuneStream?,
	wait: (ZuneChild) -> { code: number },
	kill: (ZuneChild, signal: string?) -> any,
}

return process
