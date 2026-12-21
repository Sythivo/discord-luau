local pkg = require("@zune/package")

return {
	name = "symphonia",
	version = "0.0.2",
	paths = { "src", "binaries", "README.md" },
	build = function(b: pkg.Build)
		local binary = b.dependency({ path = "../binary" })
		local logger = b.dependency({ path = "../logger" })
		local std_polyfills = b.dependency({ path = "../std_polyfills" })

		local pack = b.switch({
			["x86_64-linux"] = { path = "binaries/linux-x64/libsymphonia.so", name = "libsymphonia.so" },
			["aarch64-linux"] = { path = "binaries/linux-arm64/libsymphonia.so", name = "libsymphonia.so" },
			["x86_64-macos"] = { path = "binaries/macos-x64/libsymphonia.dylib", name = "libsymphonia.dylib" },
			["aarch64-macos"] = { path = "binaries/macos-arm64/libsymphonia.dylib", name = "libsymphonia.dylib" },
			["x86_64-windows"] = { path = "binaries/windows-x64/libsymphonia.dll", name = "libsymphonia.dll" },
			["x86-windows"] = { path = "binaries/windows-x86/libsymphonia.dll", name = "libsymphonia.dll" },
			default = nil,
		})

		if pack then
			local bin = b.self():path(pack.path)

			b.export("bin", bin)
			b.export("target_name", pack.name)
			b.module(b.self():path("src/.bin.luau"), bin)
			b.install(bin, { name = pack.name })
		else
			b.export("bin", nil)
			b.export("target_name", nil)
			b.module(b.self():path("src/.bin.luau"), nil)
		end

		b.export("lib", b.self():path("src"))

		b.bind({
			luau = {
				aliases = {
					binary = binary:get("lib"),
					logger = logger:get("lib"),
					std_polyfills = std_polyfills:get("lib"),
				},
			},
		})
	end,
}
