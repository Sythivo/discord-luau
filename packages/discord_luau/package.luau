local pkg = require("@zune/package")

return {
	name = "discord_luau",
	version = "0.0.6",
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
		local util = b.dependency({ path = "../utilities" })
		local state = b.dependency({ path = "../state" })
		local builders = b.dependency({ path = "../builders" })
		local rest = b.dependency({ path = "../rest" })
		local classes = b.dependency({ path = "../classes" })
		local logger = b.dependency({ path = "../logger" })
		local bit = b.dependency({ path = "../bit" })
		local emitter = b.dependency({ path = "../emitter" })
		local discord_stub = b.dependency({ path = "../discord_stub" })

		b.export("lib", b.self():path("src"))

		b.bind({
			luau = {
				aliases = {
					std_polyfills = std_polyfills:get("lib"),
					api_types = api_types:get("lib"),
					util = util:get("lib"),
					state = state:get("lib"),
					future = future:path("src"),
					builders = builders:get("lib"),
					rest = rest:get("lib"),
					classes = classes:get("lib"),
					logger = logger:get("lib"),
					bit = bit:get("lib"),
					emitter = emitter:get("lib"),
					discord_stub = discord_stub:get("lib"),
				},
			},
		})
	end,
}
