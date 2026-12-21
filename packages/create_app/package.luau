local pkg = require("@zune/package")

return {
	name = "create_app",
	version = "0.0.7",
	paths = { "src", "bin.luau", "README.md" },
	build = function(b: pkg.Build)
		local cli_builder = b.dependency({
			url = "git+https://github.com/4x8Matrix/cli-parser#d1add282452dbde08ab47fbfe9cc5e5b458f645d",
			hash = "D9MwHEuwQyix3x3h8ERfEH9C4aNKkwgD4k1mT7Im5f0=",
			paths = { "src", "LICENSE" },
			artifact = true,
		})
		local cli_tui = b.dependency({
			url = "git+https://github.com/4x8Matrix/tui-luau#47c82f1bd64e6d7faa9b101d0dac57e872209912",
			hash = "P7kEzKcCwXs3MHQ9TzLzWsQ9r46UdEfRkXSYLdYgyGY=",
			paths = { "src", "LICENSE" },
			artifact = true,
		})

		local std_polyfills = b.dependency({ path = "../std_polyfills" })
		local logger = b.dependency({ path = "../logger" })

		b.export("lib", b.self():path("src"))

		b.bind({
			luau = {
				aliases = {
					std_polyfills = std_polyfills:get("lib"),
					logger = logger:get("lib"),
					cli_builder = cli_builder:path("src"),
					cli_tui = cli_tui:path("src"),
				},
			},
		})
	end,
}
