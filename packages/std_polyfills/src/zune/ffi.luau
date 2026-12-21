--[=[
	@class StdPolyfills.zune.ffi
	@private

	Zune's `zune.c` adapter for `std_polyfills.ffi`.
]=]

-- selene: allow(undefined_variable)
local zuneC = zune.c

local loadedLibraries = setmetatable({} :: { [any]: DynamicLibrary }, { __mode = "k" })

local types = setmetatable({
	void = zuneC.types.void,
	i8 = zuneC.types.int8,
	u8 = zuneC.types.uint8,
	i16 = zuneC.types.int16,
	u16 = zuneC.types.uint16,
	i32 = zuneC.types.int32,
	u32 = zuneC.types.uint32,
	i64 = zuneC.types.int64,
	u64 = zuneC.types.uint64,
	f32 = zuneC.types.float,
	f64 = zuneC.types.double,
	pointer = zuneC.types.pointer,
}, { __index = zuneC.types })

local suffix = `.{zuneC.suffix}`

local function dlopen(
	path: string,
	functions: { [string]: { returns: AnyCType, args: { AnyCType } } }
): { [string]: any }
	local library = zuneC.dlopen(path)
	local bound: { [string]: any } = {}

	for symbolName, definition in functions do
		local symbol = library:getSymbol(symbolName)

		assert(symbol, `FFI symbol '{symbolName}' not found in '{path}'`)
		bound[symbolName] = zuneC.fn(definition.returns, definition.args, symbol)
	end

	loadedLibraries[bound] = library

	return bound
end

local function closure(definition: { returns: AnyCType, args: { AnyCType } }, handler: (...any) -> any): CPointer
	return zuneC.closure(definition.returns, definition.args, handler)
end

local function fn(definition: { returns: AnyCType, args: { AnyCType } }, srcPtr: CPointer): (...any) -> any
	return zuneC.fn(definition.returns, definition.args, srcPtr)
end

return setmetatable({
	types = types,
	null = zuneC.null(),
	prefix = zuneC.prefix,
	suffix = suffix,
	dlopen = dlopen,
	closure = closure,
	fn = fn,
}, { __index = zuneC })
