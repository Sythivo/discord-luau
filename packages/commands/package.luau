local pkg = require("@zune/package")

return {
	name = "commands",
	version = "0.0.4",
	paths = { "src", "README.md" },
	build = function(b: pkg.Build)
		local future = b.dependency({
			url = "git+https://github.com/YetAnotherClown/luau-futures#e6e8cf8f3f2576fe9640bb7037ae9ac8008c170b",
			hash = "ud5jlfuNleTnFW3cVkEL1sd25w3HNTkkBao6Tgkta_4=",
			paths = { "src", "LICENSE" },
			artifact = true,
		})

		local std_polyfills = b.dependency({ path = "../std_polyfills" })
		local builders = b.dependency({ path = "../builders" })
		local classes = b.dependency({ path = "../classes" })
		local api_types = b.dependency({ path = "../api_types" })
		local logger = b.dependency({ path = "../logger" })

		b.export("lib", b.self():path("src"))

		b.bind({
			luau = {
				aliases = {
					std_polyfills = std_polyfills:get("lib"),
					builders = builders:get("lib"),
					classes = classes:get("lib"),
					api_types = api_types:get("lib"),
					future = future:path("src"),
					logger = logger:get("lib"),
				},
			},
		})
	end,
}
