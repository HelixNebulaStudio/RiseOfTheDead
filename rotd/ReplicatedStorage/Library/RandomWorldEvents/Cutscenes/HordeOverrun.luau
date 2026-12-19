local Debugger = require(game.ReplicatedStorage.Library.Debugger).new(script);
--==
local RunService = game:GetService("RunService");
local CollectionService = game:GetService("CollectionService");

local modGlobalVars = shared.require(game.ReplicatedStorage:WaitForChild("GlobalVariables"));
local modVector = shared.require(game.ReplicatedStorage.Library.Util.Vector);
local modRewardsLibrary = shared.require(game.ReplicatedStorage.Library.RewardsLibrary);
--==

local HORDE_BUDGET = 20;
local HORDE_NEAR_RANGE = 100;
local SPAWN_REGION_RANGE = 128;
local HORDE_REWARD_ID = "hordeattack_default";

local zombieSizeCache = {};
local function getSpawnCFrameNear(playerPos: Vector3, spawnName: string): CFrame?
    local regions = {};
    for _, config in pairs(CollectionService:GetTagged("NpcSpawner")) do
        if not config:IsA("Configuration") then continue end;
        local spawnPart = config.Parent;
        if spawnPart == nil or not spawnPart:IsA("BasePart") then continue end;
        table.insert(regions, {
            CFrame = spawnPart.CFrame;
            Size = spawnPart.Size;
        });
    end
    if #regions == 0 then return nil end;

    local nearby = {};
    for _, region in pairs(regions) do
        if (region.CFrame.Position - playerPos).Magnitude <= SPAWN_REGION_RANGE then
            table.insert(nearby, region);
        end
    end
    if #nearby == 0 then
        local closest, closestDist = nil, math.huge;
        for _, region in pairs(regions) do
            local dist = (region.CFrame.Position - playerPos).Magnitude;
            if dist < closestDist then
                closest = region;
                closestDist = dist;
            end
        end
        if closest then table.insert(nearby, closest) end;
    end
    if #nearby == 0 then return nil end;

    local modelSize = zombieSizeCache[spawnName];
    if modelSize == nil then
        local prefab = shared.modNpcs.getNpcPrefab(spawnName);
        modelSize = prefab and prefab:GetExtentsSize() or Vector3.new(4, 5, 4);
        zombieSizeCache[spawnName] = modelSize;
    end

    for _ = 1, 8 do
        local region = nearby[math.random(1, #nearby)];
        local targetCf, spawnRegion = modVector.getRandomCFrameInBoundingBox(region.CFrame, region.Size);
        targetCf = CFrame.new(targetCf.X, spawnRegion.Max.Y, targetCf.Z);
        local targetPos = targetCf.Position;
        local rayDist = (spawnRegion.Max.Y - spawnRegion.Min.Y) + modelSize.Y;
        local groundRay = Ray.new(targetPos, Vector3.new(0, -rayDist, 0));
        local groundHit, groundPoint = workspace:FindPartOnRayWithWhitelist(groundRay, {workspace.Environment; workspace.Terrain}, false);
        if groundHit then
            targetPos = Vector3.new(targetPos.X, groundPoint.Y + modelSize.Y/2, targetPos.Z);
        end
        local targetCFrame = CFrame.new(targetPos) * CFrame.Angles(0, math.rad(math.random(0, 360)), 0);
        local isFreeSpace = modVector.IsFreeSpace(targetCFrame + Vector3.new(0, 0.5, 0), modelSize);
        if isFreeSpace then
            return targetCFrame;
        end
    end

    return nil;
end

if RunService:IsServer() then
    modItemDrops = shared.require(game.ServerScriptService.ServerLibrary.ItemDrops);

    shared.modEventService:OnInvoked("NpcComponent_BindDropReward", function(eventPacket: EventPacket, ...)
        local dropRewardComp, spawnCf = ...;
        if dropRewardComp == nil then return end;

        local npcClass: NpcClass = dropRewardComp.NpcClass;
        if npcClass == nil then return end;

        if npcClass.Properties.HordeOverrun ~= true then return end;

        local rewardLib = modRewardsLibrary:Find(HORDE_REWARD_ID);
        local chosenDrop = modItemDrops.ChooseDrop(rewardLib);
        if chosenDrop then
            modItemDrops.spawn{
                ItemId = chosenDrop.ItemId;
                Quantity = chosenDrop.Quantity;
                ItemValues = chosenDrop.ItemValues;
                SpawnCFrame = spawnCf;
                SharedDrop = true;
            };
        end;
    end)
end

return function(CutsceneSequence)
    CutsceneSequence:Initialize(function(params)
        local eventInfo = params.EventInfo or params;

        if RunService:IsStudio() then
            Debugger:StudioWarn(`Testing in studio;`);
        elseif eventInfo.World ~= nil and shared.WorldName ~= eventInfo.World then
            return;
        end

        local endTime = eventInfo.EndTime or (os.time() + 60*5);

        local budget = HORDE_BUDGET;
        local spawnedZombies = {};
        local playerNextSpawnTick = {};

        while os.time() < endTime do
            task.wait(0.5);

            for _, player in pairs(game.Players:GetPlayers()) do
                if not player:IsDescendantOf(game.Players) then continue end;


                local playerClass = shared.modPlayers.get(player);
                if playerClass == nil or playerClass.Character == nil then continue end;
                if playerClass.HealthComp == nil or playerClass.HealthComp.IsDead then continue end;

                local nextTick = playerNextSpawnTick[player] or 0;
                if tick() < nextTick then continue end;

                local playerCf = playerClass:GetCFrame();
                if playerCf == nil then continue end;
                local playerPos = playerCf.Position;

                local hasNearbyNaturalZombie = false;

                local spawnNameRollChance = {};
                local naturalZombieClasses = shared.modNpcs.listNpcClasses(function(npcClass: NpcClass)
                    if npcClass == nil or npcClass.HumanoidType ~= "Zombie" then return false end;
                    if npcClass.HealthComp == nil or npcClass.HealthComp.IsDead then return false end;
                    if npcClass.Character == nil then return false end;
                    if npcClass.Character:GetAttribute("NaturalSpawn") ~= true then return false end;
                    if npcClass:DistanceFrom(playerPos) > HORDE_NEAR_RANGE then return false end;

                    local enemyTargetData = npcClass.Properties.EnemyTargetData;
                    if enemyTargetData == nil or enemyTargetData.HealthComp == nil then return false end;
                    return enemyTargetData.HealthComp.CompOwner == playerClass;
                end);

                for _, npcClass in pairs(naturalZombieClasses) do
                    hasNearbyNaturalZombie = true;
                    spawnNameRollChance[npcClass.Name] = (spawnNameRollChance[npcClass.Name] or 0) +1;
                end
                if not hasNearbyNaturalZombie then continue end;


                local masteryLevel = 0;
                local profile = shared.modProfile:Get(player);
                local gameSave = profile and profile:GetActiveSave();
                if gameSave then
                    masteryLevel = gameSave:GetStat("Level") or 0;
                end


                local rate = 5 - math.clamp(masteryLevel / modGlobalVars.MaxLevels, 0, 1) * 4;
                playerNextSpawnTick[player] = tick() + rate;

                if budget > 0 then

                    local spawnName = nil;

                    local totalChance = 0;
                    for _, chance in pairs(spawnNameRollChance) do
                        totalChance += chance;
                    end
                    if totalChance > 0 then
                        local roll = math.random() * totalChance;
                        local acc = 0;
                        for name, chance in pairs(spawnNameRollChance) do
                            acc += chance;
                            if roll <= acc then
                                spawnName = name;
                                break;
                            end
                        end
                    end
                    if spawnName == nil then continue end;


                    local spawnCf = getSpawnCFrameNear(playerPos, spawnName);
                    if spawnCf == nil then continue end;

                    local npcClass = shared.modNpcs.spawn2{
                        Name = spawnName;
                        CFrame = spawnCf;
                        Properties = {
                            Level = modGlobalVars.GetLevelToFocus(masteryLevel);
                            HordeOverrun = true;
                            HordeAggression = true;
                            TargetableDistance = 256;
                        };
                        BindSetup = function(npcClass: NpcClass)
                            table.insert(spawnedZombies, npcClass);
                            npcClass.HealthComp.OnIsDeadChanged:Connect(function(isDead)
                                if not isDead then return end;
                                for a=#spawnedZombies, 1, -1 do
                                    if spawnedZombies[a] == npcClass then
                                        table.remove(spawnedZombies, a);
                                    end
                                end
                            end)
                        end;
                    };
                    if npcClass == nil then continue end;

                    local targetHandlerComp = npcClass:GetComponent("TargetHandler");
                    if targetHandlerComp and playerClass.Character then
                        targetHandlerComp:AddTarget(playerClass.Character);
                    end

                    budget -= 1;


                else
                    local idleZombies = {};
                    local seenZombies = {};

                    for _, npcClass in pairs(spawnedZombies) do
                        if npcClass == nil or npcClass.HealthComp == nil or npcClass.HealthComp.IsDead then continue end;
                        if npcClass.Properties.EnemyTargetData == nil then
                            table.insert(idleZombies, npcClass);
                            seenZombies[npcClass] = true;
                        end
                    end

                    local naturalZombiesClasses = shared.modNpcs.listNpcClasses(function(npcClass: NpcClass)
                        if npcClass == nil or npcClass.HumanoidType ~= "Zombie" then return false end;
                        if npcClass.HealthComp == nil or npcClass.HealthComp.IsDead then return false end;
                        if npcClass.Character == nil then return false end;
                        if npcClass.Character:GetAttribute("NaturalSpawn") ~= true then return false end;
                        return npcClass.Properties.EnemyTargetData == nil;
                    end)

                    for _, npcClass in pairs(naturalZombiesClasses) do
                        if seenZombies[npcClass] then continue end;
                        table.insert(idleZombies, npcClass);
                    end
                    if #idleZombies <= 0 then continue end;

                    local zombie = idleZombies[math.random(1, #idleZombies)];
                    local spawnCf = getSpawnCFrameNear(playerPos, zombie.Name);
                    if spawnCf == nil then continue end;

                    zombie.Properties.EnemyTargetData = nil;
                    zombie:Respawn(spawnCf);

                    local targetHandlerComp = zombie:GetComponent("TargetHandler");
                    if targetHandlerComp and playerClass.Character then
                        targetHandlerComp:AddTarget(playerClass.Character);
                    end
                    
                end
            end
        end
    end)

    return CutsceneSequence;
end;
