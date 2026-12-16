local Debugger = require(game.ReplicatedStorage.Library.Debugger).new(script);

local DeadZoneEnvironment = {};
local DeadZone = nil;

local DEADZONE_SEED = tonumber(os.date("%j"));

local WorldGenPrefabs = game.ServerStorage:WaitForChild("DeadZonePrefabs");

function DeadZoneEnvironment.onRequire(deadZone)
    DeadZone = deadZone;
end

local PATH_CLEARANCE: number;
local isNearPath: (x: number, z: number, margin: number) -> boolean;

local STRUCTURE_CLEARANCE = 24;
local isNearStructure: (x: number, z: number) -> boolean;

--==MARK: Surface
local SURFACE_OFFSET = 0;
local RAYCAST_ORIGIN_HEIGHT = 200;
local RAYCAST_DISTANCE = 400;

local function getTerrainParts(baseplate: Part): { BasePart }
    local parts: { BasePart } = {};
    for _, child in ipairs(baseplate:GetChildren()) do
        if child:IsA("BasePart") and child:GetAttribute("TerrainPart") then
            table.insert(parts, child);
        end
    end
    return parts;
end

local function raycastSurfaceY(x: number, z: number, terrainParts: { BasePart }): number
    if #terrainParts == 0 then
        return DeadZone.GROUND_LEVEL_Y;
    end

    local params = RaycastParams.new();
    params.IncludeInstances = terrainParts;
    params.IgnoreWater = true;

    local origin = Vector3.new(x, DeadZone.GROUND_LEVEL_Y + RAYCAST_ORIGIN_HEIGHT, z);
    local direction = Vector3.new(0, -RAYCAST_DISTANCE, 0);
    local result = workspace:Raycast(origin, direction, params);
    if result then
        return result.Position.Y;
    end

    return DeadZone.GROUND_LEVEL_Y;
end

function DeadZoneEnvironment.getSurfaceY(x: number, z: number, baseplate: Part): number
    return raycastSurfaceY(x, z, getTerrainParts(baseplate)) + SURFACE_OFFSET;
end

--== Seasonal changes

--==MARK: Foliage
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

local function placeTree(prefab: Instance, x: number, y: number, z: number, rng: Random, parent: Instance)
    local clone = prefab:Clone();
    local angle = rng:NextNumber(0, math.pi * 2);

    local model = clone :: Model;

    local scale = rng:NextNumber(TREE_SCALE_MIN, TREE_SCALE_MAX);
    if math.abs(scale - 1) > 0.01 then
        pcall(function()
            model:ScaleTo(scale);
        end);
    end

    model:PivotTo(CFrame.new(x, y, z) * CFrame.Angles(0, angle, 0));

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
    local half = DeadZone.CHUNK_SIZE / 2;
    local minX = -half + TREE_EDGE_MARGIN;
    local maxX = half - TREE_EDGE_MARGIN;
    local centerX = DeadZone.ORIGIN.X + cx * DeadZone.CHUNK_SIZE;
    local centerZ = DeadZone.ORIGIN.Z + cz * DeadZone.CHUNK_SIZE;
    local terrainParts = getTerrainParts(baseplate);

    local function placeAt(localX: number, localZ: number)
        local worldX = centerX + localX;
        local worldZ = centerZ + localZ;
        if isNearPath(worldX, worldZ, PATH_CLEARANCE) then
            return;
        end
        if isNearStructure(worldX, worldZ) then
            return;
        end
        local surfaceY = raycastSurfaceY(worldX, worldZ, terrainParts) + SURFACE_OFFSET;
        local prefab = treePrefabs[rng:NextInteger(1, #treePrefabs)];
        placeTree(prefab, worldX, surfaceY, worldZ, rng, baseplate);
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

--==MARK: Boulders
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
    local half = DeadZone.CHUNK_SIZE / 2;
    local minX = -half + BOULDER_EDGE_MARGIN;
    local maxX = half - BOULDER_EDGE_MARGIN;
    local centerX = DeadZone.ORIGIN.X + cx * DeadZone.CHUNK_SIZE;
    local centerZ = DeadZone.ORIGIN.Z + cz * DeadZone.CHUNK_SIZE;
    local terrainParts = getTerrainParts(baseplate);

    local count = rng:NextInteger(0, BOULDER_MAX_PER_CHUNK);
    for _ = 1, count do
        local localX = rng:NextNumber(minX, maxX);
        local localZ = rng:NextNumber(minX, maxX);
        local worldX = centerX + localX;
        local worldZ = centerZ + localZ;
        if isNearPath(worldX, worldZ, PATH_CLEARANCE) then
            continue;
        end
        if isNearStructure(worldX, worldZ) then
            continue;
        end

        local prefab = rockPrefabs[rng:NextInteger(1, #rockPrefabs)];
        local boulder = prefab:Clone();

        local baseSize = rng:NextNumber(BOULDER_SIZE_MIN, BOULDER_SIZE_MAX);
        local function axisSize(): number
            local factor = rng:NextNumber(1 - BOULDER_AXIS_VARIANCE, 1 + BOULDER_AXIS_VARIANCE);
            return math.clamp(baseSize * factor, BOULDER_SIZE_MIN, BOULDER_SIZE_MAX);
        end

        local size = Vector3.new(axisSize(), axisSize(), axisSize());
        boulder.Size = size;

        local surfaceY = raycastSurfaceY(worldX, worldZ, terrainParts) + SURFACE_OFFSET;
        local bottomOffset = rng:NextNumber(BOULDER_BOTTOM_OFFSET_MIN, BOULDER_BOTTOM_OFFSET_MAX) * size.Y;
        local y = surfaceY + bottomOffset;

        boulder.CFrame = CFrame.new(worldX, y, worldZ)
            * CFrame.Angles(rng:NextNumber(-math.pi, math.pi), rng:NextNumber(0, math.pi * 2), rng:NextNumber(-math.pi, math.pi));
        boulder.Parent = baseplate;
    end
end

--==MARK: Terrain
local TERRAIN_SPAWN_CHANCE = 0.33;
local TERRAIN_HEIGHT_THRESHOLD = 0.1;
local TERRAIN_HEIGHT_SCALE = 60;
local TERRAIN_SIZE_MULTIPLIER = 2;

local terrainsFolderCache: Folder? = nil;
local warnedMissingTerrains = false;

local function getTerrainsFolder(): Folder?
    if terrainsFolderCache and terrainsFolderCache.Parent then
        return terrainsFolderCache;
    end

    local terrains = WorldGenPrefabs:FindFirstChild("Terrains");
    if terrains and terrains:IsA("Folder") then
        local folder = terrains :: Folder;
        terrainsFolderCache = folder;
        return folder;
    end

    if not warnedMissingTerrains then
        warnedMissingTerrains = true;
        Debugger:Warn("DeadZone terrains folder missing (WorldGenPrefabs.Terrains).");
    end

    return nil;
end

local terrainPrefabsCache: { Instance }? = nil;
local terrainPrefabsCacheCount = -1;

local function getTerrainPrefabs(folder: Folder): { Instance }
    local children = folder:GetChildren();
    local cached = terrainPrefabsCache;
    if cached and terrainPrefabsCacheCount == #children then
        return cached;
    end

    local prefabs: { Instance } = {};
    for _, child in ipairs(children) do
        if child:IsA("BasePart") then
            table.insert(prefabs, child);
        end
    end

    terrainPrefabsCache = prefabs;
    terrainPrefabsCacheCount = #children;
    return prefabs;
end

local TERRAIN_CORNERS: { { dx: number, dz: number } } = {
    { dx = -1, dz = -1 },
    { dx = 1, dz = -1 },
    { dx = -1, dz = 1 },
    { dx = 1, dz = 1 },
};

local function spawnTerrainOnChunk(baseplate: Part, cx: number, cz: number)
    if DeadZone.Chunks == nil then
        return;
    end

    local rng = Random.new(DEADZONE_SEED + cx * 73856093 + cz * 19349663);
    if rng:NextNumber() >= TERRAIN_SPAWN_CHANCE then
        return;
    end

    local terrainsFolder = getTerrainsFolder();
    if terrainsFolder == nil then
        return;
    end

    local prefabs = getTerrainPrefabs(terrainsFolder);
    if #prefabs == 0 then
        return;
    end

    local validCorners: { { dx: number, dz: number, height: number } } = {};
    for _, corner in ipairs(TERRAIN_CORNERS) do
        if DeadZone.isReservedChunk(cx + corner.dx, cz + corner.dz) then
            continue;
        end

        local heightValue = DeadZone.Chunks.getHeightValue(cx + corner.dx, cz + corner.dz);
        if heightValue > TERRAIN_HEIGHT_THRESHOLD then
            table.insert(validCorners, { dx = corner.dx, dz = corner.dz, height = heightValue });
        end
    end

    if #validCorners == 0 then
        return;
    end

    local corner = validCorners[rng:NextInteger(1, #validCorners)];
    local prefab = prefabs[rng:NextInteger(1, #prefabs)];
    local part = prefab:Clone() :: BasePart;

    local size = TERRAIN_SIZE_MULTIPLIER * DeadZone.CHUNK_SIZE;
    local sizeY = corner.height * TERRAIN_HEIGHT_SCALE;
    part.Size = Vector3.new(size, sizeY, size);

    local centerX = DeadZone.ORIGIN.X + cx * DeadZone.CHUNK_SIZE + corner.dx * DeadZone.CHUNK_SIZE / 2;
    local centerZ = DeadZone.ORIGIN.Z + cz * DeadZone.CHUNK_SIZE + corner.dz * DeadZone.CHUNK_SIZE / 2;
    local rotation = rng:NextInteger(0, 3) * (math.pi / 2);

    part.Anchored = true;
    part.CFrame = CFrame.new(centerX, DeadZone.GROUND_LEVEL_Y, centerZ) * CFrame.Angles(0, rotation, 0);
    shared.WorldCore:applySeasonColors(part);
    part:SetAttribute("TerrainPart", true);
    part.Parent = baseplate;
end

--== MARK: Paths
local PATH_PIECE_SPACING = 50;
local PATH_WIDTH = 64;
local PATH_JITTER = 16;
local PATH_SCALE_MIN = 0.7;
local PATH_SCALE_MAX = 1.5;
local PATH_SKIP_CHANCE = 0.1;
local PATH_Y_OFFSET = -0.4;
local PATH_CURVE_AMOUNT = 0.33;
local PATH_CURVE_SAMPLES = 12;
local MAX_PATHS_PER_POI = 3;
PATH_CLEARANCE = PATH_WIDTH / 2 + PATH_JITTER + 16;

local pathsFolderCache: Folder? = nil;
local warnedMissingPaths = false;

local function getPathsFolder(): Folder?
    if pathsFolderCache and pathsFolderCache.Parent then
        return pathsFolderCache;
    end

    local paths = WorldGenPrefabs:FindFirstChild("Paths");
    if paths and paths:IsA("Folder") then
        pathsFolderCache = paths :: Folder;
        return pathsFolderCache;
    end

    if not warnedMissingPaths then
        warnedMissingPaths = true;
        Debugger:Warn("DeadZone paths folder missing (WorldGenPrefabs.Paths).");
    end

    return nil;
end

local pathPrefabsCache: { Instance }? = nil;
local pathPrefabsCacheCount = -1;

local function getPathPrefabs(folder: Folder): { Instance }
    local children = folder:GetChildren();
    local cached = pathPrefabsCache;
    if cached and pathPrefabsCacheCount == #children then
        return cached;
    end

    local prefabs: { Instance } = {};
    for _, child in ipairs(children) do
        if child:IsA("BasePart") then
            table.insert(prefabs, child);
        end
    end

    pathPrefabsCache = prefabs;
    pathPrefabsCacheCount = #children;
    return prefabs;
end

local function placePathPiece(prefab: Instance, x: number, z: number, rng: Random, parent: Instance)
    local clone = prefab:Clone();
    local angle = rng:NextNumber(0, math.pi * 2);
    local scale = rng:NextNumber(PATH_SCALE_MIN, PATH_SCALE_MAX);

    local part = clone :: BasePart;
    part.Size = Vector3.new(part.Size.X * scale, part.Size.Y, part.Size.Z * scale);
    part.CFrame = CFrame.new(x, DeadZone.GROUND_LEVEL_Y + part.Size.Y / 2 + PATH_Y_OFFSET, z)
        * CFrame.Angles(0, angle, 0);

    clone.Parent = parent;
end

local function bezierPoint(ax: number, az: number, cx: number, cz: number, bx: number, bz: number, t: number): (number, number)
    local mt = 1 - t;
    local x = mt * mt * ax + 2 * mt * t * cx + t * t * bx;
    local z = mt * mt * az + 2 * mt * t * cz + t * t * bz;
    return x, z;
end

local function bezierTangent(ax: number, az: number, cx: number, cz: number, bx: number, bz: number, t: number): (number, number)
    local mt = 1 - t;
    local dx = 2 * mt * (cx - ax) + 2 * t * (bx - cx);
    local dz = 2 * mt * (cz - az) + 2 * t * (bz - cz);
    return dx, dz;
end

local function hashString(str: string): number
    local hash = 0;
    for i = 1, #str do
        hash = (hash * 31 + string.byte(str, i)) % 2147483647;
    end
    return hash;
end

local function getPairCurveControl(poiA, poiB): (number, number, number, number, number, number)
    local ax, az = poiA.Position.X, poiA.Position.Z;
    local bx, bz = poiB.Position.X, poiB.Position.Z;

    local dx, dz = bx - ax, bz - az;
    local length = math.sqrt(dx * dx + dz * dz);
    if length < 1 then
        return ax, az, ax, az, bx, bz;
    end

    local loId, hiId = poiA.Id, poiB.Id;
    if loId > hiId then
        loId, hiId = hiId, loId;
    end
    local pairSeed = (DEADZONE_SEED + hashString(loId) * 73856093 + hashString(hiId) * 19349663) % 2147483647;
    local pairRng = Random.new(pairSeed);
    local curveOffset = pairRng:NextNumber(-PATH_CURVE_AMOUNT, PATH_CURVE_AMOUNT) * length;

    local midX, midZ = (ax + bx) / 2, (az + bz) / 2;
    local perpX, perpZ = -dz / length, dx / length;
    local ctrlX = midX + perpX * curveOffset;
    local ctrlZ = midZ + perpZ * curveOffset;

    return ax, az, ctrlX, ctrlZ, bx, bz;
end

local function buildPathEdges(): { { a: any, b: any } }
    local pois = DeadZone.PointsOfInterestList;
    local count = #pois;
    local edges = {};
    if count < 2 then
        return edges;
    end

    local seen: { [string]: boolean } = {};

    for i = 1, count do
        local poi = pois[i];

        local candidates = {};
        for j = 1, count do
            if j == i then continue end
            local other = pois[j];
            local dx = other.Position.X - poi.Position.X;
            local dz = other.Position.Z - poi.Position.Z;
            table.insert(candidates, { poi = other, distance = dx * dx + dz * dz });
        end
        table.sort(candidates, function(a, b) return a.distance < b.distance end);

        local maxCount = math.min(MAX_PATHS_PER_POI, #candidates);
        if maxCount == 0 then continue end

        local rng = Random.new(DEADZONE_SEED + hashString(poi.Id));
        local pathCount = rng:NextInteger(1, maxCount);

        for k = 1, pathCount do
            local other = candidates[k].poi;
            local loId, hiId = poi.Id, other.Id;
            if loId > hiId then
                loId, hiId = hiId, loId;
            end
            local edgeKey = loId .. "|" .. hiId;
            if seen[edgeKey] then continue end
            seen[edgeKey] = true;
            table.insert(edges, { a = poi, b = other });
        end
    end

    return edges;
end

local cachedPathEdges: { { a: any, b: any } }? = nil;
local cachedPathEdgesVersion = -1;

local function getPathEdges(): { { a: any, b: any } }
    local version = DeadZone.PointsOfInterestVersion or 0;
    local cached = cachedPathEdges;
    if cached and cachedPathEdgesVersion == version then
        return cached;
    end

    local edges = buildPathEdges();
    cachedPathEdges = edges;
    cachedPathEdgesVersion = version;
    return edges;
end

function isNearPath(x: number, z: number, margin: number): boolean
    local edges = getPathEdges();
    if #edges == 0 then
        return false;
    end

    for _, edge in ipairs(edges) do
        local ax, az, ctrlX, ctrlZ, bx, bz = getPairCurveControl(edge.a, edge.b);

        local dx, dz = bx - ax, bz - az;
        local length = math.sqrt(dx * dx + dz * dz);
        if length < 1 then
            continue;
        end

        local segDist = DeadZone.distanceToSegment(x, z, ax, az, bx, bz);
        if segDist > margin + 0.5 * PATH_CURVE_AMOUNT * length then
            continue;
        end

        local prevX, prevZ = ax, az;
        for k = 1, PATH_CURVE_SAMPLES do
            local t = k / PATH_CURVE_SAMPLES;
            local qx, qz = bezierPoint(ax, az, ctrlX, ctrlZ, bx, bz, t);
            local dist = DeadZone.distanceToSegment(x, z, prevX, prevZ, qx, qz);
            if dist <= margin then
                return true;
            end
            prevX, prevZ = qx, qz;
        end
    end

    return false;
end

DeadZoneEnvironment.isNearPath = isNearPath;

function isNearStructure(x: number, z: number): boolean
    local structures = DeadZone.Structures;
    if structures and structures.isNearStructure then
        return structures.isNearStructure(x, z, STRUCTURE_CLEARANCE);
    end
    return false;
end

local function spawnPathsOnChunk(baseplate: Part, cx: number, cz: number)
    local pathsFolder = getPathsFolder();
    if pathsFolder == nil then
        return;
    end

    local pathPrefabs = getPathPrefabs(pathsFolder);
    if #pathPrefabs == 0 then
        return;
    end

    local edges = getPathEdges();
    if #edges == 0 then
        return;
    end

    local rng = Random.new(DEADZONE_SEED + cx * 15485863 + cz * 32452843);
    local half = DeadZone.CHUNK_SIZE / 2;
    local centerX = DeadZone.ORIGIN.X + cx * DeadZone.CHUNK_SIZE;
    local centerZ = DeadZone.ORIGIN.Z + cz * DeadZone.CHUNK_SIZE;
    local minX = centerX - half;
    local maxX = centerX + half;
    local minZ = centerZ - half;
    local maxZ = centerZ + half;
    local terrainParts = getTerrainParts(baseplate);

    for _, edge in ipairs(edges) do
        local ax, az, ctrlX, ctrlZ, bx, bz = getPairCurveControl(edge.a, edge.b);

        local dx, dz = bx - ax, bz - az;
        local length = math.sqrt(dx * dx + dz * dz);
        if length < 1 then
            continue;
        end

        if math.max(ax, bx, ctrlX) < minX or math.min(ax, bx, ctrlX) >= maxX
            or math.max(az, bz, ctrlZ) < minZ or math.min(az, bz, ctrlZ) >= maxZ then
            continue;
        end

        local curveLength = 0;
        local prevX, prevZ = ax, az;
        for k = 1, PATH_CURVE_SAMPLES do
            local t = k / PATH_CURVE_SAMPLES;
            local qx, qz = bezierPoint(ax, az, ctrlX, ctrlZ, bx, bz, t);
            curveLength += math.sqrt((qx - prevX) ^ 2 + (qz - prevZ) ^ 2);
            prevX, prevZ = qx, qz;
        end

        local steps = math.max(1, math.floor(curveLength / PATH_PIECE_SPACING));

        for s = 0, steps do
            local t = s / steps;
            local px, pz = bezierPoint(ax, az, ctrlX, ctrlZ, bx, bz, t);

            if px < minX or px >= maxX or pz < minZ or pz >= maxZ then
                continue;
            end

            if rng:NextNumber() < PATH_SKIP_CHANCE then
                continue;
            end

            local tx, tz = bezierTangent(ax, az, ctrlX, ctrlZ, bx, bz, t);
            local tlen = math.sqrt(tx * tx + tz * tz);
            if tlen < 1e-4 then
                tlen = 1;
            end
            local nx, nz = -tz / tlen, tx / tlen;

            local lateral = rng:NextNumber(-PATH_WIDTH / 2, PATH_WIDTH / 2);
            local jitterX = rng:NextNumber(-PATH_JITTER, PATH_JITTER);
            local jitterZ = rng:NextNumber(-PATH_JITTER, PATH_JITTER);

            local finalX = px + nx * lateral + jitterX;
            local finalZ = pz + nz * lateral + jitterZ;

            local prefab = pathPrefabs[rng:NextInteger(1, #pathPrefabs)];
            placePathPiece(prefab, finalX, finalZ, rng, baseplate);
        end
    end
end

function DeadZoneEnvironment.populateChunk(baseplate: Part, cx: number, cz: number)
    spawnTerrainOnChunk(baseplate, cx, cz);
    spawnPathsOnChunk(baseplate, cx, cz);

    if DeadZone.Structures then
        DeadZone.Structures.populateChunk(baseplate, cx, cz);
    end

    spawnTreesOnChunk(baseplate, cx, cz);
    spawnBouldersOnChunk(baseplate, cx, cz);
end

return DeadZoneEnvironment;
