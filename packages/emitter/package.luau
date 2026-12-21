local pkg = require("@zune/package")

return {
	name = "emitter",
	version = "0.0.4",
	paths = { "src", "README.md" },
	build = function(b: pkg.Build)
		local logger = b.dependency({ path = "../logger" })

		b.export("lib", b.self():path("src"))

		b.bind({
			luau = {
				aliases = {
					logger = logger:get("lib"),
				},
			},
		})
	end,
}
