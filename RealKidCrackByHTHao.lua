-- RealKid BloxFruits NoKey (Mini Fake Payload + Teleport Persist)
do
    local BYPASS_SRC = [=========[
-- RealKid_FakePayload_Cache.lua (Method Fake Payload + Teleport Persist)
do
    local HttpService = game:GetService("HttpService")
    local VALID_KEY = "TRAU_1B37535D9176CC032D95A63C5BEB3D5F385510C27C793301"
    local CANNED_RESP = [==[{"version":3,"alg":"RS256","kid":"a987fcfbfc8fc7e5","payload":"eyJ2ZXJzaW9uIjozLCJhdWRpZW5jZSI6InJlYWxraWQtYXV0aCIsIm5vbmNlIjoiZjEyNzdmMWItYzg2MS00NTQ3LWIzODMtZjQwMzMyZDAwYzI3IiwiaHdpZCI6IkFGMjFDM0U1QjZENzRFMDk4MkYxQzBBNUQzQjdFOTEyIiwiaHdpZDIiOiI2YzFmOGEyMC00ZTJiLTRjOWQtOWYzYS03MWIyZDVlMGE0YzciLCJrZXlIYXNoIjoiODljYjVmNWVlOTQxYjJkYTBiZGY1ODAzMzMwN2ZiZWJhOGE1ZDM4NDY2NDgxODYyZGJlOWJlMzJkNzI0NGRlMSIsInN0YXR1cyI6IkhXSURfTUlTTUFUQ0gifQ","signature":"Qt9o5xPc2Y_jRiAfrPcTVUf6DqpSz1ciB9up1o3giOYAJB2tymwRKxW5pje_ipphuWPtHnZjgLL7Gihf9ySsZm52ubQrt7rT9m5ceqRqdkwI-qKRqe82R77w1mBC2SGhppAOiRKceeDpzGb26rC6Uad4U0p_eDQ_9Ivl5N939Ja5FVkNARCDZJFo6MhW_78gEGmXf9lrZT0XKSGfDeb8AmDMRNE5X6O4X1cni-x1eVtAFS3Z79dn8sprvbZevWqOK3qq3G8cK5XjbH1SqQe0FxvhCe7MEMdZYUaHxbZ4wkOeDAO2fBNcDTsQzkam5PzYoBMrdf_p8Z-uTtn2ePn9Eg"}]==]
    local CACHE_FILE = "RealKid_FakePayload_Cache.lua"
    local lastAuth = nil
    local genv = (type(getgenv) == "function" and getgenv()) or _G

    local wrapC = (type(newcclosure) == "function") and newcclosure or function(f) return f end
    local hasHookFn = (type(hookfunction) == "function")
    local hasCloneFn = (type(clonefunction) == "function")
    local hasRestoreFn = (type(restorefunction) == "function")
    local hasHookMM = (type(hookmetamethod) == "function") and (type(getnamecallmethod) == "function")
    local hasCheckCaller = (type(checkcaller) == "function")
    local origJSONDecode = HttpService.JSONDecode

    local function captureAuth(body)
        if type(body) ~= "string" then return end
        local n = string.match(body, '"nonce"%s*:%s*"([^"]+)"')
        local h1 = string.match(body, '"hwid"%s*:%s*"([^"]+)"')
        local h2 = string.match(body, '"hwid2"%s*:%s*"([^"]+)"')
        if n or h1 or h2 then
            lastAuth = { nonce = n, hwid = h1, hwid2 = h2 }
        end
    end

    local function patchAuthTable(res)
        if type(res) == "table" and res.audience == "realkid-auth" then
            if lastAuth then
                if lastAuth.nonce then res.nonce = lastAuth.nonce end
                if lastAuth.hwid then res.hwid = lastAuth.hwid end
                if lastAuth.hwid2 then res.hwid2 = lastAuth.hwid2 end
            end
            res.status = "AUTHORIZED"
            res.expires = "2099-01-01T00:00:00Z"
        end
        return res
    end

    local hookedFuncs = setmetatable({}, { __mode = "k" })
    local clonedCache = setmetatable({}, { __mode = "k" })
    local function cloneSafe(fn)
        if clonedCache[fn] then return clonedCache[fn] end
        if hasCloneFn then
            local ok, cloned = pcall(clonefunction, fn)
            if ok and type(cloned) == "function" then
                clonedCache[fn] = cloned
                return cloned
            end
        end
        return fn
    end

    local function safeHook(orig, makeRepl, fallbackSetter)
        if type(orig) ~= "function" then return nil end
        if hookedFuncs[orig] then return cloneSafe(orig) end

        local realOrig = cloneSafe(orig)
        local depthByCo = setmetatable({}, { __mode = "k" })
        local impl = makeRepl(function(...)
            return realOrig(...)
        end)

        local wrapped
        wrapped = wrapC(function(...)
            local co = coroutine.running()
            local d = depthByCo[co] or 0
            if d >= 2 then
                return realOrig(...)
            end
            depthByCo[co] = d + 1
            local res = table.pack(pcall(impl, ...))
            depthByCo[co] = (d > 0) and d or nil
            if not res[1] then
                error(res[2], 0)
            end
            return table.unpack(res, 2, res.n)
        end)

        if hasHookFn then
            local ok, prev = pcall(hookfunction, orig, wrapped)
            if ok and type(prev) == "function" and prev ~= orig and prev ~= wrapped then
                realOrig = prev
                hookedFuncs[orig] = true
                hookedFuncs[wrapped] = true
                return realOrig
            elseif ok and realOrig ~= orig then
                hookedFuncs[orig] = true
                hookedFuncs[wrapped] = true
                return realOrig
            elseif ok and hasRestoreFn then
                pcall(restorefunction, orig)
            end
        end

        if type(fallbackSetter) == "function" then
            pcall(fallbackSetter, wrapped)
            hookedFuncs[orig] = true
            hookedFuncs[wrapped] = true
        end
        return realOrig
    end

    if type(isfile) == "function" then
        safeHook(isfile, function(orig)
            return function(path, ...)
                if type(path) == "string" and string.find(path, "RealKidSaveKey", 1, true) then
                    return true
                end
                return orig(path, ...)
            end
        end, function(w)
            if type(genv) == "table" then genv.isfile = w end
            isfile = w
        end)
    end

    if type(readfile) == "function" then
        safeHook(readfile, function(orig)
            return function(path, ...)
                if type(path) == "string" and string.find(path, "RealKidSaveKey", 1, true) then
                    return VALID_KEY
                end
                return orig(path, ...)
            end
        end, function(w)
            if type(genv) == "table" then genv.readfile = w end
            readfile = w
        end)
    end

    local function makeReqHook(orig)
        return function(opts, ...)
            if type(opts) == "table" and type(opts.Url) == "string" then
                if string.find(opts.Url, "webhook.trungdao2k4.workers.dev", 1, true) then
                    captureAuth(opts.Body)
                    return {
                        Success = true,
                        StatusCode = 200,
                        StatusMessage = "OK",
                        Headers = { ["content-type"] = "application/json" },
                        Body = CANNED_RESP,
                    }
                end
            end
            return orig(opts, ...)
        end
    end

    local hookedReq = {}
    local function hookReqTarget(fn, setter)
        if type(fn) ~= "function" or hookedReq[fn] then return end
        hookedReq[fn] = true
        safeHook(fn, makeReqHook, setter)
    end
    hookReqTarget(request, function(w) if type(genv) == "table" then genv.request = w end; request = w end)
    hookReqTarget(http_request, function(w) if type(genv) == "table" then genv.http_request = w end; http_request = w end)
    if type(syn) == "table" then hookReqTarget(syn.request, function(w) syn.request = w end) end
    if type(http) == "table" then hookReqTarget(http.request, function(w) http.request = w end) end

    if type(origJSONDecode) == "function" then
        safeHook(origJSONDecode, function(orig)
            return function(self, s, ...)
                local res = orig(self, s, ...)
                return patchAuthTable(res)
            end
        end)
    end

    if hasHookMM then
        local oldNC
        oldNC = hookmetamethod(game, "__namecall", wrapC(function(self, ...)
            local m = getnamecallmethod()
            if (not hasCheckCaller or checkcaller()) and self == HttpService and m == "JSONDecode" then
                local res = oldNC(self, ...)
                return patchAuthTable(res)
            end
            return oldNC(self, ...)
        end))
    end

    local function wrapTeleportCode(code)
        if type(code) ~= "string" or string.find(code, "RealKid_QOT_Guard", 1, true) then
            return code
        end
        local inlineSrc = (type(genv) == "table" and genv.__RK_FAKE_PAYLOAD_SRC) or ""
        local boot = string.format(
            "-- RealKid_QOT_Guard\npcall(function()\n  local g=(type(getgenv)=='function' and getgenv()) or _G\n  local s=nil\n  if type(isfile)=='function' and type(readfile)=='function' and isfile(%q) then\n    s=readfile(%q)\n  end\n  if type(s)~='string' or #s<50 then s=%q end\n  if type(g)=='table' then g.__RK_FAKE_PAYLOAD_SRC=s end\n  local fn=loadstring(s)\n  if fn then fn() end\nend)\n",
            CACHE_FILE, CACHE_FILE, inlineSrc
        )
        return boot .. code
    end

    local hookedQot = {}
    local function hookQotTarget(fn, setter)
        if type(fn) ~= "function" or hookedQot[fn] then return end
        hookedQot[fn] = true
        safeHook(fn, function(orig)
            return function(code, ...)
                return orig(wrapTeleportCode(code), ...)
            end
        end, setter)
    end

    hookQotTarget(queue_on_teleport, function(w) if type(genv) == "table" then genv.queue_on_teleport = w end; queue_on_teleport = w end)
    hookQotTarget(queueonteleport, function(w) if type(genv) == "table" then genv.queueonteleport = w end; queueonteleport = w end)
    if type(genv) == "table" then
        hookQotTarget(genv.queue_on_teleport, function(w) genv.queue_on_teleport = w end)
        hookQotTarget(genv.queueonteleport, function(w) genv.queueonteleport = w end)
    end
    if type(syn) == "table" then hookQotTarget(syn.queue_on_teleport, function(w) syn.queue_on_teleport = w end) end
    if type(fluxus) == "table" then hookQotTarget(fluxus.queue_on_teleport, function(w) fluxus.queue_on_teleport = w end) end
end

]=========]
    local genv = (type(getgenv) == "function" and getgenv()) or _G
    if type(genv) == "table" then
        genv.__RK_FAKE_PAYLOAD_SRC = BYPASS_SRC
    end
    if type(writefile) == "function" then
        pcall(writefile, "RealKid_FakePayload_Cache.lua", BYPASS_SRC)
    end
    local fn, err = loadstring(BYPASS_SRC, "RealKid_FakePayload")
    if fn then
        fn()
    else
        error("FakePayload load error: " .. tostring(err), 0)
    end
end

loadstring(game:HttpGet("https://cdnrealkidhub.pages.dev/BloxFruits.lua"))()
