local Debugger = require(game.ReplicatedStorage.Library.Debugger).new(script);
--==
local modSafehomeService = shared.require(game.ServerScriptService.ServerLibrary.SafehomeService);

local PlayerSafehome = {};
local WorldCore = nil;
--==

function PlayerSafehome.onRequire(worldCore)
    WorldCore = worldCore;
    WorldCore.SafehomeClassList = worldCore.SafehomeClassList or {};

    WorldCore.GetSafehomeClass = PlayerSafehome.GetSafehomeClass;
    WorldCore.loadSafehome = PlayerSafehome.loadSafehome;
end

function PlayerSafehome.GetSafehomeClass(self: any, player: Player?): any
    if player == nil then return nil end;
    return self.SafehomeClassList[player];
end

function PlayerSafehome.loadSafehome(self: any, player: Player, chunkVec: Vector2)
    if self.SafehomeClassList[player] then return end;

    local profile: ProfileRotd = shared.modProfile:WaitForProfile(player) :: ProfileRotd;
    if profile == nil then return end;

    local safehomeData = profile.Safehome;

    local lastActive = safehomeData.LastActive or os.time();
    local activeSafehomeId = safehomeData.ActiveId;

    local safehomeClass = modSafehomeService.SafehomeClass.new(player, chunkVec);
    self.SafehomeClassList[player] = safehomeClass;

    player.Destroying:Once(function()
        self.SafehomeClassList[player] = nil;

        task.spawn(function()
            while self.IsChunkInUse(chunkVec, player) do
                task.wait(1);
            end

            safehomeClass:Destroy();
            self:FreeChunk(chunkVec);
        end);
    end);

    safehomeData:SetMetaSafehomeClass(safehomeClass);

    safehomeClass:ChangeMap(activeSafehomeId);
    Debugger:StudioLog(`loadSafehome`, safehomeClass);

    local npcNamesList = {};
    for npcName, npcData in pairs(safehomeData.Npc) do
        if npcData == nil or npcData.Active == nil then continue end;
        table.insert(npcNamesList, npcName);
    end
    safehomeClass:LoadNpcs(npcNamesList);

    local homeData = safehomeData.Homes[activeSafehomeId];
    safehomeClass:LoadCustomization(homeData);
end


return PlayerSafehome;
