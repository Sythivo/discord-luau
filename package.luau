local pkg = require("@zune/package")

return {
	name = "discord_luau_root",
	version = "0.0.0",
	paths = { "packages", "LICENSE", "README.md" },
	build = function(b: pkg.Build)
		local frktest = b.dependency({
			url = "git+https://github.com/itsfrank/frktest#aa7204871bdb9dda7a92359ba53fd4324ae78b7d",
			hash = "dqiZsHYmnAuAq1BMjrjIF6A9yvbj-qXfuB6lNuImvY8=",
			paths = { "src", ".luaurc", "LICENSE" },
			artifact = true,
		})

		local accumulator = b.dependency({ path = "packages/accumulator" })
		local api_types = b.dependency({ path = "packages/api_types" })
		local audio = b.dependency({ path = "packages/audio" })
		local binary = b.dependency({ path = "packages/binary" })
		local bit = b.dependency({ path = "packages/bit" })
		local builders = b.dependency({ path = "packages/builders" })
		local classes = b.dependency({ path = "packages/classes" })
		local commands = b.dependency({ path = "packages/commands" })
		local create_app = b.dependency({ path = "packages/create_app" })
		local dave = b.dependency({ path = "packages/dave" })
		local debugify = b.dependency({ path = "packages/debugify" })
		local discord_luau = b.dependency({ path = "packages/discord_luau" })
		local discord_stub = b.dependency({ path = "packages/discord_stub" })
		local emitter = b.dependency({ path = "packages/emitter" })
		local example = b.dependency({ path = "packages/example" })
		local formdata = b.dependency({ path = "packages/formdata" })
		local logger = b.dependency({ path = "packages/logger" })
		local opus = b.dependency({ path = "packages/opus" })
		local rest = b.dependency({ path = "packages/rest" })
		local secret = b.dependency({ path = "packages/secret" })
		local snowflake = b.dependency({ path = "packages/snowflake" })
		local sodium = b.dependency({ path = "packages/sodium" })
		local state = b.dependency({ path = "packages/state" })
		local std_polyfills = b.dependency({ path = "packages/std_polyfills" })
		local stream = b.dependency({ path = "packages/stream" })
		local symphonia = b.dependency({ path = "packages/symphonia" })
		local utilities = b.dependency({ path = "packages/utilities" })
		local voice = b.dependency({ path = "packages/voice" })
		local websocket = b.dependency({ path = "packages/websocket" })

		b.export("accumulator", accumulator:get("lib"))
		b.export("api_types", api_types:get("lib"))
		b.export("audio", audio:get("lib"))
		b.export("binary", binary:get("lib"))
		b.export("bit", bit:get("lib"))
		b.export("builders", builders:get("lib"))
		b.export("classes", classes:get("lib"))
		b.export("commands", commands:get("lib"))
		b.export("create_app", create_app:get("lib"))
		b.export("dave", dave:get("lib"))
		b.export("debugify", debugify:get("lib"))
		b.export("discord_luau", discord_luau:get("lib"))
		b.export("discord_stub", discord_stub:get("lib"))
		b.export("emitter", emitter:get("lib"))
		b.export("formdata", formdata:get("lib"))
		b.export("logger", logger:get("lib"))
		b.export("opus", opus:get("lib"))
		b.export("rest", rest:get("lib"))
		b.export("secret", secret:get("lib"))
		b.export("snowflake", snowflake:get("lib"))
		b.export("sodium", sodium:get("lib"))
		b.export("state", state:get("lib"))
		b.export("std_polyfills", std_polyfills:get("lib"))
		b.export("stream", stream:get("lib"))
		b.export("symphonia", symphonia:get("lib"))
		b.export("util", utilities:get("lib"))
		b.export("voice", voice:get("lib"))
		b.export("websocket", websocket:get("lib"))

		b.export("dave_bin", dave:get("bin"))
		b.export("dave_name", dave:get("target_name"))
		b.export("opus_bin", opus:get("bin"))
		b.export("opus_name", opus:get("target_name"))
		b.export("sodium_bin", sodium:get("bin"))
		b.export("sodium_name", sodium:get("target_name"))
		b.export("symphonia_bin", symphonia:get("bin"))
		b.export("symphonia_name", symphonia:get("target_name"))

		b.bind({
			luau = {
				languagemode = "strict",
				lint = {
					["*"] = false,
				},
				aliases = {
					eryx = ".eryx/typedefs/",
					frktest = frktest:path("src/entrypoint"),
					lune = ".lune/typedefs/",
					lute = ".lute/typedefs/lute/",
					std = ".lute/typedefs/std/",
					zune = b.std(),
				},
			},
		})
	end,
}
