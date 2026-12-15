local Debugger = require(game.ReplicatedStorage.Library.Debugger).new(script);
--==
local RunService = game:GetService("RunService");
local TextService = game:GetService("TextService");
local TweenService = game:GetService("TweenService");

local localPlayer = game.Players.LocalPlayer;
local camera = workspace.CurrentCamera;

local modRemotesManager = shared.require(game.ReplicatedStorage.Library:WaitForChild("RemotesManager"));
local modBranchConfigurations = shared.require(game.ReplicatedStorage.Library.BranchConfigurations);
local modConfigurations = shared.require(game.ReplicatedStorage.Library.Configurations);
local modAudio = shared.require(game.ReplicatedStorage.Library.Audio);
local modKeyBindsHandler = shared.require(game.ReplicatedStorage.Library.KeyBindsHandler);
local modItemsLibrary = shared.require(game.ReplicatedStorage.Library.ItemsLibrary);
local modMissionLibrary = shared.require(game.ReplicatedStorage.Library.MissionLibrary);
local modSyncTime = shared.require(game.ReplicatedStorage.Library.SyncTime);
local modMarkers = shared.require(game.ReplicatedStorage.Library.Markers);
local modTableManager = shared.require(game.ReplicatedStorage.Library.TableManager);
local modFormatNumber = shared.require(game.ReplicatedStorage.Library.FormatNumber);
local modStoriesLibrary = shared.require(game.ReplicatedStorage.Library.StoriesLibrary);
local modClientGuis = shared.require(game.ReplicatedStorage.PlayerScripts.ClientGuis);
local modVector = shared.require(game.ReplicatedStorage.Library.Util.Vector);
local modTables = shared.require(game.ReplicatedStorage.Library.Util.Tables);

local modNpcProfileLibrary = shared.require(game.ReplicatedStorage.Library.NpcProfileLibrary);
local modHeadIcons = shared.require(game.ReplicatedStorage.Library.HeadIcons);

local modGuiObjectTween = shared.require(game.ReplicatedStorage.Library.UI.GuiObjectTween);
local modItemInterface = shared.require(game.ReplicatedStorage.Library.UI.ItemInterface);

local MISSION_MARKER_KEY = "PinMissionMarker";
local MISSION_MARKER_COLOR = Color3.fromRGB(251, 255, 0);

local REWARDS_PRESETS = {
    Perks={Text="+$value Perks"};
    Item={Text="$amt $item"};
    Mission={Text="Unlock mission \"$value\""};
};

local MISSION_TYPE_ORDER = {
    Core=1;
    Side=2;
    Faction=4;
    Premium=5;
    Secret=6;
    Event=7;
    Unreleased=8;
};

local HUD_TASK_ID = "PinnedMissionHudTask";

local interfacePackage = {
    Type = "Character";
};
--==

function interfacePackage.onRequire()
	if RunService:IsStudio() then
		shared.modCommandsLibrary.bind{
			["missionui"]={
				Permission = shared.modCommandsLibrary.PermissionLevel.DevBranch;
				Description = [[MissionUI commands.
				/missionui teststory
				]];

				RequiredArgs = 0;
				UsageInfo = "/missionui action";
				Function = function() end;
				ClientFunction = function(player, args)
					local interface = modClientGuis.ActiveInterface;
					local window: InterfaceWindow = interface:GetWindow("Missions");

					local action = args[1];
					if action == "teststory" then
						local storyPackage = modStoriesLibrary:Find(`storyaccessgranted`);
						window.Binds.PlayStoryPackage("storyaccessgranted", math.random(1, #storyPackage.Plots));
					end
				end;
			};
		};
	end
end


function interfacePackage.newInstance(interface: InterfaceInstance)
	local modMissionPassInterface = shared.require(script:WaitForChild("MissionPassInterface"));
	local modMissionBoardInterface = shared.require(script:WaitForChild("MissionBoardInterface"));
	local modStoryScreenInterface = shared.require(script:WaitForChild("StoryScreenInterface"));

    local modData = shared.require(localPlayer:WaitForChild("DataModule"));

    local firstSync = false;

    local remoteMissionRemote = modRemotesManager:Get("MissionRemote");

	local branchColor = interface.Colors.Branch;
	local missionLogicCheckpointDebounce = {};
	local missionListings = {};
	local tabAndLists = {};
	local titleLabels = {};
	local pinnedMissionName, notifyPinnedMission, newPinNotification;
	local activeMissionLogic = {};
	local lastProgressionPoint = nil;
	local lastIncompleteFlag = nil;
	local currentStoryline = "";
	local activeEntryTween: Tween;


	local itemToolTip = modItemInterface.newItemTooltip();


	local windowFrame = script:WaitForChild("MissionMenu"):Clone();
	windowFrame.Parent = interface.ScreenGui;
	
	local LeftFrame = windowFrame:WaitForChild("LeftBackground");
	local MissionListFrame = LeftFrame:WaitForChild("MissionList");
	local missionListPadding = LeftFrame:WaitForChild("UIPadding");
	local PinnedMissionFrame = windowFrame:WaitForChild("PinnedBackground");
	
	local templateHudTaskList = script:WaitForChild("hudTaskList");
	local taskTemplate = script:WaitForChild("Task");

	local missionListingTemplate = script:WaitForChild("MissionListing");

	local notifyMissionFrame = script:WaitForChild("NotifyMission");

	local activeDetailsFrameTemplate = script:WaitForChild("ActiveMissionFrame");
	local taskListingTemplate = script:WaitForChild("TaskListing");
	local logListingTemplate = script:WaitForChild("LogListing");
	local redoButtonTemplate = script:WaitForChild("redoButton");

	local missionMapTemplate = script:WaitForChild("MissionsMap");
	local mapEntryTemplate = script:WaitForChild("mapEntry");
	
	local listTemplate = script:WaitForChild("listTemplate");
	local tabTemplate = script:WaitForChild("tabTemplate");

	local availableDetailsFrameTemplate = script:WaitForChild("AvailableMissionFrame");

	local RightFrame = windowFrame:WaitForChild("RightBackground");

	local isDev = shared.gameConfig.BranchName == "Dev";

	local missionBoard;

	for id, lib in pairs(modMissionLibrary.List()) do
		if lib.Rewards and lib.RewardText == nil then
			local text = "Rewarded: ";
			for a=1, #lib.Rewards do
				local reward = lib.Rewards[a];
				local rewardType = reward.Type;
				local preset = REWARDS_PRESETS[rewardType];
				if preset then
					if rewardType == "Mission" then
						local rewardMission = modMissionLibrary.Get(reward.Id);
						text = text..preset.Text:gsub("$value", rewardMission and rewardMission.Name or "MissionId("..reward.Id..")");

					elseif rewardType == "Perks" then
						local perkAmount = reward.Amount;
						if lib.MissionType == 4 then
							text = text..preset.Text:gsub("$value", "$dailyPerks");
						else
							text = text..preset.Text:gsub("$value", perkAmount);
						end

					elseif rewardType == "Item" then
						local itemLib = modItemsLibrary:Find(reward.ItemId);
						if itemLib then
							text = text..preset.Text:gsub("$amt", reward.Quantity):gsub("$item", itemLib.Name);
						end

					end

				end
				if a ~= #lib.Rewards then
					text = text..", ";
				end
			end
			lib.RewardText = text;
		end
	end

	if shared.gameConfig.BranchName == "Live" then
		MISSION_TYPE_ORDER.Unreleased = nil;
	end

	--MARK: PinHudData
	local missionHudTask;
	local pinHudData = {
		Active = false;

		TitleText = ``;
		HeaderText = ``;
		TaskText = ``;

		TaskList = nil;
		MissionData = nil;
	};

	local function loadObjectiveDescription(mission, objName, obj)
		local missionSaveData = mission.SaveData;
		local itemId = missionSaveData.ItemId;
		local itemlib = missionSaveData.ItemId and modItemsLibrary:Find(itemId);
		local desc = obj.Description or "";

		local needCount = tonumber(mission.ObjectivesCompleted[objName]);
		local objectiveAmount = obj.Amount or missionSaveData.Amount or 1;
		desc = string.gsub(desc, "$Amount", needCount and objectiveAmount and objectiveAmount == needCount and needCount or (objectiveAmount - (needCount or 0)).."/"..objectiveAmount);
		desc = string.gsub(desc, "$ItemName", itemlib and itemlib.Name or itemId or "");
		
		for k, v in pairs(missionSaveData) do
			if desc:find("$"..k) then
				local newVal = v;

				if tonumber(newVal) then
					newVal = modFormatNumber.Beautify(tonumber(newVal));
				end

				if ("$"..k):sub(1, 5) == "$Item" then
					local saveDataItemlib = modItemsLibrary:Find(newVal);
					desc = desc:gsub("$"..k, saveDataItemlib and saveDataItemlib.Name or newVal);
				else
					desc = desc:gsub("$"..k, newVal);
				end
			end
		end

		return desc;
	end

	function pinHudData.setActive(isActive)
		pinHudData.Active = isActive;

		local taskHudWindow: InterfaceWindow = interface:GetWindow("TaskListHud");
		missionHudTask = taskHudWindow and taskHudWindow.Binds.getOrNewTask(HUD_TASK_ID) or nil;

		local pinnedTaskList = pinHudData.TaskList;

		if not isActive then
			pinHudData.TitleText = ``;
			pinHudData.HeaderText = ``;
			pinHudData.TaskText = ``;

			if missionHudTask then
				taskHudWindow.Binds.destroyHudTask(HUD_TASK_ID);
				missionHudTask = nil;
			end
			if pinHudData.TaskList then
				pinHudData.TaskList:Destroy();
				pinHudData.TaskList = nil;
			end
			return;
		end

		if missionHudTask == nil then return end;

		missionHudTask.Properties.TitleText = pinHudData.TitleText;
		missionHudTask.Properties.HeaderText = pinHudData.HeaderText;
		missionHudTask.Properties.DescText = pinHudData.TaskText;

		local missionData = pinHudData.MissionData;
		if missionData == nil then return; end

		local missionLib = modMissionLibrary.Get(missionData.Id);
		if missionLib == nil then return end;

		local missionStage = missionData.ProgressionPoint;

		if missionData.SaveData.Timers then
			for k, v in pairs(missionData.SaveData.Timers) do
				missionHudTask.Properties.Timers[k] = v;
			end
		else
			table.clear(missionHudTask.Properties.Timers);
		end
		if missionData.SaveData.Bars then
			for k, v in pairs(missionData.SaveData.Bars) do
				missionHudTask.Properties.Bars[k] = v;
			end
		else
			table.clear(missionHudTask.Properties.Bars);
		end
		
		if pinHudData.TaskList then
			pinnedTaskList.Visible = false;
			
			local incomplete = false;
			local objectivesList;

			local checkpointInfo = missionLib.Checkpoint and missionLib.Checkpoint[missionStage];
			if checkpointInfo and checkpointInfo.Objectives then
				objectivesList = {};
				for _, objId in pairs(checkpointInfo.Objectives) do
					local objInfo = missionLib.Objectives[objId];
					if objInfo == nil then Debugger:Warn(`Missing objective info. ({missionData.Id}: {objId})`); continue end;
					
					objectivesList[objId] = objInfo;
				end

			elseif missionLib.Objectives then
				objectivesList = missionLib.Objectives;

			end

			for name, objective in pairs(objectivesList or {}) do
				local newTask = pinnedTaskList:FindFirstChild(name);
				if newTask == nil then
					newTask = taskTemplate:Clone();
					newTask.Name = name;
				end

				newTask.LayoutOrder = objective.Index;
				newTask.Text = loadObjectiveDescription(missionData, name, objective);
				newTask.Parent = pinnedTaskList;

				if missionData.ObjectivesCompleted[name] == true then
					newTask.Text = `<s>{newTask.Text}</s>`
				else
					incomplete = true;
				end
			end

			if checkpointInfo and checkpointInfo.Text then
				if not incomplete then
					
					local compText = checkpointInfo.CompleteText;
					if compText then
						local itemlib = missionData.SaveData.ItemId and modItemsLibrary:Find(missionData.SaveData.ItemId);
						compText = string.gsub(compText, "$ItemName", itemlib and itemlib.Name or missionData.SaveData.ItemId or "");
						pinHudData.TaskText = `{isDev and `[{missionStage}] ` or ``}{compText}`;

					else
						pinHudData.TaskText = `<s>{isDev and `[{missionStage}] ` or ``}{checkpointInfo.Text}</s>`;
					end
				else
					pinHudData.TaskText = `{isDev and `[{missionStage}] ` or ``}{checkpointInfo.Text}`;
				end

			elseif missionLib.Objectives then
				if incomplete then
					pinHudData.TaskText = `Complete the objectives`;
				else
					local compTxtStr = missionLib.ObjectivesCompleteText;
					if compTxtStr then
						local itemlib = missionData.SaveData.ItemId and modItemsLibrary:Find(missionData.SaveData.ItemId);
						compTxtStr = compTxtStr:gsub("$ItemName", itemlib and itemlib.Name or missionData.SaveData.ItemId or "");
					end
					pinHudData.TaskText = compTxtStr or `Return to {missionLib.From or "Giver"}`;
				end
				
			end

			if incomplete then
				pinnedTaskList.Visible = true;
			else
				pinnedTaskList.Visible = false;
			end
		end

		missionHudTask:Update();
	end

	local initMissionPass;
    --MARK: Window
	local window: InterfaceWindow = interface:NewWindow("Missions", windowFrame);
	window.BoolStringWhenActive = {String="!HotbarsHud"; Priority=2;};
	window.DisableInteractables = true;
	window.CompactFullscreen = true;
    window.CloseWithInteract = true;
	if modConfigurations.CompactInterface then
		window:SetClosePosition(UDim2.new(0.5, 0, 2, 0), UDim2.new(0.5, 0, 0.5, 0));
	else
		window:SetClosePosition(UDim2.new(0.5, 0, -1.5, 0), UDim2.new(0.5, 0, 0.5, 0));
	end
	
	local keyId = "KeyWindowMissions";
	modKeyBindsHandler:SetDefaultKey(keyId, Enum.KeyCode.B);
	local quickButton = interface:NewQuickButton("Missions", "Missions", "rbxassetid://2273398923");
	local amtLabel = quickButton:WaitForChild("AmtFrame"):WaitForChild("AmtLabel");
	quickButton.LayoutOrder = 4;
	interface:ConnectQuickButton(quickButton, keyId);


	if modConfigurations.CompactInterface then
		taskTemplate.Size = UDim2.new(0, 0, 0, 11);


		windowFrame.Position = UDim2.new(0.5, 0, 0.5, 0);
		windowFrame.Size = UDim2.new(1, 0, 1, 0);
		windowFrame:WaitForChild("UICorner"):Destroy();

		windowFrame:WaitForChild("closeButton").Visible = true;
		windowFrame:WaitForChild("closeButton").MouseButton1Click:Connect(function()
			interface:PlayButtonClick();
            window:Close();
		end)
		windowFrame:WaitForChild("hintLabel").Visible = false;
	end
    
    local binds = window.Binds;
    binds.UpdateBattlePass = function() end
    
	local missionUIShared = {
		Interface = interface;
		Window = window;
		ItemToolTip = itemToolTip;
		TemplateMissionListing = missionListingTemplate;
	};

	local storyScreen = modStoryScreenInterface.new(missionUIShared);
	binds.PlayStoryPackage = storyScreen.play;

	local hideComplete = modData.Settings and modData.Settings["HideCM"] == 1;

	local function cancelAllMissionFunctions()
		for _, m in pairs(activeMissionLogic) do
			if m.Cancel then
				m.Cancel();
			end
		end
	end

	local function getMissionData(id)
		for a=1, #modData.GameSave.Missions do
			local missionData = modData.GameSave.Missions[a];
			if missionData.Id == id then
				return missionData;
			end
		end

		return;
	end

	local function getNpc(npcName)
		if npcName == nil then return end;
		for _, obj in pairs(workspace.Entity:GetChildren()) do
			local ownerTag = obj:GetAttribute("Player");
			if (ownerTag == nil or ownerTag == localPlayer.Name) and obj.Name == npcName then
				return obj;
			end
		end
		return;
	end

	local function countAvailableMissions()
		local c = 0;
		if modData.GameSave and modData.GameSave.Missions then
			local missionsList = modData.GameSave.Missions;
			for a=1, #missionsList do
				local missionData = missionsList[a];
				if missionData.CatType == 4 then continue end;
				if missionData.Type == 2 then
					c = c +1;
				end
			end
		end
		amtLabel.Text = c > 0 and c or "";
		amtLabel.Parent.Visible = c > 0;
		return c;
	end

	local function refreshPinnedMissionFrame()
		local visible = false;
		for _, obj in pairs(PinnedMissionFrame:GetChildren()) do
			if obj:IsA("ImageButton") then
				visible = true;
				break;
			end
		end
		if visible then
			missionListPadding.PaddingTop = UDim.new(0, 90);
			PinnedMissionFrame.Visible = true;
		else
			missionListPadding.PaddingTop = UDim.new(0, 5);
			PinnedMissionFrame.Visible = false;
		end
	end

	local highlightAnimGradiant = nil;

	--MARK: OnToggle
	window.OnToggle:Connect(function(visible, action)
		if visible then
			if initMissionPass then initMissionPass() end;
			if action == "giftshop" then
				interface:HideAll{[window.Name]=true; ["Inventory"]=true;};
			else
				interface:HideAll{[window.Name]=true;};
			end
			window:Update();
			binds.RefreshMissionMap();
			binds.UpdateBattlePass(action);
			
			modData:RequestData("GameSave/Missions");
			
		else
			if highlightAnimGradiant then
				Debugger.Expire(highlightAnimGradiant);
				highlightAnimGradiant = nil;
			end
			itemToolTip.Frame.Visible = false;
			RightFrame:ClearAllChildren();
			modData:SaveSettings();

		end
	end)
	if not firstSync then
		modData:RequestData("GameSave/Missions");
	end

	--MARK: Mission Map
	function binds.RefreshMissionMap()
		
		if not interface.ScreenGui:IsAncestorOf(highlightAnimGradiant) then
			highlightAnimGradiant = Instance.new("UIGradient");
			highlightAnimGradiant.Transparency = NumberSequence.new(0, 0.8);
			TweenService:Create(
				highlightAnimGradiant, 
				TweenInfo.new(5, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), {
				Rotation = 359;
			}):Play();
		end

		local mapTypes = {
			[modMissionLibrary.MissionTypes.Core] = 0;
			[modMissionLibrary.MissionTypes.Side] = 1;
			[modMissionLibrary.MissionTypes.Premium] = 2;
		};

		local function validMissionType(missionLib)
			return mapTypes[missionLib.MissionType] ~= nil;
		end
		
		local missionsProfile = modTableManager.GetDataHierarchy(modData.Profile, "GameSave/Missions");

		local missionsData = {};
		local pinnedMission = nil;
		local selectableMissions, selectIndex = {}, 1;

		for a=1, #missionsProfile do
			local rawMission = missionsProfile[a];
			local mId = rawMission.Id;
			local lib = modMissionLibrary.Get(mId);

			if rawMission.Pinned then
				pinnedMission = modData:GetMission(mId);
			end

			missionsData[rawMission.Id] = rawMission;
			-- {"Type":2 "StartTime":1697328143 "ProgressionPoint":1 "Id":67 "AddTime":1697328143 "CatType":4 "SaveData":{}}
			if rawMission.Type ~= 3 and validMissionType(lib) then 
				table.insert(selectableMissions, rawMission);
				if rawMission.Pinned then
					selectIndex = #selectableMissions;
				end
			end
		end
		
		local activeHighlightEntry = nil;
		local function highlightMapEntry()
			local missionMap = RightFrame.MissionsMap;
			local backButton: TextButton = missionMap.BackMission;
			local nextButton: TextButton = missionMap.NextMission;
			local scrollFrame = missionMap.ScrollingFrame;
			
			if #selectableMissions <= 0 then
				backButton.Visible = false;
				nextButton.Visible = false;
				
				return;
			end
			
			backButton.Visible = true;
			nextButton.Visible = true;
			
			local missionData = selectableMissions[selectIndex];
			
			local id = missionData.Id;
			
			local newEntry: TextButton = scrollFrame:FindFirstChild(id);
			if newEntry == nil then return end;
			
			scrollFrame.CanvasPosition = Vector2.new(
				newEntry.Position.X.Offset - (missionMap.AbsoluteSize.X/2) + (newEntry.AbsoluteSize.X/2), 
				newEntry.Position.Y.Offset - (missionMap.AbsoluteSize.Y/2) + (newEntry.AbsoluteSize.Y/2)
			);
			task.spawn(function()
				task.wait(0.1);
				activeHighlightEntry = id;

				activeEntryTween = TweenService:Create(
					newEntry, 
					TweenInfo.new(1, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, 1, true), {
						BackgroundColor3=Color3.fromRGB(75, 75, 75);
					}
				);
				
				while activeHighlightEntry == id do
					activeEntryTween:Play();
					task.wait(1);
				end
			end)
		end
		
		local missionMap = RightFrame:FindFirstChild("MissionsMap");
		if missionMap == nil then
			missionMap = missionMapTemplate:Clone();
			missionMap.Parent = RightFrame;
			
			local backButton:TextButton = missionMap:WaitForChild("BackMission");
			local nextButton:TextButton = missionMap:WaitForChild("NextMission");
			
			backButton.MouseButton1Click:Connect(function()
				if #selectableMissions <= 0 then return end;
				
				interface:PlayButtonClick();
				selectIndex = selectIndex-1;
				if selectIndex < 1 then
					selectIndex = #selectableMissions;
				end
				highlightMapEntry();
			end)
			nextButton.MouseButton1Click:Connect(function()
				if #selectableMissions <= 0 then return end;
				
				interface:PlayButtonClick();
				selectIndex = selectIndex+1;
				if selectIndex > #selectableMissions then
					selectIndex = 1;
				end
				highlightMapEntry();
			end)

			local mapCanvas :ScrollingFrame = missionMap:WaitForChild("ScrollingFrame");
			mapCanvas:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
				activeHighlightEntry = nil;
				if activeEntryTween then
					activeEntryTween:Cancel();
				end
			end)

			local storylineOptions = missionMap:WaitForChild("Storylines");
			for _, button: TextButton in pairs(storylineOptions:GetChildren()) do
				if not button:IsA("TextButton") then continue end;

				button.MouseButton1Click:Connect(function()
					interface:PlayButtonClick();
					currentStoryline = button.Name;

					local missionMap = RightFrame:FindFirstChild("MissionsMap");
					if missionMap then
						missionMap:Destroy();
					end

					binds.RefreshMissionMap();
				end)
			end

		end
		
		local scrollFrame = missionMap:WaitForChild("ScrollingFrame");
		
		local rootNode = nil;
		local missionChecked = {};

		local function mapOutMission(id, parentNode, packet)
			local lib = modMissionLibrary.Get(id);
			if lib == nil then return end;

			if modMissionLibrary.StoryLineEnum[currentStoryline] then
				if lib.Storyline ~= currentStoryline and parentNode then return end;
			else
				if lib.Storyline then 
					if packet == nil or packet.StorylineInfo == nil then
						return 
					end
				end;
			end

			if missionChecked[id] then Debugger:Warn("Mission (",id,") already mapped."); return end;
			missionChecked[id] = true;

			if not validMissionType(lib) then return end;
			
			local nodeType = mapTypes[lib.MissionType];
			if packet and packet.NodeType then
				nodeType = packet.NodeType;
			end

			local newNode = {
				Id=id;
				Type=nodeType;
				Children={};
				StorylineInfo=(packet and packet.StorylineInfo or nil); 
			};
			
			if parentNode == nil then
				rootNode = newNode;
				
			else
				table.insert(parentNode.Children, newNode);
				
			end
			
			local linkNextMission = lib.LinkNextMission;
			
			if linkNextMission then
				mapOutMission(lib.LinkNextMission, newNode);
			end

			if lib.Rewards then
				for a=1, #lib.Rewards do
					local rewardInfo = lib.Rewards[a];
					if rewardInfo.Type ~= "Mission" then continue end;
					if rewardInfo.Id == linkNextMission then continue; end
					
					mapOutMission(rewardInfo.Id, newNode);
				end
			end

			if lib.StorylineSplit then
				for a=1, #lib.StorylineSplit do
					local info = lib.StorylineSplit[a];
					mapOutMission(info.NextId, newNode, {
						NodeType=nodeType+1;
						StorylineInfo=info;
					});
				end
			end

			return newNode;
		end
		
		if modMissionLibrary.StoryLineEnum[currentStoryline] then
			-- MARK: Custom Storyline
			local storylineSplitInfo = modMissionLibrary.StoryLines[currentStoryline];
			if storylineSplitInfo then
				local node = mapOutMission(storylineSplitInfo.Id, nil);
				mapOutMission(storylineSplitInfo.NextId, node);
			end

		else
			mapOutMission(1, nil);

		end

		local function sortChildren(node)
			table.sort(node.Children, function(a, b)
				return a.Type > b.Type;
			end)
			for a=1, #node.Children do
				sortChildren(node.Children[a]);
			end
		end
		sortChildren(rootNode);
		
		
		local function countChildren(node, baseType)
			local c = 0;
			
			if baseType == nil then baseType = node.Type; end
			
			for a=1, #node.Children do
				local nextNode = node.Children[a];
				if nextNode.Type > baseType then
					c = c + 1 + countChildren(nextNode, baseType);
				end
			end
			
			return c;
		end
		
		local pinRequestDebounce = false;
		
		if modConfigurations.CompactInterface then
			mapEntryTemplate.Size = UDim2.new(0, 180, 0, 35);
		end
		local entryXSize, entryYSize = (mapEntryTemplate.Size.X.Offset+20), (mapEntryTemplate.Size.Y.Offset+20);
		local order = 0;
		local function renderNode(node, parentNode, depth)
			depth = depth or 0;
			local id = node.Id;
			local lib = modMissionLibrary.Get(id);
			
			local missionData = missionsData[id];

			local orderPos = order;
			if depth then
				orderPos = orderPos - depth;
			end
			node.Order = orderPos;

			local newEntry: TextButton = scrollFrame:FindFirstChild(id);
			if newEntry == nil then
				newEntry = mapEntryTemplate:Clone();
				newEntry.Name = id;

				newEntry.MouseButton1Click:Connect(function()
					if shared.gameConfig.BranchName == "Dev" then
						Debugger:Warn("Id",id,"ChildCount",countChildren(node),"Order",node.Order, "missionData", missionData);
					end
					if missionData == nil then return end;
					interface:PlayButtonClick();
					binds.Select(id);

					local missionMap = RightFrame:FindFirstChild("MissionsMap");
					if missionMap then
						missionMap:Destroy();
					end
				end)
				newEntry.MouseButton2Click:Connect(function()
					if missionData == nil then return end;
					
					if pinRequestDebounce then return end;
					pinRequestDebounce = true;

					interface:PlayButtonClick();
                    task.spawn(function()
                        remoteMissionRemote:InvokeServer("MissionPin", missionData.Id);
                    end)

					task.wait(modConfigurations.CompactInterface and 1 or 0.5);
					pinRequestDebounce = false;

					binds.RefreshMissionMap();
				end)

				if parentNode then
					local bar;

					if node.Type == parentNode.Type then
						bar = Instance.new("Frame");
						bar.Name = "bar";
						bar.BackgroundColor3 = Color3.fromRGB(100, 100, 100);
						bar.BorderSizePixel = 0;
						bar.AnchorPoint = Vector2.new(0.5, 1);
						bar.Position = UDim2.new(0.5, 0, 0.5, 0);
						bar.Size = UDim2.new(0, 10, 0, (node.Order-parentNode.Order)*entryYSize);
						bar.ZIndex = 1;
						bar.Parent = newEntry;

					elseif node.Type > parentNode.Type then
						bar = Instance.new("Frame");
						bar.Name = "bar";
						bar.BackgroundColor3 = Color3.fromRGB(100, 100, 100);
						bar.BorderSizePixel = 0;
						bar.AnchorPoint = Vector2.new(1, 0.5);
						bar.Position = UDim2.new(0.5, 0, 0.5, 0);
						bar.Size = UDim2.new(0, (node.Type-parentNode.Type)*entryXSize, 0, 10);
						bar.ZIndex = 1;
						bar.Parent = newEntry;

					end

				end

				if node.StorylineInfo then
					local info = node.StorylineInfo;

					local storylineButton = mapEntryTemplate:Clone();
					storylineButton.Name = info.Storyline;

					storylineButton.MouseButton1Click:Connect(function()
						interface:PlayButtonClick();
						
						currentStoryline = info.Storyline;

						local missionMap = RightFrame:FindFirstChild("MissionsMap");
						if missionMap then
							missionMap:Destroy();
						end

						binds.RefreshMissionMap();
					end)
					
					local bar = Instance.new("Frame");
					bar.Name = "bar";
					bar.BackgroundColor3 = Color3.fromRGB(100, 100, 100);
					bar.BorderSizePixel = 0;
					bar.AnchorPoint = Vector2.new(1, 0.5);
					bar.Position = UDim2.new(0.5, 0, 0.5, 0);
					bar.Size = UDim2.new(0, (node.Type+1)*entryXSize, 0, 10);
					bar.ZIndex = 1;
					bar.Parent = storylineButton;
					
					storylineButton.BackgroundColor3 = info.Color;

					local titleLabel: TextLabel = storylineButton:WaitForChild("Title") :: TextLabel;
					titleLabel.Text = info.Title;
					
					local iconLabel: ImageButton = storylineButton:WaitForChild("Avatar") :: ImageButton;
					iconLabel.BackgroundColor3 = info.Color;
					iconLabel.Image = info.Icon;

					storylineButton.Position = UDim2.new(0, (node.Type+1)*entryXSize, 0, orderPos*entryYSize);
					storylineButton.Parent = scrollFrame;
				end

				if lib.MissionType == modMissionLibrary.MissionTypes.Premium then
					local premStroke = Instance.new("UIStroke");
					premStroke.Name = `PremStroke`;
					premStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
					premStroke.BorderStrokePosition = Enum.BorderStrokePosition.Inner;
					premStroke.Color = Color3.fromRGB(182, 152, 0);
					premStroke.Thickness = 2.6;
					premStroke.Parent = newEntry;
				end
			end
			
			
			local titleLabel: TextLabel = newEntry:WaitForChild("Title") :: TextLabel;
			local dbSuffix = " ("..lib.MissionId..")";
			local liveSuffix = "";
			if lib.WIP then
				liveSuffix = "\n(Dev Branch Only)";
			end
			titleLabel.Text = lib.Name.. (shared.gameConfig.BranchName == "Dev" and dbSuffix or "")
									..((shared.gameConfig.BranchName == "Live" or RunService:IsStudio()) and liveSuffix or "");
			
			local npcLib = modNpcProfileLibrary:Find(lib.From);
			local avatarLabel: ImageButton = newEntry:WaitForChild("Avatar") :: ImageButton;
			if npcLib and npcLib.Avatar then
				avatarLabel.Image = npcLib.Avatar;
			end
		
			if missionData then
				newEntry.AutoButtonColor = true;
				if missionData.Type == 1 then -- Active
					newEntry.BackgroundColor3 = Color3.fromRGB(100, 113, 120);
				elseif missionData.Type == 2 then -- Available
					newEntry.BackgroundColor3 = Color3.fromRGB(100, 100, 100);
				elseif missionData.Type == 3 then -- Complete
					newEntry.BackgroundColor3 = Color3.fromRGB(50, 50, 50);
				elseif missionData.Type == 4 then -- Failed
					newEntry.BackgroundColor3 = Color3.fromRGB(100, 80, 80);
				end
				titleLabel.TextColor3 = Color3.fromRGB(255,255,255);
				avatarLabel.ImageColor3 = Color3.fromRGB(255,255,255);

				for _, obj in pairs(newEntry:GetChildren()) do
					if obj.Name ~= "bar" then continue end;
					obj.BackgroundColor3 = Color3.fromRGB(100, 100, 100);
				end
				
			else
				newEntry.AutoButtonColor = false;
				newEntry.BackgroundColor3 = Color3.fromRGB(25, 25, 25);
				titleLabel.TextColor3 = Color3.fromRGB(50,50,50);
				avatarLabel.ImageColor3 = Color3.fromRGB(0, 0, 0);
				
				for _, obj in pairs(newEntry:GetChildren()) do
					if obj.Name ~= "bar" then continue end;
					obj.BackgroundColor3 = Color3.fromRGB(25, 25, 25);
				end
				
			end
			
			newEntry.Position = UDim2.new(0, node.Type*entryXSize, 0, orderPos*entryYSize);
			newEntry.Parent = scrollFrame;
			
			local strokeUI = newEntry:WaitForChild("UIStroke");
			if pinnedMission and pinnedMission.Id == node.Id then
				strokeUI.Color = branchColor;
				strokeUI.Enabled = true;
				highlightAnimGradiant.Parent = strokeUI;

			else
				strokeUI.Enabled = false;
			end
			
			order = order +1;
			
			for a=1, #node.Children do
				local childNode = node.Children[a];
				local newDepth = depth;
				if childNode.Type > node.Type then
					newDepth = newDepth +1;
				end
				renderNode(childNode, node, newDepth);
			end
			
		end
		renderNode(rootNode);
		highlightMapEntry();
	end
	

	function binds.Select(id)
		RightFrame:ClearAllChildren();
		
		if id == nil then return end
		local data = getMissionData(id);
		local book = modMissionLibrary.Get(id);
		if data == nil then Debugger:Warn("Missing mission data. Id:",id); return end;
		if book == nil then Debugger:Warn("Missing mission library. Id:",id); return end;
		if data.Type == 1 or data.Type == 3 then
			local menu = activeDetailsFrameTemplate:Clone();

			local contextButton = menu:WaitForChild("contextButton");

			local titleTag = menu:WaitForChild("Title");
			local fromTag = menu:WaitForChild("FromTag");
			local descTag = menu:WaitForChild("Desc");
			titleTag.Text = book.Name;
			fromTag.Text = book.From or "";
			descTag.Text = book.Description;
			
			local closeButton = menu:WaitForChild("closeButton");
			closeButton.MouseButton1Click:Connect(function()
				RightFrame:ClearAllChildren();
				binds.RefreshMissionMap();
			end)

			if data.Type == 3 and book.CanRedo then
				local newRedoButton = redoButtonTemplate:Clone();
				
				local debounce = false;
				newRedoButton.MouseButton1Click:Connect(function()
					interface:PlayButtonClick();
					local promptWindow = modClientGuis.promptQuestion("Redo "..book.Name, 
						"Are you sure you want to redo mission, <b>"..book.Name.."</b>?\n\n<b>Your choices will be updated after redoing.</b>");
					local YesClickedSignal, NoClickedSignal;

					YesClickedSignal = promptWindow.Frame.Yes.MouseButton1Click:Connect(function()
						if debounce then return end;
						debounce = true;
						interface:PlayButtonClick();

						local _r = remoteMissionRemote:InvokeServer("Redo", id);

						promptWindow:Close();
						YesClickedSignal:Disconnect();
						NoClickedSignal:Disconnect();
					end);
					NoClickedSignal = promptWindow.Frame.No.MouseButton1Click:Connect(function()
						if debounce then return end;
						interface:PlayButtonClick();
						promptWindow:Close();
						interface:ToggleWindow("Missions", true);
						YesClickedSignal:Disconnect();
						NoClickedSignal:Disconnect();
					end);
				end)

				newRedoButton.Parent = RightFrame;
			end

			if book.MissionType == modMissionLibrary.MissionTypes.Board then
				if data.AddTime and book.ExpireTime then
					local timeLapsed = book.ExpireTime-math.clamp(os.time()-data.AddTime, 0, book.ExpireTime);
					descTag.Text = descTag.Text.."\n".."Refreshes: "..(modSyncTime.ToString(timeLapsed));
				end
				titleTag.Text = titleTag.Text.." (Board Mission)";
				
				if data.Type ~= 3 then
					contextButton.Visible = true;
				end

				if data.MarkForCompletion then
					contextButton.BackgroundColor3 = Color3.fromRGB(57, 120, 57);
					contextButton.Text = "Complete";
				else
					contextButton.BackgroundColor3 = Color3.fromRGB(120, 57, 57);
					contextButton.Text = "Abort";
				end

				local debounce = false;
				contextButton.MouseButton1Click:Connect(function()
					interface:PlayButtonClick();

					if data.MarkForCompletion then
						-- COMPLETE mission;
						if debounce then return end;
						debounce = true;
						RightFrame:ClearAllChildren();
						binds.RefreshMissionMap();

						local _r = remoteMissionRemote:InvokeServer("MarkForCompletion", id);
						
						debounce = false;

					else
						-- ABORT mission;
						local promptWindow = modClientGuis.promptQuestion("Abort "..book.Name, 
							"Are you sure you want to abort mission, <b>"..book.Name.."</b>?\n\n<b>It will be considered as failed mission.</b>");
						local YesClickedSignal, NoClickedSignal;
	
						YesClickedSignal = promptWindow.Frame.Yes.MouseButton1Click:Connect(function()
							if debounce then return end;
							debounce = true;
							interface:PlayButtonClick();
	
							local _r = remoteMissionRemote:InvokeServer("Abort", id);
	
							promptWindow:Close();
							YesClickedSignal:Disconnect();
							NoClickedSignal:Disconnect();
						end);
						NoClickedSignal = promptWindow.Frame.No.MouseButton1Click:Connect(function()
							if debounce then return end;
							interface:PlayButtonClick();
							promptWindow:Close();
							interface:ToggleWindow("Missions", true);
							YesClickedSignal:Disconnect();
							NoClickedSignal:Disconnect();
						end);

					end
				end)
				
			elseif book.MissionType == modMissionLibrary.MissionTypes.Secret then
				titleTag.Text = titleTag.Text.." (Secret Mission)";
			end

			local taskLabel = menu:WaitForChild("tasksLabel");
			local taskList = menu:WaitForChild("TaskBackground"):WaitForChild("TaskList");
			
			local logList = menu:WaitForChild("LogBackground"):WaitForChild("LogList");
			local logLayout = logList:WaitForChild("UIListLayout");


			if book.Checkpoint then
				taskLabel.Text = "Checkpoint:";

				for a=1, #book.Checkpoint do
					local checkpointInfo = book.Checkpoint[a];

					local newTaskLabel = taskListingTemplate:Clone();
					local label = newTaskLabel:WaitForChild("TaskLabel");
					label.Text = `[{a}] {checkpointInfo.Text}`;
					
					if data.SaveData then
						for k, v in pairs(data.SaveData) do
							if label.Text:find("$"..k) then
								local newVal = v;

								if tonumber(newVal) then
									newVal = modFormatNumber.Beautify(tonumber(newVal));
								end

								label.Text = label.Text:gsub("$"..k, newVal);
							end
						end
					end
					
					local pointColor = Color3.fromRGB(60, 60, 60);
					
					if data.ProgressionPoint > a or data.Type == 3 then --set complete
						pointColor = Color3.fromRGB(180, 180, 180);
					elseif data.ProgressionPoint == a then
						pointColor = MISSION_MARKER_COLOR;
					end
					
					local completionBox = newTaskLabel:WaitForChild("CompletionBox");
					completionBox.BackgroundColor3 = pointColor;
					
					newTaskLabel.Parent = taskList;

					if checkpointInfo.Objectives then
						completionBox.BackgroundColor3 = pointColor;
						label.Text = `[{a}] {checkpointInfo.Text}` or `[{a}] Checkpoint`;

						local isCompleted = true;
						for _, objName in pairs(checkpointInfo.Objectives) do
							local objData = book.Objectives[objName];

							local newObjTask = taskListingTemplate:Clone();
							local paddingUi = newObjTask:WaitForChild("UIPadding");
							paddingUi.PaddingLeft = UDim.new(0, 20);
							local objLabel = newObjTask:WaitForChild("TaskLabel");

							objLabel.Text = loadObjectiveDescription(data, objName, objData);
		
							if data.SaveData then
								for k, v in pairs(data.SaveData) do
									if label.Text:find("$"..k) then
										local newVal = v;
		
										if tonumber(newVal) then
											newVal = modFormatNumber.Beautify(tonumber(newVal));
										end
		
										label.Text = label.Text:gsub("$"..k, newVal);
									end
								end
							end
							
							local objCheckColor = Color3.fromRGB(60, 60, 60);
							if data.ObjectivesCompleted[objName] then
								objCheckColor = Color3.fromRGB(180, 180, 180);
							else
								isCompleted = false;
							end
							
							local completionCheckBox = newObjTask:WaitForChild("CompletionBox");
							completionCheckBox.BackgroundColor3 = objCheckColor;
							
							newObjTask.Parent = taskList;
						end
						
					end
				end


			elseif book.Progression then
				taskLabel.Text = "Progression:";
				for a=1, #book.Progression do
					local progressionPointInfo = book.Progression[a];

					local newTaskLabel = taskListingTemplate:Clone();
					local label = newTaskLabel:WaitForChild("TaskLabel");
					label.Text = typeof(progressionPointInfo) == "table" and progressionPointInfo.ActiveText or progressionPointInfo;

					if data.SaveData then
						for k, v in pairs(data.SaveData) do
							if label.Text:find("$"..k) then
								local newVal = v;

								if tonumber(newVal) then
									newVal = modFormatNumber.Beautify(tonumber(newVal));
								end

								label.Text = label.Text:gsub("$"..k, newVal);
							end
						end
					end

					local pointColor = Color3.fromRGB(60, 60, 60);

					if data.ProgressionPoint > a or data.Type == 3 then --set complete
						pointColor = Color3.fromRGB(180, 180, 180);
					elseif data.ProgressionPoint == a then
						pointColor = Color3.fromRGB(180, 60, 60);
					end

					local completionBox = newTaskLabel:WaitForChild("CompletionBox");
					completionBox.BackgroundColor3 = pointColor;
					
					newTaskLabel.Parent = taskList;
				end

			elseif book.Objectives or data.Type == 3 then
				taskLabel.Text = "Objectives:";
				for objName, obj in pairs(book.Objectives) do
					local newTaskLabel = taskListingTemplate:Clone();
					local label = newTaskLabel:WaitForChild("TaskLabel");

					label.Text = loadObjectiveDescription(data, objName, obj);

					if data.SaveData then
						for k, v in pairs(data.SaveData) do
							if label.Text:find("$"..k) then
								local newVal = v;

								if tonumber(newVal) then
									newVal = modFormatNumber.Beautify(tonumber(newVal));
								end

								label.Text = label.Text:gsub("$"..k, newVal);
							end
						end
					end
					
					local pointColor = Color3.fromRGB(60, 60, 60);
					if data.ObjectivesCompleted[objName] then
						pointColor = Color3.fromRGB(180, 180, 180);
					end
					
					local completionBox = newTaskLabel:WaitForChild("CompletionBox");
					completionBox.BackgroundColor3 = pointColor;
					
					newTaskLabel.Parent = taskList;
				end

			end

			if data.Type == 3 then
				local order = 1;
				for a=1, #(book.LogEntry or {}) do
					local logEntries = book.LogEntry[a];
					if logEntries.Dialogue then
						local logListing = logListingTemplate:Clone();
						logListing.Text = (localPlayer.Name..": ".. logEntries.Dialogue):gsub("$PlayerName", localPlayer.Name);
						logListing.LayoutOrder = order;
						local textBounds = TextService:GetTextSize(logListing.Text, logListing.TextSize, logListing.Font, Vector2.new(logListing.AbsoluteSize.X, 999));
						logListing.Size = UDim2.new(1, -10, 0, textBounds.Y);
						logListing.Parent = logList;
						order = order +1;
					end

					local logListing = logListingTemplate:Clone();
					logListing.Text = logEntries.Speaker..": ".. logEntries.Reply;
					logListing.LayoutOrder = order;
					local textBounds = TextService:GetTextSize(logListing.Text, logListing.TextSize, logListing.Font, Vector2.new(logListing.AbsoluteSize.X, 999));
					logListing.Size = UDim2.new(1, -10, 0, textBounds.Y);
					logListing.Parent = logList; 
					order = order +1;
				end
				logList.CanvasSize = UDim2.new(0, 0, 0, logLayout.AbsoluteContentSize.Y);
				logList.CanvasPosition = Vector2.new(0, 9999);
			end

			if book.Rewards then
				local rewardsMenu = menu:WaitForChild("RewardsBackground");
				local rewardsList = rewardsMenu:WaitForChild("RewardsList");
				local listLayout = rewardsList:WaitForChild("UIListLayout");
				rewardsMenu.Visible = true;

				for a=1, #book.Rewards do
					local reward = book.Rewards[a];
					local rewardType = reward.Type;
					local preset = REWARDS_PRESETS[rewardType];
					if preset then
						local newLabel = logListingTemplate:Clone();
						newLabel.Font = Enum.Font.Arial;
						if rewardType == "Mission" then
							local rewardMission = modMissionLibrary.Get(reward.Id);
							newLabel.Text = preset.Text:gsub("$value", rewardMission and rewardMission.Name or "MissionId("..reward.Id..")");

						elseif rewardType == "Perks" then
							local perkAmount = reward.Amount;
							newLabel.Text = preset.Text:gsub("$value", perkAmount);

						elseif rewardType == "Item" then
							local itemLib = modItemsLibrary:Find(reward.ItemId);
							newLabel.Text = preset.Text:gsub("$amt", reward.Quantity):gsub("$item", itemLib.Name);

						end
						newLabel.Text = "• "..newLabel.Text;
						newLabel.LayoutOrder = a;
						newLabel.Size = UDim2.new(1, -10, 0, 15);
						newLabel.Visible = true;
						newLabel.Parent = rewardsList;
					end
				end
				rewardsList.CanvasSize = UDim2.new(0, 0, 0, listLayout.AbsoluteContentSize.Y);
			end

			menu.Parent = RightFrame;
			
			
		else
			local menu = availableDetailsFrameTemplate:Clone();
			local titleTag = menu:WaitForChild("Title");
			local fromTag = menu:WaitForChild("FromTag");
			local descTag = menu:WaitForChild("Desc");
			titleTag.Text = book.Name;
			fromTag.Text = book.From or "";
			descTag.Text = book.Description;
			menu.Parent = RightFrame;

			local closeButton = menu:WaitForChild("closeButton");
			closeButton.MouseButton1Click:Connect(function()
				RightFrame:ClearAllChildren();
				binds.RefreshMissionMap();
			end)
			
			if book.MissionType == modMissionLibrary.MissionTypes.Board then
				if data.AddTime and book.ExpireTime then
					local timeLapsed = book.ExpireTime-math.clamp(os.time()-data.AddTime, 0, book.ExpireTime);
					descTag.Text = descTag.Text.."\n".."Refreshes: "..(modSyncTime.ToString(timeLapsed));
				end
				titleTag.Text = titleTag.Text.." (Board Mission)";
			elseif book.MissionType == modMissionLibrary.MissionTypes.Secret then
				titleTag.Text = titleTag.Text.." (Secret Mission)";
			end

			local requirementsTitle = menu:WaitForChild("requirementsList");
			if book.StartRequirements then
				local requirementsMenu = menu:WaitForChild("RequirementsBackground");
				local requirementsList = requirementsMenu:WaitForChild("RequirementsList");
				local listLayout = requirementsList:WaitForChild("UIListLayout");

				requirementsTitle.Visible = true;
				requirementsMenu.Visible = true;

				local requirementPresets = {
					{Tag="Premium"; Text="• Premium Member"};
					{Tag="Level"; Text="• Mastery Level: $value"};
				};
				
				for a=1, #requirementPresets do
					local preset = requirementPresets[a];
					if book.StartRequirements[preset.Tag] then
						local newLabel = logListingTemplate:Clone();
						newLabel.Font = Enum.Font.Arial;
						newLabel.Text = preset.Text:gsub("$value", tostring(book.StartRequirements[preset.Tag]));
						newLabel.LayoutOrder = a;
						newLabel.Size = UDim2.new(1, -10, 0, 15);
						newLabel.Visible = true;
						newLabel.Parent = requirementsList;
					end
				end
				if book.StartRequirements.MissionCompleted then
					for a=1, #book.StartRequirements.MissionCompleted do
						local reqMissionId = book.StartRequirements.MissionCompleted[a];
						local reqMissionLib = modMissionLibrary.Get(reqMissionId);
						
						local newLabel = logListingTemplate:Clone();
						newLabel.Font = Enum.Font.Arial;
						newLabel.Text = "• Mission: ".. reqMissionLib.Name;
						newLabel.LayoutOrder = a;
						newLabel.Size = UDim2.new(1, -10, 0, 15);
						newLabel.Visible = true;
						newLabel.Parent = requirementsList;
					end 
				end
				requirementsList.CanvasSize = UDim2.new(0, 0, 0, listLayout.AbsoluteContentSize.Y);
			end
			local rewardsTitle = menu:WaitForChild("rewardsLabel");
			if book.Rewards then
				local rewardsMenu = menu:WaitForChild("RewardsBackground");
				local rewardsList = rewardsMenu:WaitForChild("RewardsList");
				local listLayout = rewardsList:WaitForChild("UIListLayout");
				rewardsTitle.Visible = true;
				rewardsMenu.Visible = true;

				for a=1, #book.Rewards do
					local reward = book.Rewards[a];
					local rewardType = reward.Type;
					local preset = REWARDS_PRESETS[rewardType];
					if preset then
						local newLabel = logListingTemplate:Clone();
						newLabel.Font = Enum.Font.Arial;
						if rewardType == "Mission" then
							local rewardMission = modMissionLibrary.Get(reward.Id);
							newLabel.Text = preset.Text:gsub("$value", rewardMission and rewardMission.Name or "MissionId("..reward.Id..")");

						elseif rewardType == "Perks" then
							local perkAmount = reward.Amount;
							--if book.MissionType == 4 then
							--	local playerLevel = modData.GameSave and modData.GameSave.Stats and modData.GameSave.Stats.Level or 0;
							--	perkAmount = math.clamp(playerLevel, 1, modGlobalVars.MaxDailyMissionPerkReward);
							--end
							newLabel.Text = preset.Text:gsub("$value", perkAmount);

						elseif rewardType == "Item" then
							local itemLib = modItemsLibrary:Find(reward.ItemId);
							newLabel.Text = preset.Text:gsub("$amt", reward.Quantity):gsub("$item", itemLib.Name);

						end
						newLabel.Text = "• "..newLabel.Text;
						newLabel.LayoutOrder = a;
						newLabel.Size = UDim2.new(1, -10, 0, 15);
						newLabel.Visible = true;
						newLabel.Parent = rewardsList;
					end
				end
				rewardsList.CanvasSize = UDim2.new(0, 0, 0, listLayout.AbsoluteContentSize.Y);
			end
			
			
		end
	end
	
	local pinRequestDebounce = false;

	--MARK: OnUpdate
    window.OnUpdate:Connect(function()
		hideComplete = modData.Settings and modData.Settings["HideCM"] == 1;
		local _maxActiveMissions = modData.Profile and modData.Profile.Premium and 5 or 3;

		local missionsList = modTableManager.GetDataHierarchy(modData.Profile, "GameSave/Missions") or {};

		local missionTypesList = {};
		for typeKey, _ in pairs(MISSION_TYPE_ORDER) do
			missionTypesList[typeKey] = {};
		end
		
		local pinnedMission = nil;
		local pinnedMissionLib;
		for a=1, #missionsList do
			local rawMission = missionsList[a];
			local mId = rawMission.Id;
			local book = modMissionLibrary.Get(mId);

			if rawMission.Pinned then
				pinnedMissionLib = book;
				pinnedMission = modData:GetMission(mId);
				if pinnedMissionName ~= book.Name then
					cancelAllMissionFunctions();
				end
			end

			local typeKey = modMissionLibrary.getTypeKey(book.MissionType);
			
			if missionTypesList[typeKey] then
				table.insert(missionTypesList[typeKey], {
					Data=missionsList[a];
					Lib=book;
				});
				
			end
		end
		
		
		local headIconUpdated = {};
		local updated = {}; 
		
		local function newMissionList(typeKey, typeOrder, config)
			config = config or {};
			
			local newTab, newList;
			if tabAndLists[typeKey] == nil then
				newTab = tabTemplate:Clone();
				local titleLabel = newTab:WaitForChild("titleLabel");
				local semiCollapseSign = newTab:WaitForChild("semiCollapseSign");
				local collapseSign = newTab:WaitForChild("collapseSign");
				local expandSign = newTab:WaitForChild("expandSign");
				
				newTab.Name = typeKey;
				newTab.Parent = MissionListFrame;
				newTab.LayoutOrder = typeOrder;

				if modConfigurations.CompactInterface then
					newTab.Size = UDim2.new(1, 0, 0, 10);
				end

				newList = listTemplate:Clone();
				newList.Name = typeKey;

				newList.Parent = MissionListFrame;
				newList.LayoutOrder = typeOrder;

				if typeKey == "Premium" then -- Premium missions;
					titleLabel.TextColor3 = interface.Colors.Premium;
					collapseSign.BackgroundColor3 = titleLabel.TextColor3;
					expandSign.BackgroundColor3 = titleLabel.TextColor3;
					semiCollapseSign.BackgroundColor3 = titleLabel.TextColor3;
				end

				local function toggle()
					if config.ForceExpand then
						modData.Settings["HideTab"..typeKey] = nil;
						collapseSign.Visible = false;
						semiCollapseSign.Visible = false;
						expandSign.Visible = false;
						newList.Visible = true;
						for _, obj in pairs(newList:GetChildren()) do
							if not obj:IsA("GuiObject") then continue end;

							if obj:GetAttribute("OverrideVisible") == nil then
								obj.Visible = true;
							else
								obj.Visible = obj:GetAttribute("OverrideVisible");
							end
							
						end		

					elseif modData.Settings["HideTab"..typeKey] == nil then -- Show only active;
						collapseSign.Visible = true;
						semiCollapseSign.Visible = false;
						--newList.Visible = false;

						local exist = false;
						for _, obj in pairs(newList:GetChildren()) do
							if not obj:IsA("GuiObject") then continue end;
							if obj:GetAttribute("ForceShow") == true then
								obj.Visible = true;
								exist = true;
								
							elseif obj:GetAttribute("MissionStatus") == 1 then
								obj.Visible = true;
								exist = true;
							else
								obj.Visible = false;
							end
						end
						newList.Visible = exist;

					elseif modData.Settings["HideTab"..typeKey] == 1 then -- Hide complete only
						collapseSign.Visible = false;
						semiCollapseSign.Visible = true;

						local exist = false;
						for _, obj in pairs(newList:GetChildren()) do
							if obj:GetAttribute("ForceShow") == true then
								obj.Visible = true;
								exist = true;

							elseif obj:GetAttribute("MissionStatus") == 3 then
								obj.Visible = false;
								
							elseif obj:GetAttribute("MissionStatus") == 1 or obj:GetAttribute("MissionStatus") == 2
								or obj:GetAttribute("MissionStatus") == 4 then
								obj.Visible = true;
								exist = true;
								
							end
						end
						newList.Visible = exist;

					else
						collapseSign.Visible = false;
						semiCollapseSign.Visible = false;
						newList.Visible = true;

						for _, obj in pairs(newList:GetChildren()) do
							if obj:GetAttribute("MissionStatus") ~= nil then
								obj.Visible = true;
							end
						end
						
					end
				end
				
				
				newTab.MouseButton1Click:Connect(function()
					interface:PlayButtonClick();
					modData:UpdateSettings(function()
						if modData.Settings["HideTab"..typeKey] == nil then
							modData.Settings["HideTab"..typeKey] = 1;

						elseif modData.Settings["HideTab"..typeKey] == 1 then
							modData.Settings["HideTab"..typeKey] = 2;

						else
							modData.Settings["HideTab"..typeKey] = nil;

						end
					end)
					toggle();
				end)
				
				tabAndLists[typeKey] = {Tab=newTab; List=newList; Toggle=toggle;};
			else
				newTab = tabAndLists[typeKey].Tab;
				newList = tabAndLists[typeKey].List;
			end
			
			return newTab, newList;
		end
		
		modAudio.Preload("MissionUpdated", 5);
		local function createListing(missionInfo, newTab, newList)
			local missionData = missionInfo.Data;
			local missionLib = missionInfo.Lib;

			local key = missionData.StartTime..":"..missionData.Id;
			local newListing = missionListings[key];

			local function pinButton()
				if pinRequestDebounce then return end;
				pinRequestDebounce = true;

				interface:PlayButtonClick();
                task.spawn(function()
                    remoteMissionRemote:InvokeServer("MissionPin", missionData.Id);
                end)

				task.wait(modConfigurations.CompactInterface and 1 or 0.5);
				pinRequestDebounce = false;
			end
			
			if newListing == nil or newListing.Parent == nil then
				newListing = missionListingTemplate:Clone();
				newListing.Parent = newList;

				local missionTypeIcon = newListing:WaitForChild("MissionType");

				if missionInfo.Lib.MissionType == modMissionLibrary.MissionTypes.Board then
					missionTypeIcon.Image = "rbxassetid://13870681338";
					missionTypeIcon.Visible = true;

				elseif missionInfo.Lib.MissionType == modMissionLibrary.MissionTypes.Faction then
					missionTypeIcon.Image = "rbxassetid://9890634236";
					missionTypeIcon.Visible = true;
				end

				newListing.Visible = not hideComplete;

				local missionIdTag = Instance.new("IntValue");
				missionIdTag.Name = "MissionId";
				missionIdTag.Value = missionData.Id;
				missionIdTag.Parent = newListing;

				newListing:SetAttribute("MissionStatus", missionData.Type);
				titleLabels[key] = {Label=newListing:WaitForChild("Title"); Color=Color3.fromRGB(255, 255, 255)};


				newListing.MouseLeave:Connect(function()
					newListing.Title.TextColor3 = titleLabels[key].Color;
				end)
				newListing.MouseEnter:Connect(function()
					for k, other in pairs(titleLabels) do
						other.Label.TextColor3 = titleLabels[k].Color;
					end
					newListing.Title.TextColor3 = branchColor;
				end)
				newListing.MouseButton1Click:Connect(function()
					newListing.Title.TextColor3 = Color3.new(branchColor.R*1.5, branchColor.G*1.5, branchColor.B*1.5);
					binds.Select(missionData.Id);
					task.delay(0.25, function()
						newListing.Title.TextColor3 = titleLabels[key].Color;
					end);
				end)

				newListing.TouchLongPress:Connect(pinButton);
				newListing.MouseButton2Click:Connect(pinButton);
			end
			newListing.Name = key;
			updated[key] = true;
			missionListings[key] = newListing;

			local titleTag = newListing:WaitForChild("Title");
			local fromTag = newListing:WaitForChild("QuestFrom");
			local taskTag = newListing:WaitForChild("NextTask");
			local pinStatus = newListing:WaitForChild("pinStatus");

			if missionData.Pinned and missionData.Type ~= 3 then
				newListing.LayoutOrder = 0;
				newListing.ImageColor3 = Color3.fromRGB(100, 100, 100);
				pinStatus.BackgroundColor3 = MISSION_MARKER_COLOR;
				pinStatus.Visible = true;
				newListing.Parent = PinnedMissionFrame;
				newListing.Visible = true;

			else
				newListing.Parent = newList;
				if missionData.Type == 1 then
					newListing.LayoutOrder = 1;
					newListing.ImageColor3 = Color3.fromRGB(100, 100, 100);
					pinStatus.BackgroundColor3 = MISSION_MARKER_COLOR;
					titleTag.TextColor3 = Color3.fromRGB(200, 200, 200);
					pinStatus.Visible = true;

				elseif missionData.Type == 2 then
					newListing.LayoutOrder = 2;
					newListing.ImageColor3 = Color3.fromRGB(100, 100, 100);
					pinStatus.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
					titleTag.TextColor3 = Color3.fromRGB(255, 255, 255);
					pinStatus.Visible = true;

				elseif missionData.Type == 3 then
					missionData.Pinned = false;
					newListing.LayoutOrder = 4;
					newListing.ImageColor3 = Color3.fromRGB(30, 30, 30);
					titleTag.TextColor3 = Color3.fromRGB(110, 110, 110);
					pinStatus.Visible = false;

				elseif missionData.Type == 4 then
					newListing.LayoutOrder = 2;
					newListing.ImageColor3 = Color3.fromRGB(100, 80, 80);
					pinStatus.BackgroundColor3 = Color3.fromRGB(159, 82, 82);
					pinStatus.Visible = true;
					titleTag.TextColor3 = Color3.fromRGB(255, 255, 255);

				end
				titleLabels[key].Color = titleTag.TextColor3;
			end

			if missionLib == nil then 
				warn("Unknown mission ("..missionData.Id..")");
				titleTag.Text = "Unknown Mission ("..missionData.Id..")";
				return;
			end;

			local dbSuffix = " ("..missionLib.MissionId..")";
			
			titleTag.Text = missionLib.Name.. (shared.gameConfig.BranchName == "Dev" and dbSuffix or "");
			fromTag.Text = missionLib.From or "";

			if modConfigurations.CompactInterface then
				fromTag.Visible = false;
				newListing.Size = UDim2.new(1, 0, 0, 30);
				newListing.SliceCenter = Rect.new(2, 0, 24, 0);
			end

			if missionData.Type == 1 then -- Active
				taskTag.Text = "";

				if missionLib.Checkpoint then
					local checkpointInfo = missionLib.Checkpoint[missionData.ProgressionPoint];

					if checkpointInfo then
						taskTag.Text = "• ".. checkpointInfo.Text;
						if missionData.SaveData then
							for k, v in pairs(missionData.SaveData) do
								if taskTag.Text:find("$"..k) then
									local newVal = v;
									
									if tonumber(newVal) then
										newVal = modFormatNumber.Beautify(tonumber(newVal));
									end
									
									taskTag.Text = taskTag.Text:gsub("$"..k, newVal);
								end
							end
						end
					end

				elseif missionLib.Progression then
					local progressionTask = missionLib.Progression[missionData.ProgressionPoint];

					taskTag.Text = progressionTask and "• "..progressionTask or "";
					if missionData.SaveData then
						for k, v in pairs(missionData.SaveData) do
							if taskTag.Text:find("$"..k) then
								taskTag.Text = taskTag.Text:gsub("$"..k, v);
							end
						end
					end

				elseif missionLib.Objectives then
					local allCompleted = true;
					for objName, obj in pairs(missionLib.Objectives) do
						if missionData.ObjectivesCompleted[objName] ~= true then
							taskTag.Text = loadObjectiveDescription(missionData, objName, obj);
							allCompleted = false;
							break;
						end
					end
					if allCompleted then
						local itemlib = missionData.SaveData.ItemId and modItemsLibrary:Find(missionData.SaveData.ItemId);
						taskTag.Text = missionLib.ObjectivesCompleteText:gsub("$ItemName", itemlib and itemlib.Name or missionData.SaveData.ItemId or "");
					end
					taskTag.Text = "• "..taskTag.Text;

				end

			elseif missionData.Type == 2 then -- Available
				taskTag.Text = missionLib.GuideText or "";
				if missionLib.From and workspace.Entity:FindFirstChild(missionLib.From) then
					local npcName = missionLib.From;
					modHeadIcons.Set(npcName, "Mission");
					headIconUpdated[npcName] = true;
				end

			elseif missionData.Type == 3 then -- Completed
				--local playerLevel = modData.GameSave and modData.GameSave.Stats and modData.GameSave.Stats.Level or 0;
				--taskTag.Text = book.RewardText and string.gsub(book.RewardText, "$dailyPerks", perkAmount) or "";

			elseif missionData.Type == 4 then -- Failed
				local failedReason = tonumber(missionData.FailTag) or missionData.FailTag;
				if failedReason == 1 then
					failedReason = "You ran out of time.";
				elseif failedReason == 2 then
					failedReason = "You died.";
				elseif failedReason == 3 then
					failedReason = "The mission was removed.";
				elseif failedReason == 4 then
					failedReason = "The mission has expired.";
				end

				taskTag.Text = "Failed: "..tostring(failedReason);
			end


			--MARK: Pinned Mission Render
			if missionData.Pinned ~= true then return end;

			if missionHudTask == nil then
				local taskHudWindow: InterfaceWindow = interface:GetWindow("TaskListHud");
				missionHudTask = taskHudWindow and taskHudWindow.Binds.getOrNewTask(HUD_TASK_ID, true) or nil;
			end;
			if missionHudTask == nil then return end;
			
			local function destroyTaskList()
				if pinHudData.TaskList then
					pinHudData.TaskList:Destroy();
					pinHudData.TaskList = nil;
				end
			end

			if pinHudData.MissionData and pinHudData.MissionData.Id ~= missionData.Id then
				destroyTaskList();
			end

			pinHudData.MissionData = missionData;
			pinHudData.HeaderText = `{missionLib.Name}{missionData.Redo and " (Redo)" or ""}`;

			if newPinNotification then
				local titleLabel = newPinNotification:WaitForChild("Title");
				local taskLabel = newPinNotification:WaitForChild("Task");
				titleLabel.Text = pinnedMissionName;
				taskLabel.Text = pinHudData.TaskText;
			end

			local missionTypeTitle = ""
			for mType, id in pairs(modMissionLibrary.MissionTypes) do
				if missionLib.MissionType == id then
					missionTypeTitle = mType;
					break;
				end
			end

			binds.UpdatePinnedHud = function()
				-- missionsList = modTableManager.GetDataHierarchy(modData.Profile, "GameSave/Missions");
				local missionId = missionData.Id;
				missionData = modData:GetMission(missionId);

				if missionData == nil then
					Debugger:Warn("Mission data for pinned (",missionId,") no longer exist.");
					binds.UpdatePinnedHud = nil;
					pinHudData.setActive(false);
					return;
				end
				
				local timeLapsed = os.time()-missionData.StartTime;
				pinHudData.TitleText = (timeLapsed <= 10 and "New " or "")..missionTypeTitle.." Mission";
				pinHudData.setActive(true);
			end
			binds.UpdatePinnedHud();
			if missionData == nil then return end;

			if missionData.Type == 1 then
				local missionStage = missionData.ProgressionPoint;
				if missionLib.Checkpoint and missionStage and missionLib.Checkpoint[missionStage] then
					local checkpointInfo = missionLib.Checkpoint[missionStage];

					local incomplete = false;

					local objectiveIds = checkpointInfo.Objectives;
					if objectiveIds then
						local pinnedTaskList = pinHudData.TaskList;
						if pinnedTaskList == nil then
							pinnedTaskList = templateHudTaskList:Clone();
							pinnedTaskList.Parent = missionHudTask.Frame.Content;
							pinHudData.TaskList = pinnedTaskList;
						end

						for _, obj in pairs(pinnedTaskList:GetChildren()) do
							if obj:IsA("GuiObject") then
								obj:Destroy();
							end
						end

						for a=1, #objectiveIds do
							local objectiveId = objectiveIds[a];
							local objectiveInfo = missionLib.Objectives[objectiveId];

							local newTask = taskTemplate:Clone();
							newTask.Name = objectiveId;

							local taskStr = loadObjectiveDescription(missionData, objectiveId, objectiveInfo);
							newTask.LayoutOrder = objectiveInfo.Index;
							newTask.Parent = pinnedTaskList;

							if missionData.ObjectivesCompleted[objectiveId] == true then
								taskStr = `<s>{taskStr}</s>`;
							else
								incomplete = true;
							end
							newTask.Text = `• {taskStr}`;
						end

						pinnedTaskList.Visible = true;
						
						if incomplete then
							if checkpointInfo.Text then
								pinHudData.TaskText = `{isDev and `[{missionStage}] ` or ``}{checkpointInfo.Text}`;
								
							else
								pinHudData.TaskText = ``;
							end

						else
							local compText = checkpointInfo.CompleteText;
							if compText then
								local itemlib = missionData.SaveData.ItemId and modItemsLibrary:Find(missionData.SaveData.ItemId);
								compText = string.gsub(compText, "$ItemName", itemlib and itemlib.Name or missionData.SaveData.ItemId or "");
								pinHudData.TaskText = `{isDev and `[{missionStage}] ` or ``}{compText}`;
							end
						end
						
					else
						destroyTaskList();
						pinHudData.TaskText = `{isDev and `[{missionStage}] ` or ``}{checkpointInfo.Text}`;

						if missionData.SaveData then
							for k, v in pairs(missionData.SaveData) do
								if pinHudData.TaskText:find("$"..k) then
									local newVal = v;
									
									if tonumber(newVal) then
										newVal = modFormatNumber.Beautify(tonumber(newVal));
									end
									
									pinHudData.TaskText = `{isDev and `[{missionStage}] ` or ``}{pinHudData.TaskText:gsub("$"..k, newVal)}`;
								end
							end
						end

					end


					if lastProgressionPoint ~= missionData.ProgressionPoint then
						lastProgressionPoint = missionData.ProgressionPoint;
						lastIncompleteFlag = incomplete;

						if missionData.ProgressionPoint > 1 then
							modAudio.Play("MissionUpdated", nil, nil, false);
						end

					elseif lastIncompleteFlag ~= incomplete then
						lastIncompleteFlag = incomplete;

						modAudio.Play("MissionUpdated", nil, nil, false);
					end

					if missionLib.LogicScript then
						local missionLogic = shared.require(missionLib.LogicScript);
						
						if activeMissionLogic[missionLib.Name] == nil then
							activeMissionLogic[missionLib.Name] = missionLogic;
						end;

						local logicCheckpointDebounce = missionLogic.MissionLogicCheckpointDebounce;
						logicCheckpointDebounce = missionData.ProgressionPoint;

						local missionFunction = missionLogic["Checkpoint"..missionData.ProgressionPoint];
						if missionFunction and logicCheckpointDebounce ~= missionLogicCheckpointDebounce then
							missionLogicCheckpointDebounce = missionData.ProgressionPoint;
							task.spawn(missionFunction);
						end;
					end
					
					if checkpointInfo.Notify == true and pinHudData.Active and notifyPinnedMission then
						task.spawn(notifyPinnedMission, true);
					end
					
				elseif missionLib.Progression and missionData.ProgressionPoint and missionLib.Progression[missionData.ProgressionPoint] then
					pinHudData.TaskText = missionLib.Progression[missionData.ProgressionPoint];

					if missionData.SaveData then
						for k, v in pairs(missionData.SaveData) do
							if pinHudData.TaskText:find("$"..k) then

								local newVal = v;

								if tonumber(newVal) then
									newVal = modFormatNumber.Beautify(tonumber(newVal));
								end
								
								pinHudData.TaskText = pinHudData.TaskText:gsub("$"..k, newVal);
							end
						end
					end
					if lastProgressionPoint ~= missionData.ProgressionPoint then
						lastProgressionPoint = missionData.ProgressionPoint;
						if missionData.ProgressionPoint > 1 then
							modAudio.Play("MissionUpdated", nil, nil, false);
						end
					end

					if missionLib.LogicScript then
						local missionLogic = shared.require(missionLib.LogicScript);
						
						if activeMissionLogic[missionLib.Name] == nil then
							activeMissionLogic[missionLib.Name] = missionLogic;
						end;
						local missionFunction = missionLogic["ProgressionPoint"..missionData.ProgressionPoint];
						if missionFunction then task.spawn(missionFunction); end;
					end

					destroyTaskList();


				elseif missionLib.Objectives then
					local pinnedTaskList = pinHudData.TaskList;
					if pinnedTaskList == nil then
						pinnedTaskList = templateHudTaskList:Clone();
						pinnedTaskList.Parent = missionHudTask.Frame.Content;
						pinHudData.TaskList = pinnedTaskList;
					end

				else
					destroyTaskList();
					pinHudData.TaskText = "No available task";

				end

			elseif missionData.Type == 2 or missionData.Type == 4 then
				pinHudData.TaskText = missionLib.GuideText or "";

				destroyTaskList();
			end
			
			pinHudData.setActive(true);

			--MARK: pin notification
			if pinnedMissionName ~= missionLib.Name then
				pinnedMissionName = missionLib.Name;

				notifyPinnedMission = function(checkpointNotify)
					for _,c in pairs(interface.ScreenGui:GetChildren()) do
						if c.Name == "NotifyMission" and c:IsA("GuiObject") then
							c:Destroy();
						end
					end
					
					local taskText = pinHudData.TaskText;
					newPinNotification = notifyMissionFrame:Clone();
					newPinNotification.Parent = interface.ScreenGui;
					
					local titleLabel = newPinNotification:WaitForChild("Title");
					local taskLabel = newPinNotification:WaitForChild("Task");
					
					if checkpointNotify == true then
						titleLabel.Text = "Objective";
						titleLabel.Size = UDim2.new(1, 0, 0.13, 0);
						taskLabel.Text = taskText;
						taskLabel.Size = UDim2.new(1, 0, 0.25, 0);
						
					else
						titleLabel.Text = pinnedMissionName;
						taskLabel.Text = taskText;
						
					end
					
					newPinNotification.Position = UDim2.new(0.5, 0, 0.32, 0);
					modGuiObjectTween.FadeTween(newPinNotification, modGuiObjectTween.FadeDirection.Out, TweenInfo.new(0));
					newPinNotification.Visible = true;
					task.wait();
					
					modGuiObjectTween.FadeTween(newPinNotification, modGuiObjectTween.FadeDirection.In, TweenInfo.new(2));
					pcall(function()
						newPinNotification:TweenPosition(UDim2.new(0.5, 0, 0.3, 0), Enum.EasingDirection.InOut, Enum.EasingStyle.Linear, 2, true);
					end)
					task.wait(5);
					
					pcall(function()
						newPinNotification:TweenPosition(UDim2.new(0.85, 0, 0, 40), Enum.EasingDirection.InOut, Enum.EasingStyle.Linear, 2, true);
					end)
					modGuiObjectTween.FadeTween(newPinNotification, modGuiObjectTween.FadeDirection.Out, TweenInfo.new(1.8));
					newPinNotification = nil;
				end;

				local checkpointInfo = missionLib.Checkpoint and missionLib.Checkpoint[missionData.ProgressionPoint] or nil;
				local showInitNotify = true;
				if checkpointInfo and checkpointInfo.Notify == false then
					showInitNotify = false;
				end
				if pinHudData.Active and notifyPinnedMission and showInitNotify then
					task.spawn(notifyPinnedMission);
				end
			end

		end
		
		-- MARK: Repeatable Missions;
		if missionBoard then
			missionBoard.render(missionsList, newMissionList, createListing);
		end

		-- General Missions;
		for typeKey, typeMissions in pairs(missionTypesList) do
			local typeIndex = modMissionLibrary.MissionTypes[typeKey];
			local typeOrder = MISSION_TYPE_ORDER[typeKey];

			local newTab, newList = newMissionList(typeKey, typeOrder);

			local completedCount = 0;
			local missionsOfType = modMissionLibrary.CountMissions({[typeIndex]=true;});
			for a=1, #typeMissions do
				local missionData = typeMissions[a].Data;
				if missionData.Type == 3 then
					completedCount = completedCount +1;
				end
				createListing(typeMissions[a], newTab, newList);
			end
			local allComplete = completedCount == missionsOfType;
			newTab.titleLabel.Text = (allComplete and "" or "• ")..typeKey.." missions ("..completedCount.."/"..missionsOfType..")";
		end

		for typeKey, tabListTable in pairs(tabAndLists) do
			tabListTable.Toggle();
		end

		for key, listing in pairs(missionListings) do
			if updated[key] == nil then
				listing:Destroy();
				missionListings[key] = nil;
			end
		end

		--== Markers
		if pinnedMission then
			local function setPinnedMarker(missionWorld, markInfo)
				if missionWorld == nil or missionWorld == modBranchConfigurations.WorldName then
					if markInfo.Type == modMarkers.MarkerTypes.Waypoint then
						modMarkers.SetMarker(MISSION_MARKER_KEY, markInfo.Target, markInfo.Label, markInfo.Type);

					elseif markInfo.Type == modMarkers.MarkerTypes.Npc then
						local npcModel = getNpc(markInfo.Target);

						if npcModel then
							local isHidden = modVector.isInBoundingBox(
								CFrame.new(10000, 270, 10000), 
								Vector3.one*16,
								npcModel:GetPivot().Position
							);

							if not isHidden then
								modMarkers.SetMarker(
									MISSION_MARKER_KEY, 
									npcModel.PrimaryPart, 
									markInfo.Label, 
									markInfo.Type
								);
							else
								modMarkers.ClearMarker(MISSION_MARKER_KEY);
							end
						else
							modMarkers.ClearMarker(MISSION_MARKER_KEY);
						end
					end
				else
					modMarkers.SetMarker(MISSION_MARKER_KEY, missionWorld, modBranchConfigurations.GetWorldDisplayName(missionWorld), modMarkers.MarkerTypes.Travel);
				end
				modMarkers.SetColor(MISSION_MARKER_KEY, markInfo.Color or MISSION_MARKER_COLOR);
				modMarkers.SetGlowing(MISSION_MARKER_KEY, true);
			end

			if pinnedMissionLib and pinnedMission.Type == 2 then -- Available
				
				if pinnedMissionLib.From then
					local npcModel = getNpc(pinnedMissionLib.From);

					if npcModel then
						modMarkers.SetMarker(MISSION_MARKER_KEY, npcModel.PrimaryPart, pinnedMissionLib.From, modMarkers.MarkerTypes.Npc);
						modMarkers.SetColor(MISSION_MARKER_KEY, MISSION_MARKER_COLOR);
						modMarkers.SetGlowing(MISSION_MARKER_KEY, true);

					else
						local npcLib = modNpcProfileLibrary:Find(pinnedMissionLib.From);
						local npcWorld = pinnedMissionLib.NpcWorld or (npcLib and npcLib.World) or nil;

						if npcWorld ~= modBranchConfigurations.WorldName then
							modMarkers.SetMarker(MISSION_MARKER_KEY, npcWorld, modBranchConfigurations.GetWorldDisplayName(npcWorld), modMarkers.MarkerTypes.Travel);
							modMarkers.SetColor(MISSION_MARKER_KEY, MISSION_MARKER_COLOR);
							modMarkers.SetGlowing(MISSION_MARKER_KEY, true);
						else
							modMarkers.ClearMarker(MISSION_MARKER_KEY);
						end
					end
					
				end

			elseif pinnedMissionLib and pinnedMissionLib.Markers then
				if pinnedMissionLib.Progression or pinnedMissionLib.Checkpoint then
					local markInfo = pinnedMissionLib.Markers[pinnedMission.ProgressionPoint];
					if markInfo then
						local missionWorld = markInfo.World or pinnedMissionLib.World;
						setPinnedMarker(missionWorld, markInfo);
					else
						modMarkers.ClearMarker(MISSION_MARKER_KEY);
					end

				elseif pinnedMissionLib.Objectives then
					local markInfo = pinnedMissionLib.Markers["Complete"];

					for objName, obj in pairs(pinnedMissionLib.Objectives) do
						if pinnedMission.ObjectivesCompleted[objName] ~= true then
							markInfo = pinnedMissionLib.Markers[objName];
							break;
						end
					end
					if markInfo then
						local missionWorld = markInfo.World or pinnedMissionLib.World;
						setPinnedMarker(missionWorld, markInfo);
					else
						modMarkers.ClearMarker(MISSION_MARKER_KEY);
					end

				else
					modMarkers.ClearMarker(MISSION_MARKER_KEY);
				end
			else
				modMarkers.ClearMarker(MISSION_MARKER_KEY);
			end

			pinnedMission.OnChanged:Fire();

		else
			modMarkers.ClearMarker(MISSION_MARKER_KEY);
			pinHudData.setActive(false);
			cancelAllMissionFunctions();

		end

		for name, icon in pairs(modHeadIcons.GetIcons()) do
			if icon and icon.Active == "Mission" then
				if headIconUpdated[name] == nil then modHeadIcons.Clear(name, "Mission"); end;
			end
		end

		if pinnedMission and pinnedMissionLib and pinnedMissionLib.Checkpoint then
			
		end
	end)

	interface.Scheduler.OnStepped:Connect(function(tickData: TickData)
		if tickData.ms1000 ~= true then return end;

		if binds.UpdatePinnedHud then
			binds.UpdatePinnedHud();
		end
	end)

	PinnedMissionFrame.ChildAdded:Connect(refreshPinnedMissionFrame)
	PinnedMissionFrame.ChildRemoved:Connect(refreshPinnedMissionFrame);
	
	interface:BindEvent("UpdateMissions", function()
		if not windowFrame:IsDescendantOf(localPlayer.PlayerGui) then return end;
		window:Update();
		countAvailableMissions();
	end)
	interface:BindEvent("UpdateMission", function(mId)
		if not windowFrame:IsDescendantOf(localPlayer.PlayerGui) then return end;
	
		if binds.UpdatePinnedHud then
			binds.UpdatePinnedHud();
		end
	end)

	local missionPass = modMissionPassInterface.new(missionUIShared);
	missionUIShared.MissionPass = missionPass;
	initMissionPass = missionPass.init;
	
	missionBoard = modMissionBoardInterface.new(missionUIShared);


    interface.Garbage:Tag(modData.OnDataEvent:Connect(function(action, hierarchyKey, data)
        if action ~= "sync" then return end;
        if hierarchyKey == nil then return end;

        if hierarchyKey == "GameSave/Missions" then
            firstSync=true;
            window:Update();
        end
    end));

    modClientGuis.bindGuiRemote("missionsnotify", function(notifyItems)
        local qbNotifications: InterfaceElement = interface:GetOrDefaultElement("QuickButtonsNotifications");
        if qbNotifications == nil then return end;

        qbNotifications.queueNotify("Missions", notifyItems);
    end)

    modClientGuis.bindGuiRemote("missionsunlocked", function(missionsUnlockedList)
        local qbNotifications: InterfaceElement = interface:GetOrDefaultElement("QuickButtonsNotifications");
        if qbNotifications == nil then return end;

        local notifyItems = {};
        for a=1, #missionsUnlockedList do
            local mId = missionsUnlockedList[a];

			local missionLib = modMissionLibrary:Find(mId);
			if missionLib == nil then Debugger:Warn(`Invalid QBNotify Mission={mId}`); continue end;
			local npcLib = modNpcProfileLibrary:Find(missionLib.From);

            table.insert(notifyItems, {
                Icon = npcLib and npcLib.Avatar or `rbxassetid://15641359355`;
                Desc = `Mission Unlocked\n{missionLib.Name}`;
            })
        end

        qbNotifications.queueNotify("Missions", notifyItems);
    end)
end

return interfacePackage;

