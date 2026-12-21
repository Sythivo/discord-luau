local pkg = require("@zune/package")

return {
	name = "example",
	version = "0.0.4",
	paths = { "src", "README.md" },
	build = function(b: pkg.Build)
		local discord = b.dependency({ path = "../discord_luau" })
		local builders = b.dependency({ path = "../builders" })
		local classes = b.dependency({ path = "../classes" })
		local opus = b.dependency({ path = "../opus" })
		local audio = b.dependency({ path = "../audio" })

		b.export("lib", b.self():path("src"))

		b.bind({
			luau = {
				aliases = {
					discord = discord:get("lib"),
					builders = builders:get("lib"),
					classes = classes:get("lib"),
					opus = opus:get("lib"),
					audio = audio:get("lib"),
				},
			},
		})
	end,
}
