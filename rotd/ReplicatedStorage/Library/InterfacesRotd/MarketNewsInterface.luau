local Debugger = require(game.ReplicatedStorage.Library.Debugger).new(script);
--==
local RunService = game:GetService("RunService");

local localPlayer = game.Players.LocalPlayer;

local modGlobalVars = shared.require(game.ReplicatedStorage:WaitForChild("GlobalVariables"));

local modNpcProfileLibrary = shared.require(game.ReplicatedStorage.Library.NpcProfileLibrary);

local modRemotesManager = shared.require(game.ReplicatedStorage.Library.RemotesManager);
local modBranchConfigurations = shared.require(game.ReplicatedStorage.Library.BranchConfigurations);
local modConfigurations = shared.require(game.ReplicatedStorage.Library.Configurations);
local modRandomWorldEvents = shared.require(game.ReplicatedStorage.Library.RandomWorldEvents);
local modFormatNumber = shared.require(game.ReplicatedStorage.Library.FormatNumber);
local modGoldShopLibrary = shared.require(game.ReplicatedStorage.Library.GoldShopLibrary);
local modItemsLibrary = shared.require(game.ReplicatedStorage.Library.ItemsLibrary);

local modItemInterface = shared.require(game.ReplicatedStorage.Library.UI.ItemInterface);


local interfacePackage = {
    Type = "Character";
};
--==

function interfacePackage.newInstance(interface: InterfaceInstance)
    local modData = shared.require(localPlayer:WaitForChild("DataModule"));

    local remoteTradeRequest = modRemotesManager:Get("TradeRequest");
    local remoteLimitedService = modRemotesManager:Get("LimitedService");
        
    local templateItemListing = script:WaitForChild("itemListingFrame");
	local templateLabel = script:WaitForChild("label");
    
	local windowFrame = script:WaitForChild("NewsPaper"):Clone();
	windowFrame.Parent = interface.ScreenGui;

	local navScrollFrame = windowFrame:WaitForChild("Nav");
	local navButtonsFrame = navScrollFrame:WaitForChild("Buttons");
	local contentScrollFrame = windowFrame:WaitForChild("Content");

	local breakingNewsFrame = contentScrollFrame:WaitForChild("BreakingNews");
	local newsLabelsFrame = breakingNewsFrame:WaitForChild("NewsLabels");

	local marketNewsFrame = contentScrollFrame:WaitForChild("MarketNews");
	local marketContentFrame = marketNewsFrame:WaitForChild("Content");
	
	for _, navObj in pairs(navButtonsFrame:GetChildren()) do
		if not navObj:IsA("TextButton") then continue end;

		local navName = navObj.Name;
		local textButton = navObj;
		local strokeBorder = textButton:WaitForChild("UIStroke");

		textButton:GetPropertyChangedSignal("GuiState"):Connect(function()
			if textButton.GuiState == Enum.GuiState.Hover then
				strokeBorder.Enabled = true;
			else
				strokeBorder.Enabled = false;
			end
		end)

		textButton.MouseButton1Click:Connect(function()
			local contentFrame = contentScrollFrame:FindFirstChild(navName);
			if not contentFrame or not contentFrame:IsA("GuiObject") then return end;

			local targetY = contentScrollFrame.CanvasPosition.Y + (contentFrame.AbsolutePosition.Y - contentScrollFrame.AbsolutePosition.Y);
			local maxY = math.max(0, contentScrollFrame.AbsoluteCanvasSize.Y - contentScrollFrame.AbsoluteWindowSize.Y);
			contentScrollFrame.CanvasPosition = Vector2.new(
				contentScrollFrame.CanvasPosition.X, 
				math.clamp(targetY, 0, maxY)-20
			);
		end)
	end

    --MARK: Window
	local window: InterfaceWindow = interface:NewWindow("MarketNewspaper", windowFrame);
	window.BoolStringWhenActive = {String="!HotbarsHud"; Priority=2;};
	if modConfigurations.CompactInterface then
		windowFrame.Size = UDim2.new(1, 0, 1, 0);
		
	end
	window.CompactFullscreen = true;
    window.CloseWithInteract = true;
	window:SetClosePosition(UDim2.new(0.5, 0, -1, 0), UDim2.new(0.5, 0, 0.5, 0));
	
	windowFrame:WaitForChild("closeButton").MouseButton1Click:Connect(function()
		interface:PlayButtonClick();
		window:Close();
	end)
	
	local itemMarketList;
	local articleCache = {
		TopDonor = nil;
	};
	local articleLabelCache = {};

	local function fetchNextWorldEvent()
		local rweScript = modRandomWorldEvents.Script;
		local nextEventId = rweScript:GetAttribute("NextEventId");
		local nextEventTime = rweScript:GetAttribute("NextEventTime");
		if nextEventId == nil or nextEventTime == nil then return nil end;

		local eventInfo = {};
		for k, v in pairs(rweScript:GetAttributes()) do
			if k:sub(1, 14) == "NextEventInfo_" then
				eventInfo[k:sub(15)] = v;
			end
		end

		return {
			EventId = nextEventId;
			TimeLeft = nextEventTime - workspace:GetServerTimeNow();
			Info = eventInfo;
		};
	end
	
    --MARK: OnToggle
	window.OnToggle:Connect(function(visible, toolHandler)
		if visible then
            if toolHandler == nil or toolHandler.StorageItem == nil then
                window:Close();
                return;
            end
			interface:HideAll{[window.Name]=true;};
			
			local storageItem = toolHandler.StorageItem;

			remoteTradeRequest:FireServer("marketrequest", storageItem.ID);
			
			task.spawn(function()
				articleCache.LimitedCache = remoteLimitedService:InvokeServer("fetch");
			end)
			task.spawn(function()
				local secTimer = tick();
				while window.Visible do
					local delta = task.wait();
					
					if tick()-secTimer >= 20 then
						secTimer = tick();
						remoteTradeRequest:FireServer("marketrequest", storageItem.ID);
					end
				end
			end)
		end
	end)
	
    --MARK: Update
    window.OnUpdate:Connect(function()
        for _, obj in pairs(marketContentFrame:GetChildren()) do
			if not obj:IsA("GuiObject") then continue end;
			obj:Destroy();
		end
		
		if itemMarketList then
			for a=#itemMarketList, 1, -1 do
				local itemInfo = itemMarketList[a];

				local new = templateItemListing:Clone();
				local slot = new:WaitForChild("Slot");
				local label = new:WaitForChild("label");
				local percentLabel = new:WaitForChild("percent");
				new.Parent = marketContentFrame;
				
				local quantity = itemInfo.Quantity or 1;
				local priceEach = math.round(itemInfo.Gold/quantity *10)/10;
				label.Text = "traded for <b><font color='rgb(255, 214, 112)'>".. interface.beautifyNumber(priceEach) .." Gold".. (quantity > 1 and " each" or "") .."</font></b>"
				
				local costDiff = math.round(((itemInfo.Gold/(quantity))-itemInfo.AverageCost)/itemInfo.AverageCost * 100)/100;
				if math.abs(costDiff) > 0.01 then
					local greenHex = "#65b968";
					local redHex = "#d6595b";

					percentLabel.Visible = true;
					percentLabel.BackgroundColor3 = Color3.fromHex(costDiff >= 0 and greenHex or redHex);
					percentLabel.Text = `{math.round(costDiff*1000)/10}%`;
				
				else
					percentLabel.Visible = false;

				end
				
				local itemId = itemInfo.ItemId or "t1key";

				local itemButtonObj = modItemInterface.newItemButton(itemId);
				itemButtonObj.ImageButton.Parent = slot;

				local storageItem = {
					ItemId = itemId;
					Values = itemInfo.ItemValues;
					Quantity = itemInfo.Quantity;
				}

				itemButtonObj:Update(storageItem);
			end
		end
		
		
		--== headlines
		local articleList = {};
		articleCache.NextWorldEvent = fetchNextWorldEvent();
		
		if modBranchConfigurations.Wanderer ~= nil then
			local npcProfileLib = modNpcProfileLibrary:Find(modBranchConfigurations.Wanderer.Name);
			
			local str = "Wanderer ".. npcProfileLib.Class 
				..", <b><font color='#".. modNpcProfileLibrary.ClassColors[npcProfileLib.Class]:ToHex()
				.."'>".. modBranchConfigurations.Wanderer.Name 
				.."</font></b>, was recently spotted in <b>".. modBranchConfigurations.Wanderer.WorldName
				.."</b>."
			table.insert(articleList, str);
		end
		
		if articleCache.NextWorldEvent then
			local nextEvent = articleCache.NextWorldEvent;
			local eventLib = modRandomWorldEvents.EventsTable[nextEvent.EventId];
			if eventLib then
				local timeLeft = math.max(0, nextEvent.TimeLeft);
				local minutes = math.ceil(timeLeft / 60);
				local timeLeftStr = minutes == 1 and "1 minute" or `{minutes} minutes`;

				local str = eventLib.AlertText or `A <b>$Title</b> will occur in $TimeLeft.`;
				local hasTimePlaceholder = string.find(str, "$TimeLeft", 1, true) ~= nil;
				str = str:gsub("%$TimeLeft", `<b>{timeLeftStr}</b>`);
				str = str:gsub("%$Title", eventLib.Title);

				for k, v in pairs(nextEvent.Info) do
					if typeof(v) ~= "string" then continue end;
					local vStr = v;
					if k == "World" then
						vStr = modBranchConfigurations.GetWorldDisplayName(v);
					end
					str = str:gsub(`%${k}`, `<b>{vStr}</b>`);
				end

				if not hasTimePlaceholder then
					str = str..` (in <b>{timeLeftStr}</b>)`;
				end

				table.insert(articleList, str);
			end
		end
		
		if articleCache.TopDonor then
			local str = "The top donor this week is <b>".. articleCache.TopDonor.Name
				.."</b> by donating up to <font color='rgb(170, 120, 0)'>".. interface.beautifyNumber(articleCache.TopDonor.Value).."</font> Gold!."
			table.insert(articleList, str);
		end
		
		if articleCache.LimitedCache then
			local strList = {};
			
			local sortedList = {};
			for limitedId, stock in pairs(articleCache.LimitedCache) do
				table.insert(sortedList, {Id=limitedId; Stock=stock;});
			end
			
			if #sortedList > 0 then
				table.sort(sortedList, function(a, b) return a.Stock > b.Stock; end);

				for a=1, #sortedList do
					local limitedLib = sortedList[a];
					local productLib = modGoldShopLibrary.Products:FindByKeyValue("LimitedId", limitedLib.Id);
					local itemLib = productLib and modItemsLibrary:Find(productLib.Product.ItemId);
					
					if productLib and itemLib then
						if limitedLib.Stock > 50 then
							table.insert(strList, limitedLib.Stock.." <b>".. itemLib.Name.."</b> limiteds on sale.");
							
						elseif limitedLib.Stock > 10 then
							table.insert(strList, "<b>"..itemLib.Name.."</b> only has <font color='#ff7631'>".. limitedLib.Stock .."</font> left in stock!");
							
						elseif limitedLib.Stock <= 0 then
							table.insert(strList, "<b>"..itemLib.Name.."</b> is now sold out.");
							
						end
					end
				end


				table.insert(articleList, table.concat(strList, ", "));
			end
		end
		
		local activeLabels = {};
		for a=1, #articleList do
			local articleStr = articleList[a];
			local label = articleLabelCache[articleStr];

			if label == nil or label.Parent ~= newsLabelsFrame then
				label = templateLabel:Clone();
				label.Text = `        {articleStr}`;
				label.Parent = newsLabelsFrame;
				articleLabelCache[articleStr] = label;
			end

			label.LayoutOrder = a;
			activeLabels[label] = true;
		end

		for _, obj in pairs(newsLabelsFrame:GetChildren()) do
			if not obj:IsA("TextLabel") then continue end;
			if activeLabels[obj] then continue end;
			obj:Destroy();
		end
		for articleStr, label in pairs(articleLabelCache) do
			if not activeLabels[label] then
				articleLabelCache[articleStr] = nil;
			end
		end

    end)
    
	interface.Garbage:Tag(remoteTradeRequest.OnClientEvent:Connect(function(requestType, ...)
		if requestType == "marketrequest" then
			local iML = ...;
			if iML ~= nil then
				itemMarketList = iML;
			end
			
		elseif requestType == "wandererrequest" then
			local wanderer = ...;
			if wanderer ~= nil then
				modBranchConfigurations.Wanderer = wanderer;
			end
			
		elseif requestType == "topdonorrequest" then
			local topDonor = ...;
			if topDonor ~= nil then
				articleCache.TopDonor = topDonor;
			end
			
		end
		
        window:Update();
	end));

end

return interfacePackage;

