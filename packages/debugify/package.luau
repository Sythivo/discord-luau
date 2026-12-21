local pkg = require("@zune/package")

return {
	name = "debuggify",
	version = "0.0.4",
	paths = { "src", "bin.luau", "README.md" },
	build = function(b: pkg.Build)
		local cli_builder = b.dependency({
			url = "git+https://github.com/4x8Matrix/cli-parser#d1add282452dbde08ab47fbfe9cc5e5b458f645d",
			hash = "D9MwHEuwQyix3x3h8ERfEH9C4aNKkwgD4k1mT7Im5f0=",
			paths = { "src", "LICENSE" },
			artifact = true,
		})

		local std_polyfills = b.dependency({ path = "../std_polyfills" })

		b.export("lib", b.self():path("src"))

		b.bind({
			luau = {
				aliases = {
					std_polyfills = std_polyfills:get("lib"),
					cli_builder = cli_builder:path("src"),
				},
			},
		})
	end,
}
