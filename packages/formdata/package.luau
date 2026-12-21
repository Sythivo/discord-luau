local pkg = require("@zune/package")

return {
	name = "formdata",
	version = "0.0.3",
	paths = { "src", "README.md" },
	build = function(b: pkg.Build)
		local stream = b.dependency({ path = "../stream" })

		b.export("lib", b.self():path("src"))

		b.bind({
			luau = {
				aliases = {
					stream = stream:get("lib"),
				},
			},
		})
	end,
}
