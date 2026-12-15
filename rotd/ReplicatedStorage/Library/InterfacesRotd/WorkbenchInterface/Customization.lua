local Debugger = require(game.ReplicatedStorage.Library.Debugger).new(script);
--==
local UserInputService = game:GetService("UserInputService");

local localPlayer = game.Players.LocalPlayer;

local modRemotesManager = shared.require(game.ReplicatedStorage.Library.RemotesManager);
local modGarbageHandler = shared.require(game.ReplicatedStorage.Library.GarbageHandler);
local modCustomizationData = shared.require(game.ReplicatedStorage.Library.CustomizationData);
local modColorsLibrary = shared.require(game.ReplicatedStorage.Library.ColorsLibrary);
local modItemSkinsLibrary = shared.require(game.ReplicatedStorage.Library.ItemSkinsLibrary)
local modItemSkinWear = shared.require(game.ReplicatedStorage.Library.ItemSkinWear);
local modItemUnlockablesLibrary = shared.require(game.ReplicatedStorage.Library.ItemUnlockablesLibrary);
local modItemLibrary = shared.require(game.ReplicatedStorage.Library.ItemsLibrary);
local modClientGuis = shared.require(game.ReplicatedStorage.PlayerScripts.ClientGuis);

local modDropdownList = shared.require(game.ReplicatedStorage.Library.UI.DropdownList);
local modComponents = shared.require(game.ReplicatedStorage.Library.UI.Components);
local modColorPicker = shared.require(game.ReplicatedStorage.Library.UI.ColorPicker);
local modStrings = shared.require(game.ReplicatedStorage.Library.Util.Strings);

local WorkbenchClass = {};
--==

function WorkbenchClass.init(interface: InterfaceInstance, workbenchWindow: InterfaceWindow)
	local modData = shared.require(localPlayer:WaitForChild("DataModule"));

	local remoteCustomizationData = modRemotesManager:Get("CustomizationData") :: RemoteFunction;

	local templateMainFrame = script.Parent:WaitForChild("CustomizationMain");
	local templateDropDownLabel = script.Parent:WaitForChild("DropDownLabel");
	local templateColorOption = game.ReplicatedStorage.Library.UI.ColorPicker.ColorOption;
	local templateTitledSkin = script.Parent:WaitForChild("TitledSkinButton");

	local garbage = modGarbageHandler.new();
	local firstSync = false;

	local copyCache = nil;

	local inspectWindow: InterfaceWindow = interface:GetWindow("ItemInspect");

	local binds = workbenchWindow.Binds;
	function WorkbenchClass.new(itemId, _, storageItem)
		local isDevBranch = shared.gameConfig.BranchName == "Dev";
		if firstSync == false then
			firstSync = true;

			modData:RequestData("ColorPacks");
			modData:RequestData("SkinsPacks");
			modData:GetFlag("CustomColors", true);
		end

		local siid = storageItem.ID;
		
		local listMenu = binds.List.create();
		listMenu.Menu.Name = "customize";
		listMenu:SetEnableSearchBar(false);

		local scrollFrame = listMenu.Menu.scrollList;
		local itemViewport = inspectWindow.Binds.ItemViewport;

		if itemViewport.PartDataList == nil then
			local expectedSiid = storageItem.ID;
			local timeout = tick() + 5;
			while itemViewport.PartDataList == nil and tick() < timeout do
				if itemViewport.OnDisplayID ~= expectedSiid then
					return;
				end
				task.wait();
			end
			if itemViewport.PartDataList == nil then
				Debugger:StudioWarn("Selected ("..itemId..") not customizable.");
				return;
			end
		end

		local customPlansCache = {};

		local baseCustomPlan = modCustomizationData.newCustomizationPlan();
		customPlansCache["[All]"] = baseCustomPlan;

		modCustomizationData.ClientLoadCustomizations(storageItem, itemViewport.PartDataList, customPlansCache);

		-- Clothing mode detection
		local isClothing = false;
		local isCustomizableAccessory = false;
		for a=1, #itemViewport.PartDataList do
			local partData = itemViewport.PartDataList[a];
			if partData.PartIsAccessory then
				isClothing = true;
				if partData.Customizable then
					isCustomizableAccessory = true;
				end
			end
		end

		local activeSkinId = storageItem.Values.ActiveSkin;
		local refreshConfigActive;
		local function getActiveUnlockableLib()
			local currentSkinId = storageItem.Values.ActiveSkin;
			return currentSkinId and modItemUnlockablesLibrary:Find(currentSkinId) or nil;
		end

		local customizableUnlockableLib = modItemUnlockablesLibrary:Find(activeSkinId or itemId);
		local showCustomizableSkinTint = customizableUnlockableLib ~= nil and customizableUnlockableLib.Tintable == true;
		local showCustomizableEmissiveTint = customizableUnlockableLib ~= nil and customizableUnlockableLib.EmissiveTint == true;

		-- MARK: generateSerialized()
		local function generateSerialized()
			local partDataGroups = {};
			local modifiedCustomPlans = {};

			modifiedCustomPlans["[All]"]=baseCustomPlan;

			if itemViewport.PartDataList then
				for a=1, #itemViewport.PartDataList do
					local partData = itemViewport.PartDataList[a];
		
					local groupCustomPlan = customPlansCache[partData.Group];
					if groupCustomPlan and groupCustomPlan:IsEdited() then
						modifiedCustomPlans[partData.Group] = groupCustomPlan;
					end
		
					local partCustomPlan = customPlansCache[partData.Key];
					if partCustomPlan and partCustomPlan:IsEdited() then
						modifiedCustomPlans[partData.Key] = partCustomPlan;
					end
		
					if partData.Group ~= partData.PredefinedGroup then
						if partDataGroups[partData.Group] == nil then
							partDataGroups[partData.Group] = {};
						end
						table.insert(partDataGroups[partData.Group], partData.Key);
					end
				end
				for k, v in pairs(partDataGroups) do
					if #v <= 0 then
						partDataGroups[k] = nil;
					end
				end
			end

			return modCustomizationData.Serialize(modifiedCustomPlans, partDataGroups);
		end

		-- MARK: saveCustomizations()
		local function saveCustomizations()
			local serialized = generateSerialized();
			Debugger:Print(`Save customizations (`,storageItem.ID,"):", isDevBranch and serialized or "");

			local _rPacket = remoteCustomizationData:InvokeServer("savecustomizations", {
				Siid=storageItem.ID;
				Serialized=serialized;
			});

		end

		-- MARK: GetCustomPlan
		local GetCustomPlanEnum = {
			Part=1;
			Group=2;
		}

		local function getCustomPlan(planType, planKey, newIfNil)
			local customPlan = customPlansCache[planKey];

			if customPlan == nil and newIfNil == true then
				customPlan = modCustomizationData.newCustomizationPlan();
				customPlan.BaseSkin = modCustomizationData.GetBaseSkinFromActiveId(itemId, storageItem.Values.ActiveSkin);

				if planType == GetCustomPlanEnum.Group then
					customPlan.Group = planKey;
					customPlan.PositionOffset = nil;

				elseif planType == GetCustomPlanEnum.Part then
					
				end

				customPlansCache[planKey] = customPlan;
			end

			return customPlan;
		end
		
		-- listMenu:Refresh();
		function listMenu:Refresh()
			for _, obj in pairs(scrollFrame:GetChildren()) do
				if obj:IsA("GuiObject") then
					obj:Destroy();
				end
			end

			local itemWear, _itemWearTitle = 0, "";

			if storageItem.Values.SkinWearId then
				local skinWearLib = modItemSkinWear.LoadFloat(itemId, storageItem.Values.SkinWearId);

				if skinWearLib.Title then
					_itemWearTitle = modItemSkinWear.Titles[skinWearLib.Title];
				end

				itemWear = math.round(skinWearLib.Float*10000)/10000;
			end

			local groupPartList = {};
			local groupsList = {};

			do -- load list of modelParts and part list
				if itemViewport.PartDataList then
					for a=1, #itemViewport.PartDataList do
						local partData = itemViewport.PartDataList[a];
				
						if partData.PredefinedGroup and table.find(groupsList, partData.PredefinedGroup) == nil then
							table.insert(groupsList, partData.PredefinedGroup);
						end
				
						if partData.Group and table.find(groupsList, partData.Group) == nil then
							table.insert(groupsList, partData.Group);
						end

						table.insert(groupPartList, partData.Key);
					end
				end
				table.sort(groupPartList);
				table.sort(groupsList);
				table.insert(groupsList, 1, "[All]");
			
				for a=1, #groupsList do
					table.insert(groupPartList, a, groupsList[a]);
				end
			end

			local activeGroupName = nil;
			local activePartSelection = nil;

			local newDropDownList = modDropdownList.new();
			local dropDownFrame: Frame = newDropDownList.Frame;
			dropDownFrame.Size = UDim2.new(1, 0, 1, 0);
			garbage:Tag(dropDownFrame);
			newDropDownList.Frame.Parent = scrollFrame;
		
			newDropDownList.Frame:GetPropertyChangedSignal("Visible"):Connect(function()
				if newDropDownList.Frame.Visible then 
					newDropDownList.ScrollFrame.CanvasPosition = Vector2.zero;
					return 
				end;
			end)

			local mainFrame = templateMainFrame:Clone();
			garbage:Tag(mainFrame);
			mainFrame.Parent = scrollFrame;
		
			local function toggleVisibility(frame)
				local exist = false;
				for _, obj in pairs(scrollFrame:GetChildren()) do
					if not obj:IsA("GuiObject") then continue end;
					obj.Visible = obj == frame;
					if obj.Visible then
						exist = true;
					end
				end
				if not exist then
					mainFrame.Visible = true;
				end
			end

			local selectTextbox: TextBox = mainFrame:WaitForChild("SelectTextbox");
			local saveGroupNameButton = mainFrame:WaitForChild("SaveButton") :: TextButton;
			local selectDropButton = mainFrame:WaitForChild("SelectDropButton") :: TextButton;

			local baseSkinFrame: Frame = mainFrame:WaitForChild("BaseSkins");

			local function setSkinColors(skinColors)
				local phantomValues = storageItem.PhantomValues;
				if phantomValues == nil then
					phantomValues = {};
					storageItem.PhantomValues = phantomValues;
				end
				phantomValues.SkinColors = skinColors;
			end

			local function getUnlockedSkins()
				local unlockedSkins = {};
				local skinColors = {};

				local function addUnlockedSkin(rawSkinId)
					local skinId = rawSkinId;
					local hexSuffix = modStrings.getHexSuffix(skinId);
					if hexSuffix then
						skinId = string.gsub(skinId, "%s*#%x+$", "");
						local hex = string.lower((string.gsub(hexSuffix, "^#", "")));
						if skinColors[skinId] == nil then
							skinColors[skinId] = {};
						end
						skinColors[skinId][hex] = true;
					end
					unlockedSkins[skinId] = true;
				end

				if isClothing then
					if storageItem.Values.Skins then
						for _, skinId in pairs(storageItem.Values.Skins) do
							addUnlockedSkin(skinId);
						end
					end

					if not isCustomizableAccessory then
						setSkinColors(skinColors);
						return unlockedSkins;
					end
				end

				if storageItem.Values.Skins then
					for _, oldSkinId in pairs(storageItem.Values.Skins) do
						local skinId = modItemSkinsLibrary.GetSkinIdFromOldId(oldSkinId);
						if skinId then
							unlockedSkins[skinId] = true;
						end
					end
				end
				if modData.Profile.SkinsPacks then
					for skinId, _ in pairs(modData.Profile.SkinsPacks) do
						if modItemSkinsLibrary:Find(skinId) then
							unlockedSkins[skinId] = true;
						end

						local skinLib = modItemSkinsLibrary:GetItemSkinPackList(skinId);
						if skinLib then
							unlockedSkins[skinLib.Id] = true;
						end

						local oldSkinId = modItemSkinsLibrary.GetSkinIdFromOldId(skinId);
						if oldSkinId then
							unlockedSkins[oldSkinId] = true;
						end
					end
				end

				setSkinColors(skinColors);
				return unlockedSkins;
			end

			local breakDownFrame: Frame = mainFrame:WaitForChild("BreakdownPanel");
			local breakdownLabel = breakDownFrame:WaitForChild("BreakdownLabel");
			local serialText = breakDownFrame:WaitForChild("serializeText");
			breakDownFrame:GetPropertyChangedSignal("Visible"):Connect(function()
				if not breakDownFrame.Visible then return end;
				local serialized = generateSerialized();
				serialText.Text = serialized;

				task.spawn(function()
					while breakDownFrame.Visible and self.Menu.Visible and localPlayer:IsAncestorOf(self.Menu) do
						task.wait();
						
						if itemViewport.PartDataList == nil then continue end;

						local partData = nil;
						for a=1, #itemViewport.PartDataList do
							if itemViewport.PartDataList[a].Part == itemViewport.CurrentHighlightPart then
								partData = itemViewport.PartDataList[a];
								break;
							end
						end
						if partData == nil then
							breakdownLabel.Text = "Mouse over a part to see breakdown.";
							continue;
						end;

						local partCustomPlan = customPlansCache[partData.Key];
						local groupCustomPlan = partData.Group and customPlansCache[partData.Group] or nil;

						local bdStr = "";

						bdStr = bdStr..`<b>Part:</b> {partData.Key}\n\n`;
			
						-- Color;
						local colorHex, colorDetails;
						if partCustomPlan and partCustomPlan.Color then
							colorHex = partCustomPlan.Color:ToHex();
							colorDetails = "Part Color";

						elseif groupCustomPlan and groupCustomPlan.Color then
							colorHex = groupCustomPlan.Color:ToHex();
							colorDetails = `{partData.Group} Color`;

						elseif baseCustomPlan.Color then
							colorHex = baseCustomPlan.Color:ToHex();
							colorDetails = `[All] Color`;

						end
						if colorHex and colorDetails then
							bdStr = bdStr..`<b>Color:</b> <font color="#{colorHex}">#{colorHex}</font> ({colorDetails})\n`;
						elseif baseCustomPlan.BaseSkin then
							bdStr = bdStr..`<b>Color:</b> {baseCustomPlan.BaseSkin} (Skin Colors)\n`;
						else
							bdStr = bdStr..`<b>Color:</b> Unset\n`;
						end
			

						-- Skins;
						local skinName, skinDetail;
						if partCustomPlan and partCustomPlan.Skin then
							skinName = partCustomPlan.Skin;
							skinDetail = "Part Pattern";

						elseif groupCustomPlan and groupCustomPlan.Skin then
							skinName = groupCustomPlan.Skin;
							skinDetail = `{partData.Group} Pattern`;

						elseif baseCustomPlan.Skin then
							skinName = baseCustomPlan.Skin;
							skinDetail = `[All] Pattern`;

						end
						if skinName and skinDetail then
							bdStr = bdStr..`<b>Pattern:</b> {skinName} ({skinDetail})\n`;
						else
							bdStr = bdStr..`<b>Pattern:</b> Unset\n`;
						end


						-- Transparency;
						local transparencyVal, transparencyDetail;
						if partCustomPlan and partCustomPlan.Transparency then
							transparencyVal = partCustomPlan.Transparency;
							transparencyDetail = "Part Transparency";

						elseif groupCustomPlan and groupCustomPlan.Transparency then
							transparencyVal = groupCustomPlan.Transparency;
							transparencyDetail = `{partData.Group} Transparency`;

						elseif baseCustomPlan.Transparency then
							transparencyVal = baseCustomPlan.Transparency;
							transparencyDetail = `[All] Transparency`;

						end
						if transparencyVal and transparencyDetail then
							bdStr = bdStr..`<b>Transparency:</b> {transparencyVal} ({transparencyDetail})\n`;
						else
							bdStr = bdStr..`<b>Transparency:</b> Unset\n`;
						end


						-- PatternData.Color;
						local patColor, patColorDetail;
						if partCustomPlan and partCustomPlan.PatternData.Color then
							patColor = partCustomPlan.PatternData.Color:ToHex();
							patColorDetail = "Part Pattern Color";

						elseif groupCustomPlan and groupCustomPlan.PatternData.Color then
							patColor = groupCustomPlan.PatternData.Color:ToHex();
							patColorDetail = `{partData.Group} Pattern Color`;

						elseif baseCustomPlan.PatternData.Color then
							patColor = baseCustomPlan.PatternData.Color:ToHex();
							patColorDetail = `[All] Pattern Color`;
						end
						if patColor and patColorDetail then
							bdStr = bdStr..`<b>Pattern Color:</b> <font color="#{patColor}">#{patColor}</font> ({patColorDetail})\n`;
						else
							bdStr = bdStr..`<b>Pattern Color:</b> Unset\n`;
						end


						-- PatternData.Offset
						local patOffset, patOffsetDetail;
						if partCustomPlan and partCustomPlan.PatternData.Offset then
							patOffset = partCustomPlan.PatternData.Offset;
							patOffsetDetail = "Part Pattern Offset";

						elseif groupCustomPlan and groupCustomPlan.PatternData.Offset then
							patOffset = groupCustomPlan.PatternData.Offset;
							patOffsetDetail = `{partData.Group} Pattern Offset`;

						elseif baseCustomPlan.PatternData.Offset then
							patOffset = baseCustomPlan.PatternData.Offset;
							patOffsetDetail = `[All] Pattern Offset`;

						end
						if patOffset and patOffsetDetail then
							bdStr = bdStr..`<b>Pattern Offset:</b> x:{ math.round(patOffset.X*1000)/1000 } y:{ math.round(patOffset.Y*1000)/1000 } ({patOffsetDetail})\n`;
						else
							bdStr = bdStr..`<b>Pattern Offset:</b> Unset\n`;
						end


						-- PatternData.Scale
						local patScale, patScaleDetail;
						if partCustomPlan and partCustomPlan.PatternData.Scale then
							patScale = partCustomPlan.PatternData.Scale;
							patScaleDetail = "Part Pattern Scale";

						elseif groupCustomPlan and groupCustomPlan.PatternData.Scale then
							patScale = groupCustomPlan.PatternData.Scale;
							patScaleDetail = `{partData.Group} Pattern Scale`;

						elseif baseCustomPlan.PatternData.Scale then
							patScale = baseCustomPlan.PatternData.Scale;
							patScaleDetail = `[All] Pattern Scale`;

						end
						if patScale and patScaleDetail then
							bdStr = bdStr..`<b>Pattern Scale:</b> x:{ math.round(patScale.X*1000)/1000 } y:{ math.round(patScale.Y*1000)/1000 } ({patScaleDetail})\n`;
						else
							bdStr = bdStr..`<b>Pattern Scale:</b> Unset\n`;
						end


						-- PatternData.Transparency
						local patAlpha, patAlphaDetail;
						if partCustomPlan and partCustomPlan.PatternData.Transparency then
							patAlpha = partCustomPlan.PatternData.Transparency;
							patAlphaDetail = "Part Pattern Alpha";

						elseif groupCustomPlan and groupCustomPlan.PatternData.Transparency then
							patAlpha = groupCustomPlan.PatternData.Transparency;
							patAlphaDetail = `{partData.Group} Pattern Alpha`;

						elseif baseCustomPlan.PatternData.Alpha then
							patAlpha = baseCustomPlan.PatternData.Alpha;
							patAlphaDetail = `[All] Pattern Alpha`;
		
						end
						if patAlpha and patAlphaDetail then
							bdStr = bdStr..`<b>Pattern Alpha:</b> {patAlpha} ({patAlphaDetail})\n`;
						else
							bdStr = bdStr..`<b>Pattern Alpha:</b> Unset\n`;
						end


						-- Material
						local matName, matDetail
						if partCustomPlan and partCustomPlan.Material then
							matName = partCustomPlan.Material;
							matDetail = "Part Material";

						elseif groupCustomPlan and groupCustomPlan.Material then
							matName = groupCustomPlan.Material;
							matDetail = `{partData.Group} Material`;

						elseif baseCustomPlan.Material then
							matName = baseCustomPlan.Material;
							matDetail = `[All] Material`;

						end
						if matName and matDetail then
							bdStr = bdStr..`<b>Material:</b> {matName} ({matDetail})\n`;
						else
							bdStr = bdStr..`<b>Material:</b> Unset\n`;
						end


						-- Reflectance
						local reflectanceVal, reflectanceDetail;
						if partCustomPlan and partCustomPlan.Reflectance then
							reflectanceVal = partCustomPlan.Reflectance;
							reflectanceDetail = "Part Reflectance";
						elseif groupCustomPlan and groupCustomPlan.Reflectance then
							reflectanceVal = groupCustomPlan.Reflectance;
							reflectanceDetail = `{partData.Group} Reflectance`;
						elseif baseCustomPlan.Reflectance then
							reflectanceVal = baseCustomPlan.Reflectance;
							reflectanceDetail = `[All] Reflectance`;
						end
						if reflectanceVal and reflectanceDetail then
							bdStr = bdStr..`<b>Reflectance:</b> {reflectanceVal} ({reflectanceDetail})\n`;
						else
							bdStr = bdStr..`<b>Reflectance:</b> Unset\n`;
						end

						bdStr = bdStr..`\n<b>Part Customizations:</b> <font size="9">(This values are independent per part.)</font>\n`;


						-- Offset Position;
						if partCustomPlan and partCustomPlan.PositionOffset then
							local pos = partCustomPlan.PositionOffset;
							bdStr = bdStr..`<b>Part Offset:</b> x:{math.round(pos.X*100)/100} y:{math.round(pos.Y*100)/100} z:{math.round(pos.Z*100)/100}\n`;
						else
							bdStr = bdStr..`<b>Part Offset:</b> Unset\n`;
						end


						-- Scale;
						if partCustomPlan and partCustomPlan.Scale then
							local scale = partCustomPlan.Scale;
							bdStr = bdStr..`<b>Part Scale:</b> x:{math.round(scale.X*100)/100} y:{math.round(scale.Y*100)/100} z:{math.round(scale.Z*100)/100}\n`;
						else
							bdStr = bdStr..`<b>Part Scale:</b> Unset\n`;
						end


						breakdownLabel.Text = bdStr;
					end
				end)
			end)

			-- MARK: Titled Skin List
			local rareSkinsList = {};
			local baseSkinList = modItemSkinsLibrary:GetItemSkinIdList(itemId);
			if baseSkinList and #baseSkinList > 0 then
				for a=1, #baseSkinList do
					table.insert(rareSkinsList, baseSkinList[a].Id);
				end
			end

			local unlockedSkins = getUnlockedSkins();
			if not isClothing then
				for index, skinInfo in pairs(modItemSkinsLibrary:GetIndexList()) do
					if skinInfo.Rare ~= true then continue end;
					-- Rare skins;
					if unlockedSkins[skinInfo.Id] == nil
					and (skinInfo.UnlockPack and unlockedSkins[skinInfo.UnlockPack] == nil) then
						continue
					end; --  not isDevBranch and
					table.insert(rareSkinsList, skinInfo.Id);
				end
			end

			local function refreshSkinPerm()
				local activeSkinId = storageItem.Values.ActiveSkin;
				local baseSkin = modCustomizationData.GetBaseSkinFromActiveId(itemId, activeSkinId);

				for _, customPlan in pairs(customPlansCache) do
					customPlan.BaseSkin = baseSkin;
				end
				baseCustomPlan.BaseSkin = baseSkin;

				for _, obj in pairs(baseSkinFrame:GetChildren()) do
					local skinId = obj:GetAttribute("SkinId")
					if skinId == nil then continue end;

					local selectedLabel = obj.SelectedLabel;

					local skinLib = modItemSkinsLibrary:Find(skinId);
					if skinLib == nil then 
						if skinId == "None" then
							selectedLabel.Visible = activeSkinId == nil;
						end

						continue;
					end;

					selectedLabel.Visible = activeSkinId == skinId or tostring(activeSkinId) == skinLib.OldId;
					
				end
			end
			
			if #rareSkinsList > 0 then
				table.insert(rareSkinsList, 1, "None");

				local newLabel = templateDropDownLabel:Clone();
				newLabel.TextLabel.Text = "Skin-Permanents";
				newLabel.Parent = baseSkinFrame;

				for a=1, #rareSkinsList do
					local skinId = rareSkinsList[a];
					local skinLib = modItemSkinsLibrary:Find(skinId);
					local isUnlocked = unlockedSkins[skinId] == true;

					local unlockButton = templateTitledSkin:Clone();
					local chargeLabel = unlockButton:WaitForChild("ChargesLabel");
					unlockButton.LayoutOrder = a;
					unlockButton:SetAttribute("SkinId", skinId);

					if skinLib and skinLib.UnlockPack and unlockedSkins[skinLib.UnlockPack] then
						isUnlocked = true;
						chargeLabel.Text = `∞`;
					end

					unlockButton.AutoButtonColor = isUnlocked;

					local function setBaseSkinClicked(force)
						if force then
							if not isDevBranch and localPlayer.UserId ~= 16170943 then return end;
						end
						interface:PlayButtonClick();

						local rPacket = remoteCustomizationData:InvokeServer("setbaseskin", {
							WorkbenchPart = binds.InteractPart;
							Siid = storageItem.ID;
							SkinId = skinId;
							Force = force;
						});

						if rPacket.Success then
							if skinId == "None" then
								storageItem.Values.ActiveSkin = nil;
							else
								storageItem.Values.ActiveSkin = skinId;
							end
							if rPacket.UnlockedSkins then
								storageItem.Values.Skins = rPacket.UnlockedSkins;
							end

							isCustomizableAccessory = modCustomizationData.IsCustomizableAccessory(storageItem.Values.ActiveSkin or itemId);

							refreshSkinPerm();

							modCustomizationData.ApplyCustomPlans(customPlansCache, itemViewport.PartDataList);
						end
					end
					unlockButton.MouseButton1Click:Connect(setBaseSkinClicked);
					unlockButton.MouseButton2Click:Connect(function()
						if isDevBranch or localPlayer.UserId == 16170943 then
							setBaseSkinClicked(true);
						end
					end)

					if skinId == "None" then
						local imgLabel = unlockButton:WaitForChild("TextureLabel");
						imgLabel.Image = "";
						local textLabel = unlockButton:WaitForChild("TitleLabel");
						textLabel.Text = "None";
						unlockButton.Parent = baseSkinFrame;

						continue;
					end

					if skinLib == nil then continue end;

					if skinLib.Rare and not isUnlocked and not isDevBranch then
						unlockButton.Visible = false;
					end

					local imgLabel = unlockButton:WaitForChild("TextureLabel");
					imgLabel.Image = skinLib.Icon;
					local textLabel = unlockButton:WaitForChild("TitleLabel");
					textLabel.Text = skinLib.Name;
					
					unlockButton.ImageColor3 = isUnlocked and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(100, 100, 100);
					imgLabel.ImageColor3 = isUnlocked and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(100, 100, 100);

					if skinLib.Type == modItemSkinsLibrary.SkinType.Texture then
						local variantLib = skinLib.Textures[itemId];
						imgLabel.Image = variantLib.Icon;
					end

					unlockButton.LayoutOrder = isUnlocked and unlockButton.LayoutOrder or 100+unlockButton.LayoutOrder;
					unlockButton.Parent = baseSkinFrame;

				end

				refreshSkinPerm();
			end

			if isClothing then
				local unlockableLib = modItemUnlockablesLibrary:Find(itemId);
				if unlockableLib then
					local itemUnlockables = modItemUnlockablesLibrary:ListByKeyValue("ItemId", itemId);
					if itemUnlockables then
						local newLabel = templateDropDownLabel:Clone();
						newLabel.TextLabel.Text = "Unlockables";
						newLabel.Parent = baseSkinFrame;

						local unlockableData = storageItem.Values.Skins or {};
						local unlockableIds = {};
						for _, skinId in pairs(unlockableData) do
							local baseSkinId = skinId;
							if modStrings.getHexSuffix(baseSkinId) then
								baseSkinId = string.gsub(baseSkinId, "%s*#%x+$", "");
							end
							unlockableIds[baseSkinId] = true;
						end
						local chargesData = modData.Profile and modData.Profile.ItemUnlockables[itemId] or {};
						local refreshButtonFuncs = {};
						for b=1, #itemUnlockables do
							local unlockItemLib = itemUnlockables[b];

							local isUnlocked = unlockableIds[unlockItemLib.Id];
							if unlockItemLib.Name == "Default" or unlockItemLib.Unlocked == true then
								isUnlocked = true;
							elseif typeof(unlockItemLib.Unlocked) == "string" and unlockableIds[unlockItemLib.Unlocked] then
								isUnlocked = true;
							end

							if unlockItemLib.Hidden ~= true or shared.gameConfig.BranchName == "Dev" or localPlayer.UserId == 16170943 then
								local unlockButton = templateTitledSkin:Clone();
								local txrLabel = unlockButton:WaitForChild("TextureLabel");
								local selectedLabel = unlockButton:WaitForChild("SelectedLabel");
								local titleLabel = unlockButton:WaitForChild("TitleLabel");
								local chargeLabel = unlockButton:WaitForChild("ChargesLabel");

								local unlockableIcon = unlockItemLib.Icon;
								local unlockableItemId = unlockItemLib.Id;
								local unlockableItemLib2 = modItemLibrary:Find(unlockableItemId);
								if unlockableItemLib2 then
									unlockableIcon = unlockableItemLib2.Icon;
								end

								local hasCharges = chargesData[unlockableItemId] ~= nil;
								if hasCharges then
									chargeLabel.Text = `∞`;
								end

								txrLabel.Image = unlockableIcon or "";
								titleLabel.Text = unlockItemLib.Name;
								unlockButton.LayoutOrder = unlockItemLib.Name == "Default" and 0 or unlockItemLib.LayoutOrder or 1;
								unlockButton.LayoutOrder = isUnlocked and unlockButton.LayoutOrder or unlockButton.LayoutOrder + 999;
								unlockButton.ImageColor3 = isUnlocked and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(100, 100, 100);
								txrLabel.ImageColor3 = isUnlocked and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(100, 100, 100);

								local function refresh()
									local activeSkinId = storageItem.Values.ActiveSkin;
									if activeSkinId and modStrings.getHexSuffix(activeSkinId) then
										activeSkinId = string.gsub(activeSkinId, "%s*#%x+$", "");
									end

									if activeSkinId == nil and unlockItemLib.Name == "Default" then
										selectedLabel.Visible = true;
									else
										selectedLabel.Visible = activeSkinId == unlockableItemId;
									end
								end
								table.insert(refreshButtonFuncs, refresh);
								refresh();

								unlockButton.MouseButton1Click:Connect(function()
									interface:PlayButtonClick();

									if isUnlocked == nil and hasCharges then
										-- MARK: Use infinite;
										local name = unlockableItemLib2 and unlockableItemLib2.Name or `{unlockItemLib.ItemId}:{unlockItemLib.Name}`;
										local icon = unlockableItemLib2 and unlockableItemLib2.Icon or unlockItemLib.Icon;

										modClientGuis.promptDialogBox({
											Title=`Apply {name} Skin?`;
											Desc=`You are about to apply {name} skin on {unlockableItemLib2.Name}?`;
											Icon=icon;
											Buttons={
												{
													Text="Apply";
													Style="Confirm";
													OnPrimaryClick=function(dialogWindow, textButton)
														local statusLabel = dialogWindow.Binds.StatusLabel;
														statusLabel.Text = "Applying<...>";
														remoteCustomizationData:InvokeServer("setbaseskin", {
															WorkbenchPart = binds.InteractPart;
															Siid = storageItem.ID;
															SkinId = unlockableItemId;
															ApplyCharge = true;
														});
														task.delay(0.5, function()
															listMenu:Refresh();
														end)
													end;
												};
												{
													Text="Cancel";
													Style="Cancel";
												};
											}
										});

										return;
									end

									if isUnlocked == nil then
										interface:ToggleWindow("GoldMenu", true, unlockableItemId);
										return;
									end

									local itemValues = storageItem.Values;
									local oldActiveId = itemValues.ActiveSkin;
									local setSkinId = unlockableItemId;

									local activeBaseSkinId = itemValues.ActiveSkin;
									if activeBaseSkinId and modStrings.getHexSuffix(activeBaseSkinId) then
										activeBaseSkinId = string.gsub(activeBaseSkinId, "%s*#%x+$", "");
									end
									if activeBaseSkinId == unlockableItemId then
										setSkinId = "None";
									end

									if setSkinId ~= "None" then
										local colorSkinIds = {};
										for _, skinId in pairs(itemValues.Skins or {}) do
											local skinIdStr = tostring(skinId);
											if skinIdStr:sub(1, #setSkinId + 1) == setSkinId.."#" then
												table.insert(colorSkinIds, skinIdStr);
											end
										end
										if #colorSkinIds > 0 then
											setSkinId = colorSkinIds[math.random(1, #colorSkinIds)];
										end
									end

									local rPacket = remoteCustomizationData:InvokeServer("setbaseskin", {
										WorkbenchPart = binds.InteractPart;
										Siid = storageItem.ID;
										SkinId = setSkinId;
									});

									if rPacket and rPacket.Success then
										if setSkinId == "None" then
											itemValues.ActiveSkin = nil;
										else
											itemValues.ActiveSkin = setSkinId;
										end
									end

									isCustomizableAccessory = modCustomizationData.IsCustomizableAccessory(itemValues.ActiveSkin or itemId);

									for a=1, 5, 0.1 do
										storageItem = modData.GetItemById(storageItem.ID);
										itemValues = storageItem.Values;
										if itemValues.ActiveSkin ~= oldActiveId then break; end;
										task.wait(0.1);
									end

									itemViewport:SetDisplay({
										ID = storageItem.ID;
										ItemId = itemId;
										Index = 1;
										Values = {
											ActiveSkin = itemValues.ActiveSkin;
										};
									});

									for c=1, #refreshButtonFuncs do
										if type(refreshButtonFuncs[c]) == "function" then
											refreshButtonFuncs[c]();
										end
									end

									refreshConfigActive();
								end)

								unlockButton.Parent = baseSkinFrame;
							end
						end
					end
				end
			end

			local hintLabel: TextLabel = mainFrame:WaitForChild("HintLabel");
			hintLabel.Text = not UserInputService.TouchEnabled and UserInputService.MouseEnabled and [[<b><font size="16">Customization Menu Guide</font></b>

		<b><font size="14">Edit:</font></b>
			- Click on the part on screen to select.
			- Shift + click to select multiple.
			- Use drop down menu to select parts by name / group.
			- Right click configuration options(e.g. Color, Skin, ..) to reset.
			- Right click a layer to delete layer or reset layer from the drop down menu.

		<b><font size="14">Layers:</font></b>
			Customizations are based on layers. A edit will overwrite the other based on it's layer. Layers are ordered by:

			- [All]		: Color = White
			- [Group]	: Color = Blue
			- Part		: Color = Green

			In this configuration, the final layer is Part with the color green, which will be the final color of the part.
			If the color of <b>Part</b> is empty, the next color is blue.

			Click Customization Layers to see edit breakdown based on the layers.

		<b><font size="14">Groups:</font></b>
			Groups are a group of parts that shares a layer. The [All] group is essentially the base layer which groups every part, any any changes will affect every part.
			
			To create groups:
				- Shift + click and select multiple and name the group.

		<b><font size="14">Notes:</font></b>
			- Setting a color will replace cetain skin permanents that does not have a transparent background.
			- Handle parts can not have a position offset.
			- Holding Shift while using sliders will reduce the change scale by a factor of 10.
			]] 
				or [[
			]]

			local guideButton = mainFrame:WaitForChild("GuideButton") :: TextButton;
			local layersButton = mainFrame:WaitForChild("LayersButton") :: TextButton;
			local editPanel = mainFrame:WaitForChild("EditPanel") :: Frame;
			local infoLabel: TextLabel = editPanel:WaitForChild("InfoLabel");
			local partLabel: TextLabel = editPanel:WaitForChild("PartList");

			local MenuPagesEnum = {
				Main=1;
				Edit=2;
				Guide=3;
				Layers=4;
			}
			local currentPage = MenuPagesEnum.Main;
			local function updatePage(setPage)
				if setPage then
					currentPage = setPage;
				end

				if currentPage == MenuPagesEnum.Edit then
					hintLabel.Visible = false;
					baseSkinFrame.Visible = false;
					editPanel.Visible = true;
					selectTextbox.Visible = true;
					guideButton.Visible = false;
					layersButton.Visible = false;
					breakDownFrame.Visible = false;

				elseif currentPage == MenuPagesEnum.Guide then
					hintLabel.Visible = true;
					baseSkinFrame.Visible = false;
					selectTextbox.Visible = false;
					breakDownFrame.Visible = false;

				elseif currentPage == MenuPagesEnum.Layers then
					hintLabel.Visible = false;
					baseSkinFrame.Visible = false;
					selectTextbox.Visible = false;
					breakDownFrame.Visible = true;

				else
					hintLabel.Visible = false;
					baseSkinFrame.Visible = true;
					breakDownFrame.Visible = false;
					editPanel.Visible = false;
					selectTextbox.Visible = false;
					guideButton.Visible = true;
					layersButton.Visible = true;

				end
			end

			guideButton.MouseButton1Click:Connect(function()
				if currentPage == MenuPagesEnum.Guide then
					updatePage(MenuPagesEnum.Main);
					return;
				end
				updatePage(MenuPagesEnum.Guide);
			end)
			layersButton.MouseButton1Click:Connect(function()
				if currentPage == MenuPagesEnum.Layers then
					updatePage(MenuPagesEnum.Main);
					return;
				end
				updatePage(MenuPagesEnum.Layers);
			end)

			-- MARK: function declarations;
			local newSelection;

			local markForSave = false;
			
			-- MARK: updateSerializeText
			local function updateSerializeText()
				local serializeTextBox = editPanel.serializeText;
				
				local activeCustomPlan;

				if activeGroupName then
					activeCustomPlan = getCustomPlan(GetCustomPlanEnum.Group, activeGroupName);

				elseif activePartSelection and #activePartSelection >0 then
					local partData = activePartSelection[1];
					activeCustomPlan = getCustomPlan(GetCustomPlanEnum.Part, partData.Key);
				end
				
				if activeCustomPlan then
					serializeTextBox.PlaceholderText = activeCustomPlan:Serialize();
				else
					serializeTextBox.PlaceholderText = "";
				end
			end

			-- MARK: UpdateCustomizations;
			local function updateCustomization(func, forceApplyPlans)
				
				local function clean(customPlan, basePart)
					if customPlan.PatternData.Offset == Vector2.zero then
						customPlan.PatternData.Offset = nil;
					end
					if customPlan.PatternData.Scale == Vector2.one then
						customPlan.PatternData.Scale = nil;
					end
					if customPlan.PatternData.Transparency == 0 then
						customPlan.PatternData.Transparency = nil;
					end

					if customPlan.PositionOffset == Vector3.zero then
						customPlan.PositionOffset = nil;
					end

					if customPlan.Scale == Vector3.one then
						customPlan.Scale = nil;
					end

					if basePart == nil then return end;

					local baseColor = basePart:GetAttribute("DefaultColor");
					if baseColor and customPlan.Color == baseColor then
						customPlan.Color = nil;
					end

					local baseTransparency = basePart:GetAttribute("DefaultTransparency");
					if baseTransparency and customPlan.Transparency == baseTransparency then
						customPlan.Transparency = nil;
					end

					-- local baseMaterial = basePart:GetAttribute("DefaultMaterial");
					-- if baseMaterial and customPlan.Material == baseMaterial then
					-- 	customPlan.Material = nil;
					-- end

					local baseReflectance = basePart:GetAttribute("DefaultReflectance");
					if baseReflectance and customPlan.Reflectance == baseReflectance then
						customPlan.Reflectance = nil;
					end
				end

				if activeGroupName then
					local groupCustomPlan = getCustomPlan(GetCustomPlanEnum.Group, activeGroupName, true);
					func(groupCustomPlan);
					clean(groupCustomPlan);

				elseif activePartSelection and #activePartSelection >0 then
					local partData = activePartSelection[1];

					local partCustomPlan = getCustomPlan(GetCustomPlanEnum.Part, partData.Key, true);
					if partData.Group then
						partCustomPlan.Group = string.gsub(partData.Group, "[%[%]]", "");
					end

					func(partCustomPlan);
					clean(partCustomPlan, partData.Part);

				end

				if markForSave or forceApplyPlans == true then
					local partDataList = {};

					if activeGroupName then
						for a=1, #itemViewport.PartDataList do
							local partData = itemViewport.PartDataList[a];
							if activeGroupName == "[All]"
							or (partData.Group == activeGroupName) then
								table.insert(partDataList, partData);
							end
						end

					elseif activePartSelection and #activePartSelection >0 then
						table.insert(partDataList, activePartSelection[1]);

					end
					modCustomizationData.ApplyCustomPlans(customPlansCache, partDataList);
				end

				if markForSave then
					markForSave = false;
					saveCustomizations();
					updateSerializeText();
				end
			end


			-- MARK: OpenColorCustomizations;
			local function OpenColorCustomizations(onSelectFunc, unlockedHexList)
				local customColors = modData:GetFlag("CustomColors");
				local colorGroupOptionsList = {
					"ColorPickerLabel";
					"ColorPicker";
				};
				local colorPacksList = {};

				-- Load Unique Colors;
				if customColors then
					local uniqueColors = {Name="Unique Colors"; LayoutOrder=0; List={}; Owned=true; CustomColors=true;};

					local orderList = {};
					for hex, _ in pairs(customColors.Unlocked) do
						local color = Color3.fromHex(hex);
						if modColorPicker.IsInColorPicker(color) then continue end;
						local h, s, v = color:ToHSV();
						local hLayer = math.floor(h*255/10)*10;
						table.insert(orderList, {Id=hex; Value=(hLayer*10000 + v*1000 + s*255);});
					end
					table.sort(orderList, function(a, b) 
						return a.Value > b.Value;
					end);

					for a=1, #orderList do
						local hex = orderList[a].Id;
						local customId = "#"..hex;

						local getColor = modColorsLibrary.Get(customId);
						table.insert(uniqueColors.List, getColor);
					end

					if #orderList > 0 then
						table.insert(colorGroupOptionsList, "UniqueColorsLabel");
						table.insert(colorGroupOptionsList, "UniqueColors");
						modColorsLibrary.Packs.UniqueColors = uniqueColors;
					end
				end
				table.insert(colorGroupOptionsList, "ColorPacksLabel");

				-- Load Color Packs;
				for packId, packInfo in pairs(modColorsLibrary.Packs) do
					if packId == "UniqueColors" then continue end;
					table.insert(colorPacksList, packId);
				end
				table.sort(colorPacksList, function(a, b)
					local packInfoA = modColorsLibrary.Packs[a];
					local packInfoB = modColorsLibrary.Packs[b];
					return ((packInfoA.Owned and 0 or 100) + (packInfoA.LayoutOrder or 0)) < ((packInfoB.Owned and 0 or 100) + (packInfoB.LayoutOrder or 0))
				end)
				for a=1, #colorPacksList do
					table.insert(colorGroupOptionsList, colorPacksList[a]);
				end
				
				newDropDownList:Reset();
				newDropDownList.Frame.NameTag.Text = "Select Color";
				function newDropDownList:OnNewButton(index, optionButton: TextButton)
					local selectionName = optionButton.Name;
					if selectionName == "ColorPicker" then
						optionButton.BackgroundColor3 = Color3.fromRGB(50, 50, 50);
						optionButton.AutoButtonColor = false;
						optionButton.AutomaticSize = Enum.AutomaticSize.Y;

						local colorPickerObj = modColorPicker.new(interface);
						newDropDownList.Garbage:Tag(colorPickerObj);

						local colorFrame = colorPickerObj.Frame;
						colorFrame.Size = UDim2.new(0, 310, 0, 300);
						colorFrame.UIGradient:Destroy();
						colorFrame.BackgroundColor3 = Color3.fromRGB(50, 50, 50);
						colorFrame.Content.BackgroundTransparency = 1;
						colorFrame.Content.Position = UDim2.new(0, 0, 0, 0);
						colorFrame.Content.Size = UDim2.new(1, 0, 1, 0);
						colorFrame.Content.Advance.Visible = false;
						colorFrame.Content.ColorPalette.Size = UDim2.new(1, 0, 1, 0);
						colorFrame.closeButton.Visible = false;
						colorFrame.NameTag.Visible = false;
						colorFrame.Parent = optionButton;
						
						colorPickerObj:SetUnlocked(unlockedHexList or (customColors and customColors.Unlocked));
						function colorPickerObj:OnColorSelect(selectColor, colorName, colorLabel)
							if colorLabel:FindFirstChild("LockedTemplate") then
								Debugger:StudioWarn("Selection locked");
								return;
							end

							markForSave = true;
							interface:PlayButtonClick();
							if onSelectFunc then
								onSelectFunc(selectColor);
							end

							dropDownFrame.Visible = false;
						end
						function colorPickerObj:OnForceColorSelect(selectColor, colorName, colorLabel)
							if not isDevBranch and localPlayer.UserId ~= 16170943 then return end;

							markForSave = true;
							interface:PlayButtonClick();
							if onSelectFunc then
								onSelectFunc(selectColor, true);
							end

							dropDownFrame.Visible = false;
						end

						colorFrame.Visible = true;

					elseif selectionName:sub(#selectionName-4, #selectionName) == "Label" then
						
						local newDdLabel = templateDropDownLabel:Clone();
						newDdLabel.LayoutOrder = optionButton.LayoutOrder;
						local label = newDdLabel:WaitForChild("TextLabel");
						newDdLabel.Parent = newDropDownList.ScrollFrame;

						if selectionName == "ColorPickerLabel" then
							label.Text = "Color Palette";
						elseif selectionName == "UniqueColorsLabel" then
							label.Text = "Custom Colors";
						elseif selectionName == "ColorPacksLabel" then
							label.Text = "Color Packs";
						end
						optionButton:Destroy();

					elseif modColorsLibrary.Packs[selectionName] then
						local colorPackInfo = modColorsLibrary.Packs[selectionName];
						local isOwned = colorPackInfo.Owned;

						optionButton.AutomaticSize = Enum.AutomaticSize.Y;
						optionButton.TextYAlignment = Enum.TextYAlignment.Top;
						optionButton.AutoButtonColor = false;

						optionButton.BackgroundColor3 = isOwned and Color3.fromRGB(50, 50, 50) or Color3.fromRGB(30, 30, 30);
						optionButton.TextColor3 = isOwned and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(100, 100, 100);

						local padding = Instance.new("UIPadding");
						padding.PaddingLeft = UDim.new(0, 5);
						padding.PaddingRight = UDim.new(0, 5);
						padding.PaddingBottom = UDim.new(0, 10);
						padding.PaddingTop = UDim.new(0, 10);
						padding.Parent = optionButton;

						local colorsFrame = Instance.new("Frame");
						colorsFrame.Position = UDim2.new(0, 0, 0, 25);
						colorsFrame.Size = UDim2.new(1, 0, 0, 0);
						colorsFrame.Parent = optionButton;

						if selectionName == "UniqueColors" then
							colorsFrame.Position = UDim2.new(0, 0, 0, 0);
							optionButton.TextTransparency = 1;
						end

						local gridLayout = Instance.new("UIGridLayout");
						gridLayout.CellSize = UDim2.new(0, 25, 0, 25);
						gridLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center;
						gridLayout.Parent = colorsFrame;

						local selectionHighlight = templateColorOption.Parent.SelectTemplate:Clone();
						selectionHighlight.Parent = nil;

						for a=1, #colorPackInfo.List do
							local colorInfo = colorPackInfo.List[a];
							local newColorOption = templateColorOption:Clone() :: ImageButton;
							newColorOption.ImageColor3 = colorInfo.Color;
							newColorOption.Parent = colorsFrame;

							if not isOwned then
								local newLocked = templateColorOption.Parent.LockedTemplate:Clone();
								newLocked.ImageColor3 = modColorPicker.GetBackColor(colorInfo.Color);
								newLocked.Parent = newColorOption;
							end

							newColorOption.MouseMoved:Connect(function()
								if not isOwned then return end;
								selectionHighlight.Parent = newColorOption;
							end)
							newColorOption.MouseLeave:Connect(function()
								selectionHighlight.Parent = nil;
							end)

							newColorOption.MouseButton1Click:Connect(function() 
								if not isOwned then return end;
								interface:PlayButtonClick();

								if onSelectFunc then
									onSelectFunc(colorInfo.Color);
								end

								dropDownFrame.Visible = false;
							end)

							newColorOption.MouseButton2Click:Connect(function()
								if not isDevBranch and localPlayer.UserId ~= 16170943 then return end;
								interface:PlayButtonClick();

								if onSelectFunc then
									onSelectFunc(colorInfo.Color);
								end

								dropDownFrame.Visible = false;
							end)
						end

					end
				end

				function newDropDownList:OnOptionSelect(index, optionButton)
					Debugger:StudioWarn("index", index, "optionButton", optionButton);
					
				end
		
				newDropDownList:LoadOptions(colorGroupOptionsList);
				toggleVisibility(dropDownFrame);

			end

			-- MARK: OpenSkinCustomizations;
			local function OpenSkinCustomizations(onSelectFunc)
				-- Get Owned Skins;
				local unlockedSkins = getUnlockedSkins();
				
				-- Load Skin Packs;
				local skinPackOptionsList = {"PatternsLabel";};
				local skinPacksList = {};
				local texturePhase = false;
				for index, skinInfo in pairs(modItemSkinsLibrary:GetIndexList()) do
					if skinInfo.Type == modItemSkinsLibrary.SkinType.Texture then -- and skinInfo.Textures[storageItem.ItemId] == nil
						continue;
					end
					if skinInfo.Type == modItemSkinsLibrary.SkinType.Texture and texturePhase == false then
						texturePhase = true;
						table.insert(skinPackOptionsList, "TexturesLabel");
					end

					table.insert(skinPackOptionsList, skinInfo.Name);
					table.insert(skinPacksList, skinInfo);
				end
				table.insert(skinPackOptionsList, "LockedLabel");

				local selctionStroke = Instance.new("UIStroke");
				selctionStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
				selctionStroke.Color = Color3.fromRGB(255, 255, 255);
				selctionStroke.Thickness = 4;
				selctionStroke.Parent = nil;

				newDropDownList:Reset();
				newDropDownList.Frame.NameTag.Text = "Select Skin";
				function newDropDownList:OnNewButton(index, optionButton: TextButton)
					local selectionName = optionButton.Name;
					if selectionName:sub(#selectionName-4, #selectionName) == "Label" then
						
						local newDdLabel = templateDropDownLabel:Clone();
						newDdLabel.LayoutOrder = optionButton.LayoutOrder;
						local label = newDdLabel:WaitForChild("TextLabel");
						newDdLabel.Parent = newDropDownList.ScrollFrame;

						if selectionName == "PatternsLabel" then
							label.Text = "Patterns";
							optionButton.LayoutOrder = 0;

						elseif selectionName == "TexturesLabel" then
							label.Text = "Skins";
							optionButton.LayoutOrder = 1000;

						elseif selectionName == "LockedLabel" then
							label.Text = "Locked";
							optionButton.LayoutOrder = 1500;

						end
						optionButton:Destroy();

						return;
					end

					local skinInfo = nil;
					for a=1, #skinPacksList do
						if skinPacksList[a].Name == selectionName then
							skinInfo = skinPacksList[a];
							break;
						end
					end
					if skinInfo == nil then return end;

					local isUnlocked = unlockedSkins[skinInfo.Id];

					if not isUnlocked then
						if skinInfo.Type == modItemSkinsLibrary.SkinType.Pattern then
							optionButton.LayoutOrder = 500+index

						elseif skinInfo.Type == modItemSkinsLibrary.SkinType.Texture then
							optionButton.LayoutOrder = 1500+index

						end
					end

					optionButton.AutomaticSize = Enum.AutomaticSize.Y;
					optionButton.TextYAlignment = Enum.TextYAlignment.Top;
					optionButton.AutoButtonColor = false;
					optionButton.Size = UDim2.new(1, 0, 0, 0);

					local padding = Instance.new("UIPadding");
					padding.PaddingTop = UDim.new(0, 10);
					padding.PaddingBottom = UDim.new(0, 15);
					padding.PaddingLeft = UDim.new(0, 10);
					padding.PaddingRight = UDim.new(0, 10);
					padding.Parent = optionButton;

					optionButton.BackgroundColor3 = isUnlocked and Color3.fromRGB(50, 50, 50) or Color3.fromRGB(30, 30, 30);
					optionButton.TextColor3 = isUnlocked and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(100, 100, 100);
					
					local gridFrame = Instance.new("Frame");
					gridFrame.BackgroundTransparency = 1;
					gridFrame.AutomaticSize = Enum.AutomaticSize.Y;
					gridFrame.Position = UDim2.new(0, 0, 0, 30);
					gridFrame.Size = UDim2.new(1, 0, 0, 0);
					gridFrame.ZIndex = 3;
					gridFrame.Parent = optionButton;

					local gridLayout = Instance.new("UIGridLayout");
					gridLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center;
					gridLayout.CellSize = UDim2.new(0, 60, 0, 60);
					gridLayout.Parent = gridFrame;

					if skinInfo.Type == modItemSkinsLibrary.SkinType.Pattern then
						local packIcon = Instance.new("ImageButton");
						packIcon.ZIndex = 3;
						packIcon.BackgroundTransparency = 1;
						packIcon.Image = skinInfo.Icon;
						packIcon.Parent = gridFrame;

						for a=1, #skinInfo.Patterns do
							local patternData = skinInfo.Patterns[a];

							local newPatternButton = Instance.new("ImageButton");
							newPatternButton.AutoButtonColor = false;
							newPatternButton.ZIndex = 3;
							newPatternButton.Name = patternData.Id;
							newPatternButton.Image = patternData.Image;

							newPatternButton.BackgroundColor3 = isUnlocked and Color3.fromRGB(200, 200, 200) or Color3.fromRGB(70, 70, 70);
							newPatternButton.ImageColor3 = isUnlocked and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(150, 150, 150);

							local corner = Instance.new("UICorner");
							corner.CornerRadius = UDim.new(0, 5);
							corner.Parent = newPatternButton;
							newPatternButton.Parent = gridFrame;
							
							newPatternButton.MouseMoved:Connect(function()
								if not isUnlocked then return end;
								selctionStroke.Parent = newPatternButton;
							end)

							newPatternButton.MouseLeave:Connect(function()
								selctionStroke.Parent = nil;
							end)

							local function setPatternClick()
								interface:PlayButtonClick();

								markForSave = true;
								if onSelectFunc then
									onSelectFunc(skinInfo.Id, patternData.Id);
								end

								dropDownFrame.Visible = false;
							end
							newPatternButton.MouseButton1Click:Connect(function() 
								if not isUnlocked then return end;
								setPatternClick();
							end)
							newPatternButton.MouseButton2Click:Connect(function()
								if isDevBranch or localPlayer.UserId == 16170943 then
									setPatternClick();
								end
							end)

						end

					elseif skinInfo.Type == modItemSkinsLibrary.SkinType.Texture then
						local textureData = skinInfo.Textures[itemId];
						
						if textureData then
							local newTextureButton = Instance.new("ImageButton");
							newTextureButton.AutoButtonColor = false;
							newTextureButton.ZIndex = 3;
							newTextureButton.Name = textureData.Id;
							newTextureButton.Image = textureData.Icon;

							newTextureButton.BackgroundColor3 = isUnlocked and Color3.fromRGB(200, 200, 200) or Color3.fromRGB(70, 70, 70);
							newTextureButton.ImageColor3 = isUnlocked and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(150, 150, 150);

							local corner = Instance.new("UICorner");
							corner.CornerRadius = UDim.new(0, 5);
							corner.Parent = newTextureButton;
							newTextureButton.Parent = gridFrame;
							
							newTextureButton.MouseMoved:Connect(function()
								if not isUnlocked then return end;
								selctionStroke.Parent = newTextureButton;
							end)

							newTextureButton.MouseLeave:Connect(function()
								selctionStroke.Parent = nil;
							end)

							local function setTextureClick()
								interface:PlayButtonClick();

								markForSave = true;
								if onSelectFunc then
									onSelectFunc(skinInfo.Id, textureData.Id);
								end

								dropDownFrame.Visible = false;
							end
							newTextureButton.MouseButton1Click:Connect(function() 
								if not isUnlocked then return end;
								setTextureClick();
							end)

							newTextureButton.MouseButton2Click:Connect(function()
								if isDevBranch or localPlayer.UserId == 16170943 then
									setTextureClick();
								end
							end)

						end

					end


				end
				
				function newDropDownList:OnOptionSelect(index, optionButton)
					Debugger:StudioWarn("index", index, "optionButton", optionButton);
					
				end
		
				newDropDownList:LoadOptions(skinPackOptionsList);
				toggleVisibility(dropDownFrame);
			end

			local function sliderMarkForSave()
				markForSave = true;
			end

			-- MARK: Part Color;
			local colorButton = editPanel.ColorFrame.Button;
			local function OnColorSelect(selectColor: Color3 | any, force)
				colorButton.BackgroundColor3 = selectColor or Color3.fromRGB(150, 150, 150);
				colorButton.TextColor3 = modColorPicker.GetBackColor(selectColor or Color3.fromRGB(150, 150, 150));

				if baseCustomPlan.BaseSkin then
					local skinId, variantId = modCustomizationData.GetSkinIds(baseCustomPlan.BaseSkin);
					local skinLib, skinVariantData = modItemSkinsLibrary:FindVariant(skinId, variantId);
					local hasAlphaTexture = skinLib and skinLib.HasAlphaTexture;

					if selectColor and hasAlphaTexture ~= true then
						colorButton.ImageLabel.Image = "";
						
					elseif skinVariantData and skinVariantData.Icon then
						colorButton.ImageLabel.Image = skinVariantData.Icon;

					elseif skinVariantData and skinVariantData.Image then
						colorButton.ImageLabel.Image = skinVariantData.Image;

					end
				else
					local partData = activePartSelection and #activePartSelection > 0 and activePartSelection[1];
					if partData and partData.Part:GetAttribute("BaseTexture") and selectColor == nil then
						colorButton.ImageLabel.Image = partData.Part:GetAttribute("BaseTexture");
					else
						colorButton.ImageLabel.Image = "";
					end
				end
				colorButton.Text = colorButton.ImageLabel.Image == "" and `#{(selectColor or Color3.fromRGB(150, 150, 150)):ToHex()}` or "";

				--Debugger:StudioWarn("Set Color=", colorButton.Text);
				updateCustomization(function(customPlan)
					customPlan.Color = selectColor;
				end)
			end
			colorButton.MouseButton1Click:Connect(function()
				if colorButton.Darken.Visible then return end;
				interface:PlayButtonClick();

				markForSave = true;

				local unlockedHexList = nil;
				local activeUnlockableLib = getActiveUnlockableLib();
				if activeUnlockableLib and activeUnlockableLib.BaseColorPalette then
					local activeSkinId = storageItem.Values.ActiveSkin;
					if activeSkinId then
						if modStrings.getHexSuffix(activeSkinId) then
							activeSkinId = string.gsub(activeSkinId, "%s*#%x+$", "");
						end

						local phantomValues = storageItem.PhantomValues;
						local skinColors = phantomValues and phantomValues.SkinColors;
						unlockedHexList = skinColors and skinColors[activeSkinId];
					end
				end

				OpenColorCustomizations(OnColorSelect, unlockedHexList);
				refreshConfigActive();
			end)

			local function resetPartColor()
				if colorButton.Darken.Visible then return end;
				interface:PlayButtonClick();

				markForSave = true;
				OnColorSelect(nil);
				refreshConfigActive();
			end
			colorButton.MouseButton2Click:Connect(resetPartColor);
			colorButton.TouchLongPress:Connect(resetPartColor);

			local templateDarkenFrame = colorButton.Darken;
			

			-- MARK: Skin Tint;
			local skinTintFrame = editPanel.SkinTintFrame;
			local skinTintButton = skinTintFrame.Button;
			local function OnSkinTintSelect(selectColor: Color3 | any, force)
				skinTintButton.BackgroundColor3 = selectColor or Color3.fromRGB(150, 150, 150);
				skinTintButton.TextColor3 = modColorPicker.GetBackColor(selectColor or Color3.fromRGB(150, 150, 150));

				if baseCustomPlan.BaseSkin then
					local skinId, variantId = modCustomizationData.GetSkinIds(baseCustomPlan.BaseSkin);
					local skinLib, skinVariantData = modItemSkinsLibrary:FindVariant(skinId, variantId);
					local hasAlphaTexture = skinLib and skinLib.HasAlphaTexture;

					if selectColor and hasAlphaTexture ~= true then
						skinTintButton.ImageLabel.Image = "";
						
					elseif skinVariantData and skinVariantData.Icon then
						skinTintButton.ImageLabel.Image = skinVariantData.Icon;

					elseif skinVariantData and skinVariantData.Image then
						skinTintButton.ImageLabel.Image = skinVariantData.Image;

					end
				else
					local partData = activePartSelection and #activePartSelection > 0 and activePartSelection[1];
					if partData and partData.Part:GetAttribute("BaseTexture") and selectColor == nil then
						skinTintButton.ImageLabel.Image = partData.Part:GetAttribute("BaseTexture");
					else
						skinTintButton.ImageLabel.Image = "";
					end
				end
				skinTintButton.Text = skinTintButton.ImageLabel.Image == "" and 
					`#{(selectColor or Color3.fromRGB(150, 150, 150)):ToHex()}` or "";

				updateCustomization(function(customPlan)
					if customPlan.Skin == nil and baseCustomPlan.BaseSkin then
						customPlan.Skin = baseCustomPlan.BaseSkin;
					end
					customPlan.SkinTint = selectColor;
				end);
			end
			skinTintButton.MouseButton1Click:Connect(function()
				if skinTintButton.Darken.Visible then return end;
				interface:PlayButtonClick();

				markForSave = true;
				OpenColorCustomizations(OnSkinTintSelect);
				refreshConfigActive();
			end)
			local function resetPartSkinColor()
				if skinTintButton.Darken.Visible then return end;
				interface:PlayButtonClick();

				markForSave = true;
				OnSkinTintSelect(nil);
				refreshConfigActive();
			end
			skinTintButton.MouseButton2Click:Connect(resetPartSkinColor);
			skinTintButton.TouchLongPress:Connect(resetPartSkinColor);

			
			-- MARK: EmissiveTint
			local emissiveTintFrame = editPanel.EmissiveTintFrame;
			local emissiveTintButton = emissiveTintFrame.Button;
			local function OnEmissiveTintSelect(selectColor, force)
				emissiveTintButton.BackgroundColor3 = selectColor or Color3.fromRGB(150, 150, 150);
				emissiveTintButton.TextColor3 = modColorPicker.GetBackColor(selectColor or Color3.fromRGB(150, 150, 150));

				updateCustomization(function(customPlan)
					customPlan.EmissiveTint = selectColor;
				end)
			end
			emissiveTintButton.MouseButton1Click:Connect(function()
				if emissiveTintButton.Darken.Visible then return end;
				interface:PlayButtonClick();

				markForSave = true;
				OpenColorCustomizations(OnEmissiveTintSelect);
				refreshConfigActive();
			end)
			local function resetEmissiveTint()
				if emissiveTintButton.Darken.Visible then return end;
				interface:PlayButtonClick();

				markForSave = true;
				OnEmissiveTintSelect(nil);
				refreshConfigActive();
			end
			emissiveTintButton.MouseButton2Click:Connect(resetEmissiveTint);
			emissiveTintButton.TouchLongPress:Connect(resetEmissiveTint);
			
			
			-- MARK: Part Transparency
			local transparencySlider = modComponents.NewSliderButton() :: TextButton;
			transparencySlider.AnchorPoint = Vector2.new(1, 0);
			transparencySlider.Position = UDim2.new(1, -5,0, 0);
			transparencySlider.Size = UDim2.new(0, 200, 0, 30);
			transparencySlider.Parent = editPanel.TransparencyFrame;
			templateDarkenFrame:Clone().Parent = transparencySlider;

			local function OnTransparencySet(v)
				--Debugger:StudioWarn("Set Transparency=", v);
				updateCustomization(function(customPlan)
					customPlan.Transparency = v;
				end, true)

				return v;
			end
			modComponents.CreateSlider(interface, {
				Name="PartTransparency";
				Button=transparencySlider;
				RangeInfo={Min=0; Max=100; Scale=100; Default=0; ValueType="Flat";};
				SetFunc=OnTransparencySet;
				DisplayValueFunc=OnTransparencySet;
				SaveFunc=sliderMarkForSave;
			});


			-- MARK: Texture Skin;
			local textureSetButton = editPanel.SkinFrame.Button;
			templateDarkenFrame:Clone().Parent = textureSetButton;

			local function OnSkinSelect(skinId, variantId)
				local skinLib, skinVariantData = modItemSkinsLibrary:FindVariant(skinId, variantId)
				
				if skinLib then
					if skinLib.Type == modItemSkinsLibrary.SkinType.Pattern then
						editPanel.SkinColorFrame.Button.Image = skinVariantData.Image;
						editPanel.SkinFrame.Button.Image = skinVariantData.Image;
						editPanel.SkinFrame.Button.TextLabel.Text = `{skinLib.Name}: {skinVariantData.Name}`;
		
					elseif skinLib.Type == modItemSkinsLibrary.SkinType.Texture then
						editPanel.SkinColorFrame.Button.Image = skinVariantData.Icon;
						editPanel.SkinFrame.Button.Image = skinVariantData.Icon;
						editPanel.SkinFrame.Button.TextLabel.Text = `{skinLib.Name}`;
		
					end

					updateCustomization(function(customPlan)
						customPlan.Skin = `{skinId}_{variantId}`;
					end)

				else
					editPanel.SkinColorFrame.Button.Image = "";
					editPanel.SkinFrame.Button.Image = "";
					editPanel.SkinFrame.Button.TextLabel.Text = "None";

					updateCustomization(function(customPlan)
						customPlan.Skin = nil;
					end)

				end

				editPanel.SkinFrame.Button:SetAttribute("SkinId", skinId);
				refreshConfigActive();
			end

			textureSetButton.MouseButton1Click:Connect(function()
				if textureSetButton.Darken.Visible then return end;

				markForSave = true;
				interface:PlayButtonClick();
				OpenSkinCustomizations(OnSkinSelect)
			end)
			local function resetTextureSet()
				if textureSetButton.Darken.Visible then return end;

				markForSave = true;
				interface:PlayButtonClick();
				OnSkinSelect(nil);
			end
			textureSetButton.TouchLongPress:Connect(resetTextureSet);
			textureSetButton.MouseButton2Click:Connect(resetTextureSet);

			-- MARK: Texture Color;
			local textureColorButton = editPanel.SkinColorFrame.Button;
			templateDarkenFrame:Clone().Parent = textureColorButton;

			local function OnSelectTextureColor(selectColor)

				local color = selectColor or Color3.fromRGB(255, 255, 255);
				textureColorButton.ImageColor3 = color;
				textureColorButton.BackgroundColor3 = modColorPicker.GetBackColor(color);
				textureColorButton.TextLabel.Text = `#{color:ToHex()}`;
				textureColorButton.TextLabel.TextColor3 = modColorPicker.GetBackColor(color);

				--Debugger:StudioWarn("Set TextureColor=", textureColorButton.TextLabel.Text);
				updateCustomization(function(customPlan)
					customPlan.PatternData.Color = selectColor;
				end)
			end

			textureColorButton.MouseButton1Click:Connect(function()
				if textureColorButton.Darken.Visible then return end;

				markForSave = true;
				interface:PlayButtonClick();
				OpenColorCustomizations(OnSelectTextureColor);
			end)
			local function resetTextureColor()
				if textureColorButton.Darken.Visible then return end;

				markForSave = true;
				interface:PlayButtonClick();
				OnSelectTextureColor(nil);
			end
			textureColorButton.TouchLongPress:Connect(resetTextureColor);
			textureColorButton.MouseButton2Click:Connect(resetTextureColor);
			

			-- MARK: Texture Offset
			local textureOffsetXSlider = modComponents.NewSliderButton() :: TextButton;
			textureOffsetXSlider.AnchorPoint = Vector2.new(1, 0);
			textureOffsetXSlider.Position = UDim2.new(1, -110, 0, 0);
			textureOffsetXSlider.Size = UDim2.new(0, 95, 0, 30);
			textureOffsetXSlider.Parent = editPanel.SkinOffsetFrame;
			templateDarkenFrame:Clone().Parent = textureOffsetXSlider;

			local textureOffsetYSlider = textureOffsetXSlider:Clone();
			textureOffsetYSlider.Position = UDim2.new(1, -5, 0, 0);
			textureOffsetYSlider.Parent = editPanel.SkinOffsetFrame;
			templateDarkenFrame:Clone().Parent = textureOffsetYSlider;
			
			local function onTextureOffsetX(v)
				--Debugger:StudioWarn("Set TextureOffsetX=", v);
				updateCustomization(function(customPlan)
					if customPlan.PatternData.Offset == nil then
						customPlan.PatternData.Offset = Vector2.zero;
					end
					customPlan.PatternData.Offset = Vector2.new(v, customPlan.PatternData.Offset.Y);
				end, true)

				return v;
			end
			local function onTextureOffsetY(v)
				--Debugger:StudioWarn("Set TextureOffsetY=", v);
				updateCustomization(function(customPlan)
					if customPlan.PatternData.Offset == nil then
						customPlan.PatternData.Offset = Vector2.zero;
					end
					customPlan.PatternData.Offset = Vector2.new(customPlan.PatternData.Offset.X, v);
				end, true)

				return v;
			end
			modComponents.CreateSlider(interface, {
				Name="TextureOffsetX";
				Button=textureOffsetXSlider;
				RangeInfo={Min=-400; Max=400; Scale=100; Default=0; ValueType="Flat";};
				SetFunc=onTextureOffsetX;
				DisplayValueFunc=onTextureOffsetX;
				SaveFunc=sliderMarkForSave;
			});
			modComponents.CreateSlider(interface, {
				Name="TextureOffsetY";
				Button=textureOffsetYSlider;
				RangeInfo={Min=-400; Max=400; Scale=100; Default=0; ValueType="Flat";};
				SetFunc=onTextureOffsetY;
				DisplayValueFunc=onTextureOffsetY;
				SaveFunc=sliderMarkForSave;
			});


			-- MARK: Texture Scale
			local textureScaleXSlider = modComponents.NewSliderButton() :: TextButton;
			textureScaleXSlider.AnchorPoint = Vector2.new(1, 0);
			textureScaleXSlider.Position = UDim2.new(1, -110, 0, 0);
			textureScaleXSlider.Size = UDim2.new(0, 95, 0, 30);
			textureScaleXSlider.Parent = editPanel.SkinScaleFrame;
			templateDarkenFrame:Clone().Parent = textureScaleXSlider;

			local textureScaleYSlider = textureScaleXSlider:Clone();
			textureScaleYSlider.Position = UDim2.new(1, -5, 0, 0);
			textureScaleYSlider.Parent = editPanel.SkinScaleFrame;
			templateDarkenFrame:Clone().Parent = textureScaleYSlider;
			
			local function onTextureScaleX(v)
				--Debugger:StudioWarn("Set TextureScaleX=", v);
				updateCustomization(function(customPlan)
					if customPlan.PatternData.Scale == nil then
						customPlan.PatternData.Scale = Vector2.new(1, 1);
					end
					customPlan.PatternData.Scale = Vector2.new(v, customPlan.PatternData.Scale.Y);
				end, true)

				return v;
			end
			local function onTextureScaleY(v)
				--Debugger:StudioWarn("Set TextureScaleY=", v);
				updateCustomization(function(customPlan)
					if customPlan.PatternData.Scale == nil then
						customPlan.PatternData.Scale = Vector2.new(1, 1);
					end
					customPlan.PatternData.Scale = Vector2.new(customPlan.PatternData.Scale.X, v);
				end, true)

				return v;
			end
			modComponents.CreateSlider(interface, {
				Name="TextureScaleX";
				Button=textureScaleXSlider;
				RangeInfo={Min=10; Max=400; Scale=100; Default=100; ValueType="Flat";};
				SetFunc=onTextureScaleX;
				DisplayValueFunc=onTextureScaleX;
				SaveFunc=sliderMarkForSave;
			});
			modComponents.CreateSlider(interface, {
				Name="TextureScaleY";
				Button=textureScaleYSlider;
				RangeInfo={Min=10; Max=400; Scale=100; Default=100; ValueType="Flat";};
				SetFunc=onTextureScaleY;
				DisplayValueFunc=onTextureScaleY;
				SaveFunc=sliderMarkForSave;
			});


			-- MARK: Texture Transparency;
			local textureAlphaSlider = modComponents.NewSliderButton() :: TextButton;
			textureAlphaSlider.AnchorPoint = Vector2.new(1, 0);
			textureAlphaSlider.Position = UDim2.new(1, -5,0, 0);
			textureAlphaSlider.Size = UDim2.new(0, 200, 0, 30);
			textureAlphaSlider.Parent = editPanel.SkinTransparencyFrame;
			templateDarkenFrame:Clone().Parent = textureAlphaSlider;

			local function onTextureAlphaSet(v)
				--Debugger:StudioWarn("Set TextureAlpha=", v);
				updateCustomization(function(customPlan)
					customPlan.PatternData.Transparency = v;
				end, true)

				return v;
			end
			modComponents.CreateSlider(interface, {
				Name="TextureAlpha";
				Button=textureAlphaSlider;
				RangeInfo={Min=0; Max=100; Scale=100; Default=0; ValueType="Flat";};
				SetFunc=onTextureAlphaSet;
				DisplayValueFunc=onTextureAlphaSet;
				SaveFunc=sliderMarkForSave;
			});


			-- MARK: PartOffsetFrame
			local partOffsetXSlider = modComponents.NewSliderButton() :: TextButton;
			partOffsetXSlider.AnchorPoint = Vector2.new(1, 0);
			partOffsetXSlider.Position = UDim2.new(1, -143, 0, 0);
			partOffsetXSlider.Size = UDim2.new(0, 63, 0, 30);
			partOffsetXSlider.Parent = editPanel.PartOffsetFrame;
			templateDarkenFrame:Clone().Parent = partOffsetXSlider;

			local partOffsetYSlider = partOffsetXSlider:Clone();
			partOffsetYSlider.Position = UDim2.new(1, -74, 0, 0);
			partOffsetYSlider.Parent = editPanel.PartOffsetFrame;
			templateDarkenFrame:Clone().Parent = partOffsetYSlider;

			local partOffsetZSlider = partOffsetXSlider:Clone();
			partOffsetZSlider.Position = UDim2.new(1, -5, 0, 0);
			partOffsetZSlider.Parent = editPanel.PartOffsetFrame;
			templateDarkenFrame:Clone().Parent = partOffsetZSlider;

			local function onPartOffsetX(v)
				--Debugger:StudioWarn("Set PartOffset.X=", v);
				updateCustomization(function(customPlan)
					if customPlan.PositionOffset == nil then
						customPlan.PositionOffset = Vector3.zero;
					end
					customPlan.PositionOffset = Vector3.new(
						v,
						customPlan.PositionOffset.Y,
						customPlan.PositionOffset.Z
					);
				end, true)

				return v;
			end
			modComponents.CreateSlider(interface, {
				Name="PartOffsetX";
				Button=partOffsetXSlider;
				RangeInfo={Min=-100; Max=100; Scale=100; Default=0; ValueType="Flat";};
				SetFunc=onPartOffsetX;
				DisplayValueFunc=onPartOffsetX;
				SaveFunc=sliderMarkForSave;
			});
			
			local function onPartOffsetY(v)
				--Debugger:StudioWarn("Set PartOffset.Y=", v);
				updateCustomization(function(customPlan)
					if customPlan.PositionOffset == nil then
						customPlan.PositionOffset = Vector3.zero;
					end
					customPlan.PositionOffset = Vector3.new(
						customPlan.PositionOffset.X,
						v,
						customPlan.PositionOffset.Z
					);
				end, true)

				return v;
			end
			modComponents.CreateSlider(interface, {
				Name="PartOffsetY";
				Button=partOffsetYSlider;
				RangeInfo={Min=-100; Max=100; Scale=100; Default=0; ValueType="Flat";};
				SetFunc=onPartOffsetY;
				DisplayValueFunc=onPartOffsetY;
				SaveFunc=sliderMarkForSave;
			});
			
			local function onPartOffsetZ(v)
				--Debugger:StudioWarn("Set PartOffset.Z=", v);
				updateCustomization(function(customPlan)
					if customPlan.PositionOffset == nil then
						customPlan.PositionOffset = Vector3.zero;
					end
					customPlan.PositionOffset = Vector3.new(
						customPlan.PositionOffset.X,
						customPlan.PositionOffset.Y,
						v
					);
				end, true)

				return v;
			end
			modComponents.CreateSlider(interface, {
				Name="PartOffsetZ";
				Button=partOffsetZSlider;
				RangeInfo={Min=-100; Max=100; Scale=100; Default=0; ValueType="Flat";};
				SetFunc=onPartOffsetZ;
				DisplayValueFunc=onPartOffsetZ;
				SaveFunc=sliderMarkForSave;
			});

			-- MARK: Part Scale;
			local partScaleXSlider = modComponents.NewSliderButton() :: TextButton;
			partScaleXSlider.AnchorPoint = Vector2.new(1, 0);
			partScaleXSlider.Position = UDim2.new(1, -143, 0, 0);
			partScaleXSlider.Size = UDim2.new(0, 63, 0, 30);
			partScaleXSlider.Parent = editPanel.PartScaleFrame;
			templateDarkenFrame:Clone().Parent = partScaleXSlider;

			local partScaleYSlider = partScaleXSlider:Clone();
			partScaleYSlider.Position = UDim2.new(1, -74, 0, 0);
			partScaleYSlider.Parent = editPanel.PartScaleFrame;
			templateDarkenFrame:Clone().Parent = partScaleYSlider;

			local partScaleZSlider = partScaleXSlider:Clone();
			partScaleZSlider.Position = UDim2.new(1, -5, 0, 0);
			partScaleZSlider.Parent = editPanel.PartScaleFrame;
			templateDarkenFrame:Clone().Parent = partScaleZSlider;
			

			local function onPartScaleX(v)
				--Debugger:StudioWarn("Set PartScale.X=", v);
				updateCustomization(function(customPlan)
					if customPlan.Scale == nil then
						customPlan.Scale = Vector3.one;
					end
					customPlan.Scale = Vector3.new(
						v,
						customPlan.Scale.Y,
						customPlan.Scale.Z
					);
				end, true)

				return v;
			end
			modComponents.CreateSlider(interface, {
				Name="PartScaleX";
				Button=partScaleXSlider;
				RangeInfo={Min=50; Max=150; Scale=100; Default=100; ValueType="Flat";};
				SetFunc=onPartScaleX;
				DisplayValueFunc=onPartScaleX;
				SaveFunc=sliderMarkForSave;
			});


			local function onPartScaleY(v)
				--Debugger:StudioWarn("Set PartScale.Y=", v);
				updateCustomization(function(customPlan)
					if customPlan.Scale == nil then
						customPlan.Scale = Vector3.one;
					end
					customPlan.Scale = Vector3.new(
						customPlan.Scale.X,
						v,
						customPlan.Scale.Z
					);
				end, true)

				return v;
			end
			modComponents.CreateSlider(interface, {
				Name="PartScaleY";
				Button=partScaleYSlider;
				RangeInfo={Min=50; Max=150; Scale=100; Default=100; ValueType="Flat";};
				SetFunc=onPartScaleY;
				DisplayValueFunc=onPartScaleY;
				SaveFunc=sliderMarkForSave;
			});


			local function onPartScaleZ(v)
				--Debugger:StudioWarn("Set PartScale.Z=", v);
				updateCustomization(function(customPlan)
					if customPlan.Scale == nil then
						customPlan.Scale = Vector3.one;
					end
					customPlan.Scale = Vector3.new(
						customPlan.Scale.X,
						customPlan.Scale.Y,
						v
					);
				end, true)

				return v;
			end
			modComponents.CreateSlider(interface, {
				Name="PartScaleZ";
				Button=partScaleZSlider;
				RangeInfo={Min=50; Max=150; Scale=100; Default=100; ValueType="Flat";};
				SetFunc=onPartScaleZ;
				DisplayValueFunc=onPartScaleZ;
				SaveFunc=sliderMarkForSave;
			});


			-- MARK: Part Reflectance;
			local reflectanceSlider = modComponents.NewSliderButton() :: TextButton;
			reflectanceSlider.AnchorPoint = Vector2.new(1, 0);
			reflectanceSlider.Position = UDim2.new(1, -5, 0, 0);
			reflectanceSlider.Size = UDim2.new(0, 200, 0, 30);
			reflectanceSlider.Parent = editPanel.ReflectanceFrame;
			templateDarkenFrame:Clone().Parent = reflectanceSlider;

			local function onReflectanceSet(v)
				--Debugger:StudioWarn("Set Reflectance=", v);
				updateCustomization(function(customPlan)
					customPlan.Reflectance = v;
				end, true)

				return v;
			end
			modComponents.CreateSlider(interface, {
				Name="PartReflectance";
				Button=reflectanceSlider;
				RangeInfo={Min=0; Max=100; Scale=100; Default=0; ValueType="Flat";};
				SetFunc=onReflectanceSet;
				DisplayValueFunc=onReflectanceSet;
				SaveFunc=sliderMarkForSave;
			});


			-- MARK: Part Material
			local materialButton = editPanel.MaterialFrame.Button;
			templateDarkenFrame:Clone().Parent = materialButton;

			local function OnMaterialSelect(materialName, part)
				--Debugger:StudioWarn("Set Material=", materialName);
				local matInfo = modCustomizationData.Materials[materialName];

				updateCustomization(function(customPlan)
					if matInfo then
						customPlan.Material = materialName;
					else
						customPlan.Material = nil;
					end
				end, true)

				if materialName == nil then
					materialName = part and part.Material.Name or "Default";
				end
				materialButton.Text = materialName or "None";
				refreshConfigActive();
			end

			materialButton.MouseButton1Click:Connect(function()
				if materialButton.Darken.Visible then return end;
				interface:PlayButtonClick();

				local materialOptionList = {};

				for matName, matInfo in pairs(modCustomizationData.Materials) do
					table.insert(materialOptionList, matName);
				end
				table.sort(materialOptionList, function(a, b)
					local matInfoA = modCustomizationData.Materials[a];
					local matInfoB = modCustomizationData.Materials[b];

					return matInfoA.Val < matInfoB.Val;
				end)
				
				newDropDownList:Reset();
				newDropDownList.Frame.NameTag.Text = "Select Material";

				function newDropDownList:OnNewButton(index, optionButton: TextButton)
					local selectionName = optionButton.Name;
					local matInfo = modCustomizationData.Materials[selectionName];

					optionButton.Text = optionButton.Text..(matInfo.Val < 1 and ` ({matInfo.Val})` or ``);
					
					local isUnlocked = itemWear <= math.min(matInfo.Val, 1);
					
					if isDevBranch or localPlayer.UserId == 16170943 then
						isUnlocked = true;
					end

					optionButton.AutoButtonColor = isUnlocked;
					optionButton.BackgroundColor3 = isUnlocked and Color3.fromRGB(100, 100, 100) or Color3.fromRGB(30, 30, 30);
				end

				function newDropDownList:OnOptionSelect(index, optionButton)
					if not optionButton.AutoButtonColor then return end;
					Debugger:StudioWarn("index", index, "optionButton", optionButton);

					markForSave = true;
					OnMaterialSelect(optionButton.Name);

					dropDownFrame.Visible = false;
				end
		
				newDropDownList:LoadOptions(materialOptionList);
				toggleVisibility(dropDownFrame);

			end)
			materialButton.MouseButton2Click:Connect(function()
				local activePart;
				if activePartSelection and #activePartSelection >0 then
					local partData = activePartSelection[1];
					activePart = partData.Part;
				end

				markForSave = true;
				OnMaterialSelect(nil, activePart);
			end)
				

			selectTextbox:GetPropertyChangedSignal("CursorPosition"):Connect(function()
				selectTextbox.CursorPosition = selectTextbox.CursorPosition > 0 and math.clamp(selectTextbox.CursorPosition, math.min(2, #selectTextbox.Text-1), #selectTextbox.Text) or -1;
			end)

			-- MARK: RefreshConfigActive
			local padding = "\n\t\t\t\t\t\t";
			local canEdit = false;

			local canEditColor = Color3.fromRGB(255, 255, 255);
			local disabledColor = Color3.fromRGB(100, 100, 100);

			local hwWear = 0.79;
			local imWear = 0.55;
			local mcWear = 0.31;
			local fnWear = 0.1;

			function refreshConfigActive()
				if isDevBranch or localPlayer.UserId == 16170943 then
					itemWear = 0;
				end

				local customizeOptionsAvailable = 0;

				if isClothing and not isCustomizableAccessory then
					local activeUnlockableLib = getActiveUnlockableLib();
					local showSkinTint = activeUnlockableLib ~= nil and activeUnlockableLib.Tintable == true;
					local showEmissiveTint = activeUnlockableLib ~= nil and activeUnlockableLib.EmissiveTint == true;

					editPanel.HWLine.Visible = false;
					editPanel.IMLine.Visible = false;
					editPanel.MCLine.Visible = false;
					editPanel.FNLine.Visible = false;

					editPanel.ColorFrame.Visible = activeUnlockableLib and (activeUnlockableLib.IsColorable or activeUnlockableLib.BaseColorPalette);
					if editPanel.ColorFrame.Visible then customizeOptionsAvailable += 1; end;

					editPanel.SkinTintFrame.Visible = showSkinTint;
					if editPanel.SkinTintFrame.Visible then customizeOptionsAvailable += 1; end;

					emissiveTintFrame.Visible = showEmissiveTint;
					if emissiveTintFrame.Visible then customizeOptionsAvailable += 1; end;

					local hiddenFrames = {
						"SkinFrame"; "SkinColorFrame"; "SkinOffsetFrame"; "SkinScaleFrame";
						"SkinTransparencyFrame"; "TransparencyFrame"; "ReflectanceFrame";
						"MaterialFrame"; "PartOffsetFrame"; "PartScaleFrame"; "SkinBaseColorFrame";
					};
					for a=1, #hiddenFrames do
						local f = editPanel:FindFirstChild(hiddenFrames[a]);
						if f then f.Visible = false; end
					end

					if customizeOptionsAvailable > 0 then
						editPanel.ButtonsFrame.Visible = true;
						editPanel.serializeText.Visible = true;
						editPanel.line2.Visible = true;
						editPanel.noOptionsHint.Visible = false;
					else
						editPanel.ButtonsFrame.Visible = false;
						editPanel.serializeText.Visible = false;
						editPanel.line2.Visible = false;
						editPanel.noOptionsHint.Visible = true;
					end

					return;
				end

				editPanel.ButtonsFrame.Visible = true;
				editPanel.serializeText.Visible = true;	
				editPanel.ColorFrame.Visible = true;
				editPanel.HWLine.Visible = true;
				editPanel.IMLine.Visible = true;
				editPanel.MCLine.Visible = true;
				editPanel.FNLine.Visible = true;
				editPanel.noOptionsHint.Visible = false;

				local skinLib = modItemSkinsLibrary:Find(editPanel.SkinFrame.Button:GetAttribute("SkinId"));
				local canEditPatternData = false;
				if skinLib and skinLib.Type == modItemSkinsLibrary.SkinType.Pattern then
					canEditPatternData = true;
				elseif baseCustomPlan.Skin then
					canEditPatternData = true;
				end

				-- Part Color
				editPanel.ColorFrame.Button.AutoButtonColor = canEdit;
				editPanel.ColorFrame.Button.Darken.Visible = not canEdit;
				editPanel.ColorFrame.NameLabel.TextColor3 = canEdit and canEditColor or disabledColor;

				-- Skin Tint
				if isCustomizableAccessory then
					editPanel.SkinTintFrame.Visible = showCustomizableSkinTint;
					emissiveTintFrame.Visible = showCustomizableEmissiveTint;

				elseif skinLib and skinLib.Tintable then
					editPanel.SkinTintFrame.Visible = true;

				elseif baseCustomPlan and baseCustomPlan.BaseSkin then
					local baseSkinId, baseVariantId = modCustomizationData.GetSkinIds(baseCustomPlan.BaseSkin);
					local baseSkinLib, _skinVariantData = modItemSkinsLibrary:FindVariant(baseSkinId, baseVariantId);
					if baseSkinLib and baseSkinLib.Tintable then
						editPanel.SkinTintFrame.Visible = true;
					else
						editPanel.SkinTintFrame.Visible = false;
					end

				else
					editPanel.SkinTintFrame.Visible = false;

				end

				-- Part Material
				editPanel.MaterialFrame.Button.AutoButtonColor = canEdit;
				editPanel.MaterialFrame.Button.Darken.Visible = not canEdit;
				editPanel.MaterialFrame.NameLabel.TextColor3 = canEdit and canEditColor or disabledColor;

				-- Part Skin/Pattern
				editPanel.SkinFrame.Button.AutoButtonColor = canEdit;
				editPanel.SkinFrame.Button.Darken.Visible = not canEdit;
				editPanel.SkinFrame.NameLabel.TextColor3 = canEdit and canEditColor or disabledColor;


				--== HeavilyWorn
				local canEditHW = canEdit and itemWear < hwWear;
				editPanel.HWLine.Text = "Heavily Worn"..(itemWear < hwWear and `` or `{padding}Requires Item Condition <= {hwWear}`);
				
				-- Part Transparency
				transparencySlider:SetAttribute("DisableSlider", not canEditHW);
				transparencySlider.AutoButtonColor = canEditHW;
				transparencySlider.Darken.Visible = not canEditHW;
				editPanel.TransparencyFrame.NameLabel.TextColor3 = canEditHW and canEditColor or disabledColor;
				editPanel.TransparencyFrame.Visible = itemWear < hwWear;
				
				--== Ideal Model
				local canEditIM = canEditPatternData and itemWear < imWear;
				editPanel.IMLine.Text = "Ideal Model"..(itemWear < imWear and `` or `{padding}Requires Item Condition <= {imWear}`);
				
				-- Pattern Color
				editPanel.SkinColorFrame.Button.AutoButtonColor = canEditIM;
				editPanel.SkinColorFrame.Button.Darken.Visible = not canEditIM;
				editPanel.SkinColorFrame.NameLabel.TextColor3 = canEditIM and canEditColor or disabledColor;
				editPanel.SkinColorFrame.Visible = itemWear < imWear;

				-- Pattern Offset
				textureOffsetXSlider:SetAttribute("DisableSlider", not canEditIM);
				textureOffsetXSlider.AutoButtonColor = canEditIM;
				textureOffsetXSlider.Darken.Visible = not canEditIM;
				textureOffsetYSlider:SetAttribute("DisableSlider", not canEditIM);
				textureOffsetYSlider.AutoButtonColor = canEditIM;
				textureOffsetYSlider.Darken.Visible = not canEditIM;
				editPanel.SkinOffsetFrame.NameLabel.TextColor3 = canEditIM and canEditColor or disabledColor;
				editPanel.SkinOffsetFrame.Visible = itemWear < imWear;

				-- Pattern Scale
				textureScaleXSlider:SetAttribute("DisableSlider", not canEditIM);
				textureScaleXSlider.AutoButtonColor = canEditIM;
				textureScaleXSlider.Darken.Visible = not canEditIM;
				textureScaleYSlider:SetAttribute("DisableSlider", not canEditIM);
				textureScaleYSlider.AutoButtonColor = canEditIM;
				textureScaleYSlider.Darken.Visible = not canEditIM;
				editPanel.SkinScaleFrame.NameLabel.TextColor3 = canEditIM and canEditColor or disabledColor;
				editPanel.SkinScaleFrame.Visible = itemWear < imWear;

				-- Pattern Alpha
				textureAlphaSlider:SetAttribute("DisableSlider", not canEditIM);
				textureAlphaSlider.AutoButtonColor = canEditIM;
				textureAlphaSlider.Darken.Visible = not canEditIM;
				editPanel.SkinTransparencyFrame.NameLabel.TextColor3 = canEditIM and canEditColor or disabledColor;
				editPanel.SkinTransparencyFrame.Visible = itemWear < imWear;

				--== Mint Condition
				local canEditMC = canEdit and itemWear < mcWear;
				editPanel.MCLine.Text = "Mint Condition"..(canEditMC and `` or `{padding}Requires Item Condition <= {mcWear}`);

				-- Part Offset
				local canEditOffset = false;
				if activeGroupName == nil then
					canEditOffset = true;
				end
				if activePartSelection and #activePartSelection == 1 and activePartSelection[1].Part.Name == "Handle" then
					canEditOffset = false;
				end
				canEditOffset = canEditOffset and canEditMC;

				partOffsetXSlider:SetAttribute("DisableSlider", not canEditOffset);
				partOffsetXSlider.AutoButtonColor = canEditOffset;
				partOffsetXSlider.Darken.Visible = not canEditOffset;
				partOffsetYSlider:SetAttribute("DisableSlider", not canEditOffset);
				partOffsetYSlider.AutoButtonColor = canEditOffset;
				partOffsetYSlider.Darken.Visible = not canEditOffset;
				partOffsetZSlider:SetAttribute("DisableSlider", not canEditOffset);
				partOffsetZSlider.AutoButtonColor = canEditOffset;
				partOffsetZSlider.Darken.Visible = not canEditOffset;
				editPanel.PartOffsetFrame.NameLabel.TextColor3 = canEditOffset and canEditColor or disabledColor;
				editPanel.PartOffsetFrame.Visible = itemWear < mcWear;

				--== Factory New
				local canEditFN = canEdit and itemWear < fnWear;
				editPanel.FNLine.Text = "Factory New"..(itemWear < fnWear and `` or `{padding}Requires Item Condition <= {fnWear}`);
				editPanel.FNLine.UIPadding.PaddingBottom = UDim.new(0, itemWear < fnWear and 0 or 15);

				-- Part Scale
				local canEditScale = false;
				if activeGroupName == nil then
					canEditScale = true;
				end
				canEditScale = canEditScale and canEditFN;
				
				partScaleXSlider:SetAttribute("DisableSlider", not canEditScale);
				partScaleXSlider.AutoButtonColor = canEditScale;
				partScaleXSlider.Darken.Visible = not canEditScale;
				partScaleYSlider:SetAttribute("DisableSlider", not canEditScale);
				partScaleYSlider.AutoButtonColor = canEditScale;
				partScaleYSlider.Darken.Visible = not canEditScale;
				partScaleZSlider:SetAttribute("DisableSlider", not canEditScale);
				partScaleZSlider.AutoButtonColor = canEditScale;
				partScaleZSlider.Darken.Visible = not canEditScale;
				editPanel.PartScaleFrame.NameLabel.TextColor3 = canEditScale and canEditColor or disabledColor;
				editPanel.PartScaleFrame.Visible = itemWear < fnWear;

				-- Part Reflectance
				local currentMat = editPanel.MaterialFrame.Button;
				local matInfo = modCustomizationData.Materials[currentMat.Text];
				local reflectiveMat = canEditFN and matInfo ~= nil and matInfo.Reflectance == true;

				reflectanceSlider:SetAttribute("DisableSlider", not reflectiveMat);
				reflectanceSlider.AutoButtonColor = reflectiveMat;
				reflectanceSlider.Darken.Visible = not reflectiveMat;
				editPanel.ReflectanceFrame.NameLabel.TextColor3 = reflectiveMat and canEditColor or disabledColor;
				editPanel.ReflectanceFrame.Visible = itemWear < fnWear;

				updateSerializeText();
			end
			refreshConfigActive();

			local function saveGroupName()
				activeGroupName = selectTextbox.Text;
				saveGroupNameButton.Visible = false;

				for a=1, #activePartSelection do
					local partData = activePartSelection[a];
					partData.Group = activeGroupName;
				end

				table.insert(groupsList, activeGroupName);
				table.insert(groupPartList, #groupsList, activeGroupName);
				Debugger:StudioWarn("Save group name", selectTextbox.Text);

				canEdit = true;
				refreshConfigActive();
			end
			saveGroupNameButton.MouseButton1Click:Connect(saveGroupName)
			selectTextbox.FocusLost:Connect(function(returnPressed)
				if returnPressed then
					saveGroupName();
				end
			end)

			-- MARK: ButtonsFrame;
			local buttonsFrame = editPanel.ButtonsFrame;

			buttonsFrame.CopyButton.MouseButton1Click:Connect(function()
				if buttonsFrame.CopyButton.Text ~= "Copy" then return end;
				interface:PlayButtonClick();
				
				local activeCustomPlan;
				local activeKey;

				if activeGroupName then
					activeCustomPlan = getCustomPlan(GetCustomPlanEnum.Group, activeGroupName);
					activeKey = activeGroupName;

				elseif activePartSelection and #activePartSelection >0 then
					local partData = activePartSelection[1];
					activeCustomPlan = getCustomPlan(GetCustomPlanEnum.Part, partData.Key);
					activeKey = partData.Key;
				end
				
				if activeCustomPlan then
					buttonsFrame.CopyButton.Text = "Copied!";
					copyCache = activeCustomPlan:Serialize();

				else
					buttonsFrame.CopyButton.Text = "Nothing to copy!";
					copyCache = nil;
				end

				Debugger:Warn("Copied (", copyCache, ") from", activeKey);

				task.wait(0.5);
				buttonsFrame.CopyButton.Text = "Copy";
			end)

			buttonsFrame.PasteButton.MouseButton1Click:Connect(function()
				if buttonsFrame.PasteButton.Text ~= "Paste" then return end;
				interface:PlayButtonClick();

				if copyCache == nil then
					buttonsFrame.PasteButton.Text = "Nothing to paste!";
					task.wait(0.5);
					buttonsFrame.PasteButton.Text = "Paste";
					return;
				end

				local activeCustomPlan;
				local activeKey;

				if activeGroupName then
					activeCustomPlan = getCustomPlan(GetCustomPlanEnum.Group, activeGroupName, true);
					activeKey = activeGroupName;

				elseif activePartSelection and #activePartSelection >0 then
					local partData = activePartSelection[1];
					activeCustomPlan = getCustomPlan(GetCustomPlanEnum.Part, partData.Key, true);
					activeKey = partData.Key;

				end
				
				if activeCustomPlan then
					buttonsFrame.PasteButton.Text = "Pasted!";

					local pasteCustomPlan = modCustomizationData.newCustomizationPlan();
					pasteCustomPlan:Deserialize(copyCache);

					pasteCustomPlan.BaseSkin = nil;

					if pasteCustomPlan.Skin then
						local skinId, variantId = modCustomizationData.GetSkinIds(pasteCustomPlan.Skin);
						local skinLib, _skinVariantData = modItemSkinsLibrary:FindVariant(skinId, variantId);
						
						local unlockedSkins = getUnlockedSkins();
						if skinLib.Rare and unlockedSkins[skinId] == nil then
							pasteCustomPlan.Skin = nil;
						end
					end


					if itemWear >= hwWear then
						pasteCustomPlan.Transparency = nil;
					end

					if itemWear >= imWear then
						pasteCustomPlan.PatternData.Color = nil;
						pasteCustomPlan.PatternData.Offset = nil;
						pasteCustomPlan.PatternData.Scale = nil;
						pasteCustomPlan.PatternData.Transparency = nil;
					end

					if itemWear >= mcWear then
						pasteCustomPlan.PositionOffset = nil;
					end

					if itemWear >= fnWear then
						pasteCustomPlan.Scale = nil;
						pasteCustomPlan.Reflectance = nil;
					end

					if pasteCustomPlan.Material and modCustomizationData.Materials[pasteCustomPlan.Material] then
						local matInfo = modCustomizationData.Materials[pasteCustomPlan.Material];
						local isUnlocked = itemWear <= math.min(matInfo.Val, 1);
						if not isUnlocked then
							pasteCustomPlan.Material = nil;
						end
					end

					activeCustomPlan:Copy(pasteCustomPlan);
					Debugger:Warn("Pasted (", copyCache,") to",activeKey);

					newSelection(activePartSelection, activeGroupName);

				else
					buttonsFrame.PasteButton.Text = "Fail to paste!";
				end

				saveCustomizations();
				task.wait(0.5);
				buttonsFrame.PasteButton.Text = "Paste";
			end)

			if isDevBranch then
				buttonsFrame.DebugButton.Visible = true;

				buttonsFrame.DebugButton.MouseButton1Click:Connect(function()
					interface:PlayButtonClick();
					local printTable = {};
					for key, customPlan in pairs(customPlansCache) do
						table.insert(printTable, `\n{key}="{tostring(customPlan)}" {customPlan:IsEdited() and "--edited" or ""}`);
					end
					Debugger:StudioWarn("CustomPlansCache", table.concat(printTable));
				end)
			end

			-- MARK: Part Group Edit
			local partLabelButton = partLabel:WaitForChild("Button");
			partLabelButton.MouseButton1Click:Connect(function()
				interface:PlayButtonClick();

				newDropDownList:Reset();
				if partLabelButton.Text == "+" then
					Debugger:StudioWarn("Add part to group", activeGroupName);

					newDropDownList.Frame.NameTag.Text = "Edit Group";
					function newDropDownList:OnOptionLoad(index, isLast, optionButton)
						if isLast then
							local newLabel = templateDropDownLabel:Clone();
							newLabel.TextLabel.Text = "Remove";
							newLabel.LayoutOrder = 0;
							newLabel.Parent = newDropDownList.ScrollFrame;
							
							local newLabel2 = templateDropDownLabel:Clone();
							newLabel2.TextLabel.Text = "Add";
							newLabel2.LayoutOrder = #groupPartList;
							newLabel2.Parent = newDropDownList.ScrollFrame;
						end
					end

					function newDropDownList:OnNewButton(index, optionButton: TextButton)
						local selectionName = optionButton.Name;
						
						local modelPartData = nil;
						for a=1, #itemViewport.PartDataList do
							if itemViewport.PartDataList[a].Key == selectionName then
								modelPartData = itemViewport.PartDataList[a];
								break;
							end
						end
						if modelPartData then
							local isInActiveSelection = table.find(activePartSelection, modelPartData) ~= nil;
							optionButton.BackgroundColor3 = isInActiveSelection and Color3.fromRGB(50, 50, 50) or Color3.fromRGB(150, 150, 150);
							optionButton.TextColor3 = isInActiveSelection and Color3.fromRGB(150, 150, 150) or Color3.fromRGB(255, 255, 255);
							optionButton.LayoutOrder = isInActiveSelection and optionButton.LayoutOrder or optionButton.LayoutOrder+100;
							optionButton:SetAttribute("IsInActiveSelection", isInActiveSelection);
						else
							optionButton:Destroy();
						end

					end

					function newDropDownList:OnOptionSelect(index, optionButton)
						Debugger:StudioWarn("index", index, "optionButton", optionButton);
						dropDownFrame.Visible = false;
		
						local isInActiveSelection = optionButton:GetAttribute("IsInActiveSelection")
						
						local partData = nil;
						for a=1, #itemViewport.PartDataList do
							if itemViewport.PartDataList[a].Key == optionButton.Name then
								partData = itemViewport.PartDataList[a];
								break;
							end
						end

						if partData then
							if isInActiveSelection then
								-- remove from selection;
								local selectionIndex = table.find(activePartSelection, partData);
								if selectionIndex then
									table.remove(activePartSelection, selectionIndex);
									
									partData.Group = partData.PredefinedGroup;
									
									local customPlan = getCustomPlan(GetCustomPlanEnum.Part, partData.Key);
									if customPlan then
										customPlan:Apply(partData.Part);
									else
										baseCustomPlan:Apply(partData.Part);
									end

									if #activePartSelection <= 0 then
										customPlansCache[activeGroupName] = nil;
										activePartSelection = nil;
										newSelection();
									end
								end

							else
								-- add to selection;
								if table.find(activePartSelection, partData) == nil then
									table.insert(activePartSelection, partData);

									partData.Group = activeGroupName;
								end

							end
						end

						newSelection(activePartSelection, activeGroupName);
					end
					
					local partDropDownList = {};
					for a=1, #itemViewport.PartDataList do
						table.insert(partDropDownList, itemViewport.PartDataList[a].Key);
					end

					newDropDownList:LoadOptions(partDropDownList);
					toggleVisibility(dropDownFrame);

				elseif partLabelButton.Text == "⦿" then
					local partData = activePartSelection[1];
					if partData.Group then
						local groupName = partData.Group;
						Debugger:StudioWarn("Select group of part", groupName);
		
						local selectionPartData = {};
		
						for a=1, #itemViewport.PartDataList do
							if groupName and itemViewport.PartDataList[a].Group == groupName then
								table.insert(selectionPartData, itemViewport.PartDataList[a]);
							end
						end
		
						newSelection(selectionPartData, groupName);
					end
				end
			end)

			local selectGroupTextChangeConn;
			
			-- MARK: newSelection;
			function newSelection(selectionPartData, selectGroupName)
				activeGroupName = nil;
				dropDownFrame.Visible = false;
				if selectGroupTextChangeConn then selectGroupTextChangeConn:Disconnect(); selectGroupTextChangeConn=nil; end;

				if selectionPartData == nil then
					selectionPartData = {};

					local highlightSelect = itemViewport.SelectedHighlightParts;
					for a=1, #highlightSelect do
						for b=1, #itemViewport.PartDataList do
							if itemViewport.PartDataList[b].Part == highlightSelect[a] then 
								table.insert(selectionPartData, itemViewport.PartDataList[b]);
								break;
							end;
						end
					end
				end
				activePartSelection = selectionPartData;

				selectTextbox.Text = "";
				if #selectionPartData <= 0 then
					updatePage(MenuPagesEnum.Main);
					return; 
				end

				updatePage(MenuPagesEnum.Edit);

				local partNames = {};
				for a=1, #selectionPartData do
					table.insert(partNames, selectionPartData[a].Key);
				end;
				
				if selectGroupName or #selectionPartData > 1 then
					if selectGroupName then
						activeGroupName = selectGroupName;
						selectTextbox.Text = activeGroupName;
					else
						activeGroupName = "";
						selectTextbox.Text = "[NewGroup]";
					end

					selectTextbox.PlaceholderText = "";
					infoLabel.Text = `<b>Currently Editing:</b> Group`; --    Layer: 0
					partLabel.Text = `<font size="14"><b>Group Parts:</b></font> {table.concat(partNames, "  |  ")}`;
					selectTextbox.TextEditable = true;
					
					partLabelButton.Text = "+";

				else
					local partData = selectionPartData[1];

					local linkParentPartName = partData.Part:GetAttribute("LinkParent");

					selectTextbox.Text = "";
					selectTextbox.PlaceholderText = partData.Key;
					infoLabel.Text = `<b>Currently Editing:</b> Part`;
					if linkParentPartName then
						infoLabel.Text = infoLabel.Text..`\n<b>Jointed To:</b> {linkParentPartName}`;
					end

					partLabel.Text = `<font size="14"><b>Part Group:</b> {partData.Group or "None"}</font>`;
					selectTextbox.TextEditable = false;

					partLabelButton.Text = "⦿";
					partLabelButton.Visible = partData.Group ~= nil;

					canEdit = true;
				end

				do -- MARK: selection update
					local partData = selectionPartData[1];
					local customPlan;
					
					if activeGroupName then
						customPlan = getCustomPlan(GetCustomPlanEnum.Group, activeGroupName);
					else
						customPlan = getCustomPlan(GetCustomPlanEnum.Part, partData.Key);
					end
					
					if isClothing and not isCustomizableAccessory then
						if customPlan then
							OnColorSelect(customPlan.Color);
							OnSkinTintSelect(customPlan.SkinTint);
							OnEmissiveTintSelect(customPlan.EmissiveTint);
						else
							OnColorSelect();
							OnSkinTintSelect();
							OnEmissiveTintSelect();
						end

					elseif customPlan then
						OnColorSelect(customPlan.Color);
						OnSkinTintSelect(customPlan.SkinTint);
						if isCustomizableAccessory then
							OnEmissiveTintSelect(customPlan.EmissiveTint);
						end

						local newSkin = customPlan.Skin;
						local skinId, variantId = modCustomizationData.GetSkinIds(newSkin);
						OnSkinSelect(skinId, variantId);

						local newTransparency = customPlan.Transparency;
						transparencySlider:SetAttribute("Value", newTransparency);

						OnSelectTextureColor(customPlan.PatternData.Color);
						local patOffset = customPlan.PatternData.Offset or Vector2.zero;
						textureOffsetXSlider:SetAttribute("Value", patOffset.X);
						textureOffsetYSlider:SetAttribute("Value", patOffset.Y);
						local patScale = customPlan.PatternData.Scale or Vector2.one;
						textureScaleXSlider:SetAttribute("Value", patScale.X);
						textureScaleYSlider:SetAttribute("Value", patScale.Y);
						textureAlphaSlider:SetAttribute("Value", customPlan.PatternData.Transparency);

						local newPartOffset = customPlan.PositionOffset or Vector3.zero;
						partOffsetXSlider:SetAttribute("Value", newPartOffset.X);
						partOffsetYSlider:SetAttribute("Value", newPartOffset.Y);
						partOffsetZSlider:SetAttribute("Value", newPartOffset.Z);

						local newPartScale = customPlan.Scale or Vector3.one;
						partScaleXSlider:SetAttribute("Value", newPartScale.X);
						partScaleYSlider:SetAttribute("Value", newPartScale.Y);
						partScaleZSlider:SetAttribute("Value", newPartScale.Z);

						OnMaterialSelect(customPlan.Material, partData.Part);

						reflectanceSlider:SetAttribute("Value", customPlan.Reflectance);

					else

						OnColorSelect();
						OnSkinSelect();
						if isCustomizableAccessory then
							OnEmissiveTintSelect();
						end
						transparencySlider:SetAttribute("Value", "nil");
						
						OnSelectTextureColor();
						textureOffsetXSlider:SetAttribute("Value", "nil");
						textureOffsetYSlider:SetAttribute("Value", "nil");
						textureScaleXSlider:SetAttribute("Value", "nil");
						textureScaleYSlider:SetAttribute("Value", "nil");
						textureAlphaSlider:SetAttribute("Value", "nil");

						partOffsetXSlider:SetAttribute("Value", "nil");
						partOffsetYSlider:SetAttribute("Value", "nil");
						partOffsetZSlider:SetAttribute("Value", "nil");
						partScaleXSlider:SetAttribute("Value", "nil");
						partScaleYSlider:SetAttribute("Value", "nil");
						partScaleZSlider:SetAttribute("Value", "nil");
						OnMaterialSelect(nil, partData.Part);
						reflectanceSlider:SetAttribute("Value", "nil");

					end
				end

				
				local function onTextBoxUpdate()
					if not selectTextbox.TextEditable then return end;

					local cap1 = string.gsub(selectTextbox.Text, "[%[%]]", "") or ""; --string.match(selectTextbox.Text, "%[(.*)%]")
					local groupName = string.gsub(cap1, "[^%a%d]*", "") or "NewGroup";
					groupName = groupName:sub(1, 16);
					
					selectTextbox.Text = `[{groupName}]`;
					selectTextbox.CursorPosition = math.clamp(selectTextbox.CursorPosition, #selectTextbox.Text == 3 and 3 or 2, #selectTextbox.Text);

					if activeGroupName and selectTextbox.Text ~= activeGroupName then
						saveGroupNameButton.Visible = true;

						if selectTextbox.Text == `[NewGroup]` then
							canEdit = false;
							refreshConfigActive();
						end
					else
						saveGroupNameButton.Visible = false;
						canEdit = true;
						refreshConfigActive();
					end
				end
				selectGroupTextChangeConn = selectTextbox:GetPropertyChangedSignal("Text"):Connect(onTextBoxUpdate);
				onTextBoxUpdate();

			end

			dropDownFrame:GetPropertyChangedSignal("Visible"):Connect(function()
				if dropDownFrame.Visible == false then
					toggleVisibility();

					if currentPage == MenuPagesEnum.Guide then
						updatePage();
					end
				end
			end);
		
			-- MARK: SelectPartDropDown;
			selectDropButton.MouseButton1Click:Connect(function()
				interface:PlayButtonClick();
		
				newDropDownList:Reset();

				newDropDownList.Frame.NameTag.Text = "Select Layer";
				local editedLayers = 0;
				function newDropDownList:OnOptionLoad(index, isLast, optionButton)
					local selectionName = optionButton.Name;

					local customPlan = customPlansCache[selectionName];
					if customPlan and customPlan:IsEdited() then
						editedLayers = editedLayers +1;
					end

					if isLast then
						if editedLayers > 0 then
							local newLabel = templateDropDownLabel:Clone();
							newLabel.TextLabel.Text = "Modified";
							newLabel.LayoutOrder = 0;
							newLabel.Parent = newDropDownList.ScrollFrame;
						end
						
						local newLabel2 = templateDropDownLabel:Clone();
						newLabel2.TextLabel.Text = "Default";
						newLabel2.LayoutOrder = #groupPartList;
						newLabel2.Parent = newDropDownList.ScrollFrame;
					end
				end

				function newDropDownList:OnNewButton(index, optionButton)
					local selectionName = optionButton.Name;
					local selectGroupName = selectionName:sub(1,1) == "[" and selectionName or nil;

					local customPlan = customPlansCache[selectionName];
					if customPlan and customPlan:IsEdited() then
						if selectGroupName then
							local groupCount = 0;
							
							for a=1, #itemViewport.PartDataList do
								local partData = itemViewport.PartDataList[a];
								if partData.Group == customPlan.Group then
									groupCount = groupCount +1;
								end
							end

							optionButton.Text = optionButton.Text..` ({groupCount}/{#itemViewport.PartDataList})`

						else
							if customPlan.Group then
								optionButton.Text = optionButton.Text..` [{customPlan.Group}]`;
							else
								optionButton.Text = optionButton.Text;
							end

						end

					else
						optionButton.LayoutOrder = optionButton.LayoutOrder + 200;

					end

					local function deleteLayer()
						Debugger:StudioWarn("Reset/delete layer");
						interface:PlayButtonClick();

						if selectionName == "[All]" then
							baseCustomPlan:Reset();
							local baseSkin = modCustomizationData.GetBaseSkinFromActiveId(itemId, storageItem.Values.ActiveSkin);
							baseCustomPlan.BaseSkin = baseSkin;

						else
							customPlansCache[selectionName] = nil;
							if selectGroupName then
								for a=1, #itemViewport.PartDataList do
									local partData = itemViewport.PartDataList[a];
									if partData.Group == selectionName then
										partData.Group = partData.PredefinedGroup;
									end
								end
								
								for a=#groupsList, 1, -1 do
									if groupsList[a] == selectionName then
										table.remove(groupsList, a);
									end
								end
							end
						end

						dropDownFrame.Visible = false;
						newSelection();
					end
					optionButton.TouchLongPress:Connect(deleteLayer);
					optionButton.MouseButton2Click:Connect(deleteLayer);
				end
				
				function newDropDownList:OnOptionSelect(index, optionButton)
					Debugger:StudioWarn("index", index, "optionButton", optionButton);
					dropDownFrame.Visible = false;
					activeGroupName = nil;

					local selectionName = optionButton.Name;
					local selectionPartData = {};
					local selectGroupName = selectionName:sub(1,1) == "[" and selectionName;

					for a=1, #itemViewport.PartDataList do
						local partData = itemViewport.PartDataList[a];
						if selectGroupName == "[All]" then
							table.insert(selectionPartData, partData);

						elseif selectGroupName and partData.Group == selectionName then
							table.insert(selectionPartData, partData);

						elseif partData.Key == selectionName then
							table.insert(selectionPartData, partData);

						end
					end

					newSelection(selectionPartData, selectGroupName);
					refreshConfigActive();
				end
		
				newDropDownList:LoadOptions(groupPartList);
				toggleVisibility(dropDownFrame);
			end)

			garbage:Tag(itemViewport.OnSelectionChanged:Connect(function()
				newSelection();
			end))
			
			function listMenu:OnMenuToggle()
				if not self.Menu.Visible then 
					return;
				end

				table.clear(itemViewport.SelectedHighlightParts);
				newSelection();
			end

			if itemViewport.PartDataList then
				modCustomizationData.ApplyCustomPlans(customPlansCache, itemViewport.PartDataList);
			end
		end
		
		function listMenu:OnVisiblityChanged()
			if not self.Menu.Visible then
				garbage:Destruct();

				if workbenchWindow.Visible and workbenchWindow.Binds.SelectedSlot then
					interface:ToggleWindow("WeaponStats", true);
				end
				return;
			end
			interface:ToggleWindow("WeaponStats", false);

			itemViewport.HightlightSelect = true;
			garbage:Tag(function()
				itemViewport.HightlightSelect = false;
			end)

		end

		return listMenu;
	end

	return WorkbenchClass;
end

return WorkbenchClass;
