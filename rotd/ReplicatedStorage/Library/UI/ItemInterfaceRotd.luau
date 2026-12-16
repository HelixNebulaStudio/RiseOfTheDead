local Debugger = require(game.ReplicatedStorage.Library.Debugger).new(script);
--==
local TextService = game:GetService("TextService");
local localPlayer = game.Players.LocalPlayer;

local modItemInterface = shared.require(game.ReplicatedStorage.Library.UI.ItemInterface);

local modRemotesManager = shared.require(game.ReplicatedStorage.Library.RemotesManager);
local modShopLibrary = shared.require(game.ReplicatedStorage.Library.GeneralShopLibrary);
local modBlueprintLibrary = shared.require(game.ReplicatedStorage.Library.BlueprintLibraryRotd);
local modFormatNumber = shared.require(game.ReplicatedStorage.Library.FormatNumber);

local modSyncTime = shared.require(game.ReplicatedStorage.Library.SyncTime);
local modItemsLibrary = shared.require(game.ReplicatedStorage.Library.ItemsLibraryRotd);
local modItemUnlockablesLibrary = shared.require(game.ReplicatedStorage.Library.ItemUnlockablesLibraryRotd);
local modItemSkinsLibrary = shared.require(game.ReplicatedStorage.Library.ItemSkinsLibraryRotd);
local modItemModsLibrary = shared.require(game.ReplicatedStorage.Library.ItemModsLibraryRotd);
local modItemSkinWear = shared.require(game.ReplicatedStorage.Library.ItemSkinWear);
local modDropRateCalculator = shared.require(game.ReplicatedStorage.Library.DropRateCalculator);
local modColorsLibrary = shared.require(game.ReplicatedStorage.Library.ColorsLibrary);
local modSkinsLibrary = shared.require(game.ReplicatedStorage.Library.SkinsLibrary);
local modClientGuis = shared.require(game.ReplicatedStorage.PlayerScripts.ClientGuis);

local modRichFormatter = shared.require(game.ReplicatedStorage.Library.UI.RichFormatter);

local modStrings = shared.require(game.ReplicatedStorage.Library.Util.Strings);
local modMath = shared.require(game.ReplicatedStorage.Library.Util.Math);

--==
function modItemInterface.onRequire()
	colorBoolText = modRichFormatter.ColorBoolText;
	colorStringText = modRichFormatter.ColorStringText;
	colorNumberText = modRichFormatter.ColorNumberText;

	remoteStorageItemSync = modRemotesManager:Get("StorageItemSync");

	templateFavIcon = script:WaitForChild("FavIcon");
	templateAttachmentIcon = script:WaitForChild("AttachmentIcon");
end

function modItemInterface:DefaultUpdateItemButton(storageItem: StorageItem?)
	local playerGui = localPlayer:WaitForChild("PlayerGui");
	local modData = shared.require(localPlayer:WaitForChild("DataModule") :: ModuleScript);
	local activeInterface = modClientGuis.ActiveInterface;

	local playerClass: PlayerClass = shared.modPlayers.get(localPlayer);
	local wieldComp: WieldComp = playerClass.WieldComp;

	if storageItem and self.ItemId ~= storageItem.ItemId then
		self.ItemId = storageItem.ItemId;
		self.ItemLib = nil;
	end
	
	local itemId = self.ItemId;
	local itemButton = self.ImageButton;
		
	if self.ItemLib == nil then self.ItemLib = modItemsLibrary:Find(itemId); end;
	if self.ItemLib == nil then return end;
	
	local itemLib = self.ItemLib;
	local itemIcon = itemLib.Icon or "rbxasset://textures/ui/GuiImagePlaceholder.png";

	local function renderOverlayIcons(overlayIcons)
		local overlayFrame = itemButton.Overlays;
		for _, obj in pairs(overlayFrame:GetChildren()) do
			if not obj:IsA("GuiObject") then continue end;
			obj:Destroy();
		end

		if not (overlayIcons and #overlayIcons > 0) then return end;

		overlayFrame.ZIndex = itemButton.ZIndex;

		for a=1, #overlayIcons do
			local overlayData = overlayIcons[a];

			if overlayData.Icon then
				local newImage = overlayFrame:FindFirstChild("Overlay".. a);
				newImage = newImage or Instance.new("ImageLabel");
				newImage.Name = "Overlay"..a;
				newImage.Image = overlayData.Icon;
				newImage.BackgroundTransparency = 1;
				newImage.Size = UDim2.new(1, 0, 1, 0);
				newImage.ZIndex = overlayFrame.ZIndex;
				newImage.Parent = overlayFrame;
			end

			if overlayData.Text then
				local newLabel: TextLabel = overlayFrame:FindFirstChild(`OverlayLabel{a}`);
				newLabel = newLabel or Instance.new("TextLabel");
				newLabel.Name = `OverlayLabel{a}`;
				newLabel.BackgroundTransparency = 1;
				newLabel.Size = UDim2.new(1, 0, 1, 0);
				
				newLabel.Font = Enum.Font.RobotoMono;
				newLabel.RichText = true;
				newLabel.TextSize = 14;
				newLabel.TextXAlignment = Enum.TextXAlignment.Left;
				newLabel.TextYAlignment = Enum.TextYAlignment.Top;
				newLabel.TextColor3 = Color3.new(1, 1, 1);
				newLabel.Text = overlayData.Text;

				newLabel.ZIndex = overlayFrame.ZIndex;
				newLabel.Parent = overlayFrame;
			end
		end
	end

	renderOverlayIcons(itemLib.OverlayIcons);

	local itemButtonColor = modItemsLibrary.TierColors[itemLib.Tier];
	if itemLib.Color then
		itemButtonColor = itemLib.Color;
	end
	
	local typeIconLabel = itemButton:WaitForChild("TypeIcon");
	typeIconLabel.Image = itemLib.TypeIcon or itemLib.Type and modItemsLibrary.TypeIcons[itemLib.Type] or "";
	
	if self.HideTypeIcon then
		typeIconLabel.Image = "";
	end
	
	local quantityLabel = itemButton:WaitForChild("QuantityLabel");
	local backdropFrame = itemButton:WaitForChild("Backdrop");

	if storageItem then 
		local siid = storageItem.ID;
		local storageId = storageItem.StorageId;
		local itemValues = storageItem.Values or {};
		
		if itemValues.Tier then
			itemButtonColor = modItemsLibrary.TierColors[itemValues.Tier];
		end

		if typeof(storageItem.Quantity) == "table" and storageItem.Quantity.Min and storageItem.Quantity.Max then
			quantityLabel.Visible = true;
			quantityLabel.Text = storageItem.Quantity.Min.."~"..storageItem.Quantity.Max;
			quantityLabel.TextColor3 = Color3.fromRGB(255, 255, 255);
			
		elseif storageItem.Quantity > 1 then
			quantityLabel.Visible = true;
			quantityLabel.Text = "x"..storageItem.Quantity;
			quantityLabel.TextColor3 = Color3.fromRGB(255, 255, 255);

		elseif itemValues.Power then
			quantityLabel.Visible = true;
			quantityLabel.Text = string.format("%.1f", itemValues.Power).."%";
			quantityLabel.TextColor3 = Color3.fromRGB(255, 255, 255);

		elseif itemValues.Fuel then
			quantityLabel.Visible = true;
			quantityLabel.Text = itemValues.Fuel.."%";
			quantityLabel.TextColor3 = Color3.fromRGB(255, 255, 255);

		elseif itemValues.Water then
			quantityLabel.Visible = true;
			quantityLabel.Text = itemValues.Water.."%";
			quantityLabel.TextColor3 = Color3.fromRGB(255, 255, 255);

		elseif itemValues.L then
			quantityLabel.Visible = true;
			quantityLabel.Text = itemValues.L;
			quantityLabel.TextColor3 = Color3.fromRGB(255, 227, 188);

		elseif itemValues.GoldPrice then
			quantityLabel.Visible = true;
			quantityLabel.Text = itemValues.GoldPrice.."G";
			quantityLabel.TextColor3 = Color3.fromRGB(255, 205, 79);
			
		elseif itemValues.State then
			quantityLabel.Visible = true;
			quantityLabel.Text = itemValues.State;
			quantityLabel.TextColor3 = Color3.fromRGB(255, 227, 188);
			
		elseif itemValues.Health and itemValues.MaxHealth then
			quantityLabel.Visible = true;
			quantityLabel.Text = string.format("%.0f", (itemValues.Health/itemValues.MaxHealth)*100) .."%";
			quantityLabel.TextColor3 = Color3.fromRGB(255, 82, 82);
			
		elseif storageItem.ItemId == "portableautoturret" then
			local storageId = "portableautoturret";
				
			local patStorage = modData.GetStorage(storageId);
			if patStorage == nil then
				patStorage = modData.RequestStorage{Action = "GetStorage"; StorageId=storageId;};
			end
			local patWeaponStorageItem = modData.FindIndexFromStorage(storageId, 1);

			if patWeaponStorageItem then
				local pwSiid = patWeaponStorageItem.ID;
				modItemInterface.HookValueSync(pwSiid, "UpdateQuantityLabel", function(pwStorageItem)
					local pwValues = pwStorageItem and pwStorageItem.Values or {};
					if pwStorageItem then
						quantityLabel.Visible = true;
						quantityLabel.Text = `{(pwValues.A or "Full")}/{(pwValues.MA or "Full")}`;
						quantityLabel.TextColor3 = Color3.fromRGB(255, 255, 255);

					else
						quantityLabel.Visible = false;
						quantityLabel.Text = "";
					end
				end)(patWeaponStorageItem);
			else
				quantityLabel.Visible = false;
				quantityLabel.Text = "";
			end


		else
			quantityLabel.Visible = false;
			quantityLabel.Text = "";

		end

		if itemValues.Color then
			itemButtonColor = Color3.fromHex(itemValues.Color);
		end

		if itemValues.ActiveSkin then
			local activeSkinId = itemValues.ActiveSkin;

			local permType = nil;
			local permLib = modItemUnlockablesLibrary:Find(activeSkinId);
			if permLib then
				permType = "Clothing";
				
				local unlockItemLib = modItemsLibrary:Find(permLib.Id);
				itemIcon = permLib.Icon or unlockItemLib and unlockItemLib.Icon or itemIcon;

				if unlockItemLib and unlockItemLib.OverlayIcons then
					renderOverlayIcons(unlockItemLib.OverlayIcons);
				end

			else
				permLib = modSkinsLibrary.Get(activeSkinId);
				if permLib then
					permType = "Tool";
				end
			end

			if permType then
			end;
			
			local colorSuffix = modStrings.getHexSuffix(activeSkinId);
			if colorSuffix then
				itemButtonColor = Color3.fromHex(colorSuffix);
			end
		end

		if storageItem.Fav and self.HideFavIcon ~= true then
			local iconLabel = itemButton:FindFirstChild("FavIcon") or templateFavIcon:Clone();
			iconLabel.Parent = itemButton;
			iconLabel.Visible = true;

		elseif itemButton:FindFirstChild("FavIcon") then
			Debugger.Expire(itemButton.FavIcon, 0);

		end
		
		if siid then
			local itemBar = itemButton:WaitForChild("itemBar");
			
			if self.Itembar == true then
				local function setBar(a)
					itemBar.Visible = true;
					itemBar.Size = UDim2.new(math.clamp(a, 0, 1), 0, 0, 3);

					local dimBranchColor = activeInterface.Colors.BranchDim;
					itemBar.ImageColor3 = activeInterface.Colors.Branch:Lerp(dimBranchColor, 1-a);
				end

				if itemValues.Expire and itemValues.ExpireLength then
					if modItemInterface.ItemBarsCache[siid] == nil then
						modItemInterface.ItemBarsCache[siid] = true;
						task.spawn(function()
							while modItemInterface.ItemBarsCache[siid] do
								local timeLeft = itemValues.Expire - workspace:GetServerTimeNow();
								local barFill = math.clamp(timeLeft/itemValues.ExpireLength, 0, 1);
								setBar(barFill);
								if barFill <= 0 then
									remoteStorageItemSync:FireServer("update", siid);
								end

								task.wait(1);
								if self.ImageButton == nil or not playerGui:IsAncestorOf(self.ImageButton) then
									modItemInterface.ItemBarsCache[siid] = nil;
									break;
								end
							end

							modItemInterface.ItemBarsCache[siid] = nil;
						end);
					end

				else
					local equipmentClass: EquipmentClass? = wieldComp:GetEquipmentClass(siid);
					if equipmentClass then
						local eConfigurations = equipmentClass.Configurations;
						local eProperties = equipmentClass.Properties;

						if equipmentClass.Class == "Gun" then
							local barFill = 1;
							local ammo = eProperties.Ammo or itemValues.A;
							if ammo and eConfigurations.AmmoLimit then
								barFill = ammo/eConfigurations.AmmoLimit;
							end
							setBar(barFill);
						end
					
						if itemId == "ammopouch" then
							local ammoPouchData = modData:GetEvent("AmmoPouchData");
							local charges = ammoPouchData and ammoPouchData.Charges or eConfigurations.RefillCharge;
							local barFill = charges/eConfigurations.RefillCharge;
							setBar(barFill);

						elseif itemValues.Power then
							local barFill = itemValues.Power/100;
							setBar(barFill);

						elseif itemValues.Fuel then
							local barFill = itemValues.Fuel/100;
							setBar(barFill);

						elseif itemValues.Water then
							local barFill = itemValues.Water/100;
							setBar(barFill);

						elseif itemValues.Cap then
							local barFill = itemValues.Cap/itemValues.MaxCap;
							setBar(barFill);

						elseif itemValues.Uses then
							local barFill = itemValues.Uses/3;
							setBar(barFill);
							
						elseif itemValues.MaxHealth then
							local health =  itemValues.Health or itemValues.MaxHealth;
							local barFill = health/itemValues.MaxHealth;
							setBar(barFill);
							
							if health <= 0 then
								itemButtonColor = Color3.fromRGB(140, 70, 70);
							end
						end
					end

				end

			else
				itemBar.Visible = false;
			end

			local a = 1;
			local activatableIconLabel = itemButton:FindFirstChild("ActivatableIcon");
			if activatableIconLabel then
				activatableIconLabel.Image = "";
			end
			if modData.Storages[siid] and self.HideAttachmentIcons ~= true and modItemModsLibrary then
				for id, item in pairs(modData.Storages[siid].Container) do
					local modLib = modItemModsLibrary.Get(item.ItemId);
					if modLib and modLib.ActivationDuration then
						local iconLabel = itemButton:FindFirstChild("ActivatableIcon") or templateAttachmentIcon:Clone();
						iconLabel.Name = "ActivatableIcon";
						iconLabel.Parent = itemButton;

						local itemLib = modItemsLibrary:Find(item.ItemId);
						iconLabel.Image = itemLib.Icon;
						iconLabel.AnchorPoint = Vector2.new(0.5, 0.5);

						if modLib.ActivationDuration then
							local idleSize, idlePos = UDim2.new(0, 20, 0, 20), UDim2.new(0, 10, 0, 12);
							local activeSize, activePos = UDim2.new(0, 30, 0, 30), UDim2.new(0, 30, 0, 30);

							local fullColor = Color3.fromRGB(255, 255, 255);
							local halfColor = Color3.fromRGB(100, 100, 100);
							local cooldownColor = Color3.fromRGB(80, 80, 80);
							local emptyColor = Color3.fromRGB(25, 25, 25);

							local barGradient = iconLabel:FindFirstChild("Ratio") or script.UIGradient:Clone();
							barGradient.Name = "Ratio";
							barGradient.Color = ColorSequence.new(fullColor);
							barGradient.Parent = iconLabel;

							modItemInterface.HookValueSync(id, "UpdateActivatableIcon", function(storageItem, funcKey)
								if funcKey and funcKey ~= "UpdateActivatableIcon" then return end;

								local timelapsed = modSyncTime.GetTime() - (storageItem.Values.AT or 0);

								iconLabel.ImageColor3 = modLib.Color;

								local newState = -1;
								if timelapsed > modLib.ActivationDuration+modLib.CooldownDuration then -- Idle
									barGradient.Color = ColorSequence.new(Color3.fromRGB(255,255,255));
									newState = 0;

								elseif timelapsed > modLib.ActivationDuration then -- Cooldown
									local cooldownRatio = math.clamp(1-((timelapsed-modLib.ActivationDuration)/modLib.CooldownDuration), 0, 0.999);
									cooldownRatio = modMath.MapNum(cooldownRatio, 0, 0.999, 0.1, 0.9);

									barGradient.Color = ColorSequence.new{
										ColorSequenceKeypoint.new(0, emptyColor);
										ColorSequenceKeypoint.new(cooldownRatio, emptyColor);
										ColorSequenceKeypoint.new(cooldownRatio+0.001, cooldownColor);
										ColorSequenceKeypoint.new(1, cooldownColor);
									}
									newState = 2;

								elseif timelapsed >= 0 then -- Active
									local activeRatio = math.clamp(timelapsed/modLib.ActivationDuration, 0, 0.999);
									activeRatio = modMath.MapNum(activeRatio, 0, 0.999, 0.1, 0.9);

									barGradient.Color = ColorSequence.new{
										ColorSequenceKeypoint.new(0, halfColor);
										ColorSequenceKeypoint.new(activeRatio, halfColor);
										ColorSequenceKeypoint.new(activeRatio+0.001, fullColor);
										ColorSequenceKeypoint.new(1, fullColor);
									}
									newState = 1;

								end

								if iconLabel:GetAttribute("State") ~= newState then
									iconLabel:SetAttribute("State", newState);

									if newState == 0 then -- Idle
										if localPlayer.PlayerGui:IsAncestorOf(iconLabel) then
											iconLabel:TweenSizeAndPosition(idleSize, idlePos, Enum.EasingDirection.InOut, Enum.EasingStyle.Linear, 0.2, true);

										else
											iconLabel.Size = idleSize;
											iconLabel.Position = idlePos;

										end

									elseif newState == 1 then -- Active
										if localPlayer.PlayerGui:IsAncestorOf(iconLabel) then
											iconLabel:TweenSizeAndPosition(activeSize, activePos, Enum.EasingDirection.InOut, Enum.EasingStyle.Linear, 0.2, true);

										else
											iconLabel.Size = activeSize;
											iconLabel.Position = activePos;

										end

									elseif newState == 2 then -- Cooldown;
										if localPlayer.PlayerGui:IsAncestorOf(iconLabel) then
											iconLabel:TweenSizeAndPosition(idleSize, activePos, Enum.EasingDirection.InOut, Enum.EasingStyle.Linear, 0.2, true);

										else
											iconLabel.Size = activeSize;
											iconLabel.Position = activePos;

										end

									end
								end

							end)(item);
						end

					else
						if a <= 4 then
							local iconLabel = itemButton:FindFirstChild("AttachmentIcon"..a) or templateAttachmentIcon:Clone();
							iconLabel.Name = "AttachmentIcon"..a;

							local itemLib = modItemsLibrary:Find(item.ItemId);
							if itemLib then
								iconLabel.Image = itemLib.Icon;
								iconLabel.ImageColor3 = modItemsLibrary.TierColors[itemLib.Tier];
							else
								Debugger:Log("Missing item lib for attachment icon (",item.ItemId,")");
							end
							iconLabel.Position = UDim2.new(0, 2+(14*(a-1)), 1, -2);
							iconLabel.Parent = itemButton;
							a = a +1;
						end;

					end
				end
			end
			for b=a, 4 do
				local iconLabel = itemButton:FindFirstChild("AttachmentIcon"..b);
				if iconLabel then iconLabel.Image = ""; end
			end
			if a > 1 then
				typeIconLabel.Image = "";
			end
		end

		if siid ~= nil and wieldComp.Siid == siid then
			backdropFrame.Visible = true;
			local backdropUIGradient = backdropFrame:WaitForChild("UIGradient");
			backdropUIGradient.Color = ColorSequence.new(activeInterface.Colors.BranchBright);
		else
			backdropFrame.Visible = false;
		end
	else
		backdropFrame.Visible = false;
	end
	
	
	if itemLib.CollectionTier then
		local tierColor = modItemsLibrary.TierColors[itemLib.CollectionTier];
		
		local tierDotFrame = itemButton:FindFirstChild("TierDot") or Instance.new("Frame");
		tierDotFrame.Name = "TierDot";
		tierDotFrame.Size = UDim2.new(0, 8, 0, 8);
		tierDotFrame.Position = UDim2.new(0, 2, 0, 2);

		local uiCorner = Instance.new("UICorner");
		uiCorner.CornerRadius = UDim.new(1, 0);
		uiCorner.Parent = tierDotFrame;
		tierDotFrame.Parent = itemButton;

		if self.DimOut ~= nil and self.DimOut ~= false then
			tierDotFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20);
		else
			tierDotFrame.BackgroundColor3 = tierColor;
		end
	end

	if self.DimOut ~= nil and self.DimOut ~= false then
		local dimVal = tonumber(self.DimOut) or 0.235294;
		local h, s, _v = itemButtonColor:ToHSV();
		local c = Color3.fromHSV(h, s, dimVal);

		itemButton.ImageColor3 = c;
		for _, obj in pairs(itemButton:GetDescendants()) do
			if obj:GetAttribute("DimOutIgnore") == true then continue end
			if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
				if obj:GetAttribute("NonDimColor") == nil then
					obj:SetAttribute("NonDimColor", obj.ImageColor3);
				end
				obj.ImageColor3 = c;

			end;
		end
		
	else
		itemButton.ImageColor3 = itemButtonColor;
		for _, obj in pairs(itemButton:GetDescendants()) do
			if obj:GetAttribute("DimOutIgnore") == true then continue end
			if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
				if obj:GetAttribute("NonDimColor") then
					obj.ImageColor3 = obj:GetAttribute("NonDimColor");
				end
			end;
		end
		
	end

	itemButton.Image = itemIcon;
end


function modItemInterface:DefaultUpdateItemTooltip(itemId, storageItem: StorageItem)
	if self.Frame == nil or self.Frame.Parent == nil then return end;
	local itemLib = modItemsLibrary:Find(itemId);
	if itemLib == nil then return end;
	
	local serverUnixTime = modSyncTime.GetTime();
	local modData = shared.require(localPlayer:WaitForChild("DataModule") :: ModuleScript);

	local playerClass: PlayerClass = shared.modPlayers.get(localPlayer);
	local wieldComp: WieldComp = playerClass.WieldComp;
	
	local defaultFrame = self.Frame:WaitForChild("default");
	local nameTag = self.Frame:WaitForChild("NameTag");
	local itemIcon = defaultFrame:WaitForChild("Icon");
	local quantityLabel = defaultFrame:WaitForChild("QuantityLabel");
	local typeIcon = defaultFrame:WaitForChild("TypeIcon");
	local descLabel = defaultFrame:WaitForChild("Description");
	local modUpgradesFrame = defaultFrame:WaitForChild("modUpgrades");
	
	local itemName = itemLib.Name;
	local itemLibIcon = itemLib.Icon;

	
	local itemDescStrBuilder = {};
	
	local itemColor = modItemsLibrary.TierColors[itemLib.Tier];
	
	local frameHeight = 0;

	local modRewardsLibrary = shared.require(game.ReplicatedStorage.Library.RewardsLibrary);
	
	defaultFrame.Visible = true;
	
	if storageItem and storageItem.ID and shared.gameConfig.BranchName == "Dev" then
		table.insert(itemDescStrBuilder, {Text=`Dev-ID: {storageItem.ID}`; Priority=0; Format="h3";});
	end

	local modWorkbenchLibrary = shared.require(game.ReplicatedStorage.Library.WorkbenchLibrary);
	if modWorkbenchLibrary.ItemUpgrades[itemId] then
		table.insert(itemDescStrBuilder, {Text=`Type: {table.concat(modWorkbenchLibrary.ItemUpgrades[itemId].Type, ", ")}`; Priority=10; Format="h3";});
	else
		table.insert(itemDescStrBuilder, {Text=`Type: {itemLib.Type}`; Priority=10; Format="h3";});
	end
	
	table.insert(itemDescStrBuilder, {Text=`Description: {(itemLib.Description or "Missing description")}\n`; Priority=20; Format="h3";});
    
    local bpLib = modBlueprintLibrary.Get(itemId);
    local sellingPrice = modShopLibrary.SellPrice[itemId]
                or bpLib and (bpLib.SellPrice or (bpLib.Tier and modShopLibrary.SellPrice["Tier"..bpLib.Tier])) or nil;
    if sellingPrice then
        table.insert(itemDescStrBuilder, {Text=`Sell To Shop: {colorNumberText(`${modFormatNumber.Beautify(sellingPrice)}`)}`; Priority=30; Format="h3";});
    end
    
    if bpLib then
        table.insert(itemDescStrBuilder, {Text=`Unlockable: {colorBoolText(bpLib.CanUnlock == true)}`; Priority=40; Format="h3";});
        if itemLib.RequireDesc then
            table.insert(itemDescStrBuilder, {Text=`Requires: {itemLib.RequireDesc}`; Priority=50; Format="h3";});
        end
    end
	
	if itemLib.Equippable == true then
		table.insert(itemDescStrBuilder, {Text=`Equipable: {colorBoolText(itemLib.Equippable)}`; Priority=60; Format="h3";});
	end
	if itemLib.Type == "Clothing" then
		table.insert(itemDescStrBuilder, {Text=`Wearable: {colorBoolText(true)}`; Priority=70; Format="h3";});
	end

	if itemLib.Recyclable == true then
		table.insert(itemDescStrBuilder, {Text=`Recyclable: {colorBoolText(itemLib.Recyclable)}`; Priority=80; Format="h3";});
	end
	
	if storageItem and storageItem.NonTradeable then
		if storageItem.NonTradeable == 1  then
			table.insert(itemDescStrBuilder, {Text="Tradable: Trade Restricted (Roblox Policy)"; Priority=90; Format="h3";});
		else
			table.insert(itemDescStrBuilder, {Text="Tradable: Trade Restricted (Limited)"; Priority=90; Format="h3";});
		end
		
	elseif itemLib.Tradable == modItemsLibrary.Tradable.Nontradable then
		table.insert(itemDescStrBuilder, {Text=`Tradable: {colorStringText(itemLib.Tradable)}`; Priority=90; Format="h3";});
		
	elseif storageItem and storageItem.Values and storageItem.Values.NonTradeable then
		table.insert(itemDescStrBuilder, {Text="Tradable: Not Tradable After Use"; Priority=90; Format="h3";});

	else
		local totalTax = 0;
		local taxStr = {};
		if itemLib.TradingTax and itemLib.TradingTax > 0 then
			totalTax = totalTax + itemLib.TradingTax;
			table.insert(taxStr, "(Base Tax:"..itemLib.TradingTax..")")
		end
		if itemLib.Tradable == modItemsLibrary.Tradable.PremiumOnly then -- and modData.IsPremium == false
			local npTax = (itemLib.NonPremiumTax or 50);
			totalTax = totalTax + npTax;
			table.insert(taxStr, "(Non-Premium Tax:"..npTax..")")
		end
		local tradingStr;
		if totalTax > 0 then
			tradingStr = modRichFormatter.ColorPremiumText(table.concat(taxStr, "+") .." = <b>".. totalTax .."G</b>");
		else
			tradingStr = colorStringText("Tax Free");
		end
		table.insert(itemDescStrBuilder, {Text=`Trading: {tradingStr}`; Priority=90; Format="h3";});
	end
	
	if itemId == "watch" then
		table.insert(itemDescStrBuilder, {Text=`Time: {colorNumberText(game.Lighting.TimeOfDay)}`; Priority=100; Format="h3";});
	end
	
	if modItemsLibrary:HasTag(itemId, "Skin Perm") then
		local skinLib = modItemUnlockablesLibrary:Find(itemId);
		if skinLib then
			local skinNames = {};
			table.insert(skinNames, `{skinLib.Name} {itemLib.TargetName}`);

			if skinLib.BundleList then
				for k, bundleSkinLib in pairs(skinLib.BundleList) do
					table.insert(skinNames, `{bundleSkinLib.Name} {itemLib.TargetName}`);
				end
			end

			table.insert(itemDescStrBuilder, {Text=`Unlocks: {colorStringText("\n    - "..table.concat(skinNames, "\n    - "))}`; Priority=110; Format="h3";});
		else
			skinLib = modSkinsLibrary.GetByName(itemLib.SkinPerm);

			if skinLib then
				table.insert(itemDescStrBuilder, {Text=`Unlocks: {colorStringText(`{skinLib.Name} {itemLib.TargetName}`)}`; Priority=110; Format="h3";});
			end
		end
	end
	
	if storageItem then
		local isCustomName = storageItem.CustomName;
		if isCustomName then
			itemName = storageItem.DisplayName or itemName;
		end
		
		local itemValues = storageItem.Values or {};
		
		if itemValues.Color then
			itemColor = Color3.fromHex(itemValues.Color);
		end

		if isCustomName then
			table.insert(itemDescStrBuilder, {Text=`Name: {colorStringText(itemLib.Name)}`; Priority=-10; Format="h3";});
		end
		if itemValues.PickUpItemId then
			itemName = "Place "..itemValues.PickUpItemId or "unknown";
		end
		

		if storageItem.Vanity then
			local vanityItem = modData.GetItemById(storageItem.Vanity);
			if vanityItem then
				local vanityItemLib = modItemsLibrary:Find(vanityItem.ItemId);
				table.insert(itemDescStrBuilder, {Text=`Vanity: {colorStringText(vanityItemLib.Name)}`; Priority=120; Format="h3";});
			end
		end
		
		if itemValues.ActiveSkin then
			local permType = nil;
			local permLib = modItemUnlockablesLibrary:Find(itemValues.ActiveSkin);
			local colorSuffix = modStrings.getHexSuffix(itemValues.ActiveSkin);

			if permLib then
				permType = "Clothing";

				local skinItemLib = modItemsLibrary:Find(permLib.Id);
				if skinItemLib then
					itemLibIcon = skinItemLib.Icon;
				end

			elseif modItemSkinsLibrary:Find(itemValues.ActiveSkin) then
				permLib = modItemSkinsLibrary:Find(itemValues.ActiveSkin);
				if permLib then
					permType = "Tool";
				end

			else
				permLib = modSkinsLibrary.Get(itemValues.ActiveSkin);
				if permLib then
					permType = "Tool";
				end
			end
			
			if permType ~= nil then
				itemName = string.gsub(itemName, permLib.Name, "");
				itemName = '<font color="rgb(136, 105, 191)">'..permLib.Name..'</font> '..itemName;
				table.insert(itemDescStrBuilder, {Text=`Skin-Permanent: {colorStringText(permLib.Name)}`; Priority=130; Format="h3";});
			end
			
		end

		if itemValues.Skins then
			for a=1, #itemValues.Skins do
				itemValues.Skins[a] = tostring(itemValues.Skins[a]);
			end
			table.sort(itemValues.Skins);

			local skinNames = {};
			for a=1, #itemValues.Skins do
				local skinId = itemValues.Skins[a];
				local skinName = nil;

				local skinLib = modItemUnlockablesLibrary:Find(skinId);
				if skinLib then
					skinName = skinLib.Name;
					if skinLib.BundleList then
						for k, bundleSkinLib in pairs(skinLib.BundleList) do
							skinName = skinName..` & {bundleSkinLib.Name}`;
						end
					end

				elseif modItemSkinsLibrary:Find(skinId) then
					skinLib = modItemSkinsLibrary:Find(skinId);
					if skinLib then
						skinName = skinLib.Name;
					end
				else
					skinLib = modSkinsLibrary.Get(skinId);
					if skinLib then
						skinName = skinLib.Name;
					end
					
				end

				if skinName then
					local skinNameStr = `\n    - {skinName}`;
					if table.find(skinNames, skinNameStr) == nil then
						table.insert(skinNames, skinNameStr);
					end
				end
			end

			table.insert(itemDescStrBuilder, {Text=`Skins: {modRichFormatter.RichFontSize(colorStringText(table.concat(skinNames)), 10)}`; Priority=140; Format="h3";});
		end
		
		-- if itemValues.Tweak and itemValues.TweakValues then
		-- 	local tweakValues = itemValues.TweakValues;

		-- 	local random = Random.new(itemValues.Tweak);
						
		-- 	local modToolTweaks = shared.require(game.ReplicatedStorage.Library.ToolTweaks);
		-- 	local titlesList = modToolTweaks.TierTitles[#tweakValues+1];
		-- 	local title = titlesList[random:NextInteger(1, #titlesList)];
			
		-- 	if title then
		-- 		itemName = '<font face="ArialBold" color="rgb(255,230,51)">'.. title ..'</font> '..itemName;
		-- 		itemDesc = itemDesc..h3O.."\nTrait: "..h3C.. title;
		-- 	end
		-- end
		
		if itemValues.SkinWearId then
			local skinWearLib = modItemSkinWear.LoadFloat(itemId, itemValues.SkinWearId);

			if skinWearLib.Title then
				local titleString = modItemSkinWear.Titles[skinWearLib.Title];
				
				table.insert(itemDescStrBuilder, {Text=`Condition: {colorStringText(titleString)} ({colorNumberText(math.round(skinWearLib.Float*10000)/10000)})`; Priority=150; Format="h3";});

				-- if itemValues.TimesPolished then
				-- 	itemDesc = itemDesc.." Polished: "..colorNumberText(itemValues.TimesPolished);
				-- end
			end
		end

		if itemValues.Power then
			table.insert(itemDescStrBuilder, {Text=`Battery: {colorNumberText(string.format("%.2f", itemValues.Power).."%")}`; Priority=160; Format="h3";});
		end
		if itemValues.Fuel then
			table.insert(itemDescStrBuilder, {Text=`Fuel: {colorNumberText(itemValues.Fuel.."%")}`; Priority=170; Format="h3";});
		end
		if itemValues.Uses then
			table.insert(itemDescStrBuilder, {Text=`Uses: {colorNumberText(itemValues.Uses)} left`; Priority=180; Format="h3";});
		end
		if itemValues.Unlocked then
			local unlockedList = {};
			for k, v in pairs(itemValues.Unlocked) do
				if v ~= nil and v ~= false then
					table.insert(unlockedList, colorStringText(k));
				end
			end
			table.insert(itemDescStrBuilder, {Text=`Unlocked: {table.concat(unlockedList, ", ")}`; Priority=190; Format="h3";});
		end
		
		if itemValues.L then
			table.insert(itemDescStrBuilder, {Text=`Level: {colorNumberText(itemValues.L)}`; Priority=200; Format="h3";});
		end
		if itemValues.CardGameStats then
			table.insert(itemDescStrBuilder, {Text=`Stats: {colorNumberText(itemValues.CardGameStats)}`; Priority=210; Format="h3";});
		end
		if itemValues.WantedNpc then
			local modNpcProfileLibrary = shared.require(game.ReplicatedStorage.Library.NpcProfileLibrary);
			local npcLib = modNpcProfileLibrary:Find(itemValues.WantedNpc);
			itemName = '<font face="ArialBold" color="#'.. modNpcProfileLibrary.ClassColors[npcLib.Class]:ToHex() ..'">'.. itemValues.WantedNpc ..'</font> Wanted Poster';
			table.insert(itemDescStrBuilder, {Text=`Wanted: {itemValues.WantedNpc}`; Priority=220; Format="h3";});
		end
		if itemValues.Seed and itemValues.Seed ~= 0 then
			itemName = itemName.." <font size='12'>#"..itemValues.Seed.."</font>";
			table.insert(itemDescStrBuilder, {Text=`Seed: {colorNumberText(itemValues.Seed)}`; Priority=230; Format="h3";});
		end
		
		if itemValues.Color then
			table.insert(itemDescStrBuilder, {Text=`Color: <font color="#{itemValues.Color}"> #{itemValues.Color}</font>`; Priority=240; Format="h3";});
		end

		if itemValues.DescExtend then
			table.insert(itemDescStrBuilder, {Text=itemValues.DescExtend; Priority=250;});
		end
		
		if itemId == "portableautoturret" then
			local storageId = "portableautoturret";
			local patWeaponStorageItem = modData.FindIndexFromStorage(storageId, 1);
			local patWeaponValues = patWeaponStorageItem and patWeaponStorageItem.Values or {};
			if patWeaponStorageItem then
				table.insert(itemDescStrBuilder, {Text=`Weapon: {colorStringText(patWeaponStorageItem.ItemId)}`; Priority=260; Format="h3";});
				table.insert(itemDescStrBuilder, {Text=`Ammo: {colorNumberText((patWeaponValues.A or "Full").."/"..(patWeaponValues.MA or "Full"))}`; Priority=270; Format="h3";});
			else
				table.insert(itemDescStrBuilder, {Text=`Weapon: {colorStringText("none")}`; Priority=260; Format="h3";});
			end
			
			local patBatteryStorageItem = modData.FindIndexFromStorage(itemId, 2);
			local patBatteryValues = patBatteryStorageItem and patBatteryStorageItem.Values or {};
			if patBatteryStorageItem then
				table.insert(itemDescStrBuilder, {Text=`Battery: {colorNumberText(patBatteryValues.Power and string.format("%.2f", patBatteryValues.Power).."%" or "0%")}`; Priority=280; Format="h3";});
			else
				table.insert(itemDescStrBuilder, {Text=`Battery: {colorStringText("none")}`; Priority=280; Format="h3";});
			end
			
			local turretConfig = itemLib.GetTurretConfigs();
			local configToStr = {};
			if itemValues.Config then
				for k, v in pairs(itemValues.Config) do
					local configInfo = turretConfig[k];
					if configInfo == nil or configInfo.HideTooltip then continue end;
					if k == "Hitlist" then continue end;
					
					local value = colorStringText(configInfo.Options[v]);
					
					table.insert(configToStr, "\n    - <b>"..k..":</b> "..value);
				end
			end
			table.insert(itemDescStrBuilder, {Text=`Configurations: {((#configToStr > 0) and table.concat(configToStr) or colorStringText("default"))}`; Priority=290; Format="h3";});
		end
		
		if modData.Storages[storageItem.ID] then
			if itemLib.Type == modItemsLibrary.Types.Tool or itemLib.Type == modItemsLibrary.Types.Clothing then
				local attachedNames = {};
				
				for id, item in pairs(modData.Storages[storageItem.ID].Container) do
					local attachedItemLib = modItemsLibrary:Find(item.ItemId);
					if attachedItemLib then
						table.insert(attachedNames, colorStringText(attachedItemLib.Name));
					else
						Debugger:Log("Missing item lib for description (",item.ItemId,")");
					end
				end
				if #attachedNames > 0 then
					table.insert(itemDescStrBuilder, {Text=`Attached: {table.concat(attachedNames, ", ")}`; Priority=300; Format="h3";});
				end
			end
		end
		

		local equipmentClass: EquipmentClass? = wieldComp:GetEquipmentClass(storageItem.ID);
		if equipmentClass then
			local ecConfigurations = equipmentClass.Configurations;
			local ecProperties = equipmentClass.Properties;

			if ecConfigurations.Warmth then
				table.insert(itemDescStrBuilder, {Text=`Warmth: {colorNumberText(`{ecConfigurations.Warmth}°C`)}`; Priority=310; Format="h3";});
			end
			if ecConfigurations.FlinchProtection then
				table.insert(itemDescStrBuilder, {Text=`Flinch Protection: {colorNumberText(`{string.format("%.1f",ecConfigurations.FlinchProtection*100)}%`)}`; Priority=320; Format="h3";});
			end
			if ecConfigurations.Slaughterfest then
				table.insert(itemDescStrBuilder, {Text=`Slaughterfest: {colorStringText("Wearing this into slaughterfest will yield 10% more candies when killing players!")}`; Priority=330; Format="h3";});
			end
			if equipmentClass.Class == "Gun" then
				table.insert(itemDescStrBuilder, {Text=`Ammo: {colorNumberText((itemValues.A or "Full").."/"..(itemValues.MA or "Full"))}`; Priority=340; Format="h3";});
			end

			if itemId == "ammopouch" then
				local ammoPouchData = modData:GetEvent("AmmoPouchData");
				local charges = ammoPouchData and ammoPouchData.Charges or ecConfigurations.RefillCharge;
				table.insert(itemDescStrBuilder, {Text=`Charges: {charges}/{ecConfigurations.RefillCharge}`; Priority=350; Format="h3";});
			end
		end
		

		if itemLib.Type == modItemsLibrary.Types.Mod and modItemModsLibrary then
			local modLib = modItemModsLibrary.Get(itemId);
			
			for _, obj in pairs(modUpgradesFrame:GetChildren()) do
				if obj:IsA("GuiObject") then
					obj:Destroy();
				end
			end
			
			for a=1, #modLib.Upgrades do
				local upgradeInfo = modLib.Upgrades[a];
				local upgradeLvl = (itemValues[upgradeInfo.DataTag] or 0);
				local maxLvl = modLib.Upgrades[a].MaxLevel;
				
				local upgradeValue;
				if upgradeInfo.Scaling == modItemModsLibrary.ScalingStyle.NaturalCurve then
					upgradeValue = modItemModsLibrary.NaturalInterpolate(upgradeInfo.BaseValue, upgradeInfo.MaxValue, upgradeLvl, maxLvl, upgradeInfo.Rate);
				elseif upgradeInfo.Scaling == modItemModsLibrary.ScalingStyle.Linear then
					upgradeValue = modItemModsLibrary.Linear(upgradeInfo.BaseValue, upgradeInfo.MaxValue, upgradeLvl, maxLvl);
				end
				local replaceValue;
				if upgradeInfo.ValueType == "Normal" then
					replaceValue = math.floor(upgradeValue);
				else
					replaceValue = math.floor(upgradeValue*10000)/100;
				end
				for i=1, #itemDescStrBuilder do
					local entry = itemDescStrBuilder[i];
					entry.Text = entry.Text:gsub("$"..upgradeInfo.Name, replaceValue);
				end
				
				
				local upgradesLayout = modUpgradesFrame.UIListLayout;
				local newUpgradeLabel = upgradesLayout.upgradeLabel:Clone();
				newUpgradeLabel.LayoutOrder = a*2;
				newUpgradeLabel.Text = upgradeInfo.Name..(" ($lvl/$maxlvl)"):gsub("$lvl", tostring(math.min(upgradeLvl,maxLvl))):gsub("$maxlvl", maxLvl);
				newUpgradeLabel.Parent = modUpgradesFrame;
				local newLevelList = upgradesLayout.UpgradeLevelList:Clone();
				newLevelList.LayoutOrder = a*2+1;
				for a=1, upgradeLvl do
					local newLevel = upgradesLayout.LevelSlot:Clone();
					newLevel.Parent = newLevelList;
				end
				if upgradeLvl < maxLvl then
					local newLevel = upgradesLayout.EmptyLevelSlot:Clone();
					newLevel.Parent = newLevelList;
				end
				newLevelList.Parent = modUpgradesFrame;
				
			end
			frameHeight = frameHeight + modUpgradesFrame.UIListLayout.AbsoluteContentSize.Y;
			modUpgradesFrame.Visible = true;
		end
		
		local appearanceData = {};

		if itemValues.Colors then
			local names = {};
			for partName, colorId in pairs(itemValues.Colors) do
				local lib = modColorsLibrary.Get(colorId);
				if lib then
					local packName = colorStringText(lib.Pack..":"..lib.Name);
					if table.find(names, packName) == nil then
						table.insert(names, packName);
					end
				end
			end
			table.insert(appearanceData, "      Colors: "..table.concat(names, ", "));
		end
		if itemValues.Textures then
			local names = {};
			
			for partName, textureId in pairs(itemValues.Textures) do
				if itemValues.ActiveSkin and textureId == itemValues.ActiveSkin then continue end;
				local lib = modSkinsLibrary.Get(textureId);
				if lib then
					local packName = colorStringText(lib.Pack..":"..lib.Name);
					if table.find(names, packName) == nil then
						table.insert(names, packName);
					end
				end
			end
			
			if #names > 0 then
				table.insert(appearanceData, "      Textures: "..table.concat(names, ", "));
				
			end
		end
		if #appearanceData > 0 then
			table.insert(itemDescStrBuilder, {Text="Appearance:"; Priority=360; Format="h3";});
			table.insert(itemDescStrBuilder, {Text=table.concat(appearanceData, "\n"); Priority=361;});
		end
		
		if itemValues.Expire and itemValues.ExpireLength then
			local timeLeft = itemValues.Expire - serverUnixTime;
			table.insert(itemDescStrBuilder, {Text=`Expires: {modSyncTime.ToString(timeLeft)}`; Priority=370; Format="h3";});
		end
	end;
	
	if itemLib.CollectionRewardId then
		local rewardsLib = modRewardsLibrary:Find(itemLib.CollectionRewardId);
		if rewardsLib then
			local rewardCollectionList = {};
			for a=1, #rewardsLib.Rewards do
				local rewardInfo = rewardsLib.Rewards[a];

				local rItemLib = modItemsLibrary:Find(rewardInfo.ItemId);
				if rItemLib == nil then continue end;
				
				local rItemName = rItemLib.Name:gsub(" Skin", "");
				local tierColor = modItemsLibrary.TierColors[rewardInfo.Tier or 1];
				table.insert(rewardCollectionList, `<font color="#{tierColor:ToHex()}">  {rItemLib.Id == itemId and "•  " or "   "}{rItemName}</font>`);
			end
			table.insert(itemDescStrBuilder, {Text="Reward Collection:"; Priority=380; Format="h3";});
			table.insert(itemDescStrBuilder, {Text=table.concat(rewardCollectionList, "\n"); Priority=381;});
		end
	end

	if itemLib.Type ~= modItemsLibrary.Types.Mod then
		if modUpgradesFrame then
			for _, obj in pairs(modUpgradesFrame:GetChildren()) do
				if obj:IsA("GuiObject") then
					obj:Destroy();
				end
			end
			modUpgradesFrame.Visible = false;
		end
	end

	local rewardsList = modRewardsLibrary:Find(itemId);
	if rewardsList and rewardsList.Rewards and rewardsList.Hidden ~= true then
		local rewardLines = {};

		local groups = modDropRateCalculator.Calculate(rewardsList, {HardMode=true});
		
		local multiSlot = #groups > 1;
		for a=1, #groups do
			
			local chance = 0;
			
			for b=1, #groups[a] do
				local rewardInfo = groups[a][b];
				chance = chance + rewardInfo.Chance;
				
				if rewardInfo.ItemId or rewardInfo.Type then
					local lib = modItemsLibrary:Find(rewardInfo.ItemId or rewardInfo.Type);
					if lib then
						local oddsProb = rewardInfo.Chance/groups[a].TotalChance;
						
						local line = (multiSlot and "["..a.."]  " or "•  ");
						line = line..((rewardInfo.Weekday and "("..rewardInfo.Weekday..") " or "")..(lib.Name)..": ".. math.ceil(oddsProb *1000)/10 .."%");
						table.insert(rewardLines, line);
					end
				end
			end
			if chance <= groups[a].TotalChance then
				local line = (multiSlot and "["..a.."]  " or "•  ");
				line = line..("Nothing: ".. math.ceil(( (groups[a].TotalChance-chance) /groups[a].TotalChance)*1000)/10 .."%");
				table.insert(rewardLines, line);
			end
		end
			
		table.insert(itemDescStrBuilder, {Text="Rewards:"; Priority=390; Format="h3";});
		table.insert(itemDescStrBuilder, {Text=colorStringText(table.concat(rewardLines, "\n")); Priority=391;});
	end
	
	nameTag.Text = itemName;
	if itemLib.NameColor then
		nameTag.TextColor3 = itemLib.NameColor;
	else
		nameTag.TextColor3 = Color3.fromRGB(255, 255, 255);
	end
	
	itemIcon.Image = itemLibIcon;
	itemIcon.ImageColor3 = itemColor;
	
	quantityLabel.Text = storageItem and storageItem.Quantity > 1 and "x"..storageItem.Quantity or "";
	
	typeIcon.Image =  modItemsLibrary.TypeIcons[itemLib.Type] or "";
	
	local itemDesc = modItemInterface.buildDescString(itemDescStrBuilder);
	descLabel.Text = itemDesc;
	
	local textbounds = TextService:GetTextSize(itemDesc,
		descLabel.TextSize,
		descLabel.Font,
		Vector2.new(300, 1000));
	
	self.Frame.Size = UDim2.new(0, 340, 0, frameHeight+textbounds.Y + 125);
end


return modItemInterface;