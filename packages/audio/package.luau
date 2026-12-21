local pkg = require("@zune/package")

return {
	name = "audio",
	version = "0.0.3",
	paths = { "src", "README.md" },
	build = function(b: pkg.Build)
		local future = b.dependency({
			url = "git+https://github.com/YetAnotherClown/luau-futures#e6e8cf8f3f2576fe9640bb7037ae9ac8008c170b",
			hash = "ud5jlfuNleTnFW3cVkEL1sd25w3HNTkkBao6Tgkta_4=",
			paths = { "src", "LICENSE" },
			artifact = true,
		})

		local voice = b.dependency({ path = "../voice" })
		local opus = b.dependency({ path = "../opus" })
		local std_polyfills = b.dependency({ path = "../std_polyfills" })
		local emitter = b.dependency({ path = "../emitter" })
		local symphonia = b.dependency({ path = "../symphonia" })
		local logger = b.dependency({ path = "../logger" })
		local discord_stub = b.dependency({ path = "../discord_stub" })
		local websocket = b.dependency({ path = "../websocket" })
		local secret = b.dependency({ path = "../secret" })

		b.export("lib", b.self():path("src"))

		b.bind({
			luau = {
				aliases = {
					voice = voice:get("lib"),
					opus = opus:get("lib"),
					std_polyfills = std_polyfills:get("lib"),
					emitter = emitter:get("lib"),
					symphonia = symphonia:get("lib"),
					future = future:path("src"),
					logger = logger:get("lib"),
					discord_stub = discord_stub:get("lib"),
					websocket = websocket:get("lib"),
					secret = secret:get("lib"),
				},
			},
		})
	end,
}
