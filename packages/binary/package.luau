local pkg = require("@zune/package")

return {
	name = "binary",
	version = "0.0.7",
	paths = { "src", "README.md" },
	build = function(b: pkg.Build)
		local std_polyfills = b.dependency({ path = "../std_polyfills" })

		b.export("lib", b.self():path("src"))

		b.bind({
			luau = {
				aliases = {
					std_polyfills = std_polyfills:get("lib"),
				},
			},
		})
	end,
}
