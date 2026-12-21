local pkg = require("@zune/package")

return {
	name = "websocket",
	version = "0.0.5",
	paths = { "src", "README.md" },
	build = function(b: pkg.Build)
		local future = b.dependency({
			url = "git+https://github.com/YetAnotherClown/luau-futures#e6e8cf8f3f2576fe9640bb7037ae9ac8008c170b",
			hash = "ud5jlfuNleTnFW3cVkEL1sd25w3HNTkkBao6Tgkta_4=",
			paths = { "src", "LICENSE" },
			artifact = true,
		})

		local util = b.dependency({ path = "../utilities" })
		local std_polyfills = b.dependency({ path = "../std_polyfills" })
		local api_types = b.dependency({ path = "../api_types" })
		local logger = b.dependency({ path = "../logger" })
		local emitter = b.dependency({ path = "../emitter" })
		local secret = b.dependency({ path = "../secret" })
		local accumulator = b.dependency({ path = "../accumulator" })
		local discord_stub = b.dependency({ path = "../discord_stub" })

		b.export("lib", b.self():path("src"))

		b.bind({
			luau = {
				aliases = {
					util = util:get("lib"),
					std_polyfills = std_polyfills:get("lib"),
					api_types = api_types:get("lib"),
					future = future:path("src"),
					logger = logger:get("lib"),
					emitter = emitter:get("lib"),
					secret = secret:get("lib"),
					accumulator = accumulator:get("lib"),
					discord_stub = discord_stub:get("lib"),
				},
			},
		})
	end,
}
