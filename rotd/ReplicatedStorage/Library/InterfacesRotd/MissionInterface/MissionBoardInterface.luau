local Debugger = require(game.ReplicatedStorage.Library.Debugger).new(script);
--==
local RunService = game:GetService("RunService");

local localPlayer = game.Players.LocalPlayer;

local modMissionLibrary = shared.require(game.ReplicatedStorage.Library.MissionLibrary);
local modConfigurations = shared.require(game.ReplicatedStorage.Library.Configurations);
local modBattlePassLibrary = shared.require(game.ReplicatedStorage.Library.BattlePassLibrary);
local modSyncTime = shared.require(game.ReplicatedStorage.Library.SyncTime);
local modClientGuis = shared.require(game.ReplicatedStorage.PlayerScripts.ClientGuis);
local modRemotesManager = shared.require(game.ReplicatedStorage.Library.RemotesManager);

local modItemInterface = shared.require(game.ReplicatedStorage.Library.UI.ItemInterface);
local modRadialImage = shared.require(game.ReplicatedStorage.Library.UI.RadialImage);
local modComponents = shared.require(game.ReplicatedStorage.Library.UI.Components);

local TIMER_RADIAL_CONFIG = '{"version":1,"size":128,"count":128,"columns":8,"rows":8,"images":["rbxassetid://10606346824","rbxassetid://10606347195"]}';
local BORDER_MISSION_COLORS = {
	Easy = Color3.fromRGB(100, 100, 100);
	Normal = Color3.fromRGB(51, 102, 204);
	Hard = Color3.fromRGB(101, 59, 169);
	Extreme = Color3.fromRGB(184, 25, 199);
	Insane = Color3.fromRGB(192, 20, 20);

	--Special;
	Halloween = Color3.fromRGB(75, 188, 0);
};

local MissionBoardInterface = {};
--==

function MissionBoardInterface.new(super)
	local interface = super.Interface;
	local window = super.Window;

	local templateMissionListing = super.TemplateMissionListing;
	local templateMissionBoard = script:WaitForChild("MissionsBoard");
	local templateRMissionButton = script:WaitForChild("RMissionButton");
    local modData = shared.require(localPlayer:WaitForChild("DataModule"));
    
    local remoteMissionRemote = modRemotesManager:Get("MissionRemote");

    local windowFrame = window.Frame;
	local RightFrame = windowFrame:WaitForChild("RightBackground");
	local binds = window.Binds;

	local missionPass = super.MissionPass;

	local module = {};

	module.render = function(missionsList, newMissionList, createListing)
		local repeatableMissionList = {};
		for a=1, #missionsList do
			local rawMission = missionsList[a];
			local book = modMissionLibrary.Get(rawMission.Id);
			if book and modMissionLibrary.getTypeKey(book.MissionType) == "Board" then
				table.insert(repeatableMissionList, {
					Data=rawMission;
					Lib=book;
				});
			end
		end

		-- MARK: Repeatable Missions;
		local dailyBoardBonusFlag = {Percent=0; Time=0;};

		do
			local countRepeatableMissions = 0;
			for a=1, #repeatableMissionList do
				local missionData = repeatableMissionList[a].Data;
				if missionData.Type == 1 or missionData.Type == 3 then continue end;
				countRepeatableMissions = countRepeatableMissions +1;
			end
			local repeatableTab, repeatableList = newMissionList("Board", 0, {ForceExpand=true;});

			local repeatableTabHeader = repeatableTab:WaitForChild("titleLabel");
			local maxBoardMissions = 6;
			local maxCountColor = Color3.fromRGB(255, 255, 255);
			if modData.IsPremium then
				maxBoardMissions = 9;
				maxCountColor = interface.Colors.Premium;
			end
			repeatableTabHeader.Text = `Missions Board: (<font color="#{maxCountColor:ToHex()}">{countRepeatableMissions}/{maxBoardMissions}</font>)`;

			local hourlyMissionListing = repeatableList:FindFirstChild("hourlyMission");
			local titleLabel;

			if hourlyMissionListing == nil then
				hourlyMissionListing = templateMissionListing:Clone();
				hourlyMissionListing.Name = "hourlyMission";

				titleLabel = hourlyMissionListing:WaitForChild("Title");

				local defaultTextColor = Color3.fromRGB(255,255,255);
				titleLabel.TextColor3 = defaultTextColor
				hourlyMissionListing.ImageColor3 = Color3.fromRGB(100, 100, 100);

				hourlyMissionListing.MouseMoved:Connect(function()
					hourlyMissionListing.ImageColor3 = Color3.fromRGB(160, 160, 160);
				end)
				hourlyMissionListing.MouseLeave:Connect(function()
					hourlyMissionListing.ImageColor3 = Color3.fromRGB(100, 100, 100);
				end)

				-- MARK: loadBoardMissions()
				local function loadBoardMissions()
					countRepeatableMissions = 0;
					for a=1, #repeatableMissionList do
						local missionData = repeatableMissionList[a].Data;
						if missionData.Type == 1 or missionData.Type == 3 then continue end;
						countRepeatableMissions = countRepeatableMissions +1;
					end
					if modData.IsPremium then
						maxBoardMissions = 9;
						maxCountColor = interface.Colors.Premium;
					end
					repeatableTabHeader.Text = `Missions Board: (<font color="#{maxCountColor:ToHex()}">{countRepeatableMissions}/{maxBoardMissions}</font>)`;

					RightFrame:ClearAllChildren();

					local missionBoard = templateMissionBoard:Clone();
					local descPanel = missionBoard:WaitForChild("Desc");
					missionBoard.Parent = RightFrame;
					
					local closeButton = missionBoard:WaitForChild("closeButton");
					closeButton.MouseButton1Click:Connect(function()
						RightFrame:ClearAllChildren();
						binds.RefreshMissionMap();
					end)

					local dailyBonus = missionBoard:WaitForChild("DailyBonus");
					local barFrame = dailyBonus:WaitForChild("Bar");
					local barFill = barFrame:WaitForChild("BarFill");
					local dailyLabel = dailyBonus:WaitForChild("dailyLabel");
					local activeStroke = dailyBonus:WaitForChild("UIStroke");

					local function updateDailyBonusUI()
						if not missionBoard.Parent then return end;

						local flag = modData:GetFlag("DailyBoardBonus");
						if flag then
							dailyBoardBonusFlag = flag;
						end

						local dailyBonusPercent = dailyBoardBonusFlag.Percent or 0;
						local filRatio = math.clamp( dailyBonusPercent/100 , 0, 1);
						barFill.Size = UDim2.new(filRatio, 0, 1, 0);
						dailyLabel.Text = `+{dailyBonusPercent}%`;
					end

					updateDailyBonusUI();
					local disconnectDailyBonusFlag = modData.OnFlagUpdate:Connect(function(flagId, flagData)
						if flagId ~= "DailyBoardBonus" then return end;
						if flagData then
							dailyBoardBonusFlag = flagData;
						end
						updateDailyBonusUI();
					end)
					missionBoard.Destroying:Connect(function()
						disconnectDailyBonusFlag();
					end)

					task.spawn(function()
						local fetchedFlag = modData:GetFlag("DailyBoardBonus", true);
						if fetchedFlag then
							dailyBoardBonusFlag = fetchedFlag;
							updateDailyBonusUI();
						end
					end)

					dailyBonus:GetPropertyChangedSignal("GuiState"):Connect(function()
						if dailyBonus.GuiState == Enum.GuiState.Hover then
							descPanel.Visible = true;
							descPanel.Text = `Bonus daily board mission perks! Do a board mission daily to build up your daily bonuses. Grace period of 2 days and then -15% per day.`;
						else
							descPanel.Visible = false;
						end
					end)
					
					local nextMission = missionBoard:WaitForChild("NextMission");
					local nextMissionLabel = nextMission:WaitForChild("nextLabel");
					local radialBar = nextMission:WaitForChild("radialBar");
					nextMission:GetPropertyChangedSignal("GuiState"):Connect(function()
						if nextMission.GuiState == Enum.GuiState.Hover then
							descPanel.Visible = true;
							descPanel.Text = `Time until next board mission. New missions will be added every hour.`;
						else
							descPanel.Visible = false;
						end
					end)
					
					local canStartForDailyBonus = false;
					local nextDailyBonusTime = 0;

					task.spawn(function()
						local radialBar = modRadialImage.new(TIMER_RADIAL_CONFIG, radialBar);

						while localPlayer:IsAncestorOf(missionBoard) do
							if window.Visible == false then break; end;

							local restockTimeDuration = modMissionLibrary.BoardMissionStockTimer;
							local missionCycleData = modData:GetEvent("missionCycleData");
							if missionCycleData and missionCycleData.LastAddUnixTime ~= 0 then
								local nextTime = missionCycleData.LastAddUnixTime + restockTimeDuration;
								local timeUntilNext = nextTime - workspace:GetServerTimeNow();

								if timeUntilNext <= 0 then
									nextMissionLabel.Text = "Full";
									radialBar:UpdateLabel(1);
								else
									nextMissionLabel.Text = modSyncTime.toString(timeUntilNext);
									radialBar:UpdateLabel(1-math.clamp(timeUntilNext/restockTimeDuration, 0, 0.89));
								end
							end

							nextDailyBonusTime = dailyBoardBonusFlag
												and ((dailyBoardBonusFlag.Time or 0) + shared.Const.Hours20) or 0;
							canStartForDailyBonus = workspace:GetServerTimeNow() > nextDailyBonusTime;

							if canStartForDailyBonus then
								activeStroke.Enabled = true;
							else
								activeStroke.Enabled = false;
							end
							
							task.wait(0.1);
						end
					end)


					local listFrame = missionBoard:WaitForChild("list");
					local hasActiveRepeatableMission = false;

					local function refreshActiveRepeatable()
						hasActiveRepeatableMission = false;
						for a=1, #repeatableMissionList do
							if repeatableMissionList[a].Data.Type == 1 then
								hasActiveRepeatableMission = true;
							end
						end

						for _, obj in pairs(listFrame:GetChildren()) do
							if not obj:IsA("GuiObject") then continue end;
							if obj:IsA("TextLabel") then continue end;

							local newButton = obj;

							local color: Color3 = BORDER_MISSION_COLORS[obj:GetAttribute("Tier")] or Color3.fromRGB(100, 100, 100);
							local h, s, v = color:ToHSV();

							if hasActiveRepeatableMission then
								newButton.AutoButtonColor = false;
								newButton.BackgroundColor3 = Color3.fromHSV(h, s, v*0.5);

							else
								newButton.AutoButtonColor = true;
								newButton.BackgroundColor3 = color;

							end
						end

						updateDailyBonusUI();
					end

					local lastMissionBoardUpdate = tick();
					missionBoard.MouseMoved:Connect(function()
						if tick()-lastMissionBoardUpdate < 1 then return end;
						lastMissionBoardUpdate = tick();

						refreshActiveRepeatable();
					end)

					-- MARK: Board Missions Rendering
					if #repeatableMissionList <= 0 then
						local emptyLabel = Instance.new("TextLabel");
						emptyLabel.Name = "EmptyLabel";
						emptyLabel.BackgroundTransparency = 1;
						emptyLabel.TextColor3 = Color3.fromRGB(255, 255, 255);
						emptyLabel.Size = UDim2.new(1, 0, 0, 40);
						emptyLabel.Text = "No board missions at the moment.";
						emptyLabel.Parent = listFrame;

					else
						if listFrame:FindFirstChild("EmptyLabel") then
							listFrame.EmptyLabel:Destroy();
						end

					end
					for a=1, #repeatableMissionList do
						local missionData = repeatableMissionList[a].Data;
						if missionData.Type == 1 or missionData.Type == 3 then continue end;

						local missionLib = repeatableMissionList[a].Lib;

						local newButton = templateRMissionButton:Clone() :: TextButton;
						local titleLabel = newButton:WaitForChild("Title");
						local contentFrame = newButton:WaitForChild("ContentFrame");
						local descLabel = contentFrame:WaitForChild("Desc");

						local generalRewardsFrame = contentFrame:WaitForChild("GeneralRewards");
						
						local skipHoldDownObj = modComponents.CreateHoldDownButton(interface, {
							Text="";
						});
						local skipHoldButton = skipHoldDownObj.Button;
						skipHoldButton.AnchorPoint = Vector2.new(1, 0);
						skipHoldButton.BackgroundColor3 = Color3.fromRGB(120, 57, 57);
						skipHoldButton.Position = UDim2.new(1, -5, 0, 5);
						skipHoldButton.Size = UDim2.new(0, 15, 0, 15);
						skipHoldButton.Parent = newButton;

						skipHoldDownObj.OnHoldDownConfirm = function()
							local r = remoteMissionRemote:InvokeServer("MissionBoardSkip", missionData.Id);

							if r and r.Success then
								Debugger.Expire(newButton);
							end
						end;

						titleLabel.Text = missionLib.Name;
						descLabel.Text = missionLib.Description;
						newButton:SetAttribute("Tier", missionLib.Tier);
						
						local perksReward;
						local cardsRewardInfo;
						local itemRewardsList = {};

						for b=1, #missionLib.Rewards do
							local rewardInfo = missionLib.Rewards[b];
							if rewardInfo.Type == "Perks" then
								perksReward = rewardInfo.Amount;

							elseif rewardInfo.Type == "Item" then
								table.insert(itemRewardsList, rewardInfo);

							elseif rewardInfo.Type == "Card" then
								cardsRewardInfo = rewardInfo;
							end
						end
						
						local perksLabel = generalRewardsFrame:WaitForChild("PerksReward");
						if perksReward ~= nil then
							if canStartForDailyBonus and (dailyBoardBonusFlag.Percent or 0) > 0 then
								perksReward += math.ceil(perksReward * ((dailyBoardBonusFlag.Percent or 0)/100));
							end
							perksLabel.Visible = true;
							perksLabel.TextLabel.Text = `{perksReward}`;
						else
							perksLabel.Visible = false;
						end

						local cardsRewardFrame = generalRewardsFrame:WaitForChild("CardsReward");
						local curBpLib = missionPass and missionPass.CurLib;
						if curBpLib and curBpLib.CardsActive and cardsRewardInfo then
							cardsRewardFrame.Visible = true;

							local bpData = modData.Profile and modData.Profile.BattlePassSave or nil;
							local seasonData = bpData and bpData.Passes and bpData.Passes[curBpLib.Id];
							local bpLvl = seasonData and seasonData.Level or 0;

							local bpRRandom = Random.new(localPlayer.UserId + bpLvl);
							local rewardDrops = {};

							local dropAmt = bpRRandom:NextInteger(cardsRewardInfo.Amount.Min, cardsRewardInfo.Amount.Max);
							for a=1, dropAmt do
								local pick = cardsRewardInfo.Types[bpRRandom:NextInteger(1, #cardsRewardInfo.Types)];
								table.insert(rewardDrops, pick);
							end
							for a=1, #rewardDrops do
								local cardType = rewardDrops[a];
								local newImage = Instance.new("ImageLabel");
								newImage.Size = UDim2.new(0, 35, 0, 35);
								newImage.BackgroundTransparency = 1;
								newImage.Image = `{modBattlePassLibrary.BpCardsList[cardType].Image}`;
								newImage.Parent = cardsRewardFrame;
							end

						else
							cardsRewardFrame.Visible = false;
						end

						if #itemRewardsList > 0 then
							local startPos = 60;
							
							for a=1, #itemRewardsList do
								local rewardInfo = itemRewardsList[a];
								
								local itemButtonObj = modItemInterface.newItemButton(rewardInfo.ItemId);
								local itemImgButton = itemButtonObj.ImageButton;
								itemImgButton.Size = UDim2.new(0, 40, 0, 40);
								local uiAspect = Instance.new("UIAspectRatioConstraint");
								uiAspect.Parent = itemImgButton;
				
								itemImgButton.Position = UDim2.new(0, startPos, 0, 0); startPos += 50;
								itemImgButton.Parent = generalRewardsFrame;
				
								itemImgButton.ZIndex = 1;
								itemButtonObj:Update();
							end
						end

						newButton.Parent = listFrame;
						newButton.MouseButton1Click:Connect(function()
							refreshActiveRepeatable();

							if hasActiveRepeatableMission then
								return;
							end

							interface:PlayButtonClick();

							local promptButtons = {
								{
									Text="Start";
									Style="Confirm";
									OnPrimaryClick=function(dialogWindow)
										local statusLabel = dialogWindow.Binds.StatusLabel;
										statusLabel.Text = "Starting<...>";
										
										local r = remoteMissionRemote:InvokeServer("MissionBoardStart", missionData.Id);
										r = r or {};

										if r.FailMsg then
											statusLabel.Text = `Fail to start: {r.FailMsg}`;
											task.wait(1);
										else
											task.wait(0.5);
											binds.Select(missionData.Id);
										end

									end;
								};
								{
									Text="Cancel";
									Style="Cancel";
								};
							};

							local descStr = descLabel.Text;
							if canStartForDailyBonus then
								table.insert(promptButtons, 1, {
									Text = `Start for Daily Bonus`;
									Style = "Confirm";
									OnPrimaryClick=function(dialogWindow)
										local statusLabel = dialogWindow.Binds.StatusLabel;
										statusLabel.Text = "Starting<...>";
										
										local r = remoteMissionRemote:InvokeServer(
											"MissionBoardStart", 
											missionData.Id, {
												StartAsDailyBonus = true;
											});
										r = r or {};

										if r.FailMsg then
											statusLabel.Text = `Fail to start: {r.FailMsg}`;
											task.wait(1);
										else
											task.wait(0.5);
											binds.Select(missionData.Id);
										end

									end;
								});

							else
								local timeToNextDay = modSyncTime.toString(nextDailyBonusTime-workspace:GetServerTimeNow());
								descStr = descStr..`\n\nNext Daily Bonus: {timeToNextDay}`;

							end

							modClientGuis.promptDialogBox({
								Title = `Start <b>{titleLabel.Text}</b>?`;
								Desc = descStr;
								Buttons = promptButtons;
							});
						end);

						newButton.MouseButton2Click:Connect(function()
							if RunService:IsStudio() then
								Debugger:Warn("MissionInfo", missionData.Id, missionData);
							end
						end)

					end
					refreshActiveRepeatable();
				end

				hourlyMissionListing.MouseButton1Click:Connect(function()
					interface:PlayButtonClick();

					task.spawn(function()
						local getDailyBonus = modData:GetFlag("DailyBoardBonus", true);
						if getDailyBonus then
							dailyBoardBonusFlag = getDailyBonus;
							loadBoardMissions();
						end
					end)

					loadBoardMissions();
				end)
			end

			hourlyMissionListing.LayoutOrder = 0;
			titleLabel = hourlyMissionListing:WaitForChild("Title");
			local questFrom = hourlyMissionListing:WaitForChild("QuestFrom");

			questFrom.Visible = false;
			titleLabel.Text = "Pick Mission";
			hourlyMissionListing.Parent = repeatableList;

			for a=1, #repeatableMissionList do
				local missionData = repeatableMissionList[a].Data;
				if missionData.Type == 2 or missionData.Type == 4 then continue end;

				createListing(repeatableMissionList[a], repeatableTab, repeatableList);
			end
			
			if modConfigurations.CompactInterface then
				hourlyMissionListing.Size = UDim2.new(1, 0, 0, 30);
				hourlyMissionListing.SliceCenter = Rect.new(2, 0, 24, 0);
			end

			local isVisible = countRepeatableMissions > 0;
			local localplayerStats = modData.GetStats();
			if localplayerStats and localplayerStats.Level and localplayerStats.Level >= 10 then
				isVisible = true;
			end
			hourlyMissionListing:SetAttribute("OverrideVisible", isVisible);
		end
	end

	return module;
end

return MissionBoardInterface;