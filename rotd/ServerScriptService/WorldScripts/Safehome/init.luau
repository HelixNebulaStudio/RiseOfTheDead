local Debugger = require(game.ReplicatedStorage.Library.Debugger).new(script);
--==
local RunService = game:GetService("RunService");

local modRemotesManager = shared.require(game.ReplicatedStorage.Library.RemotesManager);

local modFactions;

if RunService:IsClient() then
    localPlayer = game.Players.LocalPlayer;

    modMarkers = shared.require(game.ReplicatedStorage.Library.Markers);

elseif RunService:IsServer() then
    modFactions = shared.require(game.ServerScriptService.ServerLibrary.Factions);

end

local WorldCore = shared.require(game.ReplicatedStorage.Library.WorldCoreClassRotd).new(script);

function WorldCore.onRequire()
    if RunService:IsServer() then
        local modDeadZone = shared.require(script.DeadZone, WorldCore);
        local modFactionSafehome = shared.require(script.FactionSafehome, WorldCore);
        local modPlayerSafehome = shared.require(script.PlayerSafehome, WorldCore);

        local remoteSafehomeRequest = modRemotesManager:Get("SafehomeRequest");

        function WorldCore:applySeasonColors(target: Instance): ()
            local isWinter = workspace:GetAttribute("Season") == "Winter";
            local grassColor = isWinter and Color3.fromRGB(255, 255, 255) or modDeadZone.GRASS_COLOR;

            local function apply(part: BasePart)
                if part.Material == Enum.Material.Grass then
                    part.Color = grassColor;
                    if isWinter then
                        part.Material = Enum.Material.Snow;
                    end
                end
            end

            if target:IsA("BasePart") then apply(target); return; end
            for _, descendant in ipairs(target:GetDescendants()) do
                if descendant:IsA("BasePart") then
                    apply(descendant);
                end
            end
        end

        WorldCore:initDeadzoneChunks();

        shared.modEngineCore:ConnectOnPlayerAdded(script, function(player: Player)
            local joinData = player:GetJoinData();
            local teleportData = joinData.TeleportData;

            local headquarterData = teleportData and teleportData.FactionHeadquarter or nil;

            if headquarterData == nil and workspace:GetAttribute("TestFactionHq") == true and RunService:IsStudio() then
                local factionUser = modFactions.GetUser(player.UserId);
                headquarterData = {
                    FactionTag = factionUser and factionUser.IsInFaction and factionUser.Tag or "nofactiontag_headquarterData";
                    FactionOwnerId = "16170943";
                    SafehomeId = "default";
                };
            end

            if headquarterData then
                WorldCore:loadFactionSafehome(headquarterData);
                return;
            end

            local chunkVec = WorldCore:AllocateChunk();
            WorldCore:loadSafehome(player, chunkVec);

            local profile: ProfileRotd = shared.modProfile:WaitForProfile(player) :: ProfileRotd;
            if profile == nil then return end;

            local gameSave: GameSaveRotd = profile:GetActiveSave() :: GameSaveRotd;
            if gameSave == nil then return end;

            local safehomeData = profile.Safehome;
            safehomeData:Init();

            if gameSave.Storages and gameSave.Storages.Freezer == nil then
                gameSave.Storages.Freezer = shared.modStorage.new("Freezer", "Freezer", player);
            end

            if gameSave.Storages.Freezer then
                local freezerStorage = gameSave.Storages.Freezer;
                freezerStorage.OnChanged:Connect(safehomeData.UpdateFoodSupply);
                task.delay(5, function()
                    safehomeData.UpdateFoodSupply();
                end)

                pcall(function() remoteSafehomeRequest:InvokeClient(player, safehomeData); end)
            end

        end, 999);

        workspace:WaitForChild("SpawnLocation").Transparency = 1;

    elseif RunService:IsClient() then

        local friendIds = {};
        local friendsLoaded = false;

        local function refreshFriends()
            local friends = {};
            local success, err = pcall(function()
                friends = localPlayer.UserId > 0 and localPlayer:GetFriendsOnlineAsync() or {};
            end)
            if not success then Debugger:Warn("Failed to get friends online", err); end;

            friendIds = {};
            for _, friend in friends do
                friendIds[friend.VisitorId] = true;
            end
            friendsLoaded = true;
        end

        local function removeNonFriend(player: Player)
            if localPlayer == nil or player == localPlayer then return end;
            if friendIds[player.UserId] then
                Debugger:StudioLog(`Skipped destroy local friend {player}`);
                return;
            end;

            Debugger:StudioLog(`Destroyed local player {player}`);
            player:Destroy();
        end

        task.spawn(function()
            refreshFriends();
            for _, player in game.Players:GetPlayers() do
                removeNonFriend(player);
            end
        end)

        shared.modEngineCore:ConnectOnPlayerAdded(script, function(player: Player)
            if not friendsLoaded then
                refreshFriends();
            end
            removeNonFriend(player);
        end)

        shared.modPlayers.OnPlayerSpawn:Connect(function(playerClass: PlayerClass, character: Model)
            if playerClass:GetInstance() ~= localPlayer then return end; 

            local spawnCframe = character:GetPivot();

            local factionTag = workspace:GetAttribute("FactionHeadquarters");
            local factionColor = workspace:GetAttribute("FactionColor");
            local markerTag = factionTag or "Safehome";

            local markerPoint = spawnCframe.Position + Vector3.new(0, 10, 0);
            modMarkers.SetMarker(markerTag, markerPoint, markerTag, modMarkers.MarkerTypes.Waypoint);
            modMarkers.SetColor(markerTag, factionColor or Color3.fromRGB(110, 179, 217));
        end)
    end
end


return WorldCore;
