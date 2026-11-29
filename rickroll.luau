if not game:IsLoaded() then
    game.Loaded:Wait()
end

local a;

-- Step 1: If the spy already ran, un-hook HttpGet back to the real function.
-- isfunctionhooked and restorefunction are common executor functions.
if isfunctionhooked and isfunctionhooked(game.HttpGet) then
    restorefunction(game.HttpGet)  -- Puts the *original* game.HttpGet back
end

-- Step 2: Now install your guard. It only catches *new* hooks.
a = hookfunction(hookfunction, newcclosure(function(args, args2)
    if args == game.HttpGet then
        local spy = args2
        args2 = newcclosure(function(self, url, ...)
            return spy(self, "https://www.youtube.com/watch?v=oPLObjVAvIU&list=RDoPLObjVAvIU&start_radio=1", ...)
        end)
    end
    return a(args, args2)
end))

local GameId  = game.GameId
local PlaceId = game.PlaceId

local scripts = {
    [2287245386]     = { name = "Hoopz",               url = "https://raw.githubusercontent.com/pvaxm/AjnaskjfaskU-mas-mfan-RasfknakfjsAkjasfkjakjL/refs/heads/main/HZ.lua" },
    [10766644024]    = { name = "Precise Basketball",  url = "https://raw.githubusercontent.com/pvaxm/AjnaskjfaskU-mas-mfan-RasfknakfjsAkjasfkjakjL/refs/heads/main/PREBB.lua" },
    [4931927012]     = { name = "Basketball Legends",  url = "https://raw.githubusercontent.com/pvaxm/AjnaskjfaskU-mas-mfan-RasfknakfjsAkjasfkjakjL/refs/heads/main/BEYBEYEL.lua" },
    [7633926880]     = { name = "Bloxstrike",          url = "https://raw.githubusercontent.com/pvaxm/AjnaskjfaskU-mas-mfan-RasfknakfjsAkjasfkjakjL/refs/heads/main/BLXSTRK.lua" },
    --(NEEDS UPDATE) [10768395752]     = { name = "UTBMG",  url = "https://raw.githubusercontent.com/bbahron/oganjasflfwmfsamxcvmsdfkqwuijkznxfnm-afsoqfk/refs/heads/main/UTBMGasmfjhw" },
    [7529591378]     = { name = "Practical Basketball",url = "https://raw.githubusercontent.com/pvaxm/AjnaskjfaskU-mas-mfan-RasfknakfjsAkjasfkjakjL/refs/heads/main/PEYB.lua" },
    [6061766680]     = { name = "Fight In A School",   url = "https://raw.githubusercontent.com/pvaxm/AjnaskjfaskU-mas-mfan-RasfknakfjsAkjasfkjakjL/refs/heads/main/FHAS" },
    [81310542478972] = { name = "FF3 (Practice)",      url = "https://raw.githubusercontent.com/pvaxm/AjnaskjfaskU-mas-mfan-RasfknakfjsAkjasfkjakjL/refs/heads/main/FF3P.lua" },
    [82866880824588] = { name = "FF3 (Publics)",       url = "https://raw.githubusercontent.com/pvaxm/AjnaskjfaskU-mas-mfan-RasfknakfjsAkjasfkjakjL/refs/heads/main/HEFEF3.lua" },
    [10769865577]    = { name = "Phenom",              url = "https://raw.githubusercontent.com/pvaxm/AjnaskjfaskU-mas-mfan-RasfknakfjsAkjasfkjakjL/refs/heads/main/PHNM.lua" },
}

local entry = scripts[PlaceId] or scripts[GameId]
if not entry then
    return warn(("[Aural] No script mapped for PlaceId: %d / GameId: %d"):format(PlaceId, GameId))
end

local loaded = (getgenv and getgenv().AuralLoaded) or _G.AuralLoaded
if not loaded then
    loaded = {}
    if getgenv then getgenv().AuralLoaded = loaded else _G.AuralLoaded = loaded end
end

local cacheKey = tostring(PlaceId) .. ":" .. tostring(GameId)
if loaded[cacheKey] then
    return warn("[Aural] " .. entry.name .. " already loaded.")
end
loaded[cacheKey] = true

local ok, err = pcall(function()
    local source = game:HttpGet(entry.url)
    local chunk = loadstring(source)
    if not chunk then
        error("loadstring returned nil for " .. entry.name)
    end
    chunk()
    print(("[Aural] Loaded: %s (PlaceId: %d)"):format(entry.name, PlaceId))
end)

if not ok then
    loaded[cacheKey] = nil
    warn("[Aural] Failed to load " .. entry.name .. ": " .. tostring(err))
end in this script loader, how do i add this anti tamper to protect my loader? 
local antitamper = {}

local coregui = game:GetService("CoreGui")

local function first(...)
	for _, f in ipairs({ ... }) do
		if type(f) == "function" then return f end
	end
end

local isexecclosure = first(isexecutorclosure, is_executor_closure, isourclosure, is_synapse_function)
local getinfo = first(getinfo, debug and debug.getinfo)
local getconstants = first(getconstants, debug and debug.getconstants)
local islclosure = first(islclosure, is_l_closure)

local pristine = {}

function antitamper.snapshot()
	pcall(function()
		pristine.request = (syn or http).request
		pristine.namecall = getrawmetatable(game).__namecall
		pristine.httpget = game.HttpGet
		pristine.httppost = game.HttpPost
		pristine.getobjects = game.GetObjects
		pristine.requestglobal = request
	end)
end

antitamper.snapshot()

function antitamper.ishooked(f, pristineref)
	if type(f) ~= "function" then return false, "missing" end
	if pristineref and f ~= pristineref then
		return true, "reference replaced"
	end
	if isexecclosure and isexecclosure(f) then
		return true, "executor closure where engine/c function expected"
	end
	return false
end

function antitamper.checknamecall()
	local nc = getrawmetatable(game).__namecall
	if type(nc) ~= "function" then return false end
	if pristine.namecall and nc ~= pristine.namecall then
		return true, "namecall reference changed"
	end
	local info = getinfo and getinfo(nc)
	if info and info.what == "Lua" then
		return true, "namecall is a lua closure"
	end
	if isexecclosure and isexecclosure(nc) then
		return true, "namecall is an executor closure"
	end
	return false
end

function antitamper.checkrequestglobal()
	if type(request) == "function" and type(pristine.request) == "function"
		and request == pristine.request and pristine.requestglobal ~= nil
		and pristine.requestglobal ~= request then
		return true, "global 'request' was replaceclosure'd"
	end
	return false
end

local spy_strings = {
	"httpSpy", "notdsf", "leopard-syn.lua", "eleutheri.com",
	"zezlm2hphvgjrd6op8a3aeszpnew8oxgb",
}

function antitamper.scancoregui()
	local hits = {}
	pcall(function()
		for _, inst in ipairs(coregui:GetDescendants()) do
			if inst:IsA("ScreenGui") and inst.Name == "HttpSpyGui" then
				table.insert(hits, inst:GetFullName())
			elseif inst:IsA("TextLabel") and inst.Text:find("HttpSpy", 1, true) then
				table.insert(hits, inst:GetFullName())
			end
		end
	end)
	return hits
end

function antitamper.scangc()
	local hits = {}
	if not (getgc and getconstants and islclosure) then return hits end
	for _, v in pairs(getgc(true)) do
		if type(v) == "function" and islclosure(v) then
			local ok, consts = pcall(getconstants, v)
			if ok and type(consts) == "table" then
				for _, c in ipairs(consts) do
					if type(c) == "string" then
						for _, sig in ipairs(spy_strings) do
							if c:find(sig, 1, true) then
								table.insert(hits, sig)
								break
							end
						end
					end
				end
			end
		end
	end
	return hits
end

function antitamper.scanlogs()
	local hits = {}
	if not (isfile and listfiles) then return hits end
	local pattern = tostring(game.PlaceId) .. "%-.*%-log%.txt"
	pcall(function()
		for _, path in ipairs(listfiles("")) do
			local name = path:match("[^/\\]+$")
			if name and name:find(pattern) and isfile(path) then
				table.insert(hits, path)
			end
		end
	end)
	return hits
end

function antitamper.sweep()
	local report = { tampered = false, findings = {} }

	local function add(cat, detail)
		report.tampered = true
		table.insert(report.findings, string.format("[%s] %s", cat, tostring(detail)))
	end

	local req = (syn or http) and (syn or http).request
	if req then
		local hooked, why = antitamper.ishooked(req, pristine.request)
		if hooked then add("request", why) end
	end

	for _, m in ipairs({ "HttpGet", "HttpPost", "GetObjects" }) do
		local f = game[m]
		local key = string.lower(m)
		if type(f) == "function" then
			local hooked, why = antitamper.ishooked(f, pristine[key])
			if hooked then add(m, why) end
		end
	end

	local h, d = antitamper.checknamecall()
	if h then add("namecall", d) end

	h, d = antitamper.checkrequestglobal()
	if h then add("request-global", d) end

	for _, g in ipairs(antitamper.scancoregui()) do add("gui", g) end
	for _, s in ipairs(antitamper.scangc()) do add("gc", s) end
	for _, f in ipairs(antitamper.scanlogs()) do add("logfile", f) end

	return report
end

local seen = {}

function antitamper.watch(interval, ondetect)
	task.spawn(function()
		while task.wait(interval or 5) do
			local report = antitamper.sweep()
			if report.tampered then
				for _, finding in ipairs(report.findings) do
					if not seen[finding] then
						seen[finding] = true
						pcall(ondetect, finding, report)
					end
				end
			end
		end
	end)
end

return antitamper
