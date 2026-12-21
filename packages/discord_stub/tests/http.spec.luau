local frktest = require("@frktest")
local stdPolyfills = require("@std_polyfills")
local httpClient = require("@zune/net/http/client")

local discordStub = require("../src/init")

local test = frktest.test
local check = frktest.assert.check

return function()
	test.suite("discord_stub http", function()
		test.case("custom routes answer and unknown routes fall through to 404", function()
			local stub = discordStub.new()
			local http = stub:createHttpServer(function(request)
				if request.method == "GET" and request.path == "/api/v10/ping" then
					return {
						status = 200,
						headers = { ["content-type"] = "application/json" },
						body = '{"pong":true}',
					}
				end

				return
			end)
			local response = httpClient.request(`{http.url}/api/v10/ping`)

			check.equal(response.code, 200)
			check.equal(stdPolyfills.serde.decode("json", response.body :: buffer).pong, true)

			local missing = httpClient.request(`{http.url}/api/v10/missing`)

			check.equal(missing.code, 404)

			stub:stop()
		end)

		test.case("gateway/bot is 503 until a websocket server exists", function()
			local stub = discordStub.new()
			local http = stub:createHttpServer()
			local response = httpClient.request(`{http.url}/api/v10/gateway/bot`)

			check.equal(response.code, 503)

			stub:stop()
		end)

		test.case("a string handler return is the raw body", function()
			local stub = discordStub.new()
			local http = stub:createHttpServer(function()
				return "e"
			end)
			local response = httpClient.request(http.url)

			check.equal(response.code, 200)
			check.equal(buffer.tostring(response.body :: buffer), "e")

			stub:stop()
		end)

		test.case("stopping the handle detaches it from the world", function()
			local stub = discordStub.new()
			local http = stub:createHttpServer()

			http:stop()

			check.equal(stub.httpServer, nil)
			check.equal(stub.restUrl, nil)

			stub:createHttpServer()

			stub:stop()
		end)
	end)
end
