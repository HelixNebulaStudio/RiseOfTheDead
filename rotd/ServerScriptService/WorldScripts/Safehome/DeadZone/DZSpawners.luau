local Debugger = require(game.ReplicatedStorage.Library.Debugger).new(script);
--==
local RunService = game:GetService("RunService");

local modRaycastUtil = shared.require(game.ReplicatedStorage.Library.Util.RaycastUtil);
local modGlobalVars = shared.require(game.ReplicatedStorage.GlobalVariables);

local DeadZoneSpawners = {};
local DeadZone = nil;

--== Zombie spawning
local ZOMBIE_MAX_TOTAL = 20;
local DANGER_LEVEL_DISTANCE = 256;
local DANGER_LEVEL_SCALE = 1.4;
local SPAWN_INTERVAL = 5;

local ZOMBIE_SPAWN_MIN_DISTANCE = 100;
local ZOMBIE_SPAWN_MAX_DISTANCE = 250;
local ZOMBIE_SPAWN_ATTEMPTS = 8;
local ZOMBIE_SPAWN_VISION_SIZE = Vector3.new(4, 6, 4);
local ZOMBIE_SPAWN_RAY_HEIGHT = 100;
local ZOMBIE_SPAWN_RAY_RANGE = 200;

local ZOMBIE_DESPAWN_DISTANCE = 400;
local ZOMBIE_DESPAWN_VISION_SIZE = Vector3.new(4, 6, 4);

local PERMIN = 60/SPAWN_INTERVAL;

local SPAWN_TABLE = {
    ["Zombie"] = {BaseChance=1; ChancePerDangerLevel=0; };
    ["Leaper"] = {BaseChance=0.5; ChancePerDangerLevel=0; };
    ["Ticks"] = {BaseChance=0.2; ChancePerDangerLevel=0.04; };
    ["Heavy"] = {BaseChance=0.2; ChancePerDangerLevel=0.02; };

    ["The Prisoner"] = {BaseChance=0.2/PERMIN; ChancePerDangerLevel=0.02; MinDangerLevel=2; CooldownRange=NumberRange.new(20, 100); };
    ["Tank"] = {BaseChance=0.18/PERMIN; ChancePerDangerLevel=0.02; MinDangerLevel=2; CooldownRange=NumberRange.new(20, 100); };
    ["Fumes"] = {BaseChance=0.16/PERMIN; ChancePerDangerLevel=0.02; MinDangerLevel=2; CooldownRange=NumberRange.new(20, 100); };
    
    ["Zricera"] = {BaseChance=0.1/PERMIN; ChancePerDangerLevel=0.02; MinDangerLevel=5; CooldownRange=NumberRange.new(300, 600); };
    ["Vexeron"] = {BaseChance=0.1/PERMIN; ChancePerDangerLevel=0.01; MinDangerLevel=5; CooldownRange=NumberRange.new(300, 600); };
};

local COOLDOWN_REGION_SIZE = 4096;

local spawnRandom = Random.new();
local spawnCooldowns: { [string]: { [string]: number } } = {};

local function getCooldownRegionKey(pos: Vector3): string
    local regionX = math.floor(pos.X / COOLDOWN_REGION_SIZE);
    local regionZ = math.floor(pos.Z / COOLDOWN_REGION_SIZE);
    return regionX .. ":" .. regionZ;
end

local function startSpawnCooldown(spawnName: string, entry, regionKey: string)
    local cooldownRange = entry.CooldownRange;
    if cooldownRange == nil then
        return;
    end

    local cooldownExpireTime = os.clock() + spawnRandom:NextNumber(cooldownRange.Min, cooldownRange.Max);
    
    local regionCooldowns = spawnCooldowns[regionKey];
    if regionCooldowns == nil then
        regionCooldowns = {};
        spawnCooldowns[regionKey] = regionCooldowns;

        cooldownExpireTime -= cooldownRange.Min;
    end

    regionCooldowns[spawnName] = cooldownExpireTime;
end

local function isSpawnOnCooldown(spawnName: string, entry, regionKey: string): boolean
    if entry.CooldownRange == nil then
        return false;
    end

    local regionCooldowns = spawnCooldowns[regionKey];
    if regionCooldowns == nil then
        if not RunService:IsStudio() then
            startSpawnCooldown(spawnName, SPAWN_TABLE[spawnName], regionKey);
            return true;
        end

        return false;
    end

    local expiresAt = regionCooldowns[spawnName];
    return expiresAt ~= nil and os.clock() < expiresAt;
end

local function rollSpawnName(dangerLevel: number, regionKey: string): string
    local candidates = {};
    local totalWeight = 0;

    for name, entry in pairs(SPAWN_TABLE) do
        if entry.MinDangerLevel ~= nil and dangerLevel < entry.MinDangerLevel then
            continue;
        end

        if isSpawnOnCooldown(name, entry, regionKey) then
            continue;
        end

        local weight = math.max(entry.BaseChance + entry.ChancePerDangerLevel * dangerLevel, 0);
        if weight > 0 then
            table.insert(candidates, {Name = name; Weight = weight; });
            totalWeight += weight;
        end
    end

    if totalWeight <= 0 then
        return "Zombie";
    end

    local roll = spawnRandom:NextNumber(0, totalWeight);
    for _, candidate in ipairs(candidates) do
        roll -= candidate.Weight;
        if roll <= 0 then
            return candidate.Name;
        end
    end

    return candidates[#candidates].Name;
end

local activeZombies: { NpcClass } = {};
local zombieOwners: { [NpcClass]: Player } = {};

--==
local function isZombieAlive(npcClass: NpcClass?): boolean
    if npcClass == nil then return false end;

    local healthComp = npcClass.HealthComp;
    if healthComp == nil or healthComp.IsDead then return false end;

    local character = npcClass.Character;
    if character == nil or character.Parent == nil then return false end;

    return true;
end

local function distanceToSafehomeChunk(pos: Vector3, chunk: Vector2): number
    local centerX = DeadZone.ORIGIN.X + chunk.X * DeadZone.CHUNK_SIZE;
    local centerZ = DeadZone.ORIGIN.Z + chunk.Y * DeadZone.CHUNK_SIZE;
    local half = DeadZone.CHUNK_SIZE / 2;

    local dx = math.max(math.abs(pos.X - centerX) - half, 0);
    local dz = math.max(math.abs(pos.Z - centerZ) - half, 0);
    return math.sqrt(dx * dx + dz * dz);
end

local function getDangerLevel(pos: Vector3): number
    local nearest = math.huge;
    for _, chunk in ipairs(DeadZone.SAFEHOME_CHUNKS) do
        local distance = distanceToSafehomeChunk(pos, chunk);
        if distance < nearest then
            nearest = distance;
        end
    end

    if nearest == math.huge or nearest < DANGER_LEVEL_DISTANCE then
        return 0;
    end

    -- Exponential thresholds: level n starts at DANGER_LEVEL_DISTANCE * DANGER_LEVEL_SCALE^(n-1).
    return math.floor(math.log(nearest / DANGER_LEVEL_DISTANCE) / math.log(DANGER_LEVEL_SCALE)) + 1;
end

local function getZombieLevel(spawnPos: Vector3): number
    local nearestDist = math.huge;
    for _, home in ipairs(DeadZone.SAFEHOME_CHUNKS) do
        local homePos = Vector3.new(home.X * DeadZone.CHUNK_SIZE, 0, home.Y * DeadZone.CHUNK_SIZE);
        local distance = (Vector3.new(spawnPos.X, 0, spawnPos.Z) - homePos).Magnitude;
        if distance < nearestDist then
            nearestDist = distance;
        end
    end

    if nearestDist == math.huge then
        return 1;
    end

    local level = nearestDist / (DeadZone.SAFEHOME_SPACING * 2) * modGlobalVars.MaxLevels;
    return math.clamp(math.round(level), 1, modGlobalVars.MaxLevels);
end

local function isPositionInPlayerVision(playerClass: PlayerClass, position: Vector3, size: Vector3): boolean
    if playerClass.CameraCFrame == nil then
        return false;
    end

    return modRaycastUtil.isInVision(
        playerClass.CameraCFrame, playerClass.CameraFov, playerClass.ViewportSize,
        CFrame.new(position), size,
        nil
    );
end

local function isPositionInAnyPlayerVision(position: Vector3, size: Vector3, radius: number): boolean
    local playerClasses = shared.modPlayers.listInRange(position, radius);
    for i = 1, #playerClasses do
        local playerClass: PlayerClass = playerClasses[i];
        if playerClass.HealthComp and playerClass.HealthComp.IsDead then continue end;
        if isPositionInPlayerVision(playerClass, position, size) then
            return true;
        end
    end

    return false;
end

local function isSpawnPositionAllowed(position: Vector3): boolean
    local cx, cz = DeadZone.getChunkCoord(position);
    if DeadZone.isReservedChunk(cx, cz) then
        return false;
    end

    if isPositionInAnyPlayerVision(position, ZOMBIE_SPAWN_VISION_SIZE, ZOMBIE_SPAWN_MAX_DISTANCE) then
        return false;
    end

    return true;
end

local function spawnZombieForPlayer(player: Player, playerClass: PlayerClass, dangerLevel: number): boolean
    local rootPart = playerClass.RootPart;
    if rootPart == nil then
        return false;
    end

    local origin = rootPart.Position;

    for _ = 1, ZOMBIE_SPAWN_ATTEMPTS do
        local angle = spawnRandom:NextNumber(0, math.pi * 2);
        local distance = spawnRandom:NextNumber(ZOMBIE_SPAWN_MIN_DISTANCE, ZOMBIE_SPAWN_MAX_DISTANCE);
        local targetX = origin.X + math.cos(angle) * distance;
        local targetZ = origin.Z + math.sin(angle) * distance;

        local rayOrigin = Vector3.new(targetX, origin.Y + ZOMBIE_SPAWN_RAY_HEIGHT, targetZ);
        local groundResult = modRaycastUtil.getGround(rayOrigin, ZOMBIE_SPAWN_RAY_RANGE);
        if groundResult == nil then
            continue;
        end

        local regionKey = getCooldownRegionKey(groundResult.Position);
        local spawnName = rollSpawnName(dangerLevel, regionKey);
        local npcPrefab = shared.modNpcs.getNpcPrefab(spawnName);
        if npcPrefab == nil then
            continue;
        end

        local spawnModelSize = npcPrefab:GetExtentsSize();

        local spawnPos = groundResult.Position + Vector3.new(0, spawnModelSize.Y/2, 0);

        if not isSpawnPositionAllowed(spawnPos) then
            continue;
        end

        local spawnCFrame = CFrame.new(spawnPos)
            * CFrame.Angles(0, spawnRandom:NextNumber(0, math.pi * 2), 0);

        local npcClass = shared.modNpcs.spawn2{
            Name = spawnName;
            CFrame = spawnCFrame;
            Properties = {
                Level = getZombieLevel(spawnPos);
            };
            BindSetup = function(npcClass: NpcClass)
                npcClass.Character:SetAttribute("NaturalSpawn", true);
                if not npcClass.Properties.BasicEnemy then
                    npcClass.Character:SetAttribute("EntityHudHealth", true);
                end
                
                local bodyVelocity = Instance.new("BodyVelocity");
                local maxForce = 10000;
                bodyVelocity.MaxForce = Vector3.new(maxForce, 1000, maxForce);
                bodyVelocity.Velocity = Vector3.new(0, 0, 0);
                bodyVelocity.Parent = npcClass.RootPart;
                Debugger.Expire(bodyVelocity, 1);

            end;
        };
        if npcClass == nil then
            return false;
        end

        startSpawnCooldown(spawnName, SPAWN_TABLE[spawnName], regionKey);

        table.insert(activeZombies, npcClass);
        zombieOwners[npcClass] = player;
        return true;
    end

    return false;
end

local function shouldDespawnZombie(npcClass: NpcClass): boolean
    local properties = npcClass.Properties;
    if properties and properties.EnemyTargetData ~= nil then
        return false;
    end

    local rootPart = npcClass.RootPart;
    if rootPart == nil then
        return true;
    end

    local owner = zombieOwners[npcClass];
    if owner == nil or owner.Parent == nil then
        return true;
    end

    local ownerClass = shared.modPlayers.get(owner);
    if ownerClass == nil or ownerClass.RootPart == nil then
        return true;
    end

    local distance = (ownerClass.RootPart.Position - rootPart.Position).Magnitude;
    if distance <= ZOMBIE_DESPAWN_DISTANCE then
        return false;
    end

    -- The player outran the zombie; keep it if any player can still see it.
    if isPositionInAnyPlayerVision(rootPart.Position, ZOMBIE_DESPAWN_VISION_SIZE, ZOMBIE_DESPAWN_DISTANCE) then
        return false;
    end

    return true;
end

local function despawnTick()
    for i = #activeZombies, 1, -1 do
        local npcClass = activeZombies[i];

        if not isZombieAlive(npcClass) then
            table.remove(activeZombies, i);
            zombieOwners[npcClass] = nil;
            continue;
        end

        if shouldDespawnZombie(npcClass) then
            table.remove(activeZombies, i);
            zombieOwners[npcClass] = nil;
            npcClass:Destroy();
        end
    end
end

local function spawnTick()
    if shared.modNpcs == nil or shared.modPlayers == nil then return end;
    if next(DeadZone.realPlayers) == nil then return end;

    despawnTick();

    for player in pairs(DeadZone.realPlayers) do
        local playerClass: PlayerClass? = shared.modPlayers.get(player);
        if playerClass == nil then continue end;
        if playerClass.HealthComp and playerClass.HealthComp.IsDead then continue end;

        local rootPart = playerClass.RootPart;
        if rootPart == nil then continue end;

        local dangerLevel = getDangerLevel(rootPart.Position);
        player:SetAttribute("DangerLevel", dangerLevel);

        if dangerLevel < 1 then continue end;

        for _ = 1, dangerLevel do
            if #activeZombies >= ZOMBIE_MAX_TOTAL then
                break;
            end

            if not spawnZombieForPlayer(player, playerClass, dangerLevel) then
                break;
            end
        end
    end
end

function DeadZoneSpawners.onRequire(deadZone)
    DeadZone = deadZone;
end

function DeadZoneSpawners.destroyChunkZombies(key: string)
    -- Zombies are no longer bound to chunks; they are despawned when outrun.
end

function DeadZoneSpawners.clearAll()
    for i = #activeZombies, 1, -1 do
        local npcClass = activeZombies[i];
        if npcClass and npcClass.Character then
            npcClass:Destroy();
        end
    end

    table.clear(activeZombies);
    table.clear(zombieOwners);
    table.clear(spawnCooldowns);
end

function DeadZoneSpawners.start()
    task.spawn(function()
        while true do
            task.wait(SPAWN_INTERVAL);

            local success, err = pcall(spawnTick);
            if not success then
                Debugger:Warn("DeadZone zombie spawn failed", err);
            end
        end
    end);
end

return DeadZoneSpawners;
