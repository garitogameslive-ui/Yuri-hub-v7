local HUB_URLS = {
	"https://raw.githubusercontent.com/garitogameslive-ui/murder-mystery-2/main/src/yurihubv6.lua",
	"https://raw.githubusercontent.com/garitogameslive-ui/Yuri-Hub-v6/main/src/yurihubv6.lua",
}

local function tryFetch(urls)
	for _, baseUrl in ipairs(urls) do
		local ok, src = pcall(function()
			return game:HttpGet(baseUrl .. "?t=" .. tostring(os.time()))
		end)
		if ok and type(src) == "string" and #src > 20 and not src:find("<!DOCTYPE html>", 1, true) then
			return true, src, baseUrl
		end
	end
	return false, "404 ou HTML retornado", ""
end

local okHub, hubSrc, usedUrl = tryFetch(HUB_URLS)
if not okHub then
	warn("[YuriHubV6 Legacy] Falha ao baixar yurihubv6.lua: " .. tostring(hubSrc))
	return
end

local compiledHub, compileErr = loadstring(hubSrc)
if not compiledHub then
	warn("[YuriHubV6 Legacy] Erro de sintaxe (" .. usedUrl .. "): " .. tostring(compileErr))
	return
end

local okRun, runErr = pcall(compiledHub)
if not okRun then
	warn("[YuriHubV6 Legacy] Erro ao executar (" .. usedUrl .. "): " .. tostring(runErr))
end
