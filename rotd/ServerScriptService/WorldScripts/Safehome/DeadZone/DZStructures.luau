local Debugger = require(game.ReplicatedStorage.Library.Debugger).new(script);

local DeadZoneStructures = {};
local DeadZone = nil;

local WorldGenPrefabs = game.ServerStorage:WaitForChild("DeadZonePrefabs");

--== Config
local STRUCTURES_FOLDER_NAME = "Structures";
local STRUCTURE_EDGE_MARGIN = 48;
local STRUCTURE_SPAWN_ATTEMPTS = 8;
local STRUCTURE_PATH_CLEARANCE = 96;
local STRUCTURE_SAFEHOME_CLEARANCE = 500;
local STRUCTURE_ROTATION_STEPS = 12;

local DEADZONE_SEED = tonumber(os.date("%j")) or 1;

--== Prefab cache
local structuresFolderCache: Folder? = nil;
local warnedMissingStructures = false;

local function getStructuresFolder(): Folder?
    if structuresFolderCache and structuresFolderCache.Parent then
        return structuresFolderCache;
    end

    local structures = WorldGenPrefabs:FindFirstChild(STRUCTURES_FOLDER_NAME);
    if structures and structures:IsA("Folder") then
        structuresFolderCache = structures :: Folder;
        return structuresFolderCache;
    end

    if not warnedMissingStructures then
        warnedMissingStructures = true;
        Debugger:Warn(`DeadZone structures folder missing (WorldGenPrefabs.{STRUCTURES_FOLDER_NAME}).`);
    end

    return nil;
end

local structurePrefabsCache: { Model }? = nil;
local structurePrefabsCacheCount = -1;

local function getStructurePrefabs(folder: Folder): { Model }
    local children = folder:GetChildren();
    local cached = structurePrefabsCache;
    if cached and structurePrefabsCacheCount == #children then
        return cached;
    end

    local prefabs: { Model } = {};
    for _, child in ipairs(children) do
        if child:IsA("Model") then
            table.insert(prefabs, child);
        end
    end

    structurePrefabsCache = prefabs;
    structurePrefabsCacheCount = #children;
    return prefabs;
end

--== Spawn selection
local function getSpawnChance(prefab: Instance): number
    local chance = prefab:GetAttribute("SpawnChance");
    if typeof(chance) ~= "number" then
        return 1;
    end
    return math.clamp(chance, 0, 1);
end

local function pickStructurePrefab(prefabs: { Model }, rng: Random): Model?
    local candidates: { Model } = {};
    for _, prefab in ipairs(prefabs) do
        if rng:NextNumber() <= getSpawnChance(prefab) then
            table.insert(candidates, prefab);
        end
    end

    if #candidates == 0 then
        return nil;
    end

    return candidates[rng:NextInteger(1, #candidates)];
end

--== Placement
local placedStructures: { { Model: Model, X: number, Z: number, Radius: number } } = {};

local function placeStructure(prefab: Model, x: number, z: number, angle: number, parent: Instance)
    local clone = prefab:Clone() :: Model;
    clone:PivotTo(CFrame.new(x, DeadZone.GROUND_LEVEL_Y, z) * CFrame.Angles(0, angle, 0));
    clone.Parent = parent;

    local bboxCFrame, bboxSize = clone:GetBoundingBox();
    table.insert(placedStructures, {
        Model = clone;
        X = bboxCFrame.Position.X;
        Z = bboxCFrame.Position.Z;
        Radius = math.max(bboxSize.X, bboxSize.Z) / 2;
    });
end

function DeadZoneStructures.isNearStructure(x: number, z: number, margin: number): boolean
    for i = #placedStructures, 1, -1 do
        local entry = placedStructures[i];
        if entry.Model.Parent == nil then
            table.remove(placedStructures, i);
            continue;
        end

        local dx = x - entry.X;
        local dz = z - entry.Z;
        local limit = entry.Radius + margin;
        if dx * dx + dz * dz < limit * limit then
            return true;
        end
    end
    return false;
end

local function isNearPath(x: number, z: number): boolean
    local environment = DeadZone.Environment;
    if environment and environment.isNearPath then
        return environment.isNearPath(x, z, STRUCTURE_PATH_CLEARANCE);
    end
    return false;
end

local function isNearSafehome(x: number, z: number): boolean
    local clearanceSq = STRUCTURE_SAFEHOME_CLEARANCE * STRUCTURE_SAFEHOME_CLEARANCE;
    for _, safehome in ipairs(DeadZone.SAFEHOME_CHUNKS) do
        local homeX = safehome.X * DeadZone.CHUNK_SIZE;
        local homeZ = safehome.Y * DeadZone.CHUNK_SIZE;
        local dx = x - homeX;
        local dz = z - homeZ;
        if dx * dx + dz * dz < clearanceSq then
            return true;
        end
    end
    return false;
end

local function spawnStructureOnChunk(baseplate: Part, cx: number, cz: number)
    if DeadZone.isStructuresZone == nil or not DeadZone.isStructuresZone(cx, cz) then
        return;
    end

    local folder = getStructuresFolder();
    if folder == nil then
        return;
    end

    local prefabs = getStructurePrefabs(folder);
    if #prefabs == 0 then
        return;
    end

    local rng = Random.new(DEADZONE_SEED + cx * 73856093 + cz * 19349663);
    local prefab = pickStructurePrefab(prefabs, rng);
    if prefab == nil then
        return;
    end

    local half = DeadZone.CHUNK_SIZE / 2;
    local minX = -half + STRUCTURE_EDGE_MARGIN;
    local maxX = half - STRUCTURE_EDGE_MARGIN;
    local centerX = DeadZone.ORIGIN.X + cx * DeadZone.CHUNK_SIZE;
    local centerZ = DeadZone.ORIGIN.Z + cz * DeadZone.CHUNK_SIZE;

    for _ = 1, STRUCTURE_SPAWN_ATTEMPTS do
        local worldX = centerX + rng:NextNumber(minX, maxX);
        local worldZ = centerZ + rng:NextNumber(minX, maxX);

        if isNearPath(worldX, worldZ) or isNearSafehome(worldX, worldZ) then
            continue;
        end

        local angle = rng:NextInteger(0, STRUCTURE_ROTATION_STEPS - 1) * (math.pi * 2 / STRUCTURE_ROTATION_STEPS);

        placeStructure(prefab, worldX, worldZ, angle, baseplate);
        return;
    end
end

--== Module
function DeadZoneStructures.onRequire(deadZone)
    DeadZone = deadZone;
end

function DeadZoneStructures.populateChunk(baseplate: Part, cx: number, cz: number)
    spawnStructureOnChunk(baseplate, cx, cz);
end

return DeadZoneStructures;
