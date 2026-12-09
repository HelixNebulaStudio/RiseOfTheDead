local Debugger = require(game.ReplicatedStorage.Library.Debugger).new(script);
--==
local modRaycastUtil = shared.require(game.ReplicatedStorage.Library.Util.RaycastUtil);
local modGlobalVars = shared.require(game.ReplicatedStorage.GlobalVariables);

local DeadZoneSpawners = {};
local DeadZone = nil;

--== Zombie spawning
local ZOMBIE_SPAWN_INTERVAL = 10;
local ZOMBIE_MAX_PER_CHUNK = 5;
local ZOMBIE_MAX_TOTAL = 35;
local ZOMBIE_SPAWN_BATCH = 3;
local ZOMBIE_SPAWN_EDGE_MARGIN = 32;
local ZOMBIE_SPAWN_HEIGHT = 3;

local ZOMBIE_SPAWN_MAX_PLAYER_DISTANCE = 400;
local ZOMBIE_SPAWN_MIN_PLAYER_DISTANCE = 100;
local ZOMBIE_SPAWN_ATTEMPTS = 8;
local ZOMBIE_SPAWN_VISION_SIZE = Vector3.new(4, 6, 4);

local PATH_FALLOFF_DIST = 400;
local PATH_MIN_WEIGHT = 0.01;

local spawnRandom = Random.new();

local chunkZombies: { [string]: { NpcClass } } = {};

local function getNearestPathPoint(px: number, pz: number): (number, number)
    local homes = DeadZone.SAFEHOME_CHUNKS;
    local count = #homes;
    if count == 0 then
        return px, pz;
    end
    if count == 1 then
        local home = homes[1];
        return home.X, home.Y;
    end

    local bestX, bestZ = px, pz;
    local bestDist = math.huge;
    for i = 1, count - 1 do
        local a = homes[i];
        for j = i + 1, count do
            local b = homes[j];
            local abx, abz = b.X - a.X, b.Y - a.Y;
            local lengthSq = abx * abx + abz * abz;

            local t = 0;
            if lengthSq > 0 then
                t = math.clamp(((px - a.X) * abx + (pz - a.Y) * abz) / lengthSq, 0, 1);
            end

            local qx, qz = a.X + abx * t, a.Y + abz * t;
            local dx, dz = px - qx, pz - qz;
            local distance = math.sqrt(dx * dx + dz * dz);
            if distance < bestDist then
                bestDist = distance;
                bestX, bestZ = qx, qz;
            end
        end
    end

    return bestX, bestZ;
end

local function getPlayerPathSegments(): { { ax: number, az: number, bx: number, bz: number } }
    local segments = {};
    for player in pairs(DeadZone.realPlayers) do
        local character = player.Character;
        if character == nil then continue end;

        local rootPart = character:FindFirstChild("HumanoidRootPart");
        if rootPart == nil or not rootPart:IsA("BasePart") then continue end;

        local cx, cz = DeadZone.getChunkCoord(rootPart.Position);
        local pathX, pathZ = getNearestPathPoint(cx, cz);
        table.insert(segments, { ax = cx, az = cz, bx = pathX, bz = pathZ });
    end
    return segments;
end

function DeadZoneSpawners.onRequire(deadZone)
    DeadZone = deadZone;
end

local function isZombieAlive(npcClass: NpcClass?): boolean
    if npcClass == nil then return false end;

    local healthComp = npcClass.HealthComp;
    if healthComp == nil or healthComp.IsDead then return false end;

    local character = npcClass.Character;
    if character == nil or character.Parent == nil then return false end;

    return true;
end

local function destroyChunkZombies(key: string)
    local list = chunkZombies[key];
    if list == nil then return end;
    chunkZombies[key] = nil;

    for i = 1, #list do
        local npcClass = list[i];
        if npcClass and npcClass.Character then
            npcClass:Destroy();
        end
    end
end

local function pruneChunkZombies(key: string)
    local list = chunkZombies[key];
    if list == nil then return end;

    for i = #list, 1, -1 do
        if not isZombieAlive(list[i]) then
            table.remove(list, i);
        end
    end

    if #list == 0 then
        chunkZombies[key] = nil;
    end
end

local function countTotalZombies(): number
    local total = 0;
    for key in pairs(chunkZombies) do
        pruneChunkZombies(key);
        local list = chunkZombies[key];
        if list then
            total += #list;
        end
    end
    return total;
end

local function getChunkSpawnWeight(cx: number, cz: number, playerSegments: { { ax: number, az: number, bx: number, bz: number } }): number
    local count = #DeadZone.SAFEHOME_CHUNKS;
    if count == 0 then
        return 1;
    end

    local nearest = math.huge;
    if count == 1 then
        local home = DeadZone.SAFEHOME_CHUNKS[1];
        nearest = math.sqrt((cx - home.X) ^ 2 + (cz - home.Y) ^ 2);
    else
        for i = 1, count - 1 do
            local a = DeadZone.SAFEHOME_CHUNKS[i];
            for j = i + 1, count do
                local b = DeadZone.SAFEHOME_CHUNKS[j];
                local distance = DeadZone.distanceToSegment(cx, cz, a.X, a.Y, b.X, b.Y);
                if distance < nearest then
                    nearest = distance;
                end
            end
        end
    end

    for _, segment in ipairs(playerSegments) do
        local distance = DeadZone.distanceToSegment(cx, cz, segment.ax, segment.az, segment.bx, segment.bz);
        if distance < nearest then
            nearest = distance;
        end
    end

    local nearestDist = nearest * DeadZone.CHUNK_SIZE;
    if nearestDist <= 0 then
        return 1;
    end

    local falloff = math.clamp(1 - nearestDist / PATH_FALLOFF_DIST, 0, 1);
    return PATH_MIN_WEIGHT + (1 - PATH_MIN_WEIGHT) * falloff * falloff;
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

local function pickWeightedChunk(): Vector2?
    local candidates: { Vector2 } = {};
    local weights: { number } = {};
    local totalWeight = 0;

    local playerSegments = getPlayerPathSegments();

    for key, coord in pairs(DeadZone.chunkCoords) do
        if coord == nil then continue end;
        if DeadZone.isReservedChunk(coord.X, coord.Y) then continue end;
        pruneChunkZombies(key);

        local list = chunkZombies[key];
        if list and #list >= ZOMBIE_MAX_PER_CHUNK then
            continue;
        end

        local weight = getChunkSpawnWeight(coord.X, coord.Y, playerSegments);
        if weight <= 0 then continue end;

        table.insert(candidates, coord);
        table.insert(weights, weight);
        totalWeight += weight;
    end

    if #candidates == 0 or totalWeight <= 0 then
        return nil;
    end

    local roll = spawnRandom:NextNumber(0, totalWeight);
    local accumulated = 0;
    for i = 1, #candidates do
        accumulated += weights[i];
        if roll <= accumulated then
            return candidates[i];
        end
    end

    return candidates[#candidates];
end

local function isSpawnPositionAllowed(spawnPos: Vector3): boolean
    local playerClasses = shared.modPlayers.listInRange(spawnPos, ZOMBIE_SPAWN_MAX_PLAYER_DISTANCE);
    if #playerClasses == 0 then
        return false;
    end

    local nearestDistance = math.huge;
    for i = 1, #playerClasses do
        local playerClass: PlayerClass = playerClasses[i];
        if playerClass.HealthComp and playerClass.HealthComp.IsDead then continue end;

        local rootPart = playerClass.RootPart;
        if rootPart == nil then continue end;

        local distance = (rootPart.Position - spawnPos).Magnitude;
        if distance < nearestDistance then
            nearestDistance = distance;
        end
    end

    if nearestDistance == math.huge then
        return false;
    end

    if nearestDistance >= ZOMBIE_SPAWN_MIN_PLAYER_DISTANCE then
        return true;
    end

    -- Too close
    for i = 1, #playerClasses do
        local playerClass: PlayerClass = playerClasses[i];
        if playerClass.HealthComp and playerClass.HealthComp.IsDead then continue end;

        local rootPart = playerClass.RootPart;
        if rootPart == nil then continue end;

        local distance = (rootPart.Position - spawnPos).Magnitude;
        if distance >= ZOMBIE_SPAWN_MIN_PLAYER_DISTANCE then continue end;

        local isInVision = modRaycastUtil.isInVision(
            playerClass.CameraCFrame, playerClass.CameraFov, playerClass.ViewportSize,
            CFrame.new(spawnPos), ZOMBIE_SPAWN_VISION_SIZE,
            nil
        );
        if isInVision then
            return false;
        end
    end

    return true;
end

local function spawnZombieOnChunk(coord: Vector2): boolean
    if DeadZone.isReservedChunk(coord.X, coord.Y) then
        return false;
    end

    local key = DeadZone.chunkKey(coord.X, coord.Y);
    pruneChunkZombies(key);

    local list = chunkZombies[key];
    if list == nil then
        list = {};
        chunkZombies[key] = list;
    end
    if #list >= ZOMBIE_MAX_PER_CHUNK then
        return false;
    end

    local half = DeadZone.CHUNK_SIZE / 2 - ZOMBIE_SPAWN_EDGE_MARGIN;
    local centerX = DeadZone.ORIGIN.X + coord.X * DeadZone.CHUNK_SIZE;
    local centerZ = DeadZone.ORIGIN.Z + coord.Y * DeadZone.CHUNK_SIZE;

    for _ = 1, ZOMBIE_SPAWN_ATTEMPTS do
        local spawnPos = Vector3.new(
            centerX + spawnRandom:NextNumber(-half, half),
            DeadZone.GROUND_LEVEL_Y + ZOMBIE_SPAWN_HEIGHT,
            centerZ + spawnRandom:NextNumber(-half, half)
        );

        if not isSpawnPositionAllowed(spawnPos) then
            continue;
        end

        local spawnCFrame = CFrame.new(spawnPos)
            * CFrame.Angles(0, spawnRandom:NextNumber(0, math.pi * 2), 0);

        local npcClass = shared.modNpcs.spawn2{
            Name = "Zombie";
            CFrame = spawnCFrame;
            Properties = {
                Level = getZombieLevel(spawnPos);
            };
        };
        if npcClass == nil then
            return false;
        end

        table.insert(list, npcClass);
        return true;
    end

    return false;
end

local function spawnZombiesTick()
    if next(DeadZone.realPlayers) == nil then return end;
    if shared.modNpcs == nil then return end;

    local total = countTotalZombies();
    if total >= ZOMBIE_MAX_TOTAL then return end;

    local budget = math.min(ZOMBIE_SPAWN_BATCH, ZOMBIE_MAX_TOTAL - total);
    for _ = 1, budget do
        local coord = pickWeightedChunk();
        if coord == nil then break end;

        spawnZombieOnChunk(coord);
    end
end

function DeadZoneSpawners.destroyChunkZombies(key: string)
    destroyChunkZombies(key);
end

function DeadZoneSpawners.clearAll()
    for key in pairs(chunkZombies) do
        destroyChunkZombies(key);
    end
    table.clear(chunkZombies);
end

function DeadZoneSpawners.start()
    task.spawn(function()
        while true do
            task.wait(ZOMBIE_SPAWN_INTERVAL);

            local success, err = pcall(spawnZombiesTick);
            if not success then
                Debugger:Warn("DeadZone zombie spawn failed", err);
            end
        end
    end);
end

return DeadZoneSpawners;
