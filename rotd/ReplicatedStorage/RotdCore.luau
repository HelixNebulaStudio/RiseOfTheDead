local Debugger = require(game.ReplicatedStorage.Library.Debugger).new(script);
--==
local RunService = game:GetService("RunService");
local GroupService = game:GetService("GroupService");
local CollectionService = game:GetService("CollectionService");

local RotdCore = {};
local random = Random.new();
--==
local modGlobalVars = shared.require(game.ReplicatedStorage.GlobalVariables);
modGlobalVars.DevVersion="3.1.x";
modGlobalVars.GameVersion = "3.1";
modGlobalVars.GameBuild = "11";
modGlobalVars.ModeVerLabel = `$Fps fps\t$UpTime\tRotd $GameVersion $BranchName $IsMobile`;

--==
local modBranchConfigurations = shared.require(game.ReplicatedStorage.Library:WaitForChild("BranchConfigurationsRotd"));
local modRemotesManager = shared.require(game.ReplicatedStorage.Library.RemotesManagerRotd);
local modOnEventsHandlers = shared.require(game.ReplicatedStorage.Library.OnEventHandlersRotd);
local modPlayers = shared.require(game.ReplicatedStorage.Library.PlayersRotd);
local modItemsLibrary = shared.require(game.ReplicatedStorage.Library.ItemsLibraryRotd);
local modStoragePresetsLibrary = shared.require(game.ReplicatedStorage.Library.StoragePresetsLibraryRotd);
local modBlueprintLibrary = shared.require(game.ReplicatedStorage.Library.BlueprintLibraryRotd);
local modRewardsLibrary = shared.require(game.ReplicatedStorage.Library.RewardsLibraryRotd);
local modEquipmentClass = shared.require(game.ReplicatedStorage.Library.EquipmentClassRotd);
local modClothingLibrary = shared.require(game.ReplicatedStorage.Library.ClothingLibraryRotd);
local modWeaponsLibrary = shared.require(game.ReplicatedStorage.Library.WeaponsLibraryRotd);
local modToolsLibrary = shared.require(game.ReplicatedStorage.Library.ToolsLibraryRotd);
local modInteractables = shared.require(game.ReplicatedStorage.Library.InteractablesRotd);
local modUsableItems = shared.require(game.ReplicatedStorage.Library.UsableItemsRotd);
local modItemModsLibrary = shared.require(game.ReplicatedStorage.Library.ItemModsLibraryRotd);
local modBattlePassLibrary = shared.require(game.ReplicatedStorage.Library.BattlePassLibraryRotd);
local modItemSkinsLibrary = shared.require(game.ReplicatedStorage.Library.ItemSkinsLibraryRotd);
local modItemModifierClass = shared.require(game.ReplicatedStorage.Library.ItemModifierClassRotd);
local modItemUnlockablesLibrary = shared.require(game.ReplicatedStorage.Library.ItemUnlockablesLibraryRotd);
local modStatusLibrary = shared.require(game.ReplicatedStorage.Library.StatusLibraryRotd);
local modCrateLibrary = shared.require(game.ReplicatedStorage.Library.CrateLibraryRotd);
local modAchievementLibrary = shared.require(game.ReplicatedStorage.Library.AchievementLibraryRotd);
local modMissionLibrary = shared.require(game.ReplicatedStorage.Library.MissionLibraryRotd);
local modSettings = shared.require(game.ReplicatedStorage.Library.SettingsRotd);
local modSafehomesLibrary = shared.require(game.ReplicatedStorage.Library.SafehomesLibrary);
local modStatusEffects = shared.require(game.ReplicatedStorage.Library.StatusEffectsRotd);
local modWorldCoreClass = shared.require(game.ReplicatedStorage.Library.WorldCoreClassRotd);
local modGameModeLibrary = shared.require(game.ReplicatedStorage.Library.GameModeLibrary);
local modEmotesCommsLibrary = shared.require(game.ReplicatedStorage.Library.EmoteCommsLibraryRotd);
local modSkillTreeLibrary = shared.require(game.ReplicatedStorage.Library.SkillTreeLibraryRotd);
local modGpsLibrary = shared.require(game.ReplicatedStorage.Library.GpsLibrary);
local modFactionsLibrary = shared.require(game.ReplicatedStorage.Library.FactionsLibraryRotd);
local modNpcProfileLibrary = shared.require(game.ReplicatedStorage.Library.NpcProfileLibraryRotd);
local modFarmingSystem = shared.require(game.ReplicatedStorage.Library.FarmingSystem);
local modConfigurations = shared.require(game.ReplicatedStorage.Library.Configurations);
local modItemSkinWear = shared.require(game.ReplicatedStorage.Library.ItemSkinWear);
local modReplicationManager = shared.require(game.ReplicatedStorage.Library.ReplicationManager);
local modRandomWorldEvents = shared.require(game.ReplicatedStorage.Library.RandomWorldEvents);

if RunService:IsServer() then
    local modProfile = shared.require(game.ServerScriptService.ServerLibrary.ProfileRotd);
    local modGameSave = shared.require(game.ServerScriptService.ServerLibrary.GameSaveRotd);
    local modApiRequestLibrary = shared.require(game.ServerScriptService.ServerLibrary.ApiRequestLibraryRotd);
    local modItemDrops = shared.require(game.ServerScriptService.ServerLibrary.ItemDropsRotd);
    local modShopSystem = shared.require(game.ServerScriptService.ServerLibrary.ShopSystem);
    local modGameModeManager = shared.require(game.ServerScriptService.ServerLibrary.GameModeManager);
    local modAnalyticsService = shared.require(game.ServerScriptService.ServerLibrary.AnalyticsService);
    local modMatchMakingService = shared.require(game.ServerScriptService.ServerLibrary.MatchMakingServiceRotd);

            
    local modItemDrops = shared.require(game.ServerScriptService.ServerLibrary.ItemDrops);
    
    modMission = shared.require(game.ServerScriptService.ServerLibrary.Mission);
    modEvents = shared.require(game.ServerScriptService.ServerLibrary.Events);
    modServerManager = shared.require(game.ServerScriptService.ServerLibrary.ServerManager);
    modLeaderboardService = shared.require(game.ReplicatedStorage.Library.LeaderboardService);
    modLiveLoggingService = shared.require(game.ServerScriptService.ServerLibrary.LiveLoggingServiceRotd);
    modCombatAnalytics = shared.require(game.ServerScriptService.ServerLibrary.CombatAnalytics);

    
    modAnalyticsService:InitCurrencies{
        Money = "Money";
        Perks = "Perks";
        TweakPoints = "TweakPoints";
        Gold = "Gold";
        PlayPoints = "PlayPoints";
        FactionMoney = "FactionMoney";
    };
    modAnalyticsService:InitOnBoardingSteps{
        ClickPlay = 1;

        Mission1_WakeUp = 2;
        Mission1_TakePistol = 3;
        Mission1_EquipPistol = 4;
        Mission1_Complete = 5;

        Mission2_WakeUp = 6;
        Mission2_TalkToMason = 7;
        Mission2_ExitBedroom = 8;
        Mission2_DrDeniskiHeal = 9;
        Mission2_PurchaseAmmo = 10;
        Mission2_KillTenZombies = 11;
        Mission2_Complete = 12;

        Mission5_Start = 13;
        Mission5_CheckBlueprintCost = 14;
        Mission5_BuildDamageMod = 15;
        Mission5_CollectDamageMod = 16;
        Mission5_Complete = 17;

        Mission6_Start = 18;
        Mission6_DestroyedBarricade = 19;
        Mission6_Complete = 20;

        Mission7_Start = 21;
        Mission7_EnteredBossFight = 22;
        Mission7_DefeatedBoss = 23;
        Mission7_UnlockedBloxmartGate = 24;
        Mission7_Complete = 25;
    };

    modShopSystem = shared.require(game.ServerScriptService.ServerLibrary.ShopSystem);
    modShopSystem.RegisterActionHandler("shopopen", function(player, ...)
		modStatusEffects.DirectCamera(player, nil);
	end)

end

function RotdCore.OnPlayerAdded(player: Player)
    task.spawn(modRandomWorldEvents.start);

    if RunService:IsServer() then
        local modStorage = shared.modStorage;
        local playerClass: PlayerClass = modPlayers.get(player);

        local profile = shared.modProfile.new(player);
        local gameSave: GameSaveRotd = profile:GetActiveSave();
        
        local inventory = gameSave.Inventory;
        inventory.OnItemAdded:Connect(function(storageItem, quantity)
            if storageItem == nil then return end;
            modItemSkinWear.Generate(player, storageItem);
            
            local existCount = 0;
            for storgeId, storage in pairs(modStorage.getPrivateStorages(player)) do
                local storageItem = storage:Find(storageItem.ID);
                
                if storageItem == nil then continue end;
                existCount = existCount+1;
                if existCount > 1 then
                    break;
                end
            end
            
            if existCount > 1 then
                local lastOp = "";
                if inventory.LastRemote then
                    lastOp = table.concat(inventory.LastRemote, ", ");
                end
                modLiveLoggingService.post(
                    "ViolationLogs", 
                    `{player.Name} Dup: {storageItem.ItemId} Count: {existCount} Remote: {lastOp}`
                );
            end
        end)
        
        local healthComp = playerClass.HealthComp;
        
        healthComp.OnHealthChanged:Connect(function(curHealth, prevHealth, reason)
            if not game.Players:IsAncestorOf(player) then return end;

            gameSave.LastHealth = math.ceil(curHealth);
        end)
        playerClass.OnIsDeadChanged:Connect(function(isDead)
            if isDead then return end;
            if not game.Players:IsAncestorOf(player) then return end;

            gameSave.LastHealth = healthComp.MaxHealth*0.1;
            if gameSave.AddStat then gameSave:AddStat("Death", 1); end;
        end)


        --== Auto-savecycle;
        task.spawn(function()
            repeat
                if profile and (os.time() - profile.LastOnline) > 300 then
                    profile.LastOnline = os.time();
                    profile:Save(); -- Auto save
                end
                if profile then profile:SyncMastery(); end
                
                task.wait(60);
                if not game.Players:IsAncestorOf(player) then
                    break;
                end
            until shared.modProfile:Find(player.Name) == nil;
            
            inventory.OnItemAdded:Destroy();
        end)

        local joinData = player:GetJoinData();
        local teleportData = joinData.TeleportData;
        if teleportData and teleportData.PreviousWorldName then
            profile.PreviousWorldName = teleportData.PreviousWorldName;
        end
        profile:InitMessaging();

        if gameSave then
            gameSave.Missions:InitObjectivesTracker(); -- Activate objectives tracker;
            if shared.WorldName == "TheWarehouse" then
                local MISSION_WHERE_AM_I_ID = 2;
                local whereAmIMission = gameSave.Missions:Get(MISSION_WHERE_AM_I_ID);
                if whereAmIMission == nil then 
                    modMission:StartMission(player, MISSION_WHERE_AM_I_ID);
                end
            end
            gameSave:CalculateLevel();
        end
        
        
        task.spawn(function()
            local groupData = GroupService:GetRolesInGroupAsync(player.UserId, 4573862);
            Debugger:Warn(`Fetched GroupData`, groupData);
            
            if groupData then
                if groupData.IsMember then
                    if gameSave then
                        gameSave:AwardAchievement("gromem");
                    end
                end

                local rolesList = groupData.Roles;
                local highestRank = 0;
                local highestRole = nil;
                for a=1, #rolesList do
                    local roleInfo = rolesList[a];

                    if roleInfo.Rank > highestRank then
                        highestRole = roleInfo;
                        highestRank = roleInfo.Rank;
                    end
                end

                if highestRole then
                    profile.GroupRank = highestRole.Rank;
                end
            end;

            if modBranchConfigurations.WorldType == modBranchConfigurations.WorldTypes.Dev
            and profile.GroupRank < 200 
            and player.UserId > 0 then
                player:Kick();

                modLiveLoggingService.post(
                    "ViolationLogs", 
                    `{player.Name} Attempt to join dev world: {shared.WorldName}`
                );
            end
            
            if shared.WorldName == "Main Menu" then return end;
        end)
        
        
        if #game.Players:GetPlayers() > 1 and shared.WorldName ~= "Safehome" then
            local joinData = player:GetJoinData();
            if joinData.SourcePlaceId and modBranchConfigurations.GetWorldDisplayName(joinData.SourcePlaceId) ~= "Main Menu" then
                local worldId = modBranchConfigurations.GetWorldName(joinData.SourcePlaceId);
                local worldName = worldId and modBranchConfigurations.GetWorldDisplayName(worldId) or worldId;
                shared.Notify(game.Players:GetPlayers(), player.Name.." has arrived from "..(worldName or "unknown")..".", "Inform");
                Debugger:Log(player.Name," has arrived from",worldName,".");
            else
                shared.Notify(game.Players:GetPlayers(), player.Name.." has entered the game.", "Inform");
                Debugger:Log(player.Name.." has entered the game.");
            end
        end
        
        local arTick = tick();
        while game.Players:GetAttribute("AutoRespawn") ~= true do
            task.wait();
            if not game.Players:IsAncestorOf(player) then
                break;
            else
                if (tick()-arTick) >= 60 then
                    Debugger:StudioWarn("Init spawn waiting for AutoRespawn attribute (",player,").");
                    arTick = tick();
                end
            end
        end
        
        if game.Players:IsAncestorOf(player) then
            if (RotdCore :: any).CancelHMSpawn(player) then return; end
            if game.Players:GetAttribute("AutoRespawn") == true then
                playerClass:Spawn();
            end
        end

    elseif RunService:IsClient() then
    end
end

function RotdCore.OnCharacterAdded(player, character)
    if RunService:IsServer() then
        local modProfile = shared.modProfile;
        local templateOverHeadNameDisplay = game.ReplicatedStorage.Prefabs.Hud:WaitForChild("NameDisplay");

        local playerClass: PlayerClass = modPlayers.get(player);
        local healthComp: HealthComp = playerClass.HealthComp;

        local profile = modProfile:Get(player);
        local gameSave = profile:GetActiveSave();
        local traderProfile = profile.Trader;

        profile:RefreshSettings();
        profile:UpdateTrustLevel();
        traderProfile:SyncGold();

        local humanoid = character:WaitForChild("Humanoid");
        humanoid.NameDisplayDistance = 0;

        local rootPart = character:WaitForChild("HumanoidRootPart");
        local spawnPos = rootPart.Position;

        local ff = Instance.new("ForceField");
        ff.Name = "SpawnProtection";
        ff.Visible = false;
        ff.Parent = character;

        if RunService:IsStudio() then
            ff:Destroy();
        else
            game.Debris:AddItem(ff, modConfigurations.SpawnProtectionTimer or 10);
        end

        if gameSave then
            gameSave.LastHealth = math.max(10, gameSave.LastHealth or 10);
            local lastSavedHealth = gameSave.LastHealth;
            profile.Cache.LoadHealth = lastSavedHealth;

            local spawnId = gameSave.Spawn;

            if modMission:IsComplete(player, 1) then
                gameSave:AwardAchievement("whami", false);
            end
            if not modMission:IsComplete(player, 7) and modBranchConfigurations.WorldName == "TheWarehouse" then
                gameSave.Spawn = nil;
                spawnId = nil;
            end
            Debugger:Log("Spawning player (",player.Name,") on spawn id (",spawnId,").");

            local setSpawnCFrame = nil;
            if spawnId and workspace:FindFirstChild(spawnId) then
                local spawnPart = workspace[spawnId];

                local worldSpaceSize = spawnPart.CFrame:vectorToWorldSpace(spawnPart.Size);
                worldSpaceSize = Vector3.new(math.abs(worldSpaceSize.X), math.abs(worldSpaceSize.Y), math.abs(worldSpaceSize.Z));

                local newSpawnCFrame = spawnPart.CFrame * CFrame.new(random:NextNumber(-worldSpaceSize.X/2, worldSpaceSize.X/2), 2.35, random:NextNumber(-worldSpaceSize.Z/2, worldSpaceSize.Z/2));
                setSpawnCFrame = newSpawnCFrame;
            end
            if shared.WorldName == "Safehome" then
                local safehomeClass = shared.WorldCore and (shared.WorldCore:GetSafehomeClass(player) or shared.WorldCore:GetFactionSafehomeClass());
                local safehomeSpawnCf = safehomeClass and safehomeClass:GetSpawnCFrame();
                if safehomeSpawnCf then
                    setSpawnCFrame = safehomeSpawnCf;
                    Debugger:Log("Safehome spawn location set.");
                end
            end
            if gameSave.Gps ~= "" then
                local gpsLib = modGpsLibrary:Find(gameSave.Gps);
                if gpsLib and gpsLib.Position and gpsLib.WorldName == shared.WorldName then
                    setSpawnCFrame = CFrame.new(gpsLib.Position);
                    gameSave.Gps = "";
                    Debugger:Log("Gps spawn location set.");

                end
            end
            if setSpawnCFrame then
                Debugger:Log("Spawning on spawnId:", spawnId);

            else
                local spawnPart = nil;

                local availableSpawns = {};
                for _, obj in pairs(workspace:GetChildren()) do
                    if obj:IsA("SpawnLocation") and obj.Enabled then
                        table.insert(availableSpawns, obj);
                    end
                end
                spawnPart = #availableSpawns > 0 and availableSpawns[math.random(1, #availableSpawns)] or nil;

                if spawnPart then
                    local worldSpaceSize = spawnPart.CFrame:vectorToWorldSpace(spawnPart.Size);
                    worldSpaceSize = Vector3.new(math.abs(worldSpaceSize.X), math.abs(worldSpaceSize.Y), math.abs(worldSpaceSize.Z));

                    local newSpawnCFrame = spawnPart.CFrame * CFrame.new(random:NextNumber(-worldSpaceSize.X/2, worldSpaceSize.X/2), 2.35, random:NextNumber(-worldSpaceSize.Z/2, worldSpaceSize.Z/2));
                    setSpawnCFrame = newSpawnCFrame;
                    Debugger:Log("Spawning on random.");
                else
                    setSpawnCFrame = CFrame.new(0, 10, 0);
                    Debugger:Log("Spawning on origin.");
                end
            end

            profile.SpawnCFrame = setSpawnCFrame;
            playerClass.SpawnCFrame = setSpawnCFrame;
            spawnPos = setSpawnCFrame.Position;

            task.delay(0, function()
                playerClass:SetCFrame(setSpawnCFrame);
            end)

            gameSave:SumMasteries();

            local perkCupcakes = modEvents:GetEvent(player, "perkCupcakes");

            if perkCupcakes ~= nil then
                if perkCupcakes.Remaining > 0 then
                    task.spawn(function()
                        task.wait(5);
                        shared.Notify(player, "Your max perks have been turned into cupcakes, talk to Mason to claim them! Remaining: ".. (perkCupcakes.Remaining or 0), "Inform");

                    end)
                end

            else
                local playerPerks = gameSave:GetStat("Perks");
                if playerPerks > modGlobalVars.MaxPerks then
                    local perkCupcakes = modEvents:GetEvent(player, "perkCupcakes");

                    if perkCupcakes == nil then
                        local cupcakesCount = 0;

                        if playerPerks > modGlobalVars.MaxPerks then
                            cupcakesCount = math.floor((playerPerks-modGlobalVars.MaxPerks)/1000);
                            playerPerks = playerPerks -(1000 * cupcakesCount);
                        end

                        if cupcakesCount > 0 then
                            gameSave:AddStat("Perks", cupcakesCount * -1000);
                            modEvents:NewEvent(player, {Id="perkCupcakes"; Max=cupcakesCount; Remaining=cupcakesCount;});
                        end
                    end
                end

            end

            local customizePacks = modItemsLibrary.Library:ListByKeyValue("UnlockPack", function(value)
                return value ~= nil;
            end)

            local function unlockCodex(packId, packType)
                for a=1, #customizePacks do
                    local itemLib = customizePacks[a];
                    if itemLib.UnlockPack and itemLib.UnlockPack.Type == packType and itemLib.UnlockPack.Id == packId then

                        profile:UnlockItemCodex(itemLib.Id);

                        break;
                    end
                end
            end

            for packId, _ in pairs(profile.ColorPacks) do
                unlockCodex(packId, "Color");
            end
            for packId, _ in pairs(profile.SkinsPacks) do
                unlockCodex(packId, "Skin");
            end

            for baseItemId, list in pairs(profile.ItemUnlockables) do
                for itemId, _ in pairs(list) do
                    profile:UnlockItemCodex(itemId);
                end
            end

        end

        -- Delete ff;
        task.spawn(function()
            task.wait(10);
            if not player:IsDescendantOf(game.Players) then return end;
            while player:IsDescendantOf(game.Players) do
                local newPos = rootPart.Position;
                if (newPos-spawnPos).Magnitude > 16 then
                    break;
                end
                task.wait(1);
            end
            game.Debris:AddItem(ff, 1);
        end)


        local missionProfile = modMission.GetMissions(player.Name);
        if missionProfile then missionProfile:UpdateObjectives(); end

        task.spawn(function()
            local nameTagDisplay = templateOverHeadNameDisplay:Clone();
            nameTagDisplay.Parent = rootPart;
            nameTagDisplay.Adornee = rootPart;

            profile:RefreshPlayerTitle();
            nameTagDisplay:SetAttribute("ConfigShowNameDisplays", modConfigurations.ShowNameDisplays);

            CollectionService:AddTag(nameTagDisplay, "PlayerNameDisplays");
            local objectTag = Instance.new("ObjectValue");
            objectTag.Name = "PlayerTag";
            objectTag.Value = player;
            objectTag.Parent = nameTagDisplay;

            if profile.GamePass.PortableWorkbench then
                gameSave:AwardAchievement("theeng");
            end
            if profile.GamePass.VipTraveler then
                gameSave:AwardAchievement("viptra");
            end
        end)

        modLeaderboardService.Update();
    elseif RunService:IsClient() then
    end
end

function RotdCore.OnPlayerRemoving(player)
    if RunService:IsServer() then
        local playerClass = modPlayers.get(player);

        if shared.WorldName ~= "Safehome" then
            local exitMsg = false;
            if playerClass and playerClass.IsTeleporting and playerClass.TeleportPlaceId then
                local worldId = modBranchConfigurations.GetWorldName(playerClass.TeleportPlaceId);
                local worldName = (modBranchConfigurations.GetWorldDisplayName(worldId) or worldId);

                shared.Notify(game.Players:GetPlayers(), player.Name.." leaving to "..worldName..".", "Inform");
                Debugger:Log(player.Name.." leaving to "..worldName..".");

                exitMsg = true;
            end
            if not exitMsg then
                shared.Notify(game.Players:GetPlayers(), player.Name.." has left the game.", "Inform");
                Debugger:Log(player.Name.." has left the game.");
            end
        end
    elseif RunService:IsClient() then
    end
end

function RotdCore.onRequire()
    Debugger:Print("RotdCore onRequire.");

    if RunService:IsServer() then
        shared.require(game.ServerScriptService.ServerLibrary.WorldNaturalResource);
                        
        local remotes = game.ReplicatedStorage.Remotes;
        local remoteWorldTravelRequest = remotes.Interactable.WorldTravelRequest;

        local travelDebounce = {};

        -- MARK: Safehome travel
        local function sendSafehomeTravelRequest(player: Player, targetPlayer: Player)
            local profile = shared.modProfile:Get(player);
            if profile == nil then return end;

            if profile.LastPlayerTravelRequest and tick()-profile.LastPlayerTravelRequest < 20 then
                shared.Notify(player, "Please wait before sending another travel request.", "Negative");
                return;
            end
            profile.LastPlayerTravelRequest = tick();

            local targetProfile = shared.modProfile:Get(targetPlayer);
            if targetProfile == nil then return end;

            if targetProfile.Settings and targetProfile.Settings.DisabledTravelRequests == 1 then
                shared.Notify(player, targetPlayer.Name.." has travel requests disabled.", "Negative");
                return;
            end

            if targetProfile.TravelRequests == nil then targetProfile.TravelRequests = {} end;

            local requestData = {
                VisitorId=player.UserId;
                UserName=player.Name;
                PlaceId=game.PlaceId;
            };
            targetProfile.TravelRequests[player.Name] = requestData;

            local remoteTravelRequest = modRemotesManager:Get("TravelRequest");
            remoteTravelRequest:FireClient(targetPlayer, requestData);

            shared.Notify(targetPlayer, player.Name.." is requesting to travel to you. Check "..player.Name.." in the social menu.", "Inform");
            shared.Notify(player, "Travel request sent to "..targetPlayer.Name..".", "Inform");
        end

        local function acceptSafehomeTravelRequest(player: Player, requester: Player)
            local profile = shared.modProfile:Get(player);
            if profile == nil or profile.TravelRequests == nil then return end;

            if profile.TravelRequests[requester.Name] == nil then
                shared.Notify(player, "No travel request from "..requester.Name..".", "Negative");
                return;
            end

            local targetClass: PlayerClass = shared.modPlayers.get(player);
            local targetCf = targetClass and targetClass:GetCFrame();
            if targetCf == nil then
                shared.Notify(player, "Could not find your position.", "Negative");
                return;
            end

            local requesterClass: PlayerClass = shared.modPlayers.get(requester);
            if requesterClass then
                requesterClass.SafeCFrame = targetCf;
                requesterClass:SetCFrame(targetCf);
                shared.Notify(requester, "Traveling to "..player.Name.."..", "Positive");
            end

            profile.TravelRequests[requester.Name] = nil;
        end

        function remoteWorldTravelRequest.OnServerInvoke(player, travelType, data)
            local canFastTravel = modMission.canFastTravel(player, function(missionLib)
                shared.Notify(player, `Can not travel to people when mission "{missionLib.Name}" is active.`, "Negative");
            end);
            if not canFastTravel then
                return;
            end

            if travelDebounce[player.Name] and tick()-travelDebounce[player.Name] < 30 then return end;
            travelDebounce[player.Name] = tick();
            
            local profile: ProfileRotd = shared.modProfile:Get(player) :: ProfileRotd;
            
            local success = false;
            if travelType == "Social" then
                local targetName = data;
                if game.Players:FindFirstChild(targetName) then

                    if shared.WorldName == "Safehome" then
                        travelDebounce[player.Name] = nil;
                        sendSafehomeTravelRequest(player, game.Players:FindFirstChild(targetName) :: Player);
                        return;
                    end

                    shared.Notify(player, "Player is in the same world.", "Negative");
                    return;
                end
                
                local gameSave: GameSaveRotd = profile:GetActiveSave() :: GameSaveRotd;
                local beginningMission = gameSave and gameSave.Missions:Get(1);
                
                if beginningMission and beginningMission.Type == 3 then
                    success = modServerManager:TravelToPlayer(player, targetName);
                else
                    shared.Notify(player, "You can't join a friend yet. Start campaign first.", "Negative");
                end
                
            elseif travelType == "TravelRequest" then
                local targetName = data;
                
                if game.Players:FindFirstChild(targetName) then

                    if shared.WorldName == "Safehome" then
                        travelDebounce[player.Name] = nil;
                        sendSafehomeTravelRequest(player, game.Players:FindFirstChild(targetName) :: Player);
                        return;
                    end

                    shared.Notify(player, "Player is in the same world.", "Negative");
                    return;
                end

                modServerManager:SendTravelRequest(player, targetName);
                
            elseif travelType == "AcceptTravel" then
                local targetName = data;
                
                if game.Players:FindFirstChild(targetName) then

                    if shared.WorldName == "Safehome" then
                        travelDebounce[player.Name] = nil;
                        acceptSafehomeTravelRequest(player, game.Players:FindFirstChild(targetName) :: Player);
                        return;
                    end

                    shared.Notify(player, "Player is in the same world.", "Negative");
                    return;
                end

                modServerManager:AcceptTravelRequest(player, targetName);
                
            elseif travelType == "Interact" then
                local src = data;
                local part = src and src.Parent;
                
                if part == nil or player:DistanceFromCharacter(part:IsA("Model") and part:GetPrimaryPartCFrame().Position or part.Position) > 17 then
                    return "Too far from object.";
                end;
                
                local interactData = shared.saferequire(player, src);
                if interactData then
                    local gameSave: GameSaveRotd = profile:GetActiveSave() :: GameSaveRotd;

                    if interactData.SetSpawn and profile and gameSave then
                        gameSave.Spawn = interactData.SetSpawn;
                        Debugger:StudioWarn(`Set spawn from ({gameSave.Spawn}) to (Travel = {interactData.SetSpawn})`);
                    end

                    success = modServerManager:Travel(player, interactData.WorldId);
                end;
                
            end

            travelDebounce[player.Name] = nil;
            return success;
        end


    end
end

Debugger:Print("Init RotdCore.");
return RotdCore;