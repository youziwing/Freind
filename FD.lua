local plrs = game:GetService("Players")
local hs = game:GetService("HttpService")

local function getLabel(p)
    local ok, body = pcall(httpget, "https://users.roblox.com/v1/users/" .. p.UserId)
    if not ok or body == "" then return p.Name end
    local ok2, data = pcall(function() return hs:JSONDecode(body) end)
    if not ok2 or not data or not data.displayName then return p.Name end
    if data.displayName ~= p.Name then
        return data.displayName .. " (@" .. p.Name .. ")"
    end
    return p.Name
end

local function getFriends(uid)
    local ok, body = pcall(httpget, "https://friends.roblox.com/v1/users/" .. uid .. "/friends")
    if not ok or body == "" then return nil end
    local ok2, data = pcall(function() return hs:JSONDecode(body) end)
    if not ok2 or not data or not data.data then return nil end
    local t = {}
    for _, v in ipairs(data.data) do t[v.id] = true end
    return t
end

local players = plrs:GetPlayers()
print("[friend detector] scanning " .. #players .. " players...")

local maps, labels, failed = {}, {}, 0

for _, p in ipairs(players) do
    local ids = getFriends(p.UserId)
    if ids then maps[p.UserId] = ids else failed += 1 end
    labels[p.UserId] = getLabel(p)
    task.wait(0.3)
end

local found = {}
for i = 1, #players do
    local a = players[i]
    if maps[a.UserId] then
        for j = i + 1, #players do
            local b = players[j]
            if maps[a.UserId][b.UserId] then
                table.insert(found, labels[a.UserId] .. " <-> " .. labels[b.UserId])
            end
        end
    end
end

if #found > 0 then
    print("[friend detector] found " .. #found .. " pair(s):")
    for _, pair in ipairs(found) do
        print("  " .. pair)
    end
else
    print("[friend detector] no pairs found")
end

if failed > 0 then
    print("[friend detector] " .. failed .. " player(s) failed to fetch")
end
