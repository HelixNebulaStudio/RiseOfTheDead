local Debugger = require(game.ReplicatedStorage.Library.Debugger).new(script);
--==
local modFactions = shared.require(game.ServerScriptService.ServerLibrary.Factions);
local modSafehomeService = shared.require(game.ServerScriptService.ServerLibrary.SafehomeService);

local FactionSafehome = {};
local WorldCore = nil;

--==
function FactionSafehome.onRequire(worldCore)
    WorldCore = worldCore;
    
    WorldCore.FactionGroupCache = nil;
    WorldCore.FactionSafehomeClass = nil;

    WorldCore.GetFactionSafehomeClass = FactionSafehome.GetFactionSafehomeClass;
    WorldCore.loadFactionSafehome = FactionSafehome.loadFactionSafehome;
end

function FactionSafehome.GetFactionSafehomeClass(self: any): any
    return self.FactionSafehomeClass;
end

function FactionSafehome.loadFactionSafehome(self: any, headquarterData)
    if self.FactionSafehomeClass then return end;

    local factionTag: string = headquarterData.FactionTag;
    if factionTag == nil then return end;

    Debugger:Warn("Loading faction headquarter", headquarterData);
    workspace:SetAttribute("FactionHeadquarters", factionTag);

    local factionGroup = modFactions.Get(factionTag);
    if factionGroup == nil then Debugger:Warn("Failed to load faction group"); return end;

    self.FactionGroupCache = factionGroup;

    local ownerPlayer = game.Players:GetPlayerByUserId(tonumber(factionGroup.Owner));
    local factionColor = Color3.fromHex(factionGroup.Color);
    workspace:SetAttribute("FactionColor", factionColor);

    local activeSafehomeId = factionGroup.SafehomeId or "default";

    local safehomeClass = modSafehomeService.SafehomeClass.new(nil, Vector2.zero);
    safehomeClass.FactionTag = factionTag;
    self.FactionSafehomeClass = safehomeClass;

    safehomeClass:ChangeMap(activeSafehomeId);
    Debugger:StudioLog(`loadSafehome`, safehomeClass);

    local safehomeCustomizations = {Customization=factionGroup.SafehomeCustomizations;};
    safehomeClass:LoadCustomization(safehomeCustomizations);

    Debugger:Log("Host data Safehome activeSafehomeId", activeSafehomeId);
    
    local spawnAtt = safehomeClass:GetNpcSpot("Patrick");
    local patrickNpcClass: NpcClass = shared.modNpcs.spawn2{
        Name = "Patrick";
        CFrame = spawnAtt.WorldCFrame;
    }
    safehomeClass:AddNpc(patrickNpcClass);
end


return FactionSafehome;