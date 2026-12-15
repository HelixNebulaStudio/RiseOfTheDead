local Debugger = require(game.ReplicatedStorage.Library.Debugger).new(script);
--==
local TweenService = game:GetService("TweenService");

local localPlayer = game.Players.LocalPlayer;

local modRemotesManager = shared.require(game.ReplicatedStorage.Library:WaitForChild("RemotesManager"));
local modConfigurations = shared.require(game.ReplicatedStorage.Library.Configurations);
local modAudio = shared.require(game.ReplicatedStorage.Library.Audio);
local modItemsLibrary = shared.require(game.ReplicatedStorage.Library.ItemsLibrary);
local modMissionLibrary = shared.require(game.ReplicatedStorage.Library.MissionLibrary);
local modSyncTime = shared.require(game.ReplicatedStorage.Library.SyncTime);
local modBattlePassLibrary = shared.require(game.ReplicatedStorage.Library.BattlePassLibrary);
local modFormatNumber = shared.require(game.ReplicatedStorage.Library.FormatNumber);
local modRewardsLibrary = shared.require(game.ReplicatedStorage.Library.RewardsLibrary);
local modDropRateCalculator = shared.require(game.ReplicatedStorage.Library.DropRateCalculator);
local modClientGuis = shared.require(game.ReplicatedStorage.PlayerScripts.ClientGuis);

local modItemInterface = shared.require(game.ReplicatedStorage.Library.UI.ItemInterface);
local modRadialImage = shared.require(game.ReplicatedStorage.Library.UI.RadialImage);
local modRichFormatter = shared.require(game.ReplicatedStorage.Library.UI.RichFormatter);
local modComponents = shared.require(game.ReplicatedStorage.Library.UI.Components);
local modScrollingPageUI = shared.require(game.ReplicatedStorage.Library.UI.ScrollingPageUI);
local modUIUtil = shared.require(game.ReplicatedStorage.Library.UI.UIUtil);

local TIMER_RADIAL_CONFIG = '{"version":1,"size":128,"count":128,"columns":8,"rows":8,"images":["rbxassetid://10606346824","rbxassetid://10606347195"]}';
local BAR_COLORS = {
	Green=Color3.fromRGB(27, 106, 23);
	Yellow=Color3.fromRGB(163, 143, 27);
	Red=Color3.fromRGB(118, 54, 54);
}

local BP_COLORS = {
	CurrentNormal = Color3.fromRGB(0, 255, 34);
	CurrentPassOwner = Color3.fromRGB(230, 50, 50);
	CurrentPremium = Color3.fromRGB(255, 255, 0);
	
	Normal = Color3.fromRGB(60, 120, 60);
	PassOwner = Color3.fromRGB(150, 60, 60);
	Premium = Color3.fromRGB(120, 103, 53);
	
	LockedNormal = Color3.fromRGB(80, 80, 80);
	LockedPassOwner = Color3.fromRGB(110, 60, 60);
	LockedPremium = Color3.fromRGB(80, 72, 49);
};

local MissionPassInterface = {};
--==

function MissionPassInterface.new(super)
	local interface = super.Interface;
	local window = super.Window;

    local modData = shared.require(localPlayer:WaitForChild("DataModule"));
	local remoteBattlepassRemote = modRemotesManager:Get("BattlepassRemote");

	local windowFrame = window.Frame;
	local LeftFrame = windowFrame:WaitForChild("LeftBackground");
	local RightFrame = windowFrame:WaitForChild("RightBackground");
	local PinnedMissionFrame = windowFrame:WaitForChild("PinnedBackground");

	local itemToolTip = super.ItemToolTip;
	local binds = window.Binds;
	local branchColor = interface.Colors.Branch;

    local parentMissionInterface = script.Parent;

	local templateLevelSlot = script:WaitForChild("LevelSlot");
	local templateStartSlot = script:WaitForChild("LevelSlotStart");
	local templateLvlUIGradient = script:WaitForChild("LvlUIGradient");

	local templatePassReward = script:WaitForChild("PassReward");
	local templateLockedLabel = script:WaitForChild("LockedLabel");

	local timerRadialBar = script:WaitForChild("radialBar");
	timerRadialBar.AnchorPoint = Vector2.new(0, 1);
	timerRadialBar.Position = UDim2.new(0, 0, 1, 0);
	timerRadialBar.Size = UDim2.new(0, 18, 0, 18);
	timerRadialBar.ZIndex = 3;

	local levelSlotsInfo = {};
	local finalSlotInfo = {
		Slot=nil;
	};
	local eventStoryFlagCache = {};

	local module = {
		CurLib = nil;
		BuiltBpId = nil;
		switchPassBound = false;
	};

	module.init = function()
		local unixTime = modSyncTime.GetTime();
		
		local BottomFrame = windowFrame:WaitForChild("BottomBackground");
		local battlePassContentFrame = BottomFrame:WaitForChild("battlePass");
		local hintLabel = BottomFrame:WaitForChild("hint");

		local passButton: ImageButton = BottomFrame:WaitForChild("passButton");
		local passIconLabel = passButton:WaitForChild("EventIcon");
		local switchPassButton = passButton:WaitForChild("SwitchPassButton");

		local titleLabel = passButton:WaitForChild("Title");
		local lvlLabel = passButton:WaitForChild("LvlLabel");

		local templateBpCardListing = parentMissionInterface:WaitForChild("CardListing");
		local cardsListFrame = BottomFrame:WaitForChild("CardsList");

		local battlePassSave = modData.Profile and modData.Profile.BattlePassSave;

		local activeBpId = modBattlePassLibrary:GetCurActive(battlePassSave);
		local battlepassLib = modBattlePassLibrary:Find(activeBpId);
		
		local dOYToday = os.date("%j", unixTime); 
		local dOYEnd = battlepassLib and tonumber(os.date("%j", battlepassLib.EndUnixTime)) or 0;
		
		local yearToday = tonumber(os.date("%Y", unixTime));
		local yearEnd = battlepassLib and tonumber(os.date("%Y", battlepassLib.EndUnixTime)) or 0;
		
		local leftFrameSizeXAnchor = 0.3;
		local rightFrameSizeXAnchor = 1-leftFrameSizeXAnchor;
		
		PinnedMissionFrame.Size = UDim2.new(leftFrameSizeXAnchor, 0, 0, 90);

		local activeEventList = modBattlePassLibrary.Active or {};
		local activeIndex = 1;
		for a=1, #activeEventList do
			if activeEventList[a] == activeBpId then
				activeIndex = a;
				break;
			end
		end
		local function getNextActiveBpId()
			local curActiveId = modBattlePassLibrary:GetCurActive(modData.Profile and modData.Profile.BattlePassSave);
			local list = modBattlePassLibrary.Active or {};
			if #list <= 1 then return nil end;

			local curIndex = 1;
			for a=1, #list do
				if list[a] == curActiveId then
					curIndex = a;
					break;
				end
			end

			return list[(curIndex % #list) + 1];
		end

		local nextActiveBpId = #activeEventList > 1 and activeEventList[(activeIndex % #activeEventList) + 1] or nil;
		local nextBattlepassLib = nextActiveBpId and modBattlePassLibrary:Find(nextActiveBpId);
		if nextBattlepassLib then
			switchPassButton.Image = nextBattlepassLib.Icon;
		end
		switchPassButton.Visible = nextBattlepassLib ~= nil;

		switchPassButton:GetPropertyChangedSignal("GuiState"):Connect(function()
			if switchPassButton.GuiState == Enum.GuiState.Hover then
				switchPassButton.ImageColor3 = Color3.fromRGB(255, 255, 255);
			else
				switchPassButton.ImageColor3 = Color3.fromRGB(125, 125, 125);
			end
		end)
		if not module.switchPassBound then
			module.switchPassBound = true;
			switchPassButton.MouseButton1Click:Connect(function()
				interface:PlayButtonClick();

				local targetBpId = getNextActiveBpId();
				if targetBpId == nil then return end;

				local r = remoteBattlepassRemote:InvokeServer("setnexteventactive");
				if r and r.Success then
					local battlePassSave = modData.Profile and modData.Profile.BattlePassSave;
					if battlePassSave then
						battlePassSave.CurActive = r.ActiveId or targetBpId;
					end
					module.init();
				end
			end)
		end

		if modConfigurations.CompactInterface then
			passButton.Size = UDim2.new(0.25, 10, 0, 50);
			passIconLabel.Size = UDim2.new(0, 60, 0, 60);
			passIconLabel.Position = UDim2.new(0, 5, 0.5, 0);

			titleLabel.Position = UDim2.new(1, -20,0, 5);
			titleLabel.Size = UDim2.new(0.6, -10,0, 15);

			lvlLabel.Position = UDim2.new(1, -10, 0, 30);
			lvlLabel.Size = UDim2.new(0.6, 0,0, 15);

		else

			passButton:GetPropertyChangedSignal("GuiState"):Connect(function()
				if passButton.GuiState == Enum.GuiState.Hover then
					TweenService:Create(passButton, TweenInfo.new(0.5), {
						Size = UDim2.new(0, 370, 0, 85);
					}):Play();
				else
					TweenService:Create(passButton, TweenInfo.new(0.5), {
						Size = UDim2.new(0, 170, 0, 85);
					}):Play();
				end
			end)

			local switchPassTween;
			passButton:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				local absSizeX = passButton.AbsoluteSize.X;

				local showText = absSizeX >= 300;
				titleLabel.Visible = showText;
				lvlLabel.Visible = showText;

				battlePassContentFrame.Size = UDim2.new(1, -absSizeX +10, 1, 0);
				cardsListFrame.Position = UDim2.new(0, absSizeX-10, 0, -5);

				if showText then
					if switchPassTween == nil then
						switchPassButton.Position = UDim2.new(0, 5, 0.5, 6);
						switchPassTween = TweenService:Create(
							switchPassButton, 
							TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), 
							{
								Position = UDim2.new(0, 5, 0.5, -6);
							}
						);
						switchPassTween:Play();
					end

				elseif not showText then
					if switchPassTween then
						switchPassButton.Position = UDim2.new(0, 5, 0.5, 0);
						switchPassTween:Cancel();
						switchPassTween = nil;
					end

				end
			end)
		end
		
		local daysLeft = (dOYEnd+(yearEnd-yearToday)*365)-dOYToday-1;
		if activeBpId == nil or daysLeft < 0 then
			BottomFrame.Visible = false;
			LeftFrame.Size = UDim2.new(leftFrameSizeXAnchor, 0, 0.9, 0);
			LeftFrame.Position = UDim2.new(0, 0, 1, 0);
			RightFrame.Size = UDim2.new(rightFrameSizeXAnchor, 0, 0.9, 0);
			RightFrame.Position = UDim2.new(1, 0, 0.1, 0);
			
			hintLabel.Text = "Event Pass has ended";
			module.BuiltBpId = activeBpId;

			binds.UpdateBattlePass = function()
				local curActiveId = modBattlePassLibrary:GetCurActive(modData.Profile and modData.Profile.BattlePassSave);
				if curActiveId == module.BuiltBpId then return end;

				module.init();
				if binds.UpdateBattlePass then
					binds.UpdateBattlePass();
				end
			end
			
		else
			module.CurLib = battlepassLib;
			module.BuiltBpId = activeBpId;
			BottomFrame.Visible = true;

			if modConfigurations.CompactInterface then
				LeftFrame.Size = UDim2.new(leftFrameSizeXAnchor, 0, 0.9, -110);
				LeftFrame.Position = UDim2.new(0, 0, 1, -110);
			else
				LeftFrame.Size = UDim2.new(leftFrameSizeXAnchor, 0, 0.9, -85);
				LeftFrame.Position = UDim2.new(0, 0, 1, -85);
			end


			RightFrame.Size = UDim2.new(rightFrameSizeXAnchor, 0, 0.9, battlepassLib.CardsActive == true and -90 or -60);
			RightFrame.Position = UDim2.new(1, 0, 0.1, 0);
			
			hintLabel.Text = "Event Pass: ".. daysLeft .." Days Left";
			
			titleLabel.Text = battlepassLib.Title;
			passIconLabel.Image = battlepassLib.Icon;

			--== MARK: BpCards
			cardsListFrame.Visible = battlepassLib.CardsActive == true;
			for _, obj in pairs(cardsListFrame:GetChildren()) do
				if not obj:IsA("GuiObject") then continue end;
				obj:Destroy();
			end
			for id, cardInfo in pairs(modBattlePassLibrary.BpCardsList) do
				local new = templateBpCardListing:Clone();
				new.Name = id;
				new.LayoutOrder = cardInfo.Order;
				new:WaitForChild("ImageLabel").Image = cardInfo.Image;
				new:WaitForChild("TextLabel").Text = ``;
				new.Parent = cardsListFrame;

				if modConfigurations.CompactInterface then
					new.Size = UDim2.new(0, 40, 0, 20);
				end
			end
			if modConfigurations.CompactInterface then
				cardsListFrame.Position = UDim2.new(0.25, -10, 0, -5);
				cardsListFrame.Size = UDim2.new(0.75, 10, 0, 0);
			end

			local exchangeCardButton = Instance.new("TextButton");
			exchangeCardButton.Name = "Exchange";
			exchangeCardButton.Text = "Exchange";
			exchangeCardButton.TextColor3 = Color3.fromRGB(255, 255, 255);
			exchangeCardButton.BackgroundColor3 = interface.Colors.Branch;
			exchangeCardButton.Font = Enum.Font.ArimoBold;
			exchangeCardButton.TextSize = 16;
			exchangeCardButton.LayoutOrder = 999;
			exchangeCardButton.Size = UDim2.new(0, 0, 0, 20);
			exchangeCardButton.AutomaticSize = Enum.AutomaticSize.X;

			local uiPadding = Instance.new("UIPadding");
			uiPadding.PaddingLeft = UDim.new(0, 10);
			uiPadding.PaddingRight = UDim.new(0, 10);
			uiPadding.PaddingTop = UDim.new(0, 5);
			uiPadding.PaddingBottom = UDim.new(0, 5);
			uiPadding.Parent = exchangeCardButton;

			local uiCorner = Instance.new("UICorner");
			uiCorner.CornerRadius = UDim.new(0, 5);
			uiCorner.Parent = exchangeCardButton;

			exchangeCardButton.Parent = cardsListFrame;

			exchangeCardButton.MouseButton1Click:Connect(function()
				interface:PlayButtonClick();

				RightFrame:ClearAllChildren();

				local newCardsExchange = parentMissionInterface:WaitForChild("CardsExchange"):Clone();
				newCardsExchange.Parent = RightFrame;

				local closeButton = newCardsExchange:WaitForChild("closeButton");
				closeButton.MouseButton1Click:Connect(function()
					RightFrame:ClearAllChildren();
					binds.RefreshMissionMap();
				end)

				local scrollFrame = newCardsExchange:WaitForChild("ScrollingFrame");
				local same3Frame = scrollFrame:WaitForChild("same3Frame");
				local any4Frame = scrollFrame:WaitForChild("any4Frame");

				local templateCardPickerButton = parentMissionInterface:WaitForChild("CardPickerButton");
				local cardPicker = newCardsExchange:WaitForChild("CardPicker");

				if modConfigurations.CompactInterface then
					local uiPadding = scrollFrame:WaitForChild("UIPadding");
					uiPadding.PaddingBottom = UDim.new(0, 50);

					for _, obj in pairs(same3Frame:GetChildren()) do
						if obj:IsA("TextButton") or obj:IsA("ImageButton") then 
							obj.Size = UDim2.new(0, 50, 0, 50);
						end;
					end
					same3Frame.Size = UDim2.new(1, 0, 0, 50);

					for _, obj in pairs(any4Frame:GetChildren()) do
						if obj:IsA("TextButton") or obj:IsA("ImageButton") then 
							obj.Size = UDim2.new(0, 50, 0, 50);
						end;
					end
					any4Frame.Size = UDim2.new(1, 0, 0, 50);

				end


				--== MARK: CardPicker
				local function getSeasonCards()
					local battlePassData = modData.Profile and modData.Profile.BattlePassSave or nil;
					local seasonData = battlePassData and battlePassData.Passes and battlePassData.Passes[activeBpId] or {};
					return seasonData.Cards or {};
				end

				local pickerTarget = nil;

				local function closeCardPicker()
					cardPicker.Visible = false;
					pickerTarget = nil;
				end

				local same3Info, any4Info;

				local function refreshCardPicker(targetButton)
					local seasonCards = getSeasonCards();
					local isOutputPicker = targetButton.Name ~= "InputOption";

					local requiredAmount = 1;
					if not isOutputPicker and targetButton.Parent == same3Frame then
						requiredAmount = 3;
					end

					for _, obj in pairs(cardPicker:GetChildren()) do
						if not obj:IsA("GuiObject") then continue end;
						obj:Destroy();
					end

					for id, cardInfo in pairs(modBattlePassLibrary.BpCardsList) do
						if isOutputPicker and id == "strange" then continue end;

						local new = templateCardPickerButton:Clone();
						new.Name = id;
						new.LayoutOrder = cardInfo.Order;

						local imageLabel = new:WaitForChild("ImageLabel");
						imageLabel.Image = cardInfo.Image;

						local usedCount = 0;
						if not isOutputPicker and targetButton.Parent == any4Frame and any4Info then
							local any4Selections = any4Info.GetSelections();
							for _, selectedId in pairs(any4Selections.Inputs) do
								if selectedId == id then
									usedCount = usedCount +1;
								end
							end
						end

						local amount = (seasonCards[id] or 0) - usedCount;
						new:WaitForChild("TextLabel").Text = `{amount}`;

						local canSelect = isOutputPicker or amount >= requiredAmount;
						if not canSelect or amount <= 0 then
							imageLabel.ImageColor3 = Color3.new(0.5, 0.5, 0.5);
						end

						if canSelect then
							local baseColor = imageLabel.ImageColor3;
							new:GetPropertyChangedSignal("GuiState"):Connect(function()
								if new.GuiState == Enum.GuiState.Hover then
									imageLabel.ImageColor3 = Color3.new(baseColor.R*0.6, baseColor.G*0.6, baseColor.B*0.6);
								else
									imageLabel.ImageColor3 = baseColor;
								end
							end)

							new.MouseButton1Click:Connect(function()
								interface:PlayButtonClick();
								if pickerTarget == nil then return end;

								local frameInfo = pickerTarget.Parent == same3Frame and same3Info or any4Info;
								frameInfo.ApplyCardSelection(pickerTarget, id);

								closeCardPicker();
							end)
						end

						new.Parent = cardPicker;
					end
				end

				local function openCardPicker(button)
					refreshCardPicker(button);

					local relPos = button.AbsolutePosition - newCardsExchange.AbsolutePosition;
					local pickerSize = cardPicker.AbsoluteSize;
					local parentSize = newCardsExchange.AbsoluteSize;

					local gap = 5;
					local anchorY = 1;
					local posX = relPos.X + (button.AbsoluteSize.X/2);
					local posY = relPos.Y-gap;
					if (button.AbsolutePosition.Y-gap-pickerSize.Y) < 0 then
						anchorY = 0;
						posY = relPos.Y + button.AbsoluteSize.Y + gap;
					end

					posX = math.clamp(
						posX,
						pickerSize.X/2,
						math.max(parentSize.X-(pickerSize.X/2), pickerSize.X/2)
					);

					if anchorY == 1 then
						posY = math.min(posY, parentSize.Y);
					else
						posY = math.min(posY, math.max(parentSize.Y-pickerSize.Y, 0));
					end

					cardPicker.AnchorPoint = Vector2.new(0.5, anchorY);
					cardPicker.Position = UDim2.new(0, posX, 0, posY);
					cardPicker.Visible = true;
					pickerTarget = button;
				end

				--== MARK: Exchange Options
				local function bindHoverDarken(button)
					local baseColor = button.ImageColor3;
					button:GetPropertyChangedSignal("GuiState"):Connect(function()
						if button.GuiState == Enum.GuiState.Hover then
							button.ImageColor3 = Color3.new(baseColor.R*0.6, baseColor.G*0.6, baseColor.B*0.6);
						else
							button.ImageColor3 = baseColor;
						end
					end)
				end

				local function setupExchangeFrame(frame, isSame3)
					local outputOption = frame:WaitForChild("OutputOption");
					local exchangeButton = frame:WaitForChild("Exchange");

					local inputOptions = {};
					for _, obj in pairs(frame:GetChildren()) do
						if obj.Name ~= "InputOption" then continue end;
						table.insert(inputOptions, obj);
					end
					table.sort(inputOptions, function(a, b)
						return a.LayoutOrder < b.LayoutOrder;
					end)

					local selections = {Inputs={}; Output=nil;};

					local function isSelectionValid()
						for _, inputOption in pairs(inputOptions) do
							if selections.Inputs[inputOption.LayoutOrder] == nil then return false; end
						end
						return selections.Output ~= nil;
					end

					local function updateExchangeButton()
						exchangeButton.Visible = isSelectionValid();
					end

					local function applyCardSelection(targetButton, cardId)
						local cardLib = modBattlePassLibrary.BpCardsList[cardId];
						if cardLib == nil then return end;

						if targetButton == outputOption then
							outputOption.Image = cardLib.Image;
							selections.Output = cardId;

						elseif targetButton.Name == "InputOption" then
							if isSame3 then
								for _, inputOption in pairs(inputOptions) do
									inputOption.Image = cardLib.Image;
									selections.Inputs[inputOption.LayoutOrder] = cardId;
								end

							else
								targetButton.Image = cardLib.Image;
								selections.Inputs[targetButton.LayoutOrder] = cardId;
							end
						end

						updateExchangeButton();
					end

					for _, inputOption in pairs(inputOptions) do
						bindHoverDarken(inputOption);
						inputOption.MouseButton1Click:Connect(function()
							interface:PlayButtonClick();
							if pickerTarget == inputOption and cardPicker.Visible then
								closeCardPicker();
							else
								openCardPicker(inputOption);
							end
						end)
					end

					if outputOption then
						bindHoverDarken(outputOption);
						outputOption.MouseButton1Click:Connect(function()
							interface:PlayButtonClick();
							if pickerTarget == outputOption and cardPicker.Visible then
								closeCardPicker();
							else
								openCardPicker(outputOption);
							end
						end)
					end

					exchangeButton.MouseButton1Click:Connect(function()
						interface:PlayButtonClick();

						local inputs = {};
						for _, inputOption in pairs(inputOptions) do
							table.insert(inputs, selections.Inputs[inputOption.LayoutOrder]);
						end

						local exchangePacket = {
							Mode = isSame3 and "same3" or "any4";
							Inputs = inputs;
							Output = selections.Output;
						};

						task.spawn(function()
							local rPacket = remoteBattlepassRemote:InvokeServer("exchangecards", exchangePacket);
							if rPacket and rPacket.Success then
								modAudio.Play("Collectible", window.Frame);
							end
						end)
					end)

					return {ApplyCardSelection=applyCardSelection; GetSelections=function() return selections; end;};
				end

				same3Info = setupExchangeFrame(same3Frame, true);
				any4Info = setupExchangeFrame(any4Frame, false);

				local onPrimaryClickDisconnect = interface.Properties.OnChanged:Connect(function(key, value)
					if key ~= "PrimaryInputDown" or value ~= true then return end;
					if cardPicker.Visible ~= true or pickerTarget == nil then return end;

					if not modUIUtil.IsMouseOver(cardPicker) and not modUIUtil.IsMouseOver(pickerTarget) then
						closeCardPicker();
					end
				end)

				newCardsExchange.Destroying:Connect(function()
					closeCardPicker();
					onPrimaryClickDisconnect();
				end)
			end)


			local bpButtonFunc;

			--== MARK: Event Pass
			modData:RequestData("BattlePassSave/Passes/"..activeBpId);

			passButton.MouseEnter:Connect(function()
				passButton.ImageColor3 = Color3.fromRGB(112, 63, 63);
			end)
			passButton.MouseLeave:Connect(function()
				passButton.ImageColor3 = Color3.fromRGB(75, 40, 40);
			end)
			passButton.MouseButton1Click:Connect(function()
				interface:PlayButtonClick();
				local bpFrame = RightFrame:FindFirstChild("BpFrame");
				if bpFrame and bpFrame:FindFirstChild("ScrollFrame") and bpFrame.ScrollFrame.CanvasPosition.Y > 0 then
					bpFrame.ScrollFrame.CanvasPosition = Vector2.new(0, (bpFrame.ScrollFrame.AbsoluteWindowSize.Y/2)-1);

				elseif bpButtonFunc then
					bpButtonFunc();

				end
			end)
			
			for _, obj in pairs(battlePassContentFrame:GetChildren()) do
				if not obj:IsA("GuiObject") then continue end;
				obj:Destroy();
			end
			table.clear(levelSlotsInfo);
			
			function binds.UpdateBattlePass(action)
				local battlePassData, seasonData;

				local function refreshData()
					battlePassData = modData.Profile and modData.Profile.BattlePassSave or nil;

					activeBpId = battlePassData and battlePassData.CurActive or activeEventList[1];
					battlepassLib = modBattlePassLibrary:Find(activeBpId) or battlepassLib;
					module.CurLib = battlepassLib;
					seasonData = activeBpId and battlePassData and battlePassData.Passes and battlePassData.Passes[activeBpId];
					
					if seasonData == nil then
						seasonData = {Claim={}; Level=0;};
					end

					return battlePassData, seasonData;
				end
				refreshData();

				if module.BuiltBpId ~= activeBpId then
					RightFrame:ClearAllChildren();
					module.init();
					if binds.UpdateBattlePass then
						binds.UpdateBattlePass(action);
					end
					return;
				end
				
				
				bpButtonFunc = function()
					refreshData();

					RightFrame:ClearAllChildren();

					local passRewardFrame = templatePassReward:Clone();
					passRewardFrame.Name = "BpFrame";
					passRewardFrame.Parent = RightFrame;

					local titleLabel = passRewardFrame:WaitForChild("Title");
					titleLabel.Text =  '<font size="14">'.."Event Pass</font>\n<b>".. battlepassLib.Title .."</b>";

					local contentFrame = passRewardFrame:WaitForChild("Frame");
					local slotFrame = contentFrame:WaitForChild("Slot");
					local descLabel = contentFrame:WaitForChild("Description");

					local descStr = "";

					if battlepassLib.BpPage then
						contentFrame.Visible = false;
						titleLabel.Visible = false;

						local bpScrollingPage = modScrollingPageUI.new(battlepassLib.BpPage:Clone());
						bpScrollingPage.ScrollFrame.Parent = passRewardFrame;
						bpScrollingPage.ScrollFrame.Visible = true;

					else
						contentFrame.Visible = true;
						titleLabel.Visible = true;

						local itemIcon = passIconLabel:Clone();
						itemIcon.Size = UDim2.new(1, 0, 1, 0);
						itemIcon.Parent = slotFrame;
		
						slotFrame.AnchorPoint = Vector2.new(0.5, 0);
						slotFrame.Position = UDim2.new(0.5, 0, 0, -10);
						slotFrame.Size = UDim2.new(0.7, 0, 0.6, 0);
		
						descLabel.Position = UDim2.new(0, 0, 0.6, 0);
						descLabel.Size = UDim2.new(1, 0, 0, 0);
						descLabel.ClipsDescendants = false;

						descStr = battlepassLib.Desc;
					end
					
					local bpPrice = 2450;

					local claimButton = contentFrame:WaitForChild("ClaimButton");
					claimButton.Text = `Unlock for {modFormatNumber.Beautify(bpPrice)} Gold`;

					if battlepassLib.FreeUnlockInfo then
						descStr = descStr..`  Players joined before {battlepassLib.FreeUnlockInfo.DateStr} can unlock for free!`;

						if modData.Profile and modData.Profile.FirstJoined and modData.Profile.FirstJoined <= battlepassLib.FreeUnlockInfo.UnixTime then
							claimButton.Text = `Unlock for free!`;
							bpPrice = 0;
						end
					end

					descLabel.Text = descStr;
					
					claimButton.TextScaled = false;
					claimButton.Position = UDim2.new(0.5, 0, 1, -40);
					claimButton.Size = UDim2.new(0.6, 0, 0, 40);
					claimButton.BackgroundColor3 = branchColor;
					game.Debris:AddItem(claimButton:FindFirstChild("UITextSizeConstraint"), 0);

					claimButton.Visible = false;

					if seasonData.Owned ~= true then
						claimButton.Visible = true;
					end

					claimButton.MouseButton1Click:Connect(function()
						refreshData();
						interface:PlayButtonClick();

						local goldTxt = `<b><font color='rgb(170, 120, 0)'> {bpPrice} Gold</font></b>`;
						modClientGuis.promptDialogBox({
							Title=`Unlock Event Pass for {goldTxt}?`;
							Desc=`Are you sure you want to unlock Event Pass: {battlepassLib.Title} for {goldTxt}?`;
							Icon=battlepassLib.Icon;
							Buttons={
								{
									Text="Purchase";
									Style="Confirm";
									OnPrimaryClick=function(dialogWindow)
										local r = remoteBattlepassRemote:InvokeServer("purchase");
										if r.FailMsg then
											if r.FailMsg == "Insufficient Gold" then
												interface:ToggleWindow("GoldMenu", true, "GoldPage");
											end
										end
									end;
								};
								{
									Text="Cancel";
									Style="Cancel";
								};
							}
						});
					end)
					
					
					local function buyLevelFunc(lvlAmt)
						local price = modBattlePassLibrary.BuyLevelCost * lvlAmt;
						
						local goldTxt = "<b><font color='rgb(170, 120, 0)'> ".. price.." Gold</font></b>";
						modClientGuis.promptDialogBox({
							Title=`Level up Event Pass for {goldTxt}?`;
							Desc=`Are you sure you want to level up Event Pass by {lvlAmt} for {goldTxt}?`;
							Icon=battlepassLib.Icon;
							Buttons={
								{
									Text="Level Up";
									Style="Confirm";
									OnPrimaryClick=function(dialogWindow)
										local r = remoteBattlepassRemote:InvokeServer("purchaselvls", lvlAmt);
										if r.FailMsg then
											if r.FailMsg == "Insufficient Gold" then
												interface:ToggleWindow("GoldMenu", true, "GoldPage");
											end
										elseif r.Success then
											
										end
									end;
								};
								{
									Text="Cancel";
									Style="Cancel";
								};
							}
						});
					end
					
					local buyOneLevelButton = claimButton:Clone();
					buyOneLevelButton.BackgroundColor3 = Color3.fromRGB(170, 120, 0);
					buyOneLevelButton.AnchorPoint = Vector2.new(0, 1);
					buyOneLevelButton.Position = UDim2.new(0, 0, 1, 0);
					buyOneLevelButton.Size = UDim2.new(0.5, -10, 0, 30);
					buyOneLevelButton.Text = "Unlock 1 Level";
					buyOneLevelButton.Parent = contentFrame;
					buyOneLevelButton.Visible = true;
					
					buyOneLevelButton.MouseButton1Click:Connect(function()
						buyLevelFunc(1);
					end)
					

					local buyTenLevelButton = claimButton:Clone();
					buyTenLevelButton.BackgroundColor3 = Color3.fromRGB(170, 120, 0);
					buyTenLevelButton.AnchorPoint = Vector2.new(1, 1);
					buyTenLevelButton.Position = UDim2.new(1, 0, 1, 0);
					buyTenLevelButton.Size = UDim2.new(0.5, -10, 0, 30);
					buyTenLevelButton.Text = "Unlock 10 Levels";
					buyTenLevelButton.Parent = contentFrame;
					buyTenLevelButton.Visible = true;

					buyTenLevelButton.MouseButton1Click:Connect(function()
						buyLevelFunc(10);
					end)
				end

				--MARK: refresh bpCards
				for _, obj in pairs(cardsListFrame:GetChildren()) do
					if not obj:IsA("Frame") then continue end;
					local id = obj.Name;
					local seasonCards = seasonData.Cards or {};

					local cardLabel = obj:WaitForChild("TextLabel");
					cardLabel.Text = `{seasonCards[id] or 0}`;
				end

				local pSeasonLevel = seasonData.Level;
				local seasonTokens = seasonData.Tokens or 0;
				local treeList = battlepassLib.Tree;
				local treeCount = #treeList;

				local totalDist = 0;
				
				for lvl=0, treeCount do
					local lvlSlotInfo = levelSlotsInfo[lvl];

					if lvlSlotInfo == nil then
						local info = {};
						
						info.LevelSlot = lvl == 0 and templateStartSlot:Clone() or templateLevelSlot:Clone();
						info.LevelSlot.LayoutOrder = lvl;
						
						levelSlotsInfo[lvl] = info;
						lvlSlotInfo = info;
					end
					
					local lvlSlot = lvlSlotInfo.LevelSlot;
					
					local leafLib = treeList[lvl] or {};

					local rewardInfo = leafLib.Reward;
					local storyInfo = leafLib.Story;
					
					if leafLib.Empty == true then
						lvlSlot.Size = UDim2.new(0, 20, 1, 0);

						local anyMissionHint = lvlSlotInfo.AnyMissionHint;
						if anyMissionHint == nil and pSeasonLevel == lvl then
							anyMissionHint = parentMissionInterface:WaitForChild("AnyMissionHint"):Clone();
							lvlSlotInfo.AnyMissionHint = anyMissionHint;
							anyMissionHint.Parent = lvlSlot;
						end
						
					else
						lvlSlot.Size = UDim2.new(0, 0, 1, 0);
						
						if lvl == 0 and lvlSlotInfo.btStart == nil then
							lvlSlotInfo.btStart = true;
						end
						
						if storyInfo then
							local buttonState = "Locked";

							local storyButton = lvlSlotInfo.StoryButton;
							if storyButton == nil then
								storyButton = Instance.new("ImageButton");
								storyButton.Name = `StoryButton`;
								storyButton.BackgroundTransparency = 1;
								storyButton.Image = `rbxassetid://85915197880272`;
								storyButton.Size = UDim2.new(0, 40, 0, 40);
								storyButton.ScaleType = Enum.ScaleType.Fit;
								storyButton.Parent = lvlSlot;

								
								lvlSlotInfo.GetStoryState = function(l)
									refreshData();
									pSeasonLevel = seasonData.Level;
									
									if pSeasonLevel > (lvl+1) then
										buttonState = "Viewed"
									elseif pSeasonLevel == (lvl+1) then
										buttonState = "New";
									elseif pSeasonLevel == lvl then
										buttonState = "Next";
									end

									local bS = buttonState or "Locked";
									return bS;
								end
								
								storyButton.MouseButton1Click:Connect(function()
									lvlSlotInfo.GetStoryState();
									if buttonState == "Locked" then return end;
									itemToolTip.Frame.Visible = false;
									refreshData();
									interface:PlayButtonClick();

									eventStoryFlagCache[lvl] = true;
									binds.PlayStoryPackage(storyInfo.Id, storyInfo.Index);

									if storyButton:FindFirstChild("ClaimGlow") then
										storyButton.ClaimGlow:Destroy();
									end
								end);

								lvlSlotInfo.StoryButton = storyButton;
							end

							buttonState = lvlSlotInfo.GetStoryState();

							if buttonState == "New" then
								for _, obj in pairs(storyButton:GetChildren()) do
									if not obj:IsA("GuiObject") and obj.Name ~= "UIPadding" then continue end;
									obj:Destroy();
								end

								storyButton.AutomaticSize = Enum.AutomaticSize.None;
								storyButton.Size = UDim2.new(0, 40, 0, 40);
								storyButton.ImageColor3 = Color3.fromRGB(255, 255, 255);

								if eventStoryFlagCache[lvl] == nil then
									local newGlow = storyButton:FindFirstChild("ClaimGlow") or modItemInterface.newGlowEffect();
									newGlow.Name = "ClaimGlow"
									newGlow.ImageColor3 = Color3.fromRGB(255, 255, 255);
									newGlow.ImageTransparency = 0.6;
									newGlow:WaitForChild("Rays").ImageColor3 = Color3.fromRGB(255, 255, 255);
									newGlow.Parent = storyButton;
									lvlSlotInfo.GlowLabel = newGlow;
								end

							elseif buttonState == "Viewed" then
								for _, obj in pairs(storyButton:GetChildren()) do
									if not obj:IsA("GuiObject") and obj.Name ~= "UIPadding" then continue end;
									obj:Destroy();
								end
								
								storyButton.AutomaticSize = Enum.AutomaticSize.None;
								storyButton.Size = UDim2.new(0, 40, 0, 40);
								local parColor3H, parColor3S, parColor3V = storyButton.Parent.ImageColor3:ToHSV();
								storyButton.ImageColor3 = Color3.fromHSV(parColor3H, parColor3S, math.min(1, parColor3V+0.2));
								
								if lvlSlotInfo.GlowLabel then
									lvlSlotInfo.GlowLabel:Destroy();
								end


							elseif buttonState == "Next" then
								for _, obj in pairs(storyButton:GetChildren()) do
									if not obj:IsA("GuiObject") and obj.Name ~= "UIPadding" then continue end;
									obj:Destroy();
								end
								
								storyButton.AutomaticSize = Enum.AutomaticSize.X;
								storyButton.ImageColor3 = Color3.fromRGB(50, 50, 50);
								storyButton.Size = UDim2.new(0, 50, 0, 50);

								local cardRng = Random.new(localPlayer.UserId + lvl);
								local qty = cardRng:NextInteger(2, 3) + (cardRng:NextNumber(0, 1) <= 0.1 and 1 or 0);
								local cardCost = {};
								for a=1, qty do
									local c = modBattlePassLibrary.BpCardIdsList[cardRng:NextInteger(1, #modBattlePassLibrary.BpCardIdsList)];
									table.insert(cardCost, c);
								end
								
								
								local uiPadding = Instance.new("UIPadding");
								uiPadding.PaddingLeft = UDim.new(0, 30);
								uiPadding.PaddingRight = UDim.new(0, 30);
								uiPadding.Parent = storyButton;
								local newUnlockButton = parentMissionInterface:WaitForChild("LvlUnlockCost"):Clone();
								newUnlockButton.Parent = storyButton;
								newUnlockButton.Size = UDim2.new(0, (#cardCost*35)+10, 0, 45);

								newUnlockButton.MouseButton1Click:Connect(function()
									interface:PlayButtonClick();

									local r = remoteBattlepassRemote:InvokeServer("unlockwithcards", lvl);
									if r and r.Success then
										newUnlockButton:Destroy();
									end
								end)

								local function loadRequiredCards()
									for _, obj in pairs(newUnlockButton:GetChildren()) do
										if not obj:IsA("GuiObject") then continue end;
										obj:Destroy();
									end
									
									newUnlockButton.Size = UDim2.new(0, (#cardCost*35)+10, 0, 45);
								
									local cardCount = {};
									for a=1, #cardCost do
										local cKey = cardCost[a];
										local cardLib = modBattlePassLibrary.BpCardsList[cKey];

										cardCount[cKey] = (cardCount[cKey] or 0) +1;

										local newCard = Instance.new("ImageLabel");
										newCard.Size = UDim2.new(0, 35, 0, 35);
										newCard.LayoutOrder = cardLib.Order;
										newCard.BackgroundTransparency = 1;
										newCard.Image = cardLib.Image;
										newCard.Parent = newUnlockButton;

										newCard:GetPropertyChangedSignal("GuiState"):Connect(function()
											if newCard.GuiState == Enum.GuiState.Hover then
												local cardListing = cardsListFrame:FindFirstChild(cKey);
												if cardListing then
													local uiShadow = cardListing:WaitForChild("UIShadow");
													uiShadow.Enabled = true;
													uiShadow.Transparency = 1;

													TweenService:Create(
														uiShadow, 
														TweenInfo.new(1, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1, true, 0), 
														{Transparency = 0;}
													):Play();
												end
												
											else
												for _, cardListing in pairs(cardsListFrame:GetChildren()) do
													local uiShadow = cardListing:FindFirstChild("UIShadow");
													if uiShadow then
														uiShadow.Enabled = false;
													end
												end

											end
										end)
										
										local uiGlow = Instance.new("UIShadow");
										uiGlow.BlurRadius = UDim.new(0, 10);
										uiGlow.Color = Color3.new(1, 1, 1);
										uiGlow.Spread = UDim2.new(0, 4, 0, 4);
										uiGlow.Transparency = 0;
										uiGlow.Parent = newCard;

										TweenService:Create(
											uiGlow, 
											TweenInfo.new(1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1, true, 0), 
											{Transparency = 1;}
										):Play();
														
										local seasonCards = seasonData.Cards or {};
										local hasCard = (seasonCards[cKey] or 0) >= cardCount[cKey];
										
										newCard.ImageColor3 = hasCard and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(150, 150, 150);
										uiGlow.Enabled = hasCard;
										
									end

								end
								loadRequiredCards();

								task.spawn(function()
									local r = remoteBattlepassRemote:InvokeServer("unlockwithcards", lvl, true);
									if r and typeof(r.CardCostDict) == "table" then
										table.clear(cardCost);
										
										for cardName, c in pairs(r.CardCostDict) do
											for i=1, c do
												table.insert(cardCost, cardName);
											end
										end

										loadRequiredCards();
									end
								end)

							else
								for _, obj in pairs(storyButton:GetChildren()) do
									if not obj:IsA("GuiObject") and obj.Name ~= "UIPadding" then continue end;
									obj:Destroy();
								end
								
								storyButton.AutomaticSize = Enum.AutomaticSize.None;
								storyButton.Size = UDim2.new(0, 40, 0, 40);
								storyButton.ImageColor3 = Color3.fromRGB(50, 50, 50);

							end
						end

						if rewardInfo then
							if lvlSlotInfo.ItemButton == nil then
								local itemButtonObj = modItemInterface.newItemButton(rewardInfo.ItemId);
								local itemLib = modItemsLibrary:Find(rewardInfo.ItemId);
								
								local aspectRatioConstraint = Instance.new("UIAspectRatioConstraint");
								aspectRatioConstraint.Parent = itemButtonObj.ImageButton;

								itemButtonObj.ImageButton.AnchorPoint = Vector2.new(0.5, 0.5);
								itemButtonObj.ImageButton.Position = UDim2.new(0.5, 0, 0.5, 0);
								itemButtonObj.ImageButton.Size = UDim2.new(0, 50, 0, 50);
								itemButtonObj.ImageButton.Parent = lvlSlot;
								
								itemButtonObj:SetZIndex(1);
								lvlSlotInfo.ItemButton = itemButtonObj;
								
								lvlSlotInfo.GetClaimState = function(l)
									refreshData();
									pSeasonLevel = seasonData.Level;
									
									local r = "n/a";
									if pSeasonLevel > l then
										if table.find(seasonData.Claim, l) then
											r = "Claimed";
										else
											r = "CanClaim";
										end
									else
										r ="Locked";
									end
									return r;
								end
								
								itemButtonObj.ImageButton.MouseButton1Click:Connect(function()
									if itemButtonObj.DimOut then return end;
									itemToolTip.Frame.Visible = false;
									refreshData();
									interface:PlayButtonClick();

									RightFrame:ClearAllChildren();

									local passRewardFrame = templatePassReward:Clone();
									passRewardFrame.Parent = RightFrame;

									local titleLabel = passRewardFrame:WaitForChild("Title");
									local titleStr = '<font size="10">'.."Level "..lvl

									if rewardInfo.PassOwner then
										titleLabel.TextColor3 = BP_COLORS.CurrentPassOwner
										titleStr = titleStr.." (Event Pass)";
										
									elseif rewardInfo.RequiresPremium then
										titleLabel.TextColor3 = BP_COLORS.CurrentPremium;
										titleStr = titleStr.." (Premium)";
										
									end
									titleLabel.Text = titleStr.."</font>\n<b>".. (rewardInfo.ItemNameOverwrite or itemLib.Name) .."</b>";
									
									local contentFrame = passRewardFrame:WaitForChild("Frame");
									local claimButton = contentFrame:WaitForChild("ClaimButton");
									local slotFrame = contentFrame:WaitForChild("Slot");
									local descLabel = contentFrame:WaitForChild("Description");
									
									local cloneItemButton = itemButtonObj.ImageButton:Clone();
									cloneItemButton.Size = UDim2.new(1, 0, 1, 0);
									cloneItemButton.Parent = slotFrame;
									
									itemToolTip:BindHoverOver(cloneItemButton, function()
										itemToolTip.Frame.Parent = windowFrame;
										itemToolTip:Update(itemLib.Id);
										itemToolTip:SetPosition(cloneItemButton);
									end);

									local function h3(txt)
										return '<b><font size="18">' .. txt .. '</font></b>'
									end
									
									local descText = "";
									descText = descText..h3("Unlock Level: ").. lvl;
									
									if leafLib.Requirements then
										descText = descText.."\n"..h3("Unlock Requirements: ");
										for a=1, #leafLib.Requirements do
											local rInfo = leafLib.Requirements[a];
											
											if rInfo.Type == "Stats" then
												if rInfo.Key == "Level" then
													descText = descText.."\n    • ".. rInfo.Key.." ".. rInfo.Value;
												else
													descText = descText.."\n    • ".. rInfo.Value.." ".. rInfo.Key;
												end

											elseif rInfo.Type == "Mission" then
												local missionLib = modMissionLibrary.Get(rInfo.Key);

												descText = descText.."\n    • Mission: ".. missionLib.Name .." ".. rInfo.Value;
												
											elseif rInfo.Type == "Premium" then
												descText = descText.."\n    • Premium Member";
												
											end
											
										end
										
									end
									
									descText = descText.."\n\n"..h3("Name: ").. (rewardInfo.ItemNameOverwrite or itemLib.Name);
									descText = descText.."\n"..h3("Type: ").. itemLib.Type;
									descText = descText.."\n"..h3("Description: ").. (rewardInfo.ItemDescriptionOverwrite or itemLib.Description);
									
									descLabel.Text = descText;

									if lvlSlotInfo.GetClaimState(lvl) ~= "CanClaim" then return end;
									
									claimButton.Visible = true;
									
									local requiresMP = seasonData.Owned ~= true and rewardInfo.PassOwner == true
									if requiresMP then
										claimButton.Text = "Requires Event Pass";
									end
									
									if rewardInfo.RequiresPremium == true and modData.IsPremium == false then
										claimButton.Text = "Requires Premium";
									end
									
									local  claimText = claimButton.Text;
									claimButton.MouseButton1Click:Connect(function()
										if requiresMP then
											bpButtonFunc();
											return;
										end
										refreshData();
										if lvlSlotInfo.GetClaimState(lvl) ~= "CanClaim" then return end;
										
										claimButton.Text = "Claiming...";
										local r = remoteBattlepassRemote:InvokeServer("claim", lvl);
										if r.FailMsg then
											if r.FailMsg == "Requires Event Pass" then
												bpButtonFunc();
												
											elseif r.FailMsg == "Requires Premium" then
												interface:ToggleWindow("GoldMenu", true, "premium");
												return;
												
											else
												claimButton.Text = r.FailMsg;
												task.wait(2);
												
											end
											
										elseif r.Success == true then
											game.Debris:AddItem(lvlSlotInfo.GlowLabel, 0);
											itemButtonObj.DimOut = true;
											
											interface:ToggleWindow("Inventory", true);
											claimButton.Visible = false;
											
										end
										claimButton.Text = claimText;
									end)
								end)
							end
							
							local itemButtonObj = lvlSlotInfo.ItemButton;
							
							local claimState = lvlSlotInfo.GetClaimState(lvl);
							
							if claimState == "CanClaim" then
								game.Debris:AddItem(itemButtonObj.ImageButton:FindFirstChild("LockLabel"), 0);

								local newGlow = itemButtonObj.ImageButton:FindFirstChild("ClaimGlow") or modItemInterface.newGlowEffect();
								newGlow.Name = "ClaimGlow"
								newGlow.ImageColor3 = Color3.fromRGB(255, 255, 255);
								newGlow.ImageTransparency = 0.6;
								newGlow.Parent = itemButtonObj.ImageButton;
								lvlSlotInfo.GlowLabel = newGlow;
								itemButtonObj.DimOut = nil;
								
								
							elseif claimState == "Claimed" then
								game.Debris:AddItem(itemButtonObj.ImageButton:FindFirstChild("LockLabel"), 0);
								game.Debris:AddItem(lvlSlotInfo.GlowLabel, 0);
								itemButtonObj.DimOut = true;
								
								
							elseif claimState == "Locked" then
								if leafLib.Requirements then
									itemButtonObj.DimOut = nil;

									local lockLabel = itemButtonObj.ImageButton:FindFirstChild("LockLabel") or templateLockedLabel:Clone();
									lockLabel.Name = "LockLabel";
									lockLabel:SetAttribute("DimOutIgnore", true);
									lockLabel.Parent = itemButtonObj.ImageButton;
								end
								
								
							end
							
							local itemData = rewardInfo.Data or {};
							itemData.ItemId = rewardInfo.ItemId;
							itemData.Quantity = rewardInfo.Quantity or 1;
							itemButtonObj:Update(itemData);
						end
					end

					if lvl <= pSeasonLevel then
						totalDist = totalDist + lvlSlot.AbsoluteSize.X;
					end
						

					if pSeasonLevel >= lvl then
						local gradHighlight = lvlSlot:FindFirstChild("LvlUIGradient");
						if gradHighlight == nil then
							gradHighlight = templateLvlUIGradient:Clone();
							gradHighlight.Parent = lvlSlot;
						end
					end
					
					if pSeasonLevel > lvl then
						if lvlSlotInfo.AnyMissionHint then
							lvlSlotInfo.AnyMissionHint:Destroy();
							lvlSlotInfo.AnyMissionHint = nil;
						end
						-- passed
						if rewardInfo == nil then
							lvlSlot.ImageColor3 = BP_COLORS.Normal
							
						else
							if rewardInfo.PassOwner then
								lvlSlot.ImageColor3 = BP_COLORS.PassOwner;

							elseif rewardInfo.RequiresPremium then
								lvlSlot.ImageColor3 = BP_COLORS.Premium;

							else
								lvlSlot.ImageColor3 = BP_COLORS.Normal;
								
							end
						end
						
					elseif pSeasonLevel == lvl then
						-- current
						if rewardInfo == nil then
							lvlSlot.ImageColor3 = BP_COLORS.CurrentNormal

						else
							if rewardInfo.PassOwner then
								lvlSlot.ImageColor3 = BP_COLORS.CurrentPassOwner;

							elseif rewardInfo.RequiresPremium then
								lvlSlot.ImageColor3 = BP_COLORS.CurrentPremium;

							else
								lvlSlot.ImageColor3 = BP_COLORS.CurrentNormal;
								
							end
						end
						
					else
						-- locked
						if rewardInfo == nil then
							lvlSlot.ImageColor3 = BP_COLORS.LockedNormal

						else
							if rewardInfo.PassOwner then
								lvlSlot.ImageColor3 = BP_COLORS.LockedPassOwner;

							elseif rewardInfo.RequiresPremium then
								lvlSlot.ImageColor3 = BP_COLORS.LockedPremium;
								
							else
								lvlSlot.ImageColor3 = BP_COLORS.LockedNormal;
								
							end
						end
						
					end
					
					lvlSlot.Parent = battlePassContentFrame;
				end
				
				if modConfigurations.CompactInterface then
					lvlLabel.Text = `Level: {modFormatNumber.Beautify(pSeasonLevel or 0)}`;
				else
					lvlLabel.Text = `Pass Level: {modFormatNumber.Beautify(pSeasonLevel or 0)}`;
				end
				--== MARK: Post Rewards
				local giftShopRewards = modBattlePassLibrary.GiftShop;

				local rewardsLib = modRewardsLibrary:Find(activeBpId);
				if rewardsLib then
					local postRewardInfo = "rewardlib";
					local lvlSlotInfo = levelSlotsInfo[postRewardInfo];

					if lvlSlotInfo == nil then
						local info = {};

						info.LevelSlot = templateLevelSlot:Clone();
						info.LevelSlot.LayoutOrder = #treeList;
						info.LevelSlot.Size = UDim2.new(0, 120, 1, 0);

						levelSlotsInfo[postRewardInfo] = info;
						lvlSlotInfo = info;
						
						if lvlSlotInfo.ItemButton == nil then
							local itemButtonObj = modItemInterface.newItemButton("unknowncrate");
							
							local aspectRatioConstraint = Instance.new("UIAspectRatioConstraint");
							aspectRatioConstraint.Parent = itemButtonObj.ImageButton;

							itemButtonObj.ImageButton.AnchorPoint = Vector2.new(0.5, 0.5);
							itemButtonObj.ImageButton.Position = UDim2.new(0.5, 0, 0.5, 0);
							itemButtonObj.ImageButton.Size = UDim2.new(0, 100, 0, 100);
							itemButtonObj.ImageButton.Rotation = 1;
							itemButtonObj.ImageButton.Parent = info.LevelSlot;

							lvlSlotInfo.ItemButton = itemButtonObj;
							
							itemButtonObj.ImageButton.MouseButton1Click:Connect(function()
								itemToolTip.Frame.Visible = false;
								refreshData();
								interface:PlayButtonClick();

								RightFrame:ClearAllChildren();

								local passRewardFrame = templatePassReward:Clone();
								passRewardFrame.Parent = RightFrame;

								local titleLabel = passRewardFrame:WaitForChild("Title");
								local titleStr = "<b>Post Rewards!</b>";
								titleLabel.TextColor3 = BP_COLORS.CurrentPassOwner;

								local contentFrame = passRewardFrame:WaitForChild("Frame");
								local claimButton = contentFrame:WaitForChild("ClaimButton");
								local slotFrame = contentFrame:WaitForChild("Slot");
								local descLabel = contentFrame:WaitForChild("Description") :: TextLabel;
								local scrollFrame = contentFrame:WaitForChild("ScrollFrame");
								
								slotFrame.Visible = false;
								claimButton.Visible = false;
								scrollFrame.Visible = true;
								descLabel.Size = UDim2.new(1, 0, 1, 0);
								
								local descText = "";
								if seasonData.Owned ~= true then
									titleStr = titleStr.." (Event Pass)";
									descText = "Requires Event Pass!\n"..descText;
								end

								descText = descText.. modRichFormatter.RichFontSize(`Unlock a reward every {modBattlePassLibrary.PostRewardLvlFmod} levels.`, 20);
								
								local str = "\nPossible Rewards: \n";
								
								descText = descText.. modRichFormatter.RichFontSize("\nReward drops will expire after 24 hours.", 11);
								titleLabel.Text = titleStr;
								
								local groups = modDropRateCalculator.Calculate(rewardsLib);

								for a=1, #groups do

									for b=1, #groups[a] do
										local rewardInfo = groups[a][b];
										
										if rewardInfo.ItemId or rewardInfo.Type then
											local lib = modItemsLibrary:Find(rewardInfo.ItemId or rewardInfo.Type);
											if lib then
												local oddsProb = rewardInfo.Chance/groups[a].TotalChance;

												local itemButtonObject = modItemInterface.newItemButton(lib.Id);
												local newItemButton = itemButtonObject.ImageButton;
												
												itemToolTip:BindHoverOver(newItemButton, function()
													itemToolTip.Frame.Parent = windowFrame;
													itemToolTip:Update(lib.Id);
													itemToolTip:SetPosition(newItemButton);
												end);
												
												newItemButton.Parent = scrollFrame;

												itemButtonObject:Update();
												
												local quantityLabel = newItemButton:WaitForChild("QuantityLabel");
												quantityLabel.Font = Enum.Font.Arial;
												quantityLabel.TextSize = 10;
												quantityLabel.Visible = true;
												
												quantityLabel.Text = math.ceil(oddsProb *1000)/10 .."%";
											end
										end
									end
								end

								descText = descText.."\n\n"..str;
								descLabel.Text = descText;
								descLabel.LineHeight = 1.2;
								
							end)

							itemButtonObj:Update();
						end
						
						info.LevelSlot.Parent = battlePassContentFrame;
					end
					
					if pSeasonLevel > treeCount then
						lvlSlotInfo.LevelSlot.ImageColor3 = BP_COLORS.CurrentPassOwner;
						
					else
						lvlSlotInfo.LevelSlot.ImageColor3 = BP_COLORS.LockedPassOwner;
						
					end
					
					local postRewards = seasonData.PostRewards;
					if pSeasonLevel > treeCount then
						for lvl, rewardInfo in pairs(postRewards) do
							local postLvlSlotInfo = levelSlotsInfo[lvl];

							if postLvlSlotInfo == nil then
								local info = {};

								info.LevelSlot = templateLevelSlot:Clone();

								levelSlotsInfo[lvl] = info;
								postLvlSlotInfo = info;
							end

							local lvlSlot = postLvlSlotInfo.LevelSlot;
							lvlSlot.LayoutOrder = tonumber(lvl);
							
							if postLvlSlotInfo.ItemButton == nil then
								local itemButtonObj = modItemInterface.newItemButton(rewardInfo.ItemId);
								local itemLib = modItemsLibrary:Find(rewardInfo.ItemId);

								local aspectRatioConstraint = Instance.new("UIAspectRatioConstraint");
								aspectRatioConstraint.Parent = itemButtonObj.ImageButton;

								itemButtonObj.ImageButton.AnchorPoint = Vector2.new(0.5, 0.5);
								itemButtonObj.ImageButton.Position = UDim2.new(0.5, 0, 0.5, 0);
								itemButtonObj.ImageButton.Size = UDim2.new(1, 0, 1, 0);
								itemButtonObj.ImageButton.Parent = lvlSlot;
								
								postLvlSlotInfo.ItemButton = itemButtonObj;

								postLvlSlotInfo.GetClaimState = function(l)
									refreshData();
									pSeasonLevel = seasonData.Level;

									local r = "n/a";
									if seasonData.PostRewards[l] ~= nil then
										r = "CanClaim";
									else
										r = "Claimed";
									end
									
									if rewardInfo.ExpireTime == nil then
										r = "Expired";
									else
										local timeRemaining = rewardInfo.ExpireTime - workspace:GetServerTimeNow();
										if timeRemaining <= 0 then
											r = "Expired";
										end
									end
									
									return r;
								end

								local radialBarLabel = timerRadialBar:Clone();
								radialBarLabel.Parent = itemButtonObj.ImageButton;

								local radialBar = modRadialImage.new(TIMER_RADIAL_CONFIG, radialBarLabel);
								local itemUpdateFunc = itemButtonObj.Update;

								itemButtonObj.Update = function(self, storageItemData)
									if rewardInfo.ExpireTime == nil then return end;
									local timeRemaining = rewardInfo.ExpireTime - workspace:GetServerTimeNow();
									if timeRemaining <= 0 then
										return;
									end

									itemUpdateFunc(self, storageItemData);
									local timeLeftRatio = timeRemaining/shared.Const.OneDaySecs;
									radialBar:UpdateLabel(math.max(timeLeftRatio, 0.1));

									if timeRemaining <= (3600*4) then
										radialBarLabel.ImageColor3 = BAR_COLORS.Yellow;
									elseif timeRemaining <= 3600 then
										radialBarLabel.ImageColor3 = BAR_COLORS.Red;
									else
										radialBarLabel.ImageColor3 = BAR_COLORS.Green;
									end
								end

								itemButtonObj.ImageButton.MouseButton1Click:Connect(function()
									if itemButtonObj.DimOut then return end;
									if workspace:GetAttribute("DebugModeToggled") == true then
										Debugger:Warn(`Level {lvl} RewardInfo`,rewardInfo);
									end

									itemToolTip.Frame.Visible = false;
									refreshData();
									interface:PlayButtonClick();

									RightFrame:ClearAllChildren();

									local passRewardFrame = templatePassReward:Clone();
									passRewardFrame.Parent = RightFrame;

									local titleLabel = passRewardFrame:WaitForChild("Title");
									titleLabel.Text = '<font size="12">'.."Level "..lvl.."</font>\n<b>".. itemLib.Name .."</b>";
									
									if rewardInfo.RequiresPremium then
										titleLabel.Text = titleLabel.Text.." (Premium)";
									end
									
									local contentFrame = passRewardFrame:WaitForChild("Frame");
									local claimButton = contentFrame:WaitForChild("ClaimButton") :: TextButton;
									local slotFrame = contentFrame:WaitForChild("Slot");
									local descLabel = contentFrame:WaitForChild("Description");

									if rewardInfo.ItemId ~= "gold" then
										claimButton.AnchorPoint = Vector2.new(1, 1);
										claimButton.Position = UDim2.new(1, 0, 1, 0);
		
										if giftShopRewards then
											local holdDownScrapObj = modComponents.CreateHoldDownButton(interface, {
												Text = `<b>Trade in for {rewardInfo.TokensAmount or "1"} Gift Shop Tokens</b>`;
												Color = Color3.fromRGB(165, 140, 75);
											})
			
											local holdDownScrapButton: TextButton = holdDownScrapObj.Button;
											holdDownScrapButton.AnchorPoint = Vector2.new(0, 1);
											holdDownScrapButton.Position = UDim2.new(0, 0, 1, 0);
											holdDownScrapButton.Size = UDim2.new(0.5, -10, 0, 30);
											holdDownScrapButton.TextSize = 16;
											holdDownScrapButton.Parent = contentFrame;

											local noteLabel = Instance.new("TextLabel");
											noteLabel.Text = "";
											noteLabel.AnchorPoint = Vector2.new(0, 1);
											noteLabel.Position = UDim2.new(0, 0, 1, -40);
											noteLabel.BackgroundTransparency = 1;
											noteLabel.TextColor3 = Color3.fromRGB(200, 200, 200);
											noteLabel.TextSize = 9;
											noteLabel.Size = UDim2.new(1, 0, 0, 20);
											if modItemsLibrary:HasTag(itemLib.Id, "Skin Perm") then
												noteLabel.Text = "* Once claimed, each skin permanents can only be traded for 1 gift shop token in Rat shop.";
											else
												noteLabel.Text = "* Once claimed, this is no longer tradable for gift shop tokens.";
											end
											noteLabel.Parent = contentFrame;

											local lastMoved = tick();
											claimButton.MouseMoved:Connect(function()
												noteLabel.TextTransparency = 0;
												lastMoved = tick();
												task.wait(1);
												if tick()-lastMoved < 1 then return end;
												TweenService:Create(noteLabel, TweenInfo.new(1), {TextTransparency=1}):Play();
											end)
				
											holdDownScrapObj.OnHoldDownConfirm = function()
												holdDownScrapButton.Text = "Trading in...";
												local r = remoteBattlepassRemote:InvokeServer("tradeinreward", lvl);
												if r.FailMsg then
													
													
												elseif r.Success == true then
													game.Debris:AddItem(postLvlSlotInfo.GlowLabel, 0);
													itemButtonObj.DimOut = true;
													itemButtonObj:Update();
													
													task.delay(3, function()
														lvlSlot.ClipsDescendants = true;
														lvlSlot.AutomaticSize = Enum.AutomaticSize.None;
														lvlSlot:TweenSize(UDim2.new(0, 0, 1, 0));
														
														task.wait(1);
														game.Debris:AddItem(lvlSlot, 0);
														levelSlotsInfo[lvl] = nil;
														itemButtonObj:Destroy();
													end)
			
													holdDownScrapButton.Visible = false;
													claimButton.Visible = false;
												end
											end;
										end

									end
									
									local cloneItemButton = itemButtonObj.ImageButton:Clone();
									cloneItemButton.Parent = slotFrame;

									itemToolTip:BindHoverOver(cloneItemButton, function()
										itemToolTip.Frame.Parent = windowFrame;
										itemToolTip:Update(rewardInfo.ItemId);
										itemToolTip:SetPosition(cloneItemButton);
									end);

									local function h3(txt)
										return '<b><font size="18">' .. txt .. '</font></b>'
									end

									local descText = "";
									descText = descText..h3("Unlock Level: ").. lvl;

									descText = descText.."\n\n"..h3("Name: ").. itemLib.Name;
									descText = descText.."\n"..h3("Type: ").. itemLib.Type;
									descText = descText.."\n"..h3("Description: ").. itemLib.Description;

									if rewardInfo.ExpireTime then
										local timeLeft = rewardInfo.ExpireTime-workspace:GetServerTimeNow();
										descText = descText.."\n\n"..h3("Expires: ").. modSyncTime.ToString(timeLeft);
									end

									descLabel.Text = descText;

									if postLvlSlotInfo.GetClaimState(lvl) ~= "CanClaim" then return end;

									claimButton.Visible = true;

									local requiresMP = seasonData.Owned ~= true;
									if requiresMP then
										claimButton.Text = "Requires Event Pass";
									end

									local  claimText = claimButton.Text;
									claimButton.MouseButton1Click:Connect(function()
										if requiresMP then
											bpButtonFunc();
											return;
										end
										refreshData();
										if postLvlSlotInfo.GetClaimState(lvl) ~= "CanClaim" then return end;

										claimButton.Text = "Claiming...";
										local r = remoteBattlepassRemote:InvokeServer("claimpostreward", lvl);
										if r.FailMsg then
											if r.FailMsg == "Requires Event Pass" then
												bpButtonFunc();

											else
												claimButton.Text = r.FailMsg;
												task.wait(2);

											end

										elseif r.Success == true then
											game.Debris:AddItem(postLvlSlotInfo.GlowLabel, 0);
											itemButtonObj.DimOut = true;
											itemButtonObj:Update();
											
											task.delay(3, function()
												lvlSlot.ClipsDescendants = true;
												lvlSlot.AutomaticSize = Enum.AutomaticSize.None;
												lvlSlot:TweenSize(UDim2.new(0, 0, 1, 0));
												
												task.wait(1);
												game.Debris:AddItem(lvlSlot, 0);
												levelSlotsInfo[lvl] = nil;
												itemButtonObj:Destroy();
											end)

											interface:ToggleWindow("Inventory", true);
											claimButton.Visible = false;

										end
										claimButton.Text = claimText;
									end)
								end)
							end

							local itemButtonObj = postLvlSlotInfo.ItemButton;

							local claimState = postLvlSlotInfo.GetClaimState(lvl);

							if claimState == "CanClaim" then
								game.Debris:AddItem(itemButtonObj.ImageButton:FindFirstChild("LockLabel"), 0);

								local newGlow = itemButtonObj.ImageButton:FindFirstChild("ClaimGlow") or modItemInterface.newGlowEffect();
								newGlow.Name = "ClaimGlow"
								newGlow.ImageColor3 = Color3.fromRGB(255, 255, 255);
								newGlow.ImageTransparency = 0.6;
								newGlow.Parent = itemButtonObj.ImageButton;
								postLvlSlotInfo.GlowLabel = newGlow;
								itemButtonObj.DimOut = nil;
								itemButtonObj.ImageButton.radialBar.Visible = true;


							elseif claimState == "Claimed" then
								game.Debris:AddItem(itemButtonObj.ImageButton:FindFirstChild("LockLabel"), 0);
								game.Debris:AddItem(postLvlSlotInfo.GlowLabel, 0);
								itemButtonObj.DimOut = true;
								itemButtonObj.ImageButton.radialBar.Visible = false;

							elseif claimState == "Expired" then
								game.Debris:AddItem(itemButtonObj.ImageButton, 0);
								game.Debris:AddItem(lvlSlotInfo.GlowLabel, 0);

							end

							local itemData = rewardInfo.Data or {};
							itemData.ItemId = rewardInfo.ItemId;
							itemData.Quantity = rewardInfo.Quantity or 1;
							itemButtonObj:Update(itemData);

							lvlSlot.ImageColor3 = BP_COLORS.CurrentPassOwner;
							lvlSlot.Parent = battlePassContentFrame;
							
							
						end
					end
				end

				--== MARK: Gift Shop
				local giftShop = "giftshop";
				local lvlSlotInfo = levelSlotsInfo[giftShop];

				if giftShopRewards then
					if lvlSlotInfo == nil then
						local info = {};

						info.LevelSlot = templateLevelSlot:Clone() :: ImageLabel;
						info.LevelSlot.LayoutOrder = 9999-1;
						info.LevelSlot.Size = UDim2.new(0, 120, 1, 0);

						levelSlotsInfo[giftShop] = info;
						lvlSlotInfo = info;
						
						if lvlSlotInfo.ItemButton == nil then
							local itemButtonObj = modItemInterface.newItemButton("unknowngift");
							
							local aspectRatioConstraint = Instance.new("UIAspectRatioConstraint");
							aspectRatioConstraint.Parent = itemButtonObj.ImageButton;

							itemButtonObj.ImageButton.AnchorPoint = Vector2.new(0, 0.5);
							itemButtonObj.ImageButton.Position = UDim2.new(0, 0, 0.5, 0);
							itemButtonObj.ImageButton.Size = UDim2.new(0, 100, 0, 100);
							itemButtonObj.ImageButton.Rotation = 1;
							itemButtonObj.ImageButton.Parent = info.LevelSlot;

							info.LevelSlot.AutomaticSize = Enum.AutomaticSize.X;

							local tokenLabel = Instance.new("TextLabel");
							tokenLabel.RichText = true;
							tokenLabel.AutomaticSize = Enum.AutomaticSize.X;
							tokenLabel.Font = Enum.Font.Arial;
							tokenLabel.TextColor3 = Color3.fromRGB(255,255,255);
							tokenLabel.BackgroundTransparency = 1;
							tokenLabel.TextScaled = true;
							tokenLabel.Size = UDim2.new(0, 0, 1, 0);
							tokenLabel.Position = UDim2.new(0, 100, 0, 0);
							tokenLabel.Parent = info.LevelSlot;
							lvlSlotInfo.Label = tokenLabel;

							local padding = Instance.new("UIPadding");
							padding.PaddingLeft = UDim.new(0, 0);
							padding.PaddingRight = UDim.new(0, 15);
							padding.PaddingTop = UDim.new(0, 15);
							padding.PaddingBottom = UDim.new(0, 15);
							padding.Parent = tokenLabel;

							local slotPadding = Instance.new("UIPadding");
							slotPadding.PaddingLeft = UDim.new(0, 10);
							slotPadding.PaddingRight = UDim.new(0, 10);
							slotPadding.Parent = info.LevelSlot;

							lvlSlotInfo.ItemButton = itemButtonObj;
							
							local function loadGiftShop()
								itemToolTip.Frame.Visible = false;
								refreshData();
								interface:PlayButtonClick();

								RightFrame:ClearAllChildren();
								local passRewardFrame = templatePassReward:Clone();
								passRewardFrame.Parent = RightFrame;

								local titleLabel = passRewardFrame:WaitForChild("Title");
								local titleStr = "<b>Gift Shop!</b>";
								titleLabel.TextColor3 = BP_COLORS.CurrentPremium;

								local contentFrame = passRewardFrame:WaitForChild("Frame");
								local claimButton = contentFrame:WaitForChild("ClaimButton");
								local slotFrame = contentFrame:WaitForChild("Slot");
								local descLabel = contentFrame:WaitForChild("Description");
								local scrollFrame = contentFrame:WaitForChild("ScrollFrame");
								
								slotFrame.Visible = false;
								claimButton.Visible = false;
								scrollFrame.Visible = true;
								descLabel.Size = UDim2.new(1, 0, 1, 0);
								
								local descText = "Trade in your rewards for past event pass rewards! You can also trade in skin permanents in the Rat shop. Accumulated Tokens will only be usable during current event pass.";

								-- if modData.IsPremium ~= true then
								-- 	titleStr = titleStr.." (Premium)";
								-- 	descText = "Requires Premium!\n"..descText;
								-- end

								titleLabel.Text = titleStr;
								descLabel.Text = descText;

								local uiGridLayout = scrollFrame:WaitForChild("UIGridLayout") :: UIGridLayout;
								uiGridLayout.CellPadding = UDim2.new(0, 10, 0, 10);
								uiGridLayout.CellSize = UDim2.new(0, 120, 0, 120);
								uiGridLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center;

								scrollFrame.Size = UDim2.new(1, 0, 1, -50);

								local giftShopButtonTemplate = parentMissionInterface:WaitForChild("GiftShopButton");

								for a=1, #giftShopRewards do
									local shopLib = giftShopRewards[a];

									local newButton = giftShopButtonTemplate:Clone() :: TextButton;
									local slotLabel = newButton:WaitForChild("ItemSlot");
									local costLabel = newButton:WaitForChild("Title") :: TextLabel;

									local giftItemButtonObj = modItemInterface.newItemButton(shopLib.ItemId);
									giftItemButtonObj.ImageButton.Parent = slotLabel;
									giftItemButtonObj:Update();

									newButton.Parent = scrollFrame;

									itemToolTip:BindHoverOver(giftItemButtonObj.ImageButton, function()
										itemToolTip.Frame.Parent = windowFrame;
										itemToolTip:Update(shopLib.ItemId);
										itemToolTip:SetPosition(giftItemButtonObj.ImageButton);
									end);
									

									local tradeCost = shopLib.Cost;
									costLabel.Text = `{tradeCost} Tokens`;

									local itemLib = modItemsLibrary:Find(shopLib.ItemId);
									local function onButtonClick()
										interface:PlayButtonClick();

										if tradeCost == nil then
											costLabel.TextColor3 = Color3.fromRGB(200, 50, 50);
											TweenService:Create(costLabel, TweenInfo.new(1), {
												TextColor3 = Color3.fromRGB(255, 255, 255);
											}):Play();
											return;
										end

										seasonTokens = seasonData.Tokens or 0;
										if seasonTokens < tradeCost then
											lvlSlotInfo.Label.TextColor3 = Color3.fromRGB(200, 50, 50);
											TweenService:Create(lvlSlotInfo.Label, TweenInfo.new(1), {
												TextColor3 = Color3.fromRGB(255, 255, 255);
											}):Play();
											return;
										end

										local promptWindow = modClientGuis.promptQuestion(`Trade For {itemLib.Name}`,
											`Are you sure you would like to trade in <b>{modFormatNumber.Beautify(tradeCost)} Tokens</b> for a {itemLib.Name}`, "Trade", "Cancel", itemLib.Icon);
										local YesClickedSignal, NoClickedSignal;
					
										local debounce = false;
										YesClickedSignal = promptWindow.Frame.Yes.MouseButton1Click:Connect(function()
											if debounce then return end;
											debounce = true;
											interface:PlayButtonClick();
					
											local _r = remoteBattlepassRemote:InvokeServer("purchasegiftshop", shopLib.ItemId);
											interface:ToggleWindow("Inventory", true);
											interface:ToggleWindow("Missions", true, "giftshop");

											promptWindow:Close();
											YesClickedSignal:Disconnect();
											NoClickedSignal:Disconnect();
										end);
										NoClickedSignal = promptWindow.Frame.No.MouseButton1Click:Connect(function()
											if debounce then return end;
											interface:PlayButtonClick();
											promptWindow:Close();
											interface:ToggleWindow("Missions", true, "giftshop");
											YesClickedSignal:Disconnect();
											NoClickedSignal:Disconnect();
										end);
									end
									
									giftItemButtonObj.ImageButton.MouseButton1Click:Connect(onButtonClick);
									newButton.MouseButton1Click:Connect(onButtonClick);
								end
							end

							lvlSlotInfo.Label.InputBegan:Connect(function(inputObject)
								if (inputObject.UserInputType == Enum.UserInputType.MouseButton1 or inputObject.UserInputType == Enum.UserInputType.Touch)
									and inputObject.UserInputState == Enum.UserInputState.Begin then
									loadGiftShop();
								end
							end)
							itemButtonObj.ImageButton.MouseButton1Click:Connect(loadGiftShop);
							itemButtonObj.ImageButton:GetAttributeChangedSignal("FireClick"):Connect(loadGiftShop);

							itemButtonObj:Update();
						end

						lvlSlotInfo.LevelSlot.ImageColor3 = BP_COLORS.Premium;
						info.LevelSlot.Parent = battlePassContentFrame;
					end
					lvlSlotInfo.Label.Text = "<b>".. modFormatNumber.Beautify(seasonTokens or 0) .." Tokens</b>";
					if action == "giftshop" then
						lvlSlotInfo.ItemButton.ImageButton:SetAttribute("FireClick", not lvlSlotInfo.ItemButton.ImageButton:GetAttribute("FireClick") );
					end
				end

				--== MARK: Final Level
				if pSeasonLevel > treeCount then
					if finalSlotInfo.Slot == nil or finalSlotInfo.Slot.Parent == nil then
						finalSlotInfo.Slot = templateLevelSlot:Clone();
						finalSlotInfo.Slot.Size = UDim2.new(0, 160, 1, 0);
						finalSlotInfo.Slot.LayoutOrder = 9999;

						local finalLabel = Instance.new("TextLabel");
						finalLabel.RichText = true;
						finalLabel.Size = UDim2.new(1, 0, 1, 0);
						finalLabel.Font = Enum.Font.Arial;
						finalLabel.TextColor3 = Color3.fromRGB(255,255,255);
						finalLabel.BackgroundTransparency = 1;
						finalLabel.TextScaled = true;
						finalLabel.TextStrokeColor3 = Color3.fromRGB(255,255,255);
						finalLabel.TextStrokeTransparency = 1;
						
						local padding = Instance.new("UIPadding");
						padding.PaddingLeft = UDim.new(0, 10);
						padding.PaddingRight = UDim.new(0, 10);
						padding.PaddingTop = UDim.new(0, 15);
						padding.PaddingBottom = UDim.new(0, 15);
						padding.Parent = finalLabel;

						local uiSizeConstraint = Instance.new("UISizeConstraint");
						uiSizeConstraint.MaxSize = Vector2.new(200, math.huge);
						uiSizeConstraint.Parent = finalSlotInfo.Slot;
						
						finalSlotInfo.Label = finalLabel;
						finalLabel.Parent = finalSlotInfo.Slot;
					end

					finalSlotInfo.BackgroundColor3 = BP_COLORS.CurrentPassOwner;
					finalSlotInfo.Label.Text = `<b>Level {pSeasonLevel}</b>`;
					finalSlotInfo.Slot.Parent = battlePassContentFrame;
					
					battlePassContentFrame.UIPadding.PaddingRight = UDim.new(0, 0);
					
				else
					battlePassContentFrame.UIPadding.PaddingRight = UDim.new(0, 100);
				end
				

				if pSeasonLevel > treeCount then
					battlePassContentFrame.CanvasPosition = battlePassContentFrame.AbsoluteCanvasSize;
						
				else
					local midCanvasPoint = totalDist- (battlePassContentFrame.AbsoluteSize.X/2);
					battlePassContentFrame.CanvasPosition = Vector2.new(midCanvasPoint, 0);
				end
			end
		end
		
		battlePassContentFrame:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
			for _, info in pairs(levelSlotsInfo) do
				if info.GlowLabel == nil then continue end;
				local rays = info.GlowLabel:FindFirstChild("Rays");
				if rays == nil then continue end;
				
				local offset = BottomFrame:GetAttribute("RayRange") or Vector2.new(-60, -60);
				if rays.AbsolutePosition.X <= (BottomFrame.AbsolutePosition.X + offset.X)
					or rays.AbsolutePosition.X >= (BottomFrame.AbsolutePosition.X+BottomFrame.AbsoluteSize.X + offset.Y) then
					rays.Visible = false;
				else
					rays.Visible = true;
				end
				
			end
		end)
	end

	interface.Garbage:Tag(modData.OnDataEvent:Connect(function(action, hierarchyKey, data)
		if action ~= "sync" then return end;
		if hierarchyKey == nil then return end;

		if hierarchyKey:sub(1, 14) == "BattlePassSave" then
			binds.UpdateBattlePass();
		end
	end));

	modClientGuis.bindGuiRemote("cardsreceived", function(cardNames)
		local qbNotifications: InterfaceElement = interface:GetOrDefaultElement("QuickButtonsNotifications");
		if qbNotifications == nil then return end;

		local notifyItems = {};
		for a=1, #cardNames do
			local cardLib = modBattlePassLibrary.BpCardsList[cardNames[a]];
			if cardLib == nil then continue end;

			table.insert(notifyItems, {
				Icon = cardLib.Image;
				Desc = `Event Card Received\n{cardLib.Name}`;
			})
		end

		qbNotifications.queueNotify("Missions", notifyItems);
	end)

	return module;
end

return MissionPassInterface;