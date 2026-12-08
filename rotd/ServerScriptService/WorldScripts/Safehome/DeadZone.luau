local Debugger = require(game.ReplicatedStorage.Library.Debugger).new(script);
--==
local RunService = game:GetService("RunService");
local Players = game:GetService("Players");

local DeadZone = {};
local WorldCore = nil;

local WorldGenPrefabs = game.ServerStorage:WaitForChild("DeadZonePrefabs");
--==

local CHUNK_SIZE = 512;
local SAFEHOME_SPACING = 5000;
local CHUNK_SPACING = math.ceil(SAFEHOME_SPACING / CHUNK_SIZE);
local CHUNK_GRID_WIDTH = 8;

local PREALLOCATE_SLOTS = 16;

local DEADZONE_SEED = tonumber(os.date("%j"));
local allocationRandom = Random.new(DEADZONE_SEED);

local SAFEHOME_BORDER_RADIUS = 0;

local RESERVED_CHUNKS: { [string]: boolean } = {};

local function chunkKey(cx: number, cz: number): string
    return string.format("%d:%d", cx, cz);
end

local function isReservedChunk(cx: number, cz: number): boolean
    return RESERVED_CHUNKS[chunkKey(cx, cz)] == true;
end

local function reserveSafehomeChunk(chunkVec: Vector2)
    for dx = -SAFEHOME_BORDER_RADIUS, SAFEHOME_BORDER_RADIUS do
        for dz = -SAFEHOME_BORDER_RADIUS, SAFEHOME_BORDER_RADIUS do
            RESERVED_CHUNKS[chunkKey(chunkVec.X + dx, chunkVec.Y + dz)] = true;
        end
    end
end

local function unreserveSafehomeChunk(chunkVec: Vector2)
    for dx = -SAFEHOME_BORDER_RADIUS, SAFEHOME_BORDER_RADIUS do
        for dz = -SAFEHOME_BORDER_RADIUS, SAFEHOME_BORDER_RADIUS do
            RESERVED_CHUNKS[chunkKey(chunkVec.X + dx, chunkVec.Y + dz)] = nil;
        end
    end
end

reserveSafehomeChunk(Vector2.zero);

function DeadZone.onRequire(worldCore)
    WorldCore = worldCore;

    WorldCore.AllocatedChunks = {};
    WorldCore.FreeChunks = {};
    WorldCore.NextChunkIndex = 0;
    WorldCore.ChunkPool = {};

    WorldCore.AllocateChunk = DeadZone.AllocateChunk;
    WorldCore.FreeChunk = DeadZone.FreeChunk;
    WorldCore.initDeadzoneChunks = DeadZone.initDeadzoneChunks;
    WorldCore.IsChunkInUse = DeadZone.IsChunkInUse;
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
        local key = chunkKey(chunkVec.X, chunkVec.Y);

        if self.AllocatedChunks[key] or isReservedChunk(chunkVec.X, chunkVec.Y) then
            continue;
        end

        local duplicate = false;
        for _, other in ipairs(pool) do
            if other == chunkVec then
                duplicate = true;
                break;
            end
        end
        if duplicate then continue end;

        table.insert(pool, chunkVec);
    end

    return pool;
end

function DeadZone.AllocateChunk(self: any): Vector2
    local freeChunk = table.remove(self.FreeChunks);
    if freeChunk then
        self.AllocatedChunks[chunkKey(freeChunk.X, freeChunk.Y)] = true;
        reserveSafehomeChunk(freeChunk);
        return freeChunk;
    end

    if self.ChunkPool == nil or #self.ChunkPool == 0 then
        self.ChunkPool = buildChunkPool(self);
    end

    if #self.ChunkPool > 0 then
        local pickIndex = allocationRandom:NextInteger(1, #self.ChunkPool);
        local chunkVec = table.remove(self.ChunkPool, pickIndex);

        self.AllocatedChunks[chunkKey(chunkVec.X, chunkVec.Y)] = true;
        reserveSafehomeChunk(chunkVec);
        return chunkVec;
    end

    while true do
        local index = self.NextChunkIndex;
        self.NextChunkIndex += 1;

        local chunkVec = Vector2.new(
            (index % CHUNK_GRID_WIDTH) * CHUNK_SPACING,
            math.floor(index / CHUNK_GRID_WIDTH) * CHUNK_SPACING
        );
        local key = chunkKey(chunkVec.X, chunkVec.Y);
        if self.AllocatedChunks[key] or isReservedChunk(chunkVec.X, chunkVec.Y) then
            continue;
        end

        self.AllocatedChunks[key] = true;
        reserveSafehomeChunk(chunkVec);
        return chunkVec;
    end
end

function DeadZone.FreeChunk(self: any, chunkVec: Vector2?)
    if chunkVec == nil then return end;

    local key = chunkKey(chunkVec.X, chunkVec.Y);
    if not self.AllocatedChunks[key] then return end;

    self.AllocatedChunks[key] = nil;
    unreserveSafehomeChunk(chunkVec);
    table.insert(self.FreeChunks, chunkVec);
end

--== Deadzone chunk streaming
local CHUNK_HEIGHT = 8;

local ORIGIN = Vector3.zero;

local GROUND_LEVEL_Y = -0.994;

local LOAD_RADIUS = 2;
local UNLOAD_RADIUS = 3;
local UPDATE_INTERVAL = 0.25;

local CHUNKS_FOLDER_NAME = "DeadzoneChunks";
local GRASS_COLOR = Color3.fromRGB(32, 88, 40);

local chunks: { [string]: Part } = {};
local chunkCoords: { [string]: Vector2? } = {};
local realPlayers: { [Player]: boolean } = {};

local function getOrCreateChunksFolder(): Folder
    local existing = workspace:FindFirstChild(CHUNKS_FOLDER_NAME);
    if existing and existing:IsA("Folder") then
        return existing;
    end

    local folder = Instance.new("Folder");
    folder.Name = CHUNKS_FOLDER_NAME;
    folder.Parent = workspace;
    return folder;
end

local function clearChunks(): ()
    table.clear(chunks);
    table.clear(chunkCoords);

    local folder = workspace:FindFirstChild(CHUNKS_FOLDER_NAME);
    if folder then
        folder:Destroy();
    end
end

--== Foliage
local TREE_CLUSTERS_MIN = 2;
local TREE_CLUSTERS_MAX = 5;
local TREE_CLUSTER_RADIUS_MIN = 30;
local TREE_CLUSTER_RADIUS_MAX = 90;
local TREE_CLUSTER_COUNT_MIN = 3;
local TREE_CLUSTER_COUNT_MAX = 8;
local TREE_LONE_MIN = 0;
local TREE_LONE_MAX = 4;
local TREE_SCALE_MIN = 0.85;
local TREE_SCALE_MAX = 1.25;
local TREE_EDGE_MARGIN = 16;

local treesFolderCache: Folder? = nil;
local warnedMissingTrees = false;

local function getTreesFolder(): Folder?
    if treesFolderCache and treesFolderCache.Parent then
        return treesFolderCache;
    end

    local foliage = WorldGenPrefabs:FindFirstChild("Foliage");
    if foliage == nil then
        if not warnedMissingTrees then
            warnedMissingTrees = true;
            Debugger:Warn("DeadZone foliage folder missing (WorldGenPrefabs.Foliage.Trees).");
        end
        return nil;
    end

    local trees = foliage:FindFirstChild("Trees");
    if trees and trees:IsA("Folder") then
        treesFolderCache = trees :: Folder;
        return treesFolderCache;
    end

    return nil;
end

local function placeTree(prefab: Instance, x: number, z: number, rng: Random, parent: Instance)
    local clone = prefab:Clone();
    local angle = rng:NextNumber(0, math.pi * 2);

    local model = clone :: Model;

    local scale = rng:NextNumber(TREE_SCALE_MIN, TREE_SCALE_MAX);
    if math.abs(scale - 1) > 0.01 then
        pcall(function()
            model:ScaleTo(scale);
        end);
    end

    model:PivotTo(CFrame.new(x, GROUND_LEVEL_Y, z) * CFrame.Angles(0, angle, 0));

    clone.Parent = parent;
end

local function spawnTreesOnChunk(baseplate: Part, cx: number, cz: number)
    local treesFolder = getTreesFolder();
    if treesFolder == nil then
        return;
    end

    local treePrefabs: { Instance } = {};
    for _, child in ipairs(treesFolder:GetChildren()) do
        if child:IsA("Model") or child:IsA("BasePart") then
            table.insert(treePrefabs, child);
        end
    end
    if #treePrefabs == 0 then
        return;
    end

    local rng = Random.new(DEADZONE_SEED + cx * 73856093 + cz * 19349663);
    local half = CHUNK_SIZE / 2;
    local minX = -half + TREE_EDGE_MARGIN;
    local maxX = half - TREE_EDGE_MARGIN;
    local centerX = ORIGIN.X + cx * CHUNK_SIZE;
    local centerZ = ORIGIN.Z + cz * CHUNK_SIZE;

    local function placeAt(localX: number, localZ: number)
        local prefab = treePrefabs[rng:NextInteger(1, #treePrefabs)];
        placeTree(prefab, centerX + localX, centerZ + localZ, rng, baseplate);
    end

    local clusterCount = rng:NextInteger(TREE_CLUSTERS_MIN, TREE_CLUSTERS_MAX);
    for _ = 1, clusterCount do
        local clusterX = rng:NextNumber(minX, maxX);
        local clusterZ = rng:NextNumber(minX, maxX);
        local radius = rng:NextNumber(TREE_CLUSTER_RADIUS_MIN, TREE_CLUSTER_RADIUS_MAX);
        local count = rng:NextInteger(TREE_CLUSTER_COUNT_MIN, TREE_CLUSTER_COUNT_MAX);

        for _ = 1, count do
            local angle = rng:NextNumber(0, math.pi * 2);
            local distance = math.sqrt(rng:NextNumber()) * radius;
            local localX = math.clamp(clusterX + math.cos(angle) * distance, minX, maxX);
            local localZ = math.clamp(clusterZ + math.sin(angle) * distance, minX, maxX);
            placeAt(localX, localZ);
        end
    end

    local loneCount = rng:NextInteger(TREE_LONE_MIN, TREE_LONE_MAX);
    for _ = 1, loneCount do
        placeAt(rng:NextNumber(minX, maxX), rng:NextNumber(minX, maxX));
    end
end

--== Boulders
local BOULDER_MAX_PER_CHUNK = 3;
local BOULDER_SIZE_MIN = 40;
local BOULDER_SIZE_MAX = 200;
local BOULDER_AXIS_VARIANCE = 0.25;
local BOULDER_EDGE_MARGIN = 24;
local BOULDER_BOTTOM_OFFSET_MIN = -0.75;
local BOULDER_BOTTOM_OFFSET_MAX = 0.05;

local rocksFolderCache: Folder? = nil;
local warnedMissingRocks = false;

local function getRocksFolder(): Folder?
    if rocksFolderCache and rocksFolderCache.Parent then
        return rocksFolderCache;
    end

    local rocks = WorldGenPrefabs:FindFirstChild("Rocks");
    if rocks and rocks:IsA("Folder") then
        rocksFolderCache = rocks :: Folder;
        return rocksFolderCache;
    end

    if not warnedMissingRocks then
        warnedMissingRocks = true;
        Debugger:Warn("DeadZone rocks folder missing (WorldGenPrefabs.Rocks).");
    end

    return nil;
end

local function spawnBouldersOnChunk(baseplate: Part, cx: number, cz: number)
    local rocksFolder = getRocksFolder();
    if rocksFolder == nil then
        return;
    end

    local rockPrefabs: { MeshPart } = {};
    for _, child in ipairs(rocksFolder:GetChildren()) do
        if child:IsA("MeshPart") then
            table.insert(rockPrefabs, child);
        end
    end
    if #rockPrefabs == 0 then
        return;
    end

    local rng = Random.new(DEADZONE_SEED + cx * 83492791 + cz * 2971215073);
    local half = CHUNK_SIZE / 2;
    local minX = -half + BOULDER_EDGE_MARGIN;
    local maxX = half - BOULDER_EDGE_MARGIN;
    local centerX = ORIGIN.X + cx * CHUNK_SIZE;
    local centerZ = ORIGIN.Z + cz * CHUNK_SIZE;

    local count = rng:NextInteger(0, BOULDER_MAX_PER_CHUNK);
    for _ = 1, count do
        local prefab = rockPrefabs[rng:NextInteger(1, #rockPrefabs)];
        local boulder = prefab:Clone();

        local baseSize = rng:NextNumber(BOULDER_SIZE_MIN, BOULDER_SIZE_MAX);
        local function axisSize(): number
            local factor = rng:NextNumber(1 - BOULDER_AXIS_VARIANCE, 1 + BOULDER_AXIS_VARIANCE);
            return math.clamp(baseSize * factor, BOULDER_SIZE_MIN, BOULDER_SIZE_MAX);
        end

        local size = Vector3.new(axisSize(), axisSize(), axisSize());
        boulder.Size = size;

        local localX = rng:NextNumber(minX, maxX);
        local localZ = rng:NextNumber(minX, maxX);
        local bottomOffset = rng:NextNumber(BOULDER_BOTTOM_OFFSET_MIN, BOULDER_BOTTOM_OFFSET_MAX) * size.Y;
        local y = GROUND_LEVEL_Y + bottomOffset;

        boulder.CFrame = CFrame.new(centerX + localX, y, centerZ + localZ)
            * CFrame.Angles(rng:NextNumber(-math.pi, math.pi), rng:NextNumber(0, math.pi * 2), rng:NextNumber(-math.pi, math.pi));
        boulder.Parent = baseplate;
    end
end

local function createChunkBaseplate(cx: number, cz: number, parent: Folder): Part
    local centerX = ORIGIN.X + cx * CHUNK_SIZE;
    local centerZ = ORIGIN.Z + cz * CHUNK_SIZE;

    local baseplate = Instance.new("Part");
    baseplate.Name = "Chunk_" .. chunkKey(cx, cz);
    baseplate.Anchored = true;
    baseplate.Size = Vector3.new(CHUNK_SIZE, CHUNK_HEIGHT, CHUNK_SIZE);
    baseplate.Position = Vector3.new(centerX, GROUND_LEVEL_Y - CHUNK_HEIGHT / 2, centerZ);
    baseplate.Color = GRASS_COLOR;
    baseplate.Material = Enum.Material.Grass;
    baseplate.TopSurface = Enum.SurfaceType.Smooth;
    baseplate.BottomSurface = Enum.SurfaceType.Smooth;
    baseplate:SetAttribute("ChunkX", cx);
    baseplate:SetAttribute("ChunkZ", cz);
    baseplate:SetAttribute("ChunkSize", CHUNK_SIZE);

    spawnTreesOnChunk(baseplate, cx, cz);
    spawnBouldersOnChunk(baseplate, cx, cz);

    baseplate.Parent = parent;

    return baseplate;
end

local function getChunkCoord(worldPos: Vector3): (number, number)
    local cx = math.floor((worldPos.X - ORIGIN.X) / CHUNK_SIZE + 0.5);
    local cz = math.floor((worldPos.Z - ORIGIN.Z) / CHUNK_SIZE + 0.5);
    return cx, cz;
end

local function updateChunks(playerChunks: { Vector2 }): ()
    local folder = getOrCreateChunksFolder();

    local desired: { [string]: Vector2 } = {};
    for _, chunkPos in ipairs(playerChunks) do
        for cx = chunkPos.X - LOAD_RADIUS, chunkPos.X + LOAD_RADIUS do
            for cz = chunkPos.Y - LOAD_RADIUS, chunkPos.Y + LOAD_RADIUS do
                if isReservedChunk(cx, cz) then
                    continue;
                end

                desired[chunkKey(cx, cz)] = Vector2.new(cx, cz);
            end
        end
    end

    for key, coord in pairs(desired) do
        if chunks[key] then
            continue;
        end

        chunks[key] = createChunkBaseplate(coord.X, coord.Y, folder);
        chunkCoords[key] = coord;
    end

    for key, part in pairs(chunks) do
        local coord = chunkCoords[key];
        if coord == nil then
            part:Destroy();
            chunks[key] = nil;
            continue;
        end

        local keep = false;
        for _, chunkPos in ipairs(playerChunks) do
            local distance = math.max(math.abs(coord.X - chunkPos.X), math.abs(coord.Y - chunkPos.Y));
            if distance <= UNLOAD_RADIUS then
                keep = true;
                break;
            end
        end

        if not keep or isReservedChunk(coord.X, coord.Y) then
            part:Destroy();
            chunks[key] = nil;
            chunkCoords[key] = nil;
        end
    end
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

local function collectChunkCoords(): { Vector2 }
    local result: { Vector2 } = {};

    for player in pairs(realPlayers) do
        local pos = getPlayerPosition(player);
        if pos then
            local cx, cz = getChunkCoord(pos);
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
    if realPlayers[player] then
        return;
    end

    realPlayers[player] = true;

    refreshChunks();
    player.CharacterAdded:Connect(refreshChunks);
end

local function onPlayerRemoving(player: Player): ()
    if not realPlayers[player] then
        return;
    end

    realPlayers[player] = nil;

    refreshChunks();
end

function DeadZone.IsChunkInUse(chunkVec: Vector2, ignorePlayer: Player?): boolean
    for player in pairs(realPlayers) do
        if player == ignorePlayer then continue end;

        local pos = getPlayerPosition(player);
        if pos == nil then continue end;

        local cx, cz = getChunkCoord(pos);
        local distance = math.max(math.abs(cx - chunkVec.X), math.abs(cz - chunkVec.Y));
        if distance <= UNLOAD_RADIUS then
            return true;
        end
    end

    return false;
end

function DeadZone.initDeadzoneChunks(self: any): ()
    clearChunks();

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
end

return DeadZone;