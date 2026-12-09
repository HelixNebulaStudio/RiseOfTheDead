local RunService = game:GetService("RunService");
local Players = game:GetService("Players");

local DeadZoneChunks = {};
local DeadZone = nil;

--== Local constants
local SAFEHOME_BORDER_RADIUS = 0;
local CHUNK_GRID_WIDTH = 8;
local PREALLOCATE_SLOTS = 16;
local CHUNK_HEIGHT = 8;
local LOAD_RADIUS = 2;
local UNLOAD_RADIUS = 3;
local UPDATE_INTERVAL = 0.25;
local CHUNKS_FOLDER_NAME = "DeadzoneChunks";
local GRASS_COLOR = Color3.fromRGB(32, 88, 40);

--== Terrain height field
local NOISE_SEED = tonumber(os.date("%j")) or 1;
local HEIGHT_NOISE_SCALE = 0.12;
local STRUCTURE_NOISE_SCALE = 0.08;
local SAFEHOME_FALLOFF_CHUNKS = 3;
local STRUCTURE_ZONE_THRESHOLD = 0.55;
local STRUCTURE_FALLOFF_CHUNKS = 2;

local SAMPLES_PER_CHUNK = 4;

local CHUNK_SPACING: number;

local allocationRandom = Random.new(tonumber(os.date("%j")));

--== Local state
local chunks: { [string]: Part } = {};
local chunkPlaceholders: { [string]: boolean } = {};
local claimedSafehomeChunks: { [string]: boolean } = {};
local heightMap: { [string]: number } = {};
local structuresZone: { [string]: number } = {};

--== Local helpers
local function reserveSafehomeChunk(chunkVec: Vector2)
    for dx = -SAFEHOME_BORDER_RADIUS, SAFEHOME_BORDER_RADIUS do
        for dz = -SAFEHOME_BORDER_RADIUS, SAFEHOME_BORDER_RADIUS do
            DeadZone.RESERVED_CHUNKS[DeadZone.chunkKey(chunkVec.X + dx, chunkVec.Y + dz)] = true;
        end
    end
end

local function unreserveSafehomeChunk(chunkVec: Vector2)
    for dx = -SAFEHOME_BORDER_RADIUS, SAFEHOME_BORDER_RADIUS do
        for dz = -SAFEHOME_BORDER_RADIUS, SAFEHOME_BORDER_RADIUS do
            DeadZone.RESERVED_CHUNKS[DeadZone.chunkKey(chunkVec.X + dx, chunkVec.Y + dz)] = nil;
        end
    end
end

local function addSafehomeChunk(chunkVec: Vector2)
    for _, existing in ipairs(DeadZone.SAFEHOME_CHUNKS) do
        if existing == chunkVec then return end;
    end
    table.insert(DeadZone.SAFEHOME_CHUNKS, chunkVec);
    DeadZone.SafehomeChunksVersion += 1;
    table.clear(heightMap);
end

local function addSafehomePointOfInterest(chunkVec: Vector2)
    DeadZone.addPointOfInterest({
        Id = `Safehome_{chunkVec.X}_{chunkVec.Y}`;
        Position = Vector3.new(chunkVec.X * DeadZone.CHUNK_SIZE, 0, chunkVec.Y * DeadZone.CHUNK_SIZE);
        Type = "Safehome";
    });
end

local function getPlayerPosition(player: Player): Vector3?
    local character = player.Character;
    if character == nil then
        return nil;
    end

    local rootPart = character:FindFirstChild("HumanoidRootPart");
    if rootPart and rootPart:IsA("BasePart") then
        return rootPart.Position;
    end

    return nil;
end

--== Terrain height field
local function sampleNoise(scale: number, cx: number, cz: number): number
    -- math.noise returns roughly [-1, 1]; remap to [0, 1].
    return (math.noise(cx * scale, cz * scale, NOISE_SEED) + 1) * 0.5;
end

local function getBaseHeight(cx: number, cz: number): number
    return sampleNoise(HEIGHT_NOISE_SCALE, cx, cz);
end

local function sampleStructuresZone(cx: number, cz: number): number
    return sampleNoise(STRUCTURE_NOISE_SCALE, cx, cz);
end

local function nearestSafehomeDistance(cx: number, cz: number): number
    local best = math.huge;
    for _, safehome in ipairs(DeadZone.SAFEHOME_CHUNKS) do
        local dx = cx - safehome.X;
        local dz = cz - safehome.Y;
        local dist = math.sqrt(dx * dx + dz * dz);
        if dist < best then
            best = dist;
        end
    end
    return best;
end

local function structureZoneDistance(cx: number, cz: number): number
    local radius = STRUCTURE_FALLOFF_CHUNKS;
    local best = math.huge;
    for ox = -radius, radius do
        for oz = -radius, radius do
            if sampleStructuresZone(cx + ox, cz + oz) >= STRUCTURE_ZONE_THRESHOLD then
                local dist = math.sqrt(ox * ox + oz * oz);
                if dist < best then
                    best = dist;
                end
            end
        end
    end
    return best;
end

local function computeHeightValue(cx: number, cz: number): number
    local baseLayer = getBaseHeight(cx, cz);

    local safehomeDist = nearestSafehomeDistance(cx, cz);
    local distanceFromSafehomeChunk = math.clamp(1 - safehomeDist / SAFEHOME_FALLOFF_CHUNKS, 0, 1);

    local structureDist = structureZoneDistance(cx, cz);
    local distanceFromStructureZone = math.clamp(1 - structureDist / STRUCTURE_FALLOFF_CHUNKS, 0, 1);

    return baseLayer * (1 - distanceFromSafehomeChunk) * (1 - distanceFromStructureZone);
end

function DeadZoneChunks.getHeightValue(cx: number, cz: number): number
    local key = DeadZone.chunkKey(cx, cz);
    local cached = heightMap[key];
    if cached ~= nil then
        return cached;
    end
    local value = computeHeightValue(cx, cz);
    heightMap[key] = value;
    return value;
end

function DeadZoneChunks.getStructuresZone(cx: number, cz: number): number
    local key = DeadZone.chunkKey(cx, cz);
    local cached = structuresZone[key];
    if cached ~= nil then
        return cached;
    end
    local value = sampleStructuresZone(cx, cz);
    structuresZone[key] = value;
    return value;
end

local function sampleKey(sx: number, sz: number): string
    return string.format("s%g:%g", sx, sz);
end

function DeadZoneChunks.getHeightValueAt(sx: number, sz: number): number
    local key = sampleKey(sx, sz);
    local cached = heightMap[key];
    if cached ~= nil then
        return cached;
    end
    local value = computeHeightValue(sx / SAMPLES_PER_CHUNK, sz / SAMPLES_PER_CHUNK);
    heightMap[key] = value;
    return value;
end

function DeadZoneChunks.getStructuresZoneAt(sx: number, sz: number): number
    local key = sampleKey(sx, sz);
    local cached = structuresZone[key];
    if cached ~= nil then
        return cached;
    end
    local value = sampleStructuresZone(sx / SAMPLES_PER_CHUNK, sz / SAMPLES_PER_CHUNK);
    structuresZone[key] = value;
    return value;
end

function DeadZoneChunks.isStructuresZone(cx: number, cz: number): boolean
    return DeadZoneChunks.getStructuresZone(cx, cz) >= STRUCTURE_ZONE_THRESHOLD;
end

function DeadZoneChunks.onRequire(deadZone)
    DeadZone = deadZone;
    CHUNK_SPACING = math.ceil(DeadZone.SAFEHOME_SPACING / DeadZone.CHUNK_SIZE);

    DeadZone.GRASS_COLOR = GRASS_COLOR;
    DeadZone.STRUCTURE_ZONE_THRESHOLD = STRUCTURE_ZONE_THRESHOLD;
    DeadZone.SAMPLES_PER_CHUNK = SAMPLES_PER_CHUNK;
    DeadZone.SafehomeChunksVersion = 0;
    DeadZone.heightMap = heightMap;
    DeadZone.structuresZone = structuresZone;
    DeadZone.getHeightValue = DeadZoneChunks.getHeightValue;
    DeadZone.getStructuresZone = DeadZoneChunks.getStructuresZone;
    DeadZone.getHeightValueAt = DeadZoneChunks.getHeightValueAt;
    DeadZone.getStructuresZoneAt = DeadZoneChunks.getStructuresZoneAt;
    DeadZone.isStructuresZone = DeadZoneChunks.isStructuresZone;

    DeadZone.AllocateChunk = DeadZoneChunks.AllocateChunk;
    DeadZone.FreeChunk = DeadZoneChunks.FreeChunk;
    DeadZone.initDeadzoneChunks = DeadZoneChunks.initDeadzoneChunks;
    DeadZone.IsChunkInUse = DeadZoneChunks.IsChunkInUse;
    DeadZone.ClaimSafehomeChunk = DeadZoneChunks.ClaimSafehomeChunk;
    DeadZone.ReleaseSafehomeChunk = DeadZoneChunks.ReleaseSafehomeChunk;

    reserveSafehomeChunk(Vector2.zero);
    addSafehomeChunk(Vector2.zero);
end

--== Chunk allocation
local function isChunkAvailable(self: any, chunkVec: Vector2): boolean
    local key = DeadZone.chunkKey(chunkVec.X, chunkVec.Y);
    return not self.AllocatedChunks[key] and not DeadZone.isReservedChunk(chunkVec.X, chunkVec.Y);
end

local function getRandomChunkVec(): Vector2
    return Vector2.new(
        allocationRandom:NextInteger(0, CHUNK_GRID_WIDTH) * CHUNK_SPACING,
        allocationRandom:NextInteger(0, CHUNK_GRID_WIDTH) * CHUNK_SPACING
    );
end

local function buildChunkPool(self: any): { Vector2 }
    local pool: { Vector2 } = {};

    local attempts = 0;
    local maxAttempts = PREALLOCATE_SLOTS * 8;
    while #pool < PREALLOCATE_SLOTS and attempts < maxAttempts do
        attempts += 1;

        local chunkVec = getRandomChunkVec();
        if not isChunkAvailable(self, chunkVec) then continue end

        local duplicate = false;
        for _, other in ipairs(pool) do
            if other == chunkVec then
                duplicate = true;
                break;
            end
        end
        if duplicate then continue end

        table.insert(pool, chunkVec);
        addSafehomeChunk(chunkVec);
        addSafehomePointOfInterest(chunkVec);
    end

    return pool;
end

local function findClosestPoolChunk(self: any): Vector2?
    local pool = self.ChunkPool;
    if pool == nil or #pool == 0 then return nil end

    local claimed = self.ClaimedChunks;
    if claimed == nil or #claimed == 0 then
        return table.remove(pool, 1);
    end

    local bestIndex = 1;
    local bestDistance = math.huge;
    for index, candidate in ipairs(pool) do
        for _, origin in ipairs(claimed) do
            local distance = (candidate - origin).Magnitude;
            if distance < bestDistance then
                bestDistance = distance;
                bestIndex = index;
            end
        end
    end

    return table.remove(pool, bestIndex);
end

local function findFallbackFreeChunk(self: any): Vector2
    local index = 0;
    while true do
        local chunkVec = Vector2.new(
            (index % CHUNK_GRID_WIDTH) * CHUNK_SPACING,
            math.floor(index / CHUNK_GRID_WIDTH) * CHUNK_SPACING
        );
        if isChunkAvailable(self, chunkVec) then
            return chunkVec;
        end
        index += 1;
    end
end

function DeadZoneChunks.AllocateChunk(self: any): Vector2
    if self.ChunkPool == nil or #self.ChunkPool == 0 then
        self.ChunkPool = buildChunkPool(self);
    end

    local chunkVec = findClosestPoolChunk(self) or findFallbackFreeChunk(self);

    self.AllocatedChunks[DeadZone.chunkKey(chunkVec.X, chunkVec.Y)] = true;
    reserveSafehomeChunk(chunkVec);
    addSafehomeChunk(chunkVec);
    addSafehomePointOfInterest(chunkVec);
    table.insert(self.ClaimedChunks, chunkVec);
    return chunkVec;
end

function DeadZoneChunks.FreeChunk(self: any, chunkVec: Vector2?)
    if chunkVec == nil or chunkVec == Vector2.zero then return end;

    local key = DeadZone.chunkKey(chunkVec.X, chunkVec.Y);
    if not self.AllocatedChunks[key] then return end;

    self.AllocatedChunks[key] = nil;
    unreserveSafehomeChunk(chunkVec);

    for i = #self.ClaimedChunks, 1, -1 do
        if self.ClaimedChunks[i] == chunkVec then
            table.remove(self.ClaimedChunks, i);
        end
    end

    addSafehomeChunk(chunkVec);
    table.insert(self.ChunkPool, chunkVec);
end

--== Chunk streaming
local function getOrCreateChunksFolder(): Folder
    local existing = workspace.Environment:FindFirstChild(CHUNKS_FOLDER_NAME);
    if existing and existing:IsA("Folder") then
        return existing;
    end

    local folder = Instance.new("Folder");
    folder.Name = CHUNKS_FOLDER_NAME;
    folder.Parent = workspace.Environment;
    return folder;
end

local function clearChunks(): ()
    table.clear(chunks);
    table.clear(DeadZone.chunkCoords);
    table.clear(chunkPlaceholders);
    table.clear(claimedSafehomeChunks);
    table.clear(heightMap);
    table.clear(structuresZone);

    DeadZone.Spawners.clearAll();

    local folder = workspace:FindFirstChild(CHUNKS_FOLDER_NAME);
    if folder then
        folder:Destroy();
    end
end

local function createChunkBaseplate(cx: number, cz: number, parent: Folder, isPlaceholder: boolean?): Part
    local centerX = DeadZone.ORIGIN.X + cx * DeadZone.CHUNK_SIZE;
    local centerZ = DeadZone.ORIGIN.Z + cz * DeadZone.CHUNK_SIZE;

    local baseplate = Instance.new("Part");
    baseplate.Name = `{isPlaceholder and "Placeholder" or "Chunk"}_{DeadZone.chunkKey(cx, cz)}`;
    baseplate.Anchored = true;
    baseplate.Size = Vector3.new(DeadZone.CHUNK_SIZE, CHUNK_HEIGHT, DeadZone.CHUNK_SIZE);
    baseplate.Position = Vector3.new(centerX, DeadZone.GROUND_LEVEL_Y - CHUNK_HEIGHT / 2, centerZ);
    baseplate.Color = GRASS_COLOR;
    baseplate.Material = Enum.Material.Grass;
    baseplate.TopSurface = Enum.SurfaceType.Smooth;
    baseplate.BottomSurface = Enum.SurfaceType.Smooth;
    shared.WorldCore:applySeasonColors(baseplate);
    baseplate:SetAttribute("ChunkX", cx);
    baseplate:SetAttribute("ChunkZ", cz);
    baseplate:SetAttribute("ChunkSize", DeadZone.CHUNK_SIZE);
    baseplate:SetAttribute("HeightMap", DeadZone.Chunks.getHeightValue(cx, cz));
    baseplate:SetAttribute("StructuresZone", DeadZone.Chunks.getStructuresZone(cx, cz));

    if isPlaceholder then
        baseplate:SetAttribute("SafehomePlaceholder", true);
    end

    baseplate.Parent = parent;

    if not isPlaceholder then
        DeadZone.Environment.populateChunk(baseplate, cx, cz);
    end

    return baseplate;
end

local function updateChunks(playerChunks: { Vector2 }): ()
    local folder = getOrCreateChunksFolder();

    local desired: { [string]: Vector2 } = {};
    local placeholderDesired: { [string]: boolean } = {};
    for _, chunkPos in ipairs(playerChunks) do
        for cx = chunkPos.X - LOAD_RADIUS, chunkPos.X + LOAD_RADIUS do
            for cz = chunkPos.Y - LOAD_RADIUS, chunkPos.Y + LOAD_RADIUS do
                local key = DeadZone.chunkKey(cx, cz);

                local reserved = DeadZone.isReservedChunk(cx, cz);
                if reserved and claimedSafehomeChunks[key] then
                    continue;
                end

                desired[key] = Vector2.new(cx, cz);
                if reserved then
                    placeholderDesired[key] = true;
                end
            end
        end
    end

    for key, part in pairs(chunks) do
        local coord = DeadZone.chunkCoords[key];
        local destroy = false;

        if coord == nil then
            destroy = true;
        elseif claimedSafehomeChunks[key] then
            destroy = true;
        elseif chunkPlaceholders[key] and not DeadZone.isReservedChunk(coord.X, coord.Y) then
            destroy = true;
        else
            local keep = false;
            for _, chunkPos in ipairs(playerChunks) do
                local distance = math.max(math.abs(coord.X - chunkPos.X), math.abs(coord.Y - chunkPos.Y));
                if distance <= UNLOAD_RADIUS then
                    keep = true;
                    break;
                end
            end

            destroy = not keep;
        end

        if destroy then
            part:Destroy();
            chunks[key] = nil;
            DeadZone.chunkCoords[key] = nil;
            chunkPlaceholders[key] = nil;
            DeadZone.Spawners.destroyChunkZombies(key);
        end
    end

    for key, coord in pairs(desired) do
        if chunks[key] then
            continue;
        end

        local isPlaceholder = placeholderDesired[key] == true;
        chunks[key] = createChunkBaseplate(coord.X, coord.Y, folder, isPlaceholder);
        DeadZone.chunkCoords[key] = coord;
        chunkPlaceholders[key] = isPlaceholder or nil;
    end
end

function DeadZoneChunks.ClaimSafehomeChunk(self: any, chunkVec: Vector2?)
    if chunkVec == nil then return end;

    local key = DeadZone.chunkKey(chunkVec.X, chunkVec.Y);
    claimedSafehomeChunks[key] = true;

    local part = chunks[key];
    if part == nil then return end;

    part:Destroy();
    chunks[key] = nil;
    DeadZone.chunkCoords[key] = nil;
    chunkPlaceholders[key] = nil;
    DeadZone.Spawners.destroyChunkZombies(key);
end

function DeadZoneChunks.ReleaseSafehomeChunk(self: any, chunkVec: Vector2?)
    if chunkVec == nil then return end;
    claimedSafehomeChunks[DeadZone.chunkKey(chunkVec.X, chunkVec.Y)] = nil;
end

--== Player tracking
local function collectChunkCoords(): { Vector2 }
    local result: { Vector2 } = {};

    for player in pairs(DeadZone.realPlayers) do
        local pos = getPlayerPosition(player);
        if pos then
            local cx, cz = DeadZone.getChunkCoord(pos);
            table.insert(result, Vector2.new(cx, cz));
        end
    end

    return result;
end

local function refreshChunks(): ()
    local playerChunks = collectChunkCoords();
    if #playerChunks == 0 then
        return;
    end

    updateChunks(playerChunks);
end

local function onPlayerAdded(player: Player): ()
    if DeadZone.realPlayers[player] then
        return;
    end

    DeadZone.realPlayers[player] = true;

    refreshChunks();
    player.CharacterAdded:Connect(refreshChunks);
end

local function onPlayerRemoving(player: Player): ()
    if not DeadZone.realPlayers[player] then
        return;
    end

    DeadZone.realPlayers[player] = nil;

    refreshChunks();
end

function DeadZoneChunks.IsChunkInUse(chunkVec: Vector2, ignorePlayer: Player?): boolean
    for player in pairs(DeadZone.realPlayers) do
        if player == ignorePlayer then continue end;

        local pos = getPlayerPosition(player);
        if pos == nil then continue end;

        local cx, cz = DeadZone.getChunkCoord(pos);
        local distance = math.max(math.abs(cx - chunkVec.X), math.abs(cz - chunkVec.Y));
        if distance <= UNLOAD_RADIUS then
            return true;
        end
    end

    return false;
end

function DeadZoneChunks.initDeadzoneChunks(self: any): ()
    clearChunks();

    if self.ChunkPool == nil or #self.ChunkPool == 0 then
        self.ChunkPool = buildChunkPool(self);
    end

    shared.modEngineCore:ConnectOnPlayerAdded(script, onPlayerAdded, 999);
    Players.PlayerRemoving:Connect(onPlayerRemoving);

    local initialChunks = collectChunkCoords();
    if #initialChunks > 0 then
        updateChunks(initialChunks);
    end

    local accumulator = 0;

    RunService.Heartbeat:Connect(function(dt: number)
        local playerChunks = collectChunkCoords();
        if #playerChunks == 0 then
            return;
        end

        accumulator += dt;
        if accumulator < UPDATE_INTERVAL then
            return;
        end
        accumulator = 0;

        updateChunks(playerChunks);
    end);

    DeadZone.Spawners.start();
end

return DeadZoneChunks;
