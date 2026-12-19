local Debugger = require(game.ReplicatedStorage.Library.Debugger).new(script);
--==
local RunService = game:GetService("RunService");
local MemoryStoreService = game:GetService("MemoryStoreService");

local localPlayer = game.Players.LocalPlayer;

local modSyncTime = shared.require(game.ReplicatedStorage.Library.SyncTime);
local modBranchConfigurations = shared.require(game.ReplicatedStorage.Library.BranchConfigurations);
local modCutscene = shared.require(game.ReplicatedStorage.Library.Cutscene);


local RandomWorldEvents = {
    Script = script;
    _started=false;

    ActiveEvents = {};
};
local rweActiveEvents = RandomWorldEvents.ActiveEvents;
--==

local BASE_RANDOMEVENT_INTERVAL = 60*20;
local RANDOM_INTERVAL_NOISE = 60*5;
local MAX_EVENT_DURATION = 60*12;

if RunService:IsStudio() then -- or shared.gameConfig.BranchName == "Dev"
    BASE_RANDOMEVENT_INTERVAL = 60*5;
    RANDOM_INTERVAL_NOISE = 60*1;
    MAX_EVENT_DURATION = 60*3;
end

local DAY_SECONDS = shared.Const.OneDaySecs;
local MAX_SLOT = math.floor(DAY_SECONDS / BASE_RANDOMEVENT_INTERVAL);
RandomWorldEvents.MAX_EVENT_DURATION = MAX_EVENT_DURATION;

local RANDOM_EVENTS_TABLE = {
    HordeOverrun = {
        BaseChance = 1;
        Title = "Horde Overrun";
        AlertText = "A horde is marching to $World in $TimeLeft.";
        ActiveText = "The horde is overrunning $World!";
        WorldChance = {TheWarehouse=1;  TheUnderground=1; TheMall=1; TheResidentials=1; TheHarbor=1;};
        Duration = NumberRange.new(60*5, 60*8);
    };
    SafehouseAttack = {
        BaseChance = 1;
        Title = "Safehouse Attack";
        AlertText = "The $Safehouse <b>Safehouse</b> is being apporached by a horde in $TimeLeft..";
        ActiveText = "The $Safehouse <b>Safehouse</b> is under attack!";
        SafehouseChance = {["Warehouse"]=1; ["Sunday's"]=1; ["Underbridge"]=1; ["Train Station"]=0.5; ["Mall"]=1; ["Clinic"]=1; ["Community"]=1;};
        Duration = NumberRange.new(60*3, 60*5);
    };
    WanderingBoss = {
        BaseChance = 1;
        Title = "Wandering Boss";
        AlertText = "A <b>Wandering</b> $Boss is roaming to $World in $TimeLeft..";
        ActiveText = "A <b>Wandering</b> $Boss is causing chaos in $World!";
        WorldChance = {TheWarehouse=1; TheUnderground=1; TheMall=1; TheResidentials=1; TheHarbor=1;};
        BossChance = {Tanker=1; Corrosive=0.7; Zpider=0.4;};
    };
    InjuredScavengers = {
        BaseChance = 1;
        Title = "Injured Scavengers";
        AlertText = "Someone in $World is requesting for help in $TimeLeft..";
        ActiveText = "Help a group of injured scavengers in $World!";
        WorldChance = {TheWarehouse=1; TheUnderground=1; TheMall=1; TheResidentials=1; TheHarbor=1;};
    };
    FlybyPiracy = {
        BaseChance = 1;
        Title = "Flyby Piracy";
        AlertText = "A stolen cargo is rumored to fly by $World in $TimeLeft..";
        ActiveText = "Take down the helicopter flying by $World!";
        WorldChance = {TheWarehouse=1; TheMall=1; TheResidentials=1;};
        FactionChance = {Bandits=1; Rats=1;};
        Duration = NumberRange.new(60*9, 60*10);
    };

};
RandomWorldEvents.EventsTable = RANDOM_EVENTS_TABLE;

local rweMemoryStoreHashMap: MemoryStoreHashMap;
local dailySeedCache: {[number]: number} = {};

local folderCutscenes = script:WaitForChild("Cutscenes");
--==

local function loadCutsceneScripts()
    for _, child in pairs(folderCutscenes:GetChildren()) do
        if child:IsA("ModuleScript") then
            modCutscene:LoadScript(child.Name, child);
        end
    end
end
loadCutsceneScripts();
folderCutscenes.ChildAdded:Connect(function(child)
    if child:IsA("ModuleScript") then
        modCutscene:LoadScript(child.Name, child);
    end
end);

local function getDayStart(unixTime: number): number
    return math.floor(unixTime / DAY_SECONDS) * DAY_SECONDS;
end

local function getSlotIndex(unixTime: number): number
    local dayStart = getDayStart(unixTime);
    return math.floor((unixTime - dayStart) / BASE_RANDOMEVENT_INTERVAL) + 1;
end

local function getSlotEventTime(dayStart: number, slotIndex: number, dailySeed: number): number
    local rng = Random.new(dailySeed + slotIndex);
    local noise = rng:NextInteger(-RANDOM_INTERVAL_NOISE, 0);
    local slotStart = dayStart + (slotIndex - 1) * BASE_RANDOMEVENT_INTERVAL;
    return slotStart + BASE_RANDOMEVENT_INTERVAL + noise;
end


local function getDailySeed(dayStart: number): number
    local cached = dailySeedCache[dayStart];
    if cached ~= nil then
        return cached;
    end

    local seed = nil;
    local key = `DailySeed_{dayStart}`;
    for a = 0, 3 do
        local s, e = pcall(function()
            rweMemoryStoreHashMap:UpdateAsync(key, function(ov)
                ov = ov or Random.new():NextInteger(1, 2^31 - 1);
                seed = ov;
                return ov;
            end, DAY_SECONDS + 60);
        end)
        if s then
            break;
        end
        Debugger:Warn(`Failed to fetch/update daily seed Error:{e}`);
        task.wait((2^a) - 0.5);
    end

    if seed ~= nil then
        dailySeedCache[dayStart] = seed;
    end
    return seed or 0;
end

local function getNextEventTime(ct: number?): (number, number)
    local curTime = ct or os.time();

    local dayStart = getDayStart(curTime);
    local slotIndex = getSlotIndex(curTime);
    local dailySeed = getDailySeed(dayStart);

    for i = slotIndex, MAX_SLOT do
        local eventTime = getSlotEventTime(dayStart, i, dailySeed);
        if eventTime > curTime then
            return eventTime, i;
        end
    end

    local nextDayStart = dayStart + DAY_SECONDS;
    return nextDayStart + BASE_RANDOMEVENT_INTERVAL, 1;
end

local function getLastEventTime(ct: number?): number?
    local curTime = ct or os.time();

    local dayStart = getDayStart(curTime);
    local slotIndex = getSlotIndex(curTime);
    local dailySeed = getDailySeed(dayStart);

    for i = slotIndex, 1, -1 do
        local eventTime = getSlotEventTime(dayStart, i, dailySeed);
        if eventTime <= curTime then
            return eventTime;
        end
    end

    if slotIndex == 1 then
        local prevDayStart = dayStart - DAY_SECONDS;
        local prevDailySeed = getDailySeed(prevDayStart);
        local eventTime = getSlotEventTime(prevDayStart, MAX_SLOT, prevDailySeed);
        if eventTime <= curTime then
            return eventTime;
        end
    end

    return nil;
end

local function rollWeighted(rng: Random, chanceTable: {[string]: number}): string?
    local total = 0;
    for _, weight in chanceTable do
        total += weight;
    end
    if total <= 0 then
        return nil;
    end

    local roll = rng:NextNumber() * total;
    local acc = 0;
    for id, weight in chanceTable do
        acc += weight;
        if roll <= acc then
            return id;
        end
    end
    return nil;
end


local function rollEventChances(eventId: string, rng: Random)
    local eventData = RANDOM_EVENTS_TABLE[eventId];
    if eventData == nil then
        return nil;
    end

    local result = {
        EventId = eventId;
    };

    for key, value in eventData do
        if type(value) == "table" and string.sub(key, -6) == "Chance" then
            local fieldName = string.sub(key, 1, -7);
            result[fieldName] = rollWeighted(rng, value);
        end
    end

    return result;
end

local function getEventDuration(eventId: string, seed: number): number
    local eventData = RANDOM_EVENTS_TABLE[eventId];
    local durationRange = eventData and eventData.Duration;
    if durationRange == nil then
        return MAX_EVENT_DURATION;
    end

    local duration = durationRange;
    if typeof(durationRange) == "NumberRange" then
        duration = Random.new(seed):NextNumber(durationRange.Min, durationRange.Max);
    end
    return math.min(duration, MAX_EVENT_DURATION);
end

function RandomWorldEvents.pickRandomEvent(seed)
    local rng = Random.new(seed);

    local eventWeights = {};
    for eventId, eventData in RANDOM_EVENTS_TABLE do
        eventWeights[eventId] = eventData.BaseChance or 1;
    end

    local eventId = rollWeighted(rng, eventWeights);
    if not eventId then
        return nil;
    end

    return rollEventChances(eventId, rng);
end

function RandomWorldEvents:StartEvent(eventId: string, preGeneratedData: {[string]: any}?)
    if not RunService:IsServer() then return nil end;
    if RANDOM_EVENTS_TABLE[eventId] == nil then return nil end;

    local startTime = os.time();
    local eventInfo;
    if preGeneratedData ~= nil then
        eventInfo = table.clone(preGeneratedData);
        eventInfo.EventId = eventId;
        if eventInfo.StartTime ~= nil then
            startTime = eventInfo.StartTime;
        end
    else
        eventInfo = rollEventChances(eventId, Random.new(startTime));
    end
    local duration = getEventDuration(eventId, startTime);
    eventInfo.StartTime = startTime;
    eventInfo.Duration = duration;
    eventInfo.EndTime = startTime + duration;

    local remaining = eventInfo.EndTime - os.time();
    if remaining <= 0 then return nil end;

    local index = 1;
    while rweActiveEvents[index] ~= nil do
        index += 1;
    end
    rweActiveEvents[index] = eventInfo;

    script:SetAttribute(`ActiveEventId_{index}`, eventId);
    for k, v in pairs(eventInfo) do
        if k == "EventId" then continue end;
        script:SetAttribute(`EventInfo_{index}_{k}`, v);
    end

    task.delay(remaining, function()
        if rweActiveEvents[index] ~= eventInfo then return end;
        rweActiveEvents[index] = nil;

        script:SetAttribute(`ActiveEventId_{index}`, nil);
        for k in pairs(eventInfo) do
            script:SetAttribute(`EventInfo_{index}_{k}`, nil);
        end
    end)

    local cutsceneScript = folderCutscenes:FindFirstChild(eventId);
    if cutsceneScript and cutsceneScript:IsA("ModuleScript") then
        modCutscene:LoadScript(eventId, cutsceneScript);
        modCutscene:PlayCutscene(eventId, {
            EventId = eventId;
            EventInfo = eventInfo;
            StartTime = eventInfo.StartTime;
            EndTime = eventInfo.EndTime;
        });
    end

    return eventInfo;
end

function RandomWorldEvents:EndEvent(eventInfo: anydict)
    if not RunService:IsServer() then return end;
    if eventInfo == nil then return end;

    local index = nil;
    for i, activeEvent in pairs(rweActiveEvents) do
        if activeEvent == eventInfo then
            index = i;
            break;
        end
    end
    if index == nil then return end;

    eventInfo.EndTime = os.time();
    script:SetAttribute(`EventInfo_{index}_EndTime`, eventInfo.EndTime);

    rweActiveEvents[index] = nil;
    script:SetAttribute(`ActiveEventId_{index}`, nil);
    for k in pairs(eventInfo) do
        script:SetAttribute(`EventInfo_{index}_{k}`, nil);
    end
end

function RandomWorldEvents.start()
    if RandomWorldEvents._started then return end;
    RandomWorldEvents._started = true;

    rweMemoryStoreHashMap = MemoryStoreService:GetHashMap(`RWE_HASHMAP`);

    local UTC_MONTH = os.date("!*t").month;
    local OVERWORLD_INDEX: number = modBranchConfigurations.WorldInfo.OverWorldIndex;

    if RunService:IsServer() then
        local pendingNextEventInfo = nil;
        local pendingNextEventTime = nil;

        local function refreshNextEvent(curTime)
            local nextEventTime, slotIndex = getNextEventTime(curTime);

            if rweActiveEvents.SlotIndex == slotIndex then return end;
            rweActiveEvents.SlotIndex = slotIndex;

            for k, v in pairs(script:GetAttributes()) do
                if k:sub(1, 10) ~= "NextEventInfo_" then continue end;
                script:SetAttribute(k, nil);
            end

            local nextEventInfo = RandomWorldEvents.pickRandomEvent(nextEventTime);
            if nextEventInfo == nil then
                pendingNextEventInfo = nil;
                pendingNextEventTime = nil;
                script:SetAttribute("NextEventTime", nil);
                script:SetAttribute("NextEventId", nil);
                return;
            end

            pendingNextEventInfo = nextEventInfo;
            pendingNextEventTime = nextEventTime;

            script:SetAttribute("NextEventTime", nextEventTime);
            script:SetAttribute("NextEventId", nextEventInfo.EventId);

            for k, v in pairs(nextEventInfo) do
                if k == "EventId" then continue end;
                script:SetAttribute(`NextEventInfo_{k}`, v);
            end
        end

        local function catchUpActiveEvent(curTime)
            local lastEventTime = getLastEventTime(curTime);
            if lastEventTime == nil then return end;

            local eventInfo = RandomWorldEvents.pickRandomEvent(lastEventTime);
            if eventInfo == nil then return end;

            local duration = getEventDuration(eventInfo.EventId, lastEventTime);
            if curTime >= lastEventTime + duration then return end;

            eventInfo.StartTime = lastEventTime;
            RandomWorldEvents:StartEvent(eventInfo.EventId, eventInfo);
        end

        local clock = modSyncTime.GetClock();
        catchUpActiveEvent(clock.Value);
        refreshNextEvent(clock.Value);

        clock:GetPropertyChangedSignal("Value"):Connect(function()
            local curTime = clock.Value;

            if pendingNextEventTime ~= nil and curTime >= pendingNextEventTime then
                local eventInfo = pendingNextEventInfo;
                pendingNextEventTime = nil;
                pendingNextEventInfo = nil;

                if eventInfo ~= nil then
                    RandomWorldEvents:StartEvent(eventInfo.EventId, eventInfo);
                end
            end

            refreshNextEvent(curTime);
        end)

    elseif RunService:IsClient() then
        

    end
end

function RandomWorldEvents.onRequire()
    if RunService:IsServer() then
		shared.modCommandsLibrary.bind{
			["randomevent"]={
				Permission = shared.modCommandsLibrary.PermissionLevel.DevBranch;
				Description = [[RandomWorldEvents commands.
                            /randomevent check
				            /randomevent start [eventId]
				]];

				RequiredArgs = 0;
				UsageInfo = "/randomevent check";
				Function = function(speaker, args)
                    local player = speaker;

					local action = args[1];
					if action == "check" then
                        local nextEventTime, slotIndex = getNextEventTime();
                        local timeUntil = nextEventTime - os.time();
                        local nextEventInfo = RandomWorldEvents.pickRandomEvent(nextEventTime);

                        if nextEventInfo == nil then
                            shared.Notify(player, `No next event..`, "Inform");
                            return;
                        end

                        shared.Notify(player, `Next event ({slotIndex}) in: {timeUntil}s    unixTime: {nextEventTime}`, "Inform");
                        shared.Notify(player, `  EventId: {nextEventInfo.EventId}`, "Inform");
                        for k, v in pairs(nextEventInfo) do
                            if k == "EventId" then continue end;
                            shared.Notify(player, `  {k}: {v}`, "Inform");
                        end


                    elseif action == "start" then
                        local eventId = args[2];
                        if eventId == nil then
                            local picked = RandomWorldEvents.pickRandomEvent(os.time());
                            eventId = picked and picked.EventId;
                        end

                        if eventId == nil or RANDOM_EVENTS_TABLE[eventId] == nil then
                            shared.Notify(player, `Unknown eventId: {tostring(eventId)}`, "Negative");
                            return;
                        end

                        local eventInfo = RandomWorldEvents:StartEvent(eventId);
                        if eventInfo == nil then
                            shared.Notify(player, `Failed to start event: {eventId}`, "Negative");
                            return;
                        end

                        shared.Notify(player, `Started event: {eventId} (expires in {eventInfo.Duration}s)`, "Inform");
                        for k, v in pairs(eventInfo) do
                            if k == "EventId" then continue end;
                            shared.Notify(player, `  {k}: {v}`, "Inform");
                        end


                    end
                end;    
			};
		};
    end
end

return RandomWorldEvents;