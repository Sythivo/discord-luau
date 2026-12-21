local pkg = require("@zune/package")

return {
	name = "sodium",
	version = "0.0.6",
	paths = { "src", "binaries", "README.md" },
	build = function(b: pkg.Build)
		local binary = b.dependency({ path = "../binary" })
		local std_polyfills = b.dependency({ path = "../std_polyfills" })

		local pack = b.switch({
			["x86_64-linux"] = { path = "binaries/linux-x64/libsodium.so", name = "libsodium.so" },
			["aarch64-linux"] = { path = "binaries/linux-arm64/libsodium.so", name = "libsodium.so" },
			["x86_64-macos"] = { path = "binaries/macos-x64/libsodium.dylib", name = "libsodium.dylib" },
			["aarch64-macos"] = { path = "binaries/macos-arm64/libsodium.dylib", name = "libsodium.dylib" },
			["x86_64-windows"] = { path = "binaries/windows-x64/libsodium.dll", name = "libsodium.dll" },
			["x86-windows"] = { path = "binaries/windows-x86/libsodium.dll", name = "libsodium.dll" },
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
					std_polyfills = std_polyfills:get("lib"),
				},
			},
		})
	end,
}
