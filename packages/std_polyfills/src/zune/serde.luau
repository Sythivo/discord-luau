-- selene: allow(undefined_variable)
local zuneIo = require("@zune/io")
local zuneSerde = zune.serde

local PRETTY_FOUR_SPACES = 2

local serde = {}

local function inputLength(value: string | buffer): number
	return if typeof(value) == "buffer" then buffer.len(value) else #value
end

local function decompressStream(
	codec: { createDecompressor: (input: BufferArray) -> InflateStream },
	data: string | buffer
): string
	local input = zune.io.createBufferArray()
	local _, appendError = input:append(data)

	if appendError then
		error(appendError, 0)
	end

	local decompressor = codec.createDecompressor(input)
	local reader = zuneIo.createReader(decompressor)
	local ok, result = pcall(reader.readRemainingAlloc, reader)

	decompressor:finish()

	if not ok then
		error(result, 0)
	end

	return buffer.tostring(result :: buffer)
end

function serde.encode(format: string, value: any, pretty: boolean?): string
	if format == "json" then
		local config = if pretty then { pretty_indent = PRETTY_FOUR_SPACES } else nil
		return zuneSerde.json.encode(value, config)
	elseif format == "yaml" then
		return zuneSerde.yaml.encode(value)
	elseif format == "toml" then
		return zuneSerde.toml.encode(value)
	end

	error(`Unsupported serde format: {format}`)
end

function serde.decode(format: string, encoded: string | buffer): any
	if format == "json" then
		return zuneSerde.json.decode(encoded)
	elseif format == "yaml" then
		return zuneSerde.yaml.decode(encoded)
	elseif format == "toml" then
		return zuneSerde.toml.decode(encoded)
	end

	error(`Unsupported serde format: {format}`)
end

function serde.compress(format: string, s: string | buffer, level: number?): string
	local length = inputLength(s)

	if format == "gzip" then
		local dest = buffer.create(zuneSerde.gzip.calcSize(length))
		local written = zuneSerde.gzip.compress(dest, 0, s, 0, nil, level)

		return buffer.readstring(dest, 0, written)
	elseif format == "lz4" then
		local dest = buffer.create(zuneSerde.lz4.calcFrameSize(length))
		local written = zuneSerde.lz4.compressFrame(dest, 0, s, 0, nil, level)

		return buffer.readstring(dest, 0, written)
	elseif format == "zlib" then
		local dest = buffer.create(zuneSerde.zlib.calcSize(length))
		local written = zuneSerde.zlib.compress(dest, 0, s, 0, nil, level)

		return buffer.readstring(dest, 0, written)
	end

	error(`Unsupported compression format: {format}`)
end

function serde.decompress(format: string, s: string | buffer): string
	if format == "gzip" then
		return decompressStream(zuneSerde.gzip, s)
	elseif format == "lz4" then
		local source = if typeof(s) == "buffer" then s else buffer.fromstring(s)
		assert(buffer.len(source) >= 4)
		local sizeHint = buffer.readu32(source, 0)
		local dest = buffer.create(sizeHint)
		local written = zuneSerde.lz4.decompressFrame(dest, 0, source, 0)
		return buffer.readstring(dest, 0, written)
	elseif format == "zlib" then
		return decompressStream(zuneSerde.zlib, s)
	end

	error(`Unsupported decompression format: {format}`)
end

return serde
