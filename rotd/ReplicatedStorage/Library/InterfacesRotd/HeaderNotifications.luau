local Debugger = require(game.ReplicatedStorage.Library.Debugger).new(script);
--==
local TweenService = game:GetService("TweenService");

local camera = workspace.CurrentCamera;
local localPlayer = game.Players.LocalPlayer;

local modAudio = shared.require(game.ReplicatedStorage.Library.Audio);
local modRemotesManager = shared.require(game.ReplicatedStorage.Library.RemotesManager);
local modConfigurations = shared.require(game.ReplicatedStorage.Library.Configurations);
local modBranchConfigurations = shared.require(game.ReplicatedStorage.Library.BranchConfigurations);
local modRandomWorldEvents = shared.require(game.ReplicatedStorage.Library.RandomWorldEvents);
local modSyncTime = shared.require(game.ReplicatedStorage.Library.SyncTime);
local modClientGuis = shared.require(game.ReplicatedStorage.PlayerScripts.ClientGuis);

local interfacePackage = {
    Type = "Player";
};

local ALERT_TWEENINFO = TweenInfo.new(5, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut); 
--==

function interfacePackage.newInstance(interface: InterfaceInstance)
    local modData = shared.require(localPlayer:WaitForChild("DataModule"));

    local branchColor = modBranchConfigurations.BranchColor;
    local remoteHudNotification = modRemotesManager:Get("HudNotification");
    
    local frame: Frame = Instance.new("Frame");
    frame.Name = "HeaderNotificationFrame";
    frame.BackgroundTransparency = 1;
    frame.AnchorPoint = Vector2.new(0.5, 0.5);
    frame.Size = UDim2.new(0, 0, 0, 0);
    frame.Position = UDim2.new(0.5, 0, 0.5, 0);
    frame.Parent = interface.ScreenGui;

    local window: InterfaceWindow = interface:NewWindow("HeaderNotificationsWindow", frame);
	window.IgnoreHideAll = true;
	window.ReleaseMouse = false;
    window:Open();
    
    -- MARK: Major Notifications
    local majorFrame = script:WaitForChild("headerFrame");
    local majorNotificitionQueue = {}; 
    local flushingMajorNotifications = false; 
    local displayingMasteryLevel = true;

    local function MajorNotification(Type, notificationData)
        local modItemLibrary = shared.require(game.ReplicatedStorage.Library.ItemsLibrary);
        
        table.insert(majorNotificitionQueue, function(timerOveride)
            if not modConfigurations.DisableMajorNotifications then
                local values = notificationData;
                local displayFrame = majorFrame:Clone();
                local titleImage = displayFrame:WaitForChild("Title");
                local titleLabel = displayFrame:WaitForChild("Label");
                local titleText = "";
                TweenService:Create(titleImage, TweenInfo.new(0), {ImageTransparency=1}):Play();
                TweenService:Create(titleLabel, TweenInfo.new(0), {TextTransparency=1;}):Play();
                if Type == "Levelup" then
                    titleImage.Image = "rbxassetid://2048330360";
                    titleText = ("You are now mastery level $Level!"):gsub("$Level", values.Level or "NIL");

                    local masteryInterfaceClass: InterfaceWindow = interface:GetWindow("MasteryInterface");
                    if masteryInterfaceClass then
                        masteryInterfaceClass:Update();
                    end
                    modAudio.Preload("LevelUp", 5);
                    modAudio.Play("LevelUp");
                    
                elseif Type == "Unlocked" then
                    titleImage.Image = "rbxassetid://2696762854";
                    titleText = ("You have unlocked $Name!"):gsub("$Name", values.Name or "NIL");
                    modAudio.Preload("Unlocked", 5);
                    modAudio.Play("Unlocked");
                    
                elseif Type == "MissionFail" then
                    titleImage.Image = "rbxassetid://3376501069";
                    titleText = ("You have failed $Name!"):gsub("$Name", values.Name or "NIL");
                    modAudio.Preload("MissionFail", 5);
                    modAudio.Play("MissionFail");
                    
                elseif Type == "MissionComplete" then
                    titleImage.Image = "rbxassetid://2740686675";
                    titleText = ("You have completed $Name!"):gsub("$Name", values.Name or "NIL");
                    modAudio.Preload("MissionComplete", 5);
                    modAudio.Play("MissionComplete");
                    
                elseif Type == "MissionStart" then
                    titleImage.Image = "rbxassetid://2741993719";
                    titleText = ("You have started $Name!"):gsub("$Name", values.Name or "NIL");
                    modAudio.Preload("MissionStart", 5);
                    modAudio.Play("MissionStart");
                
                elseif Type == "HordeAttack" then
                    titleImage.Image = "rbxassetid://4473237759";
                    titleText = ("The horde is attacking $Name!"):gsub("$Name", values.Name or "NIL");
                    modAudio.Preload("HordeGrowl", 5);
                    modAudio.Play("HordeGrowl");

                elseif Type == "Breach" then
                    titleImage.Image = "rbxassetid://86937890959915";
                    titleText = "There's a breach in a safehome!";
                    modAudio.Preload("TerrorAlert", 5);
                    modAudio.Play("TerrorAlert");
                    
                    
                elseif Type == "PremiumAward" then
                    titleImage.Image = "rbxassetid://3235348619";
                    titleText = ("$PlayerName have been upgrade to Premium!"):gsub("$PlayerName", localPlayer.Name);
                    modAudio.Preload("Ascended", 5);
                    modAudio.Play("Ascended");

                elseif Type == "WeaponLevelup" then
                    local storageItem = values.StorageItem;
                    
                    local itemLib = modItemLibrary:Find(storageItem.ItemId);
                    
                    titleImage.Image = "rbxassetid://2048330360";
                    titleText = itemLib.Name.." leveled up to "..values.Level.."! Weapon mastery+ Weapon damage+"
                    modAudio.Preload("WeaponLevelUp", 5);
                    modAudio.Play("WeaponLevelUp");
                    
                elseif Type == "BattlePassLevelUp" then
                    titleImage.Image = "rbxassetid://2048330360";
                    titleText = `{values.Title or "Event"} leveled up to `.. values.Level .."!".. (values.HasRewards and " Check your missions menu for rewards!" or "");
                    modAudio.Preload("Collectible", 5);
                    modAudio.Play("Collectible");
                    
                elseif Type == "BattlePassComplete" then
                    titleImage.Image = "rbxassetid://2740686675";
                    titleText = "You have completed Event Pass: ".. values.Title .."!";
                    modAudio.Preload("Ascended", 5);
                    modAudio.Play("Ascended");

                    
                end
                
                titleLabel.TextColor3 = branchColor;
                titleLabel.Text = titleText;
                titleImage.Size = UDim2.new(1, 0, 0.4, 0);
                displayFrame.Parent = interface.ScreenGui;
                displayFrame.Visible = true;
                TweenService:Create(
                    titleImage, 
                    TweenInfo.new(timerOveride*3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), 
                    {
                        Size = UDim2.new(1, 0, 0.8, 0);
                    }
                ):Play();
                TweenService:Create(
                    titleImage, 
                    TweenInfo.new(timerOveride, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), 
                    {
                        ImageTransparency=0;
                    }
                ):Play();
                TweenService:Create(titleLabel, TweenInfo.new(timerOveride, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {TextTransparency=0;}):Play();
                task.wait(timerOveride*5);
                TweenService:Create(titleImage, TweenInfo.new(timerOveride, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {ImageTransparency=1}):Play();
                TweenService:Create(titleLabel, TweenInfo.new(timerOveride, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {TextTransparency=1;}):Play();
                task.wait(timerOveride);
                displayFrame.Visible = false;
                game.Debris:AddItem(displayFrame, 0.1);
            end
        end);
        if not flushingMajorNotifications then
            flushingMajorNotifications = true;
            repeat
                majorNotificitionQueue[1](1/#majorNotificitionQueue);
                table.remove(majorNotificitionQueue, 1);
            until #majorNotificitionQueue <= 0;
            flushingMajorNotifications = false;
        end
    end
    remoteHudNotification.OnClientEvent:Connect(MajorNotification);


    local templateRandomEventHud = script:WaitForChild("randomEvent");
	-- modClientGuis.bindGuiRemote("cardsreceived", function(cardNames)
    -- end)

    local topLeftHud = interface.ScreenGui:WaitForChild("TopLeftHud");
    local function getEventInfoId(str: string): number?
        local idStr = string.match(str, "^EventInfo_(%d+)_");
        return tonumber(idStr)
    end
    local function getTimeLeftString(timeleft)
        if timeleft <= 10 then
            return `{math.max(1, math.ceil(timeleft))}s`;
        end

        local minutes = math.ceil(timeleft / 60);
        return minutes == 1 and "1 minute" or `{minutes} minutes`;
    end
    local function updateRandomEventsHud()
        local randomWorldEventScript = modRandomWorldEvents.Script;

        local nextEventTime = randomWorldEventScript:GetAttribute("NextEventTime");
        local nextEventId = randomWorldEventScript:GetAttribute("NextEventId");
        
        local activeEvents = {};
        local nextEventInfo = {};
        for k, v in pairs(randomWorldEventScript:GetAttributes()) do
            if k:sub(1, 14) == "NextEventInfo_" then
                nextEventInfo[k:sub(15)] = v;
            end

            local eventId = nil;
            local index = getEventInfoId(k);
            if index == nil then
                if k:sub(1, 14) == "ActiveEventId_" then
                    index = tonumber(k:sub(15, #k));
                    eventId = v;
                end
            end
            if index == nil then continue end;

            local activeEventInfo = activeEvents[index];
            if activeEventInfo == nil then
                activeEventInfo = {};
                activeEvents[index] = activeEventInfo;
            end

            if eventId then
                activeEventInfo.EventId = eventId;
            end

            local eventInfoKey = `EventInfo_{index}_`;
            if k:sub(1, #eventInfoKey) == eventInfoKey then
                local newK = k:gsub(eventInfoKey, "");
                activeEventInfo[newK] = v;
            end
        end

        modData.ActiveEventsData = activeEvents;
        local updatedList = {};
        local function updateEventEntry(entryName: string, eventLib: anydict, ei: anydict?)
            local eventInfo = ei or {};

            local new = topLeftHud:FindFirstChild(entryName);
            if new == nil then
                new = templateRandomEventHud:Clone();
                new.Name = entryName;
                new.Parent = topLeftHud;

                local newLabel = new:WaitForChild("TextLabel");
                local newGradient = newLabel:WaitForChild("UIGradient");
                newLabel.TextColor3 = Color3.fromRGB(255, 255, 255);
                newGradient.Rotation = 0;
                newGradient.Color = ColorSequence.new{
                    ColorSequenceKeypoint.new(0, interface.Colors.BranchText);
                    ColorSequenceKeypoint.new(0.001, Color3.fromRGB(255, 255, 255));
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255));
                };
            end

            updatedList[new] = true;

            local label = new:WaitForChild("TextLabel");
            local labelGradient = label:WaitForChild("UIGradient");

            local noteStr = nil;
            local timeLeft, duration = nil, nil;
            if eventInfo.TimeLeft then
                timeLeft = eventInfo.TimeLeft;
                duration = 180;
                noteStr = (`ALERT! {eventLib.AlertText}` or `ALERT! A <b>$Title</b> will occur in $TimeLeft.`)
                            :gsub("$TimeLeft", `<b>{getTimeLeftString(eventInfo.TimeLeft)}</b>`);

            else
                if eventInfo.EndTime then
                    timeLeft = eventInfo.EndTime - workspace:GetServerTimeNow();
                    duration = eventInfo.EndTime - (eventInfo.StartTime or (eventInfo.EndTime - modRandomWorldEvents.MAX_EVENT_DURATION));
                end
                noteStr = eventInfo.Text or eventLib.ActiveText or `A <b>$Title</b> is occuring..`;

            end

            noteStr = noteStr:gsub("$Title", eventLib.Title);

            for k, v in pairs(eventInfo) do
                if typeof(v) ~= "string" then continue end;

                local vStr = v;
                if k == "World" then
                    vStr = modBranchConfigurations.GetWorldDisplayName(v);
                end

                noteStr = noteStr:gsub(`${k}`, `<b>{vStr}</b>`);
            end


            label.Text = noteStr;

            if timeLeft and duration and duration > 0 then
                local timeLeftFloored = math.floor(timeLeft);
                if timeLeftFloored <= 10 and timeLeftFloored % 2 == 0 then
                    labelGradient.Offset = Vector2.new(1, 0);
                else
                    local ratio = math.clamp(timeLeft / duration, 0, 1);
                    labelGradient.Offset = Vector2.new(ratio, 0);
                end
            else
                labelGradient.Offset = Vector2.new(0, 0);
            end
        end

        -- MARK: Active events
        for idx, eventInfo in pairs(activeEvents) do
            local eventId = eventInfo.EventId;
            if eventId == nil then continue end;

            local eventLib = modRandomWorldEvents.EventsTable[eventId];
            if eventLib == nil then continue end;

            updateEventEntry(`RandomEvent_{idx}`, eventLib, eventInfo);
        end

        -- MARK: NextEventId
        if nextEventId and nextEventTime then
            local eventLib = modRandomWorldEvents.EventsTable[nextEventId];
            if eventLib then
                local timeLeft = nextEventTime - workspace:GetServerTimeNow();
                if timeLeft > 0 and timeLeft <= 180 then
                    nextEventInfo.TimeLeft = timeLeft;
                    updateEventEntry("RandomEvent_nextEventTime", eventLib, nextEventInfo);
                end
            end
        end
                    
        for _, obj in pairs(topLeftHud:GetChildren()) do
            if obj.Name:sub(1,12) ~= "RandomEvent_" then continue end;
            if updatedList[obj] then continue end;
            obj:Destroy();
        end
    end
    local attChangeDebounce = 0;
    interface.Garbage:Tag(modRandomWorldEvents.Script.AttributeChanged:Connect(function()
        if attChangeDebounce > tick() then return end;
        attChangeDebounce = tick()+0.5;

        task.wait(0.5);
        updateRandomEventsHud();
    end));
    interface.Garbage:Tag(game.Players:GetAttributeChangedSignal("PlayerCount"):Connect(updateRandomEventsHud));
    interface.Garbage:Tag(modSyncTime.GetClock():GetPropertyChangedSignal("Value"):Connect(updateRandomEventsHud));
    task.delay(1, updateRandomEventsHud);


end

return interfacePackage;