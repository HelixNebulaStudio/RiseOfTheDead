local DeadZone: any = {};
local WorldCore = nil;

--== Shared constants
local CHUNK_SIZE = 512;
local SAFEHOME_SPACING = 5000;

local ORIGIN = Vector3.zero;
local GROUND_LEVEL_Y = -0.994;

--== Shared state
local RESERVED_CHUNKS: { [string]: boolean } = {};
local SAFEHOME_CHUNKS: { Vector2 } = {};

local chunkCoords: { [string]: Vector2? } = {};
local realPlayers: { [Player]: boolean } = {};

--== Shared helpers
local function chunkKey(cx: number, cz: number): string
    return string.format("%d:%d", cx, cz);
end

local function isReservedChunk(cx: number, cz: number): boolean
    return RESERVED_CHUNKS[chunkKey(cx, cz)] == true;
end

local function getChunkCoord(worldPos: Vector3): (number, number)
    local cx = math.floor((worldPos.X - ORIGIN.X) / CHUNK_SIZE + 0.5);
    local cz = math.floor((worldPos.Z - ORIGIN.Z) / CHUNK_SIZE + 0.5);
    return cx, cz;
end

local function distanceToSegment(px: number, pz: number, ax: number, az: number, bx: number, bz: number): number
    local abx, abz = bx - ax, bz - az;
    local apx, apz = px - ax, pz - az;
    local lengthSq = abx * abx + abz * abz;

    local t = 0;
    if lengthSq > 0 then
        t = math.clamp((apx * abx + apz * abz) / lengthSq, 0, 1);
    end

    local dx = px - (ax + abx * t);
    local dz = pz - (az + abz * t);
    return math.sqrt(dx * dx + dz * dz);
end

--== Points of interest
local POINTS_OF_INTEREST: { { Id: string, Position: Vector3, Type: string } } = {};
local pointsOfInterestById: { [string]: any } = {};

local function addPointOfInterest(poi: { Id: string, Position: Vector3, Type: string }): boolean
    if poi == nil or poi.Id == nil or poi.Position == nil then
        return false;
    end
    if pointsOfInterestById[poi.Id] then
        return false;
    end

    pointsOfInterestById[poi.Id] = poi;
    table.insert(POINTS_OF_INTEREST, poi);
    DeadZone.PointsOfInterestVersion += 1;
    return true;
end

local function getPointOfInterest(id: string)
    return pointsOfInterestById[id];
end

--== Expose shared core to sub-modules
DeadZone.CHUNK_SIZE = CHUNK_SIZE;
DeadZone.SAFEHOME_SPACING = SAFEHOME_SPACING;
DeadZone.ORIGIN = ORIGIN;
DeadZone.GROUND_LEVEL_Y = GROUND_LEVEL_Y;

DeadZone.RESERVED_CHUNKS = RESERVED_CHUNKS;
DeadZone.SAFEHOME_CHUNKS = SAFEHOME_CHUNKS;
DeadZone.chunkCoords = chunkCoords;
DeadZone.realPlayers = realPlayers;

DeadZone.chunkKey = chunkKey;
DeadZone.isReservedChunk = isReservedChunk;
DeadZone.getChunkCoord = getChunkCoord;
DeadZone.distanceToSegment = distanceToSegment;

DeadZone.PointsOfInterestList = POINTS_OF_INTEREST;
DeadZone.PointsOfInterestVersion = 0;
DeadZone.addPointOfInterest = addPointOfInterest;
DeadZone.getPointOfInterest = getPointOfInterest;

addPointOfInterest({
    Id = "Safehome_0_0";
    Position = Vector3.new(0, 0, 0);
    Type = "Safehome";
});

--== Sub-modules
local modDZChunks = shared.require(script.DZChunks, DeadZone);
local modDZEnvironment = shared.require(script.DZEnvironment, DeadZone);
local modDZSpawners = shared.require(script.DZSpawners, DeadZone);
local modDZStructures = shared.require(script.DZStructures, DeadZone);
local modDZDebug = shared.require(script.DZDebug, DeadZone);

DeadZone.Chunks = modDZChunks;
DeadZone.Environment = modDZEnvironment;
DeadZone.Spawners = modDZSpawners;
DeadZone.Structures = modDZStructures;
DeadZone.Debug = modDZDebug;

--==
function DeadZone.onRequire(worldCore)
    WorldCore = worldCore;

    WorldCore.AllocatedChunks = {};
    WorldCore.ClaimedChunks = { Vector2.zero };
    WorldCore.ChunkPool = {};

    WorldCore.AllocateChunk = DeadZone.AllocateChunk;
    WorldCore.FreeChunk = DeadZone.FreeChunk;
    WorldCore.initDeadzoneChunks = DeadZone.initDeadzoneChunks;
    WorldCore.IsChunkInUse = DeadZone.IsChunkInUse;
    WorldCore.ClaimSafehomeChunk = DeadZone.ClaimSafehomeChunk;
    WorldCore.ReleaseSafehomeChunk = DeadZone.ReleaseSafehomeChunk;
    WorldCore.Debug = DeadZone.Debug;

    WorldCore.PointsOfInterestList = POINTS_OF_INTEREST;
    WorldCore.AddPointOfInterest = function(self: any, poi)
        return addPointOfInterest(poi);
    end;
    WorldCore.GetPointOfInterest = function(self: any, id: string)
        return getPointOfInterest(id);
    end;
end

return DeadZone;
