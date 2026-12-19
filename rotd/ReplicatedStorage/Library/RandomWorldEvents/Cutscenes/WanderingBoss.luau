local Debugger = require(game.ReplicatedStorage.Library.Debugger).new(script);
--==
local RunService = game:GetService("RunService");
local CollectionService = game:GetService("CollectionService");

local modGlobalVars = shared.require(game.ReplicatedStorage:WaitForChild("GlobalVariables"));
local modVector = shared.require(game.ReplicatedStorage.Library.Util.Vector);
local modRandomWorldEvents = shared.require(game.ReplicatedStorage.Library.RandomWorldEvents);
--==

local function getFurthestSpawnPart(playerPositions: {Vector3}): BasePart?
    local furthestSpawnParts = {};
    local furthestDist = -1;

    for _, config in pairs(CollectionService:GetTagged("NpcSpawner")) do
        if not config:IsA("Configuration") then continue end;
        local spawnPart = config.Parent;
        if spawnPart == nil or not spawnPart:IsA("BasePart") then continue end;

        local minDist = math.huge;
        for _, pos in pairs(playerPositions) do
            local dist = (spawnPart.Position - pos).Magnitude;
            if dist < minDist then
                minDist = dist;
            end
        end

        if minDist > furthestDist then
            furthestDist = minDist;
            furthestSpawnParts = {spawnPart};
        elseif minDist == furthestDist then
            table.insert(furthestSpawnParts, spawnPart);
        end
    end

    if #furthestSpawnParts == 0 then return nil end;
    return furthestSpawnParts[math.random(1, #furthestSpawnParts)];
end

local function getSpawnCFrame(spawnPart: BasePart, modelSize: Vector3): CFrame?
    local rayParam = RaycastParams.new();
    rayParam.IncludeInstances = {workspace.Environment; workspace.Terrain};

    local startTime = tick();
    while true do
        for _ = 1, 4 do
            local targetCf, spawnRegion = modVector.getRandomCFrameInBoundingBox(spawnPart.CFrame, spawnPart.Size);
            targetCf = CFrame.new(targetCf.X, spawnRegion.Max.Y, targetCf.Z);
            local targetPos = targetCf.Position;

            local rayDist = (spawnRegion.Max.Y - spawnRegion.Min.Y) + modelSize.Y;

            local groundRayResult = workspace:Raycast(targetPos, Vector3.new(0, -rayDist, 0), rayParam);
            if groundRayResult == nil then continue end;
            
            targetPos = groundRayResult.Position;
            targetPos = targetPos + Vector3.new(0, modelSize.Y/2, 0);

            local targetCFrame = CFrame.new(targetPos) * CFrame.Angles(0, math.rad(math.random(0, 360)), 0);

            local isFreeSpace = modVector.IsFreeSpace(targetCFrame + Vector3.new(0, 0.5, 0), modelSize);
            if isFreeSpace then
                return targetCFrame;
            end
        end

        if tick() - startTime >= 60 then
            break;
        end
        task.wait(1);
    end

    return nil;
end

return function(CutsceneSequence)
    CutsceneSequence:Initialize(function(params)
        local eventInfo = params.EventInfo or params;

        if RunService:IsStudio() then
            Debugger:StudioWarn(`Testing in studio;`);
        elseif eventInfo.World ~= nil and shared.WorldName ~= eventInfo.World then
            return;
        end

        local bossName = eventInfo.Boss;
        if bossName == nil then
            Debugger:Warn(`WanderingBoss event missing Boss name.`);
            return;
        end


        local playerPositions = {};
        for _, player in pairs(game.Players:GetPlayers()) do
            local playerClass = shared.modPlayers.get(player);
            if playerClass == nil or playerClass.Character == nil then continue end;
            if playerClass.HealthComp == nil or playerClass.HealthComp.IsDead then continue end;

            local playerCf = playerClass:GetCFrame();
            if playerCf == nil then continue end;
            table.insert(playerPositions, playerCf.Position);
        end


        local spawnPart = getFurthestSpawnPart(playerPositions);
        if spawnPart == nil then
            Debugger:Warn(`WanderingBoss event found no NpcSpawner spawn parts.`);
            return;
        end


        local npcPrefab = shared.modNpcs.getNpcPrefab(bossName);
        local modelSize = npcPrefab and npcPrefab:GetExtentsSize() or Vector3.new(4, 5, 4);

        local spawnCf = getSpawnCFrame(spawnPart, modelSize);
        if spawnCf == nil then
            Debugger:Warn(`WanderingBoss event failed to find a spawn CFrame at {spawnPart:GetFullName()}.`);
            return;
        end

        local npcClass = shared.modNpcs.spawn2{
            Name = bossName;
            CFrame = spawnCf;
            Properties = {
                KnockbackResistant = 0.95;
                Level = math.ceil(modGlobalVars.MaxLevels/10);
                TargetableDistance = 50;
            };
            BindSetup = function(npcClass: NpcClass)
                local configurations: ConfigVariable = npcClass.Configurations;

                local maxArmor = math.ceil(configurations:GetBase("MaxHealth") * 0.1);
                configurations.BaseValues.MaxArmor = maxArmor;

                local healthComp: HealthComp = npcClass.HealthComp;
                healthComp:SetMaxArmor(maxArmor);
            end;
        };
        if npcClass == nil then
            Debugger:Warn(`Failed to spawn WanderingBoss ({bossName}).`);
            return;
        end

        Debugger:Log(`Spawned WanderingBoss ({bossName}) at {spawnCf.Position}.`);

        npcClass.Character:SetAttribute("EntityHudHealth", true);
        if npcClass.StatusComp then
            npcClass.StatusComp:Apply("InfernalArmor", {});
        end

        if npcClass.HealthComp then
            npcClass.HealthComp.OnIsDeadChanged:Connect(function(isDead)
                if not isDead then return end;
                modRandomWorldEvents:EndEvent(eventInfo);
            end)
        end

        local endTime = eventInfo.EndTime or (os.time() + 60*5);
        local remaining = endTime - os.time();
        if remaining > 0 then
            task.delay(remaining, function()
                npcClass:Destroy();
                Debugger.Expire(npcClass.Character, 0);
                Debugger:Log(`Despawned WanderingBoss ({bossName}) as event time ran out.`);
            end)

        else
            npcClass:Destroy();
            Debugger.Expire(npcClass.Character, 0);

        end
    end)

    return CutsceneSequence;
end;
