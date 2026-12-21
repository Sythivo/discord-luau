local pkg = require("@zune/package")

return {
	name = "discord_stub",
	version = "0.0.2",
	paths = { "src", "README.md" },
	build = function(b: pkg.Build)
		local std_polyfills = b.dependency({ path = "../std_polyfills" })
		local api_types = b.dependency({ path = "../api_types" })

		b.export("lib", b.self():path("src"))

		b.bind({
			luau = {
				aliases = {
					std_polyfills = std_polyfills:get("lib"),
					api_types = api_types:get("lib"),
				},
			},
		})
	end,
}
