-- selene: allow(undefined_variable)
local zuneFs = require("@zune/fs")

local EVENT_MAP: { [string]: string } = {
	modified = "change",
	created = "create",
	deleted = "remove",
	renamed = "rename",
}

local fileSystem = {}

fileSystem.readFile = zuneFs.readFile
fileSystem.writeFile = zuneFs.writeFile
fileSystem.removeFile = zuneFs.deleteFile

function fileSystem.readDir(path: string): { string }
	local names = {}

	for _, entry in zuneFs.entries(path) do
		table.insert(names, entry.name)
	end

	return names
end

function fileSystem.readDirEntries(path: string): { { name: string, kind: string } }
	return zuneFs.entries(path) :: any
end

function fileSystem.stat(path: string): { kind: string, modified: number?, size: number? }
	local meta = zuneFs.stat(path)

	if meta.kind == "none" then
		return { kind = "none", modified = nil, size = nil }
	end

	return {
		kind = (meta :: any).kind,
		modified = (meta :: any).modified_at,
		size = (meta :: any).size,
	}
end

function fileSystem.watch(path: string, callback: (path: string, events: { string }) -> ()): { stop: () -> () }
	local watcher = zune.fs.createWatcher()
	local stopped = false

	watcher:add(path, true)

	zune.task.spawn(function()
		while not stopped do
			local watchPath, watchEvent = watcher:next()

			if not watchPath or not watchEvent or stopped then
				break
			end

			callback(watchPath, { EVENT_MAP[watchEvent] or watchEvent })
		end
	end)

	return {
		stop = function()
			stopped = true
			watcher:stop()
		end,
	}
end

function fileSystem.writeDir(path: string)
	return zuneFs.makeDir(path, true)
end

function fileSystem.removeDir(path: string)
	return zuneFs.deleteDir(path, true)
end

function fileSystem.isFile(path: string): boolean
	return zuneFs.stat(path).kind == "file"
end

function fileSystem.isDir(path: string): boolean
	return zuneFs.stat(path).kind == "directory"
end

return fileSystem
