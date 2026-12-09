local Debugger = require(game.ReplicatedStorage.Library.Debugger).new(script);
--==
local RunService = game:GetService("RunService");

local modBranchConfigurations = shared.require(game.ReplicatedStorage.Library.BranchConfigurations);
local modRemotesManager = shared.require(game.ReplicatedStorage.Library.RemotesManager);
local modSafehomesLibrary = shared.require(game.ReplicatedStorage.Library.SafehomesLibrary);
local modGarbageHandler = shared.require(game.ReplicatedStorage.Library.GarbageHandler);
local modMapLibrary = shared.require(game.ReplicatedStorage.Library.MapLibrary);

local modInteractables = shared.require(game.ReplicatedStorage.Library.Interactables);
local modDestructibles = shared.require(game.ReplicatedStorage.Entity.Destructibles);
local modDoors = shared.require(game.ReplicatedStorage.Entity.Doors);

local modVector = shared.require(game.ReplicatedStorage.Library.Util.Vector);

local SafehomeService = {};
SafehomeService.__index = SafehomeService;

function SafehomeService.onRequire()
    remoteSafehomeRequest = modRemotesManager:Get("SafehomeRequest");

    if RunService:IsClient() then return end;
    
	shared.modNpcs.OnNpcSpawn:Connect(function(npcClass: NpcClass)
        npcClass.Properties.InSafehome = true;

    end);
end

local CHUNK_SIZE = 512;

local function applySeasonColorsToGrassTerrain(grassTerrain: Instance)
    local worldCore = shared.WorldCore;
    if worldCore == nil or worldCore.applySeasonColors == nil then
        return;
    end

    worldCore:applySeasonColors(grassTerrain);
end

local function notifySafehomeChunkClaim(chunkVec: Vector2?, isClaimed: boolean)
    local worldCore = shared.WorldCore;
    if worldCore == nil or chunkVec == nil then return end;

    local notifyFunc = isClaimed and worldCore.ClaimSafehomeChunk or worldCore.ReleaseSafehomeChunk;
    if notifyFunc == nil then return end;

    local success, err = pcall(notifyFunc, worldCore, chunkVec);
    if not success then
        Debugger:Warn("Failed to notify safehome chunk state", err);
    end
end

local SafehomeClass = {};
SafehomeClass.__index = SafehomeClass;

function SafehomeClass.new(player: Player?, chunkVec: Vector2?)
    local resolvedChunkVec = chunkVec or Vector2.zero;

    local self = {
        IsLoading = false;
        IsSafehomeWorld = shared.WorldName == "Safehome";

        Owner = player;
        FactionTag = nil;
        MapId = nil;
        IsInspectOnly = false;

        ChunkVec = resolvedChunkVec;
        ChunkOffset = Vector3.new(resolvedChunkVec.X * CHUNK_SIZE, 0, resolvedChunkVec.Y * CHUNK_SIZE);
        MapLayerName = nil;

        Garbage = modGarbageHandler.new();

        SpawnBasePart = nil;
        SpawnLocation = nil;
        
        EnvironmentFolder = nil;
        DebrisFolder = nil;
        ClipsFolder = nil;
        InteractablesFolder = nil;
        WorldFolder = nil;
        CustomizableFolder = nil;

        LightSources = {};
        PartyLightsDebounce = false;
        PartyLightsActive = false;

        InteractConfigList = {};
        DestructConfigList = {};
        NpcClassList = {};
    };

    setmetatable(self, SafehomeClass);

    return self;
end

function SafehomeClass:GetFolderName(): string
    if self.FactionTag then
        return `Safehome_Faction_{self.FactionTag}`;
    elseif self.Owner then
        return `Safehome_{self.Owner.UserId}`;
    end
    return "Safehome_Unknown";
end

function SafehomeClass:GetLayerName(): string?
    if self.Owner then
        return `{self.Owner.Name} Safehome`;
    elseif self.FactionTag then
        return `{self.FactionTag} Headquarters`;
    end
    return nil;
end

function SafehomeClass:RegisterMapLayer()
    local layerName = self:GetLayerName();
    if layerName == nil then return end;

    if self.MapLayerName and self.MapLayerName ~= layerName then
        modMapLibrary:UnregisterLayer(self.MapLayerName);
    end

    local layerCFrame = CFrame.new(self.ChunkOffset);
    local layerSize = Vector3.new(CHUNK_SIZE, CHUNK_SIZE, CHUNK_SIZE);
    modMapLibrary:RegisterLayer(layerName, layerCFrame, layerSize);
    self.MapLayerName = layerName;
end

function SafehomeClass:Destroy()
    Debugger:Warn(`SafehomeClass:Destroy()`);
    notifySafehomeChunkClaim(self.ChunkVec, false);

    if self.MapLayerName then
        modMapLibrary:UnregisterLayer(self.MapLayerName);
        self.MapLayerName = nil;
    end

    self.Garbage:Destruct();
    table.clear(self.InteractConfigList);
    table.clear(self.DestructConfigList);

    for npcName, npcClass in pairs(self.NpcClassList) do
        npcClass:Destroy();
    end
    table.clear(self.NpcClassList);

    if self.Owner then
        self.Owner:SetAttribute("SafehomeMap", nil);

        local soundSystemName = `SafehomeSoundSystem_{self.Owner.UserId}`;
        local soundSystem = workspace:FindFirstChild(soundSystemName);
        if soundSystem then
            soundSystem:Destroy();
        end
    end

    self.Owner = nil;
end

--MARK: ChangeMap
function SafehomeClass:ChangeMap(mapId: string)
    if self.IsLoading then return end;
    self.IsLoading = true;

    mapId = mapId or "default";
    if self.MapId == mapId then
        self.IsLoading = false;
        return
    end;
    self.MapId = mapId;

    if self.FactionTag then
        workspace:SetAttribute("SafehomeMap", mapId);
    elseif self.Owner then
        self.Owner:SetAttribute("SafehomeMap", mapId);
    end

	local safehomeLib = modSafehomesLibrary:Find(mapId);
	if safehomeLib == nil then
        Debugger:Warn("Invalid safehome lib", mapId);
        self.IsLoading = false;
        return;
    end;

    for npcName, npcClass: NpcClass in pairs(self.NpcClassList) do
        npcClass.RootPart.Anchored = true;
    end
    table.clear(self.InteractConfigList);
    table.clear(self.DestructConfigList);
    
    self.Garbage:Destruct();

    self.SpawningPlatformFolder = nil;
    self.SpawnBasePart = nil;
    self.SpawnLocation = nil;
    self.EnvironmentFolder = nil;
    self.DebrisFolder = nil;
    self.ClipsFolder = nil;
    self.InteractablesFolder = nil;
    self.WorldFolder = nil;
    self.CustomizableFolder = nil;

    if self.IsSafehomeWorld then
        local TEMPLATE_SAFEHOME_MAPS = game.ServerStorage:WaitForChild("SafehomeMaps");
        local mapModel = TEMPLATE_SAFEHOME_MAPS:FindFirstChild(mapId);
        if mapModel == nil then
            Debugger:Warn("Missing safehome map", mapId);
            self.IsLoading = false;
            return;
        end

        local newMap: Model = mapModel:Clone();

        -- Move the whole map to the allocated chunk so multiple safehomes
        -- can coexist in the same world without overlapping.
        local offset = self.ChunkOffset;
        if offset ~= Vector3.zero then
            newMap:PivotTo(CFrame.new(offset));
        end

        -- Personal safehomes get their own container folders so that
        -- multiple safehomes in the same world do not collide.
        local useContainers = self.FactionTag == nil;
        if useContainers then
            local folderName = self:GetFolderName();

            self.EnvironmentFolder = Instance.new("Folder");
            self.EnvironmentFolder.Name = folderName;
            self.EnvironmentFolder.Parent = workspace.Environment;
            self.Garbage:Tag(self.EnvironmentFolder);

            self.DebrisFolder = Instance.new("Folder");
            self.DebrisFolder.Name = folderName;
            self.DebrisFolder.Parent = workspace.Debris;
            self.Garbage:Tag(self.DebrisFolder);

            self.ClipsFolder = Instance.new("Folder");
            self.ClipsFolder.Name = folderName;
            self.ClipsFolder.Parent = workspace.Clips;
            self.Garbage:Tag(self.ClipsFolder);

            self.InteractablesFolder = Instance.new("Folder");
            self.InteractablesFolder.Name = folderName;
            self.InteractablesFolder.Parent = workspace.Interactables;
            self.Garbage:Tag(self.InteractablesFolder);

            self.WorldFolder = Instance.new("Folder");
            self.WorldFolder.Name = folderName;
            self.WorldFolder.Parent = workspace;
            self.Garbage:Tag(self.WorldFolder);
        end

        local environmentTarget = self.EnvironmentFolder or workspace.Environment;
        local debrisTarget = self.DebrisFolder or workspace.Debris;
        local clipsTarget = self.ClipsFolder or workspace.Clips;
        local interactablesTarget = self.InteractablesFolder or workspace.Interactables;
        local worldTarget = self.WorldFolder or workspace;

        for _, obj in pairs(newMap:GetChildren()) do
            if obj.Name == "Environment" then
                for _, c in pairs(obj:GetChildren()) do
                    if c.Name == "FactionElements" and self.FactionTag == nil then
                        c:Destroy();

                    elseif c.Name == "Game" then
                        for _, gameChild in pairs(c:GetChildren()) do
                            if not gameChild:IsA("Model") then continue end;
                            
                            local interactConfig = gameChild:FindFirstChild("Interactable", true);
                            if interactConfig and interactConfig:IsA("Configuration") then
                                table.insert(self.InteractConfigList, interactConfig);
                            end

                            local destructibleConfig = gameChild:FindFirstChild("Destructible", true);
                            if destructibleConfig and destructibleConfig:IsA("Configuration") then
                                table.insert(self.DestructConfigList, destructibleConfig);
                            end
                        end
                        self.Garbage:Tag(c);
                        c.Parent = environmentTarget;

                    else
                        if c.Name == "Customizable" then
                            self.CustomizableFolder = c;
                        end
                        if c.Name == "GrassTerrain" then
                            applySeasonColorsToGrassTerrain(c);
                        end
                        self.Garbage:Tag(c);
                        c.Parent = environmentTarget;
                    end
                end
                
            elseif obj.Name == "Debris" then
                for _, c in pairs(obj:GetChildren()) do
                    self.Garbage:Tag(c);
                    c.Parent = debrisTarget;
                end
                
            elseif obj.Name == "Clips" then
                for _, c in pairs(obj:GetChildren()) do
                    self.Garbage:Tag(c);
                    c.Parent = clipsTarget;
                end
                
                
            elseif obj.Name == "LightingConfiguration" then
                for _, c in pairs(obj:GetChildren()) do
                    local configTag = game.Lighting:FindFirstChild("Configuration") and game.Lighting.Configuration:FindFirstChild(c.Name);
                    if configTag then
                        configTag.Value = c.Value;
                    end
                end
                
            elseif obj.Name == "Interactables" then
                for _, c in pairs(obj:GetChildren()) do
                    self.Garbage:Tag(c);
                    c.Parent = interactablesTarget;
                    
                    local interactConfig = c:FindFirstChild("Interactable", true);
                    if interactConfig and interactConfig:IsA("Configuration") then
                        table.insert(self.InteractConfigList, interactConfig);
                    end
                end
                
            elseif obj.Name == "SpawningPlatforms" then
                local spawningPlatformFolder = obj;
                spawningPlatformFolder.Parent = game.ServerStorage;
                self.Garbage:Tag(spawningPlatformFolder);

                self.SpawningPlatformFolder = spawningPlatformFolder;
                
            else
                if obj.Name == "Spawns" then
                    self.SpawnBasePart = obj;
                elseif obj:IsA("SpawnLocation") then
                    self.SpawnLocation = obj;
                end
                self.Garbage:Tag(obj);
                obj.Parent = worldTarget;

            end
        end
    end
    
    for a=1, #self.InteractConfigList do
        local interactConfig = self.InteractConfigList[a];

        local interactable: InteractableInstance = modInteractables.getOrNew(interactConfig);
        if interactable == nil then continue end;

        if interactable.Type == "Door" then
		    local door: DoorInstance = modDoors.getOrNew(interactConfig.Parent:FindFirstChild("Door"));
            if door then
            end
        end
    end

    for npcName, npcClass: NpcClass in pairs(self.NpcClassList) do
        local npcSpotAtt = self:GetNpcSpot(npcClass.Name);
        if npcSpotAtt then
            npcClass:SetCFrame(npcSpotAtt.WorldCFrame);
        end

        npcClass.RootPart.Anchored = false;
    end

    self:TeleportPlayersToSpawn();

    notifySafehomeChunkClaim(self.ChunkVec, true);

    self:RegisterMapLayer();

    self.IsLoading = false;
end

function SafehomeClass:GetSpawnCFrame(): CFrame?
    local spawnsBasePart = self.SpawnBasePart;
    if spawnsBasePart then
        local defaultSpawnAtt = spawnsBasePart:FindFirstChild("DefaultSpawn");
        if defaultSpawnAtt and defaultSpawnAtt:IsA("Attachment") then
            return defaultSpawnAtt.WorldCFrame;
        end
    end

    if self.SpawnLocation then
        return self.SpawnLocation.CFrame * CFrame.new(0, 3, 0);
    end

    return nil;
end

function SafehomeClass:IsPositionInSafehomeChunk(position: Vector3): boolean
    local halfSize = CHUNK_SIZE / 2;
    local offset = self.ChunkOffset;

    return math.abs(position.X - offset.X) <= halfSize
        and math.abs(position.Z - offset.Z) <= halfSize;
end

function SafehomeClass:TeleportPlayersToSpawn()
    local spawnCf = self:GetSpawnCFrame();
    if spawnCf == nil then return end;

    for _, player in ipairs(game.Players:GetPlayers()) do
        local playerClass: PlayerClass = shared.modPlayers.get(player);
        if playerClass == nil then continue end;

        local shouldTeleport = (player == self.Owner) or (self.FactionTag ~= nil);

        if not shouldTeleport then
            local rootPart = playerClass.RootPart;
            if rootPart and self:IsPositionInSafehomeChunk(rootPart.Position) then
                shouldTeleport = true;
            end
        end

        if not shouldTeleport then continue end;

        playerClass.SafeCFrame = spawnCf;

        if playerClass.Humanoid and playerClass.RootPart then
            playerClass:SetCFrame(spawnCf);
        end
    end
end

function SafehomeClass:GetNpcSpot(npcName: string)
    local spawnsBasePart = self.SpawnBasePart;
    if spawnsBasePart == nil then return end;
    
    local defaultSpawnAtt = spawnsBasePart:WaitForChild("DefaultSpawn");
	
	local npcSpots = {};
	for _, spawnAtt in pairs(spawnsBasePart:GetChildren()) do
		if spawnAtt.Name == "NpcSpot" then
            if spawnAtt:GetAttribute("ActiveNpc") == npcName then
                return spawnAtt;
            elseif spawnAtt:GetAttribute("ActiveNpc") == nil then
			    table.insert(npcSpots, spawnAtt);
            end
		end
	end
	
	if #npcSpots <= 0 then return defaultSpawnAtt end;
	
	local rngNpcSpot = npcSpots[math.random(1, #npcSpots)];
	rngNpcSpot:SetAttribute("ActiveNpc", npcName);
	
	return rngNpcSpot;
end

function SafehomeClass:AddNpc(npcClass: NpcClass)
    local npcName = npcClass.Name;
    self.NpcClassList[npcName] = npcClass;
end

function SafehomeClass:LoadNpcs(namesList)
    local spawnsBasePart = self.SpawnBasePart;
    if self.SpawnBasePart == nil then return end;

    for _, spawnAtt in pairs(spawnsBasePart:GetChildren()) do
        if spawnAtt.Name == "NpcSpot" then
            spawnAtt:SetAttribute("ActiveNpc", nil);
        end
    end

    for a=1, #namesList do
        local npcName = namesList[a];
        local npcClass: NpcClass = self.NpcClassList[npcName];

        if npcClass then continue end;

        local npcSpotAtt = self:GetNpcSpot(npcName);

        npcClass = shared.modNpcs.spawn2{
            Name = npcName;
            CFrame = npcSpotAtt.WorldCFrame;
            Player = self.Owner;
            Properties = {
                InSafehome = true;
            };
            AddComponents = {
                "SafehomeSurvivor";
            };
        };

        self.NpcClassList[npcName] = npcClass;
    end
end

function SafehomeClass:SetInspectMode(value: boolean)
    if value == self.IsInspectOnly then return end;

    self.IsInspectOnly = value;

    for a=1, #self.InteractConfigList do
        local interactConfig: Configuration = self.InteractConfigList[a];

        local interactable = modInteractables.getOrNew(interactConfig);
        if interactable == nil then continue end;
        if interactable.Type:sub(1,4) == "Door" then continue end;

        if value == true then
            interactConfig:SetAttribute("InspectMode", true);
        else
            interactConfig:SetAttribute("InspectMode", nil);
        end
    end

    for a=1, #self.DestructConfigList do
        local destructConfig: Configuration = self.DestructConfigList[a];

        local destructible = modDestructibles.getOrNew(destructConfig);
        if destructible == nil then continue end;

        destructible.Properties.InspectMode = value;
    end
end

function SafehomeClass:LoadCustomization(homeData)
    if homeData == nil then return end;

    Debugger:Warn("Safehome homeData", homeData);

    local safehomeCustomizableFolder = self.CustomizableFolder;
    if safehomeCustomizableFolder then
        for groupId, groupData in pairs(homeData and homeData.Customization or {}) do
            local folder = safehomeCustomizableFolder:FindFirstChild(groupId);
            if folder then
                local newColor = Color3.fromHex(groupData.Color);
                for _, obj in pairs(folder:GetChildren()) do
                    obj.Color = newColor;
                end
            end
        end
    end

end

function SafehomeClass:GetSpawnPlatform(spaceSize, platformsFilterFunc)
    local spawningPlatformFolder = self.SpawningPlatformFolder;
    if spawningPlatformFolder == nil then return end;

    local outsideSpawnPlatforms = {};
    for _, obj in pairs(spawningPlatformFolder:GetChildren()) do
        if platformsFilterFunc ~= nil and platformsFilterFunc(obj) ~= true then continue end;

        table.insert(outsideSpawnPlatforms, obj);
    end

    for a=1, 100 do
        local platformPart = outsideSpawnPlatforms[math.random(1, #outsideSpawnPlatforms)];
        
        local size = platformPart.Size;
        local cframe = platformPart.CFrame;

        local worldSpaceSize = cframe:VectorToWorldSpace(size);
        worldSpaceSize = Vector3.new(math.abs(worldSpaceSize.X), math.abs(worldSpaceSize.Y), math.abs(worldSpaceSize.Z));
        
        local pos = cframe.Position;
        local pointMin = pos - worldSpaceSize/2;
        local pointMax = pos + worldSpaceSize/2;

        local targetPos = Vector3.new(
            math.random(pointMin.X*10, pointMax.X*10)/10,
            pointMax.Y,
            math.random(pointMin.Z*10, pointMax.Z*10)/10
        );

        local targetCFrame = CFrame.new(targetPos) * CFrame.Angles(0, math.rad(math.random(0, 360)), 0);

        local isFreeSpace = modVector.IsFreeSpace(targetCFrame + Vector3.new(0, 0.5 + spaceSize.Y/2, 0), spaceSize);
        if not isFreeSpace then continue end;

        return targetCFrame;
    end

    return;
end

SafehomeService.SafehomeClass = SafehomeClass;
return SafehomeService;