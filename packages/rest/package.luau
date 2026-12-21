local pkg = require("@zune/package")

return {
	name = "rest",
	version = "0.0.5",
	paths = { "src", "README.md" },
	build = function(b: pkg.Build)
		local future = b.dependency({
			url = "git+https://github.com/YetAnotherClown/luau-futures#e6e8cf8f3f2576fe9640bb7037ae9ac8008c170b",
			hash = "ud5jlfuNleTnFW3cVkEL1sd25w3HNTkkBao6Tgkta_4=",
			paths = { "src", "LICENSE" },
			artifact = true,
		})

		local std_polyfills = b.dependency({ path = "../std_polyfills" })
		local api_types = b.dependency({ path = "../api_types" })
		local formdata = b.dependency({ path = "../formdata" })

		b.export("lib", b.self():path("src"))

		b.bind({
			luau = {
				aliases = {
					std_polyfills = std_polyfills:get("lib"),
					api_types = api_types:get("lib"),
					formdata = formdata:get("lib"),
					future = future:path("src"),
				},
			},
		})
	end,
}
