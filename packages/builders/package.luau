local pkg = require("@zune/package")

return {
	name = "builders",
	version = "0.0.4",
	paths = { "src", "README.md" },
	build = function(b: pkg.Build)
		local std_polyfills = b.dependency({ path = "../std_polyfills" })
		local api_types = b.dependency({ path = "../api_types" })
		local util = b.dependency({ path = "../utilities" })
		local bit = b.dependency({ path = "../bit" })

		b.export("lib", b.self():path("src"))

		b.bind({
			luau = {
				aliases = {
					std_polyfills = std_polyfills:get("lib"),
					api_types = api_types:get("lib"),
					util = util:get("lib"),
					bit = bit:get("lib"),
				},
			},
		})
	end,
}
