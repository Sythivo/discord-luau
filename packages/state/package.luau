local pkg = require("@zune/package")

return {
	name = "state",
	version = "0.0.5",
	paths = { "src", "README.md" },
	build = function(b: pkg.Build)
		local std_polyfills = b.dependency({ path = "../std_polyfills" })
		local api_types = b.dependency({ path = "../api_types" })
		local utils = b.dependency({ path = "../utilities" })
		local websocket = b.dependency({ path = "../websocket" })
		local rest = b.dependency({ path = "../rest" })
		local secret = b.dependency({ path = "../secret" })
		local formdata = b.dependency({ path = "../formdata" })
		local logger = b.dependency({ path = "../logger" })

		b.export("lib", b.self():path("src"))

		b.bind({
			luau = {
				aliases = {
					std_polyfills = std_polyfills:get("lib"),
					api_types = api_types:get("lib"),
					utils = utils:get("lib"),
					websocket = websocket:get("lib"),
					rest = rest:get("lib"),
					secret = secret:get("lib"),
					formdata = formdata:get("lib"),
					logger = logger:get("lib"),
				},
			},
		})
	end,
}
