local Debugger = require(game.ReplicatedStorage.Library.Debugger).new(script);
--==
local TweenService = game:GetService("TweenService");
local UserInputService = game:GetService("UserInputService");

local localPlayer = game.Players.LocalPlayer;

local modItemLibrary = shared.require(game.ReplicatedStorage.Library.ItemsLibrary);
local modClothingLibrary = shared.require(game.ReplicatedStorage.Library.ClothingLibrary);

local modColorsLibrary = shared.require(game.ReplicatedStorage.Library.ColorsLibrary);
local modSkinsLibrary = shared.require(game.ReplicatedStorage.Library.SkinsLibrary);
local modItemUnlockablesLibrary = shared.require(game.ReplicatedStorage.Library.ItemUnlockablesLibrary);
local modGoldShopLibrary = shared.require(game.ReplicatedStorage.Library.GoldShopLibrary);
local modClientGuis = shared.require(game.ReplicatedStorage.PlayerScripts.ClientGuis);
local modStrings = shared.require(game.ReplicatedStorage.Library.Util.Strings);
local modCustomizationData = shared.require(game.ReplicatedStorage.Library.CustomizationData);

local selectedColor3 = Color3.fromRGB(163, 255, 130);

local WorkbenchClass = {};
--==

function WorkbenchClass.init(interface: InterfaceInstance, workbenchWindow: InterfaceWindow)
	local modData = shared.require(localPlayer:WaitForChild("DataModule"));
	local binds = workbenchWindow.Binds;

	local _appearanceFrameTemplate = script:WaitForChild("AppearanceFrame");
	local appearanceListingTemplate = script:WaitForChild("AppearanceListing");
	local templateHintLabel = script:WaitForChild("HintLabel");

	local packFrameTemplate = script:WaitForChild("PackFrame");
	local styleButtonTemplate = script:WaitForChild("StyleButton");
	local unlockButtonTemplate = script:WaitForChild("UnlockableButton");

	local remotes = game.ReplicatedStorage.Remotes;
	local remoteSetAppearance = remotes.Workbench:WaitForChild("SetAppearance");

	local inspectWindow: InterfaceWindow = interface:GetWindow("ItemInspect");

	local firstSync = false;
	function WorkbenchClass.new(itemId, library, storageItem)
		Debugger:Warn(`Deprecated Appearance menu`);
		local itemDisplay = inspectWindow.Binds.ItemViewport;

		if firstSync == false then
			firstSync = true;

			modData:RequestData("ColorPacks");
			modData:RequestData("SkinsPacks");
			modData:GetFlag("CustomColors", true);
		end
		
		local listMenu = workbenchWindow.Binds.List.create();
		listMenu.Menu.Name = "appearanceMenu";
		listMenu:SetListPadding(UDim2.new(1, 0, 1, 0), {Top=UDim.new(0, 2)});
		listMenu:SetEnableScrollBar(false);
		listMenu:SetEnableSearchBar(false);
		
		local itemValues = storageItem.Values;
		local previousPart, previousPartMat, previousPartCol, tweenLink, itemPartSelected;
		
		local pickerMenu;
		
		local function highlightPart(partInstance)
			if partInstance == nil then
				if tweenLink then tweenLink:Cancel(); end;
				if previousPart then
					previousPart.Material = previousPartMat or Enum.Material.Metal;
					previousPart.Color = previousPartCol or Color3.fromRGB(60, 60, 60);
				end
				previousPart = nil;
			else
				previousPartMat = partInstance.Material;
				previousPartCol = partInstance.Color;
				
				partInstance.Material = Enum.Material.Glass;
				partInstance.Color = Color3.fromRGB(50, 50, 50);
				
				tweenLink = TweenService:Create(partInstance, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {Color=Color3.fromRGB(30, 30, 30)});
				tweenLink:Play();
				previousPart = partInstance;
			end;
		end
		
		function listMenu:OnVisiblityChanged()
			if self.Menu.Visible then
				itemDisplay.HightlightSelect = true;
			else
				itemDisplay.HightlightSelect = false;
			end
		end

		local appearanceListingFrames = {};
		local styleButtonDebounce = false;
		local previewChangeTick = tick();
		
		local unlockableLib = modItemUnlockablesLibrary:Find(itemId);
		if unlockableLib then
			local itemUnlockables = modItemUnlockablesLibrary:ListByKeyValue("ItemId", itemId);
			if itemUnlockables then
				local function setCharacterAccessories(unlockId)
					local previewActiveSkin = nil;
					if itemDisplay.DisplayStorageItem
					and itemDisplay.DisplayStorageItem.Values then
						previewActiveSkin = itemDisplay.DisplayStorageItem.Values.ActiveSkin;
					end

					if previewActiveSkin == unlockId then return end;
					
					itemDisplay:SetDisplay({
						ID = storageItem.ID;
						ItemId = itemId;
						Index = 1;
						Values = {
							ActiveSkin = unlockId;
						};
					});
				end
				setCharacterAccessories(itemValues.ActiveSkin);
				
				listMenu:SetEnableScrollBar(true);
				listMenu:SetEnableSearchBar(true);
				
				local unlockablesList = listMenu:NewBasicList();
				local newCateTab = listMenu:NewTab(unlockablesList);
				newCateTab.titleLabel.Text = "Skins";
				listMenu:Add(newCateTab, 1);
				listMenu:Add(unlockablesList, 2);

				local refreshButtonFuncs = {};
				
				local unlockableData = itemValues.Skins or {};
				local unlockableIds = {};
				for _, skinId in pairs(unlockableData) do
					local baseSkinId = skinId;
					if modStrings.getHexSuffix(baseSkinId) then
						baseSkinId = string.gsub(baseSkinId, "%s*#%x+$", "");
					end
					unlockableIds[baseSkinId] = true;
				end
				local chargesData = modData.Profile and modData.Profile.ItemUnlockables[itemId] or {};
				for b=1, #itemUnlockables do
					local unlockItemLib = itemUnlockables[b];
					
					local isUnlocked = unlockableIds[unlockItemLib.Id];
					if unlockItemLib.Name == "Default" or unlockItemLib.Unlocked == true then
						isUnlocked = true;
					elseif typeof(unlockItemLib.Unlocked) == "string" and unlockableIds[unlockItemLib.Unlocked] then
						isUnlocked = true;
					end
					
					if unlockItemLib.Hidden ~= true then
						-- MARK: New UnlockableButton 
						local unlockButton = unlockButtonTemplate:Clone();
						local txrLabel = unlockButton:WaitForChild("TextureLabel");
						local selectedLabel = unlockButton:WaitForChild("SelectedLabel");
						local titleLabel = unlockButton:WaitForChild("TitleLabel");
						local chargeLabel = unlockButton:WaitForChild("ChargesLabel");
						local goldIcon = unlockButton:WaitForChild("GoldIcon");
						local editButton = unlockButton:WaitForChild("Edit");

						local unlockableIcon = unlockItemLib.Icon;
						local unlockableItemId = unlockItemLib.Id;
						
						local unlockableItemLib = modItemLibrary:Find(unlockableItemId);
						if unlockableItemLib then
							unlockableIcon = unlockableItemLib.Icon;
						end
						
						txrLabel.Image = unlockableIcon or "";
						titleLabel.Text = unlockItemLib.Name;
						unlockButton.LayoutOrder = unlockItemLib.Name == "Default" and 0 or unlockItemLib.LayoutOrder or 1;
						unlockButton.LayoutOrder = isUnlocked and unlockButton.LayoutOrder or unlockButton.LayoutOrder + 999;
						unlockButton.ImageColor3 = isUnlocked and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(100, 100, 100);
						txrLabel.ImageColor3 = isUnlocked and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(100, 100, 100);

						local hasCharges = chargesData[unlockableItemId] ~= nil;
						if hasCharges then
							chargeLabel.Text = `∞`;
						end

						local goldShopLib = modGoldShopLibrary.Products:Find(unlockableItemId);
						if goldShopLib and unlockItemLib.Name ~= "Default" then
							goldIcon.Visible = true;
						else
							goldIcon.Visible = false;
						end
						

						local function refresh()
							if itemValues.ActiveSkin == nil and unlockItemLib.Name == "Default" then
								selectedLabel.Visible = true;
							else
								selectedLabel.Visible = itemValues.ActiveSkin == unlockableItemId;
							end
						end
						table.insert(refreshButtonFuncs, refresh);
						
						local function previewStyle()
							previewChangeTick = tick();
							setCharacterAccessories(unlockableItemId);
						end

						unlockButton.MouseEnter:Connect(previewStyle);

						unlockButton.MouseLeave:Connect(function()
							local t = tick();
							previewChangeTick = t;
							task.delay(0.2, function()
								if previewChangeTick ~= t then return end;

								setCharacterAccessories(itemValues.ActiveSkin);
							end)
						end)

						if unlockItemLib.Tintable then
							editButton.Visible = true;
							editButton.MouseButton1Click:Connect(function()
								interface:PlayButtonClick();

								
							end)

						else
							editButton.Visible = false;

						end
						
						if localPlayer.UserId == 16170943 or shared.gameConfig.BranchName == "Dev" then
							unlockButton.MouseButton2Click:Connect(function()
								interface:PlayButtonClick();
								
								local oldActiveId = itemValues.ActiveSkin;
								if itemValues.ActiveSkin == unlockableItemId then
									remoteSetAppearance:FireServer(binds.InteractPart , 9, storageItem.ID, "UnlockableId");
								else
									remoteSetAppearance:FireServer(binds.InteractPart , 9, storageItem.ID, "UnlockableId", unlockableItemId);
								end
								
								for a=1, 10, 0.1 do
									storageItem = modData.GetItemById(storageItem.ID);
									itemValues = storageItem.Values;
									if itemValues.ActiveSkin ~= oldActiveId then break; end;
									task.wait(0.1);
								end
								
								if unlockItemLib.PackageId or unlockItemLib.DefaultPackage then
									-- switch viewport accessory
									itemDisplay:SetDisplay(storageItem);
								end

								for b=1, #refreshButtonFuncs do
									if type(refreshButtonFuncs[b]) == "function" then
										refreshButtonFuncs[b]();
									end
								end
							end)
						end
						
						unlockButton.MouseButton1Click:Connect(function()
							interface:PlayButtonClick();

							if isUnlocked == nil and hasCharges then
								-- MARK: Use infinite;
								
								local name = unlockableItemLib and unlockableItemLib.Name or `{unlockItemLib.ItemId}:{unlockItemLib.Name}`;
								local icon = unlockableItemLib and unlockableItemLib.Icon or unlockItemLib.Icon;
								
								modClientGuis.promptDialogBox({
									Title=`Apply {name} Skin?`;
									Desc=`You are about to apply {name} skin on {unlockableItemLib.Name}?`;
									Icon=icon;
									Buttons={
										{
											Text="Apply";
											Style="Confirm";
											OnPrimaryClick=function(dialogWindow, textButton)
												local statusLabel = dialogWindow.Binds.StatusLabel;
												statusLabel.Text = "Applying<...>";
												remoteSetAppearance:FireServer(binds.InteractPart , 9, storageItem.ID, "UnlockableId", unlockableItemId);
												task.wait(0.5);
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
								
								return
							end;
							
							local oldActiveId = itemValues.ActiveSkin;
							if itemValues.ActiveSkin == unlockableItemId then
								remoteSetAppearance:FireServer(binds.InteractPart , 9, storageItem.ID, "UnlockableId");
							else
								remoteSetAppearance:FireServer(binds.InteractPart , 9, storageItem.ID, "UnlockableId", unlockableItemId);
							end
							canPreview = false;
							
							for a=1, 10, 0.1 do
								storageItem = modData.GetItemById(storageItem.ID);
								itemValues = storageItem.Values;
								if itemValues.ActiveSkin ~= oldActiveId then break; end;
								task.wait(0.1);
							end
							
							if unlockItemLib.PackageId or unlockItemLib.DefaultPackage then
								-- switch viewport accessory
								if itemDisplay.OnDisplayID == storageItem.ID then
									itemDisplay:SetDisplay(storageItem, function()
										for a=1, #itemDisplay.DisplayModels do
											local prefab = itemDisplay.DisplayModels[a].Prefab;

											for _, obj in pairs(prefab:GetChildren()) do
												local plan = modCustomizationData.newCustomizationPlan();
												plan.BaseSkin = itemValues.ActiveSkin;
												if obj:IsA("BasePart") then
													plan:ApplyAccessory(obj);
												else
													for _, part in pairs(obj:GetDescendants()) do
														if not part:IsA("BasePart") then continue end;
														plan:ApplyAccessory(part);
													end
												end
											end
										end
									end);
								end

							end
							
							for b=1, #refreshButtonFuncs do
								if type(refreshButtonFuncs[b]) == "function" then
									refreshButtonFuncs[b]();
								end
							end
						end)

						refresh();
						listMenu:AddSearchIndex(unlockButton, {unlockItemLib.ItemId; unlockableItemId; titleLabel.Text;});
						unlockButton.Parent = unlockablesList.list;
					end
				end
			end
		end

		for a=1, #itemDisplay.DisplayModels do
			local basePrefab = itemDisplay.DisplayModels[a].BasePrefab;
			local prefab = itemDisplay.DisplayModels[a].Prefab;
			
			if library == nil then continue end; -- weapon customizations;
			if itemDisplay.OnDisplayID == nil then continue end;

			local weldName = itemDisplay.DisplayModels[a].WeldName;
			
			local sortedAppearLib = {};
			for _, weaponPart in pairs(prefab:GetChildren()) do
				if not weaponPart:IsA("BasePart") then continue end
				if shared.gameConfig.BranchName ~= "Dev" and weaponPart:GetAttribute("WorkbenchIgnore") == true then continue end;
				table.insert(sortedAppearLib, weaponPart.Name);
			end
			table.sort(sortedAppearLib, function(a, b) return a:lower() < b:lower() end);
			
			local canPreview = true;
			for a=1, #sortedAppearLib do
				local partName = sortedAppearLib[a];
				
				local refBasePart = basePrefab:FindFirstChild(partName);
				
				local newListing = appearanceListingTemplate:Clone();
				local listTitle = newListing:WaitForChild("Title");
				local colorButton = newListing:WaitForChild("ColorButton");
				local textureLabel = colorButton:WaitForChild("TextureLabel");

				local partInstance = prefab and prefab:FindFirstChild(partName);

				local prefix = (weldName == "LeftToolGrip" and "L-" or weldName == "RightToolGrip" and "R-" or "");
				local partTitle = (prefix == "L-" and "Left " or prefix == "R-" and "Right " or "")..(refBasePart:GetAttribute("PartLabel") or partName);

				if partInstance:GetAttribute("WorkbenchIgnore") == true then
					partTitle = "[DB] "..partTitle;
				end
				if partInstance:GetAttribute("MatchCustomization") then
					continue
				end;
				
				local dataKey = prefix..partName;
				
				local function updateUi()
					if itemValues.PartAlpha and itemValues.PartAlpha[dataKey] == true then
						partTitle = "<s>"..partTitle.."</s>";
					end

					listTitle.Text = partTitle;
				end
				updateUi();

				local defaultPartColor = refBasePart.Color;
				local colorObject = itemValues.Colors and itemValues.Colors[dataKey] and modColorsLibrary.Get(itemValues.Colors[dataKey]);
				if colorObject then
					textureLabel.BackgroundColor3 = colorObject.Color;
				else
					textureLabel.BackgroundColor3 = partInstance and partInstance.Color or defaultPartColor;
				end
				local skinObject = itemValues.Textures and itemValues.Textures[dataKey] and modSkinsLibrary.Get(itemValues.Textures[dataKey]);
				if skinObject then
					textureLabel.Image = skinObject.Image;
					textureLabel.ImageColor3 = skinObject.Color;
				else
					textureLabel.Image = "";
				end
				
				local function clearAllButtonClick()
					if styleButtonDebounce then return end;
					if partInstance == nil then return end;

					Debugger:Log("Clear")
					styleButtonDebounce = true;
					interface:PlayButtonClick();
					highlightPart();

					textureLabel.BackgroundColor3 = defaultPartColor;
					remoteSetAppearance:FireServer(binds.InteractPart , 5, storageItem.ID, dataKey);
					
					modColorsLibrary.SetColor(partInstance, nil);
					modSkinsLibrary.SetTexture(partInstance, nil);

					textureLabel.Image = "";
					task.wait(0.1);
					styleButtonDebounce = false;
				end
				
				colorButton.MouseButton2Click:Connect(clearAllButtonClick)
				if UserInputService.TouchEnabled then
					colorButton.TouchLongPress:Connect(clearAllButtonClick);
				end
				
				colorButton.MouseButton1Click:Connect(function()
					if styleButtonDebounce then return end;

					itemPartSelected = partInstance;
					if itemPartSelected == nil then
						return 
					end;
					
					styleButtonDebounce = true;
					interface:PlayButtonClick();
					highlightPart();
					
					local activePartColor = itemPartSelected:GetAttribute("ColorId");
					local activePartTexture = itemPartSelected:GetAttribute("SkinId");

					local function newAppearancePicker()
						local listMenuAppearance = binds.List.create();
						listMenuAppearance.Menu.Name = "appearancePicker";

						local function revertPartColor()
							modColorsLibrary.SetColor(itemPartSelected, activePartColor);
							modSkinsLibrary.SetTexture(itemPartSelected, activePartTexture);

							local invis = itemValues.PartAlpha and itemValues.PartAlpha[dataKey]
							if invis == true then
								itemPartSelected.Transparency = 1;
								
							else
								if itemPartSelected:GetAttribute("DefaultTransparency") then
									itemPartSelected.Transparency = itemPartSelected:GetAttribute("DefaultTransparency");
								end
							end
						end

						local function loadPackList(packsList, listFrame)
							local refreshButtonFuncs = {};

							local customColors = modData:GetFlag("CustomColors");
							if customColors and packsList == modColorsLibrary.Packs then
								packsList.Custom = {Name="Lydia's Colors"; LayoutOrder=0; List={}; Owned=true; CustomColors=true;};

								local orderList = {};

								for hex, _ in pairs(customColors.Unlocked) do
									local color = Color3.fromHex(hex);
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
									table.insert(packsList.Custom.List, getColor);
								end
							end

							for packIndex, packData in pairs(packsList) do
								if packData.Owned == nil or packData.Owned == false then continue end;

								local newPackFrame = packFrameTemplate:Clone();
								local titleLabel = newPackFrame:WaitForChild("Title");
								local stylesList = newPackFrame:WaitForChild("GridList");
								local stylesListGridLayout = stylesList:WaitForChild("UIGridLayout");

								titleLabel.Text = packData.Name;
								newPackFrame.LayoutOrder = packData.LayoutOrder;

								for a=1, #packData.List do
									local styleButton = styleButtonTemplate:Clone();
									local txrLabel = styleButton:WaitForChild("TextureLabel");
									local selectedLabel = styleButton:WaitForChild("SelectedLabel");
									
									if packsList == modColorsLibrary.Packs then
										stylesListGridLayout.CellSize = UDim2.new(0, 25, 0, 25);
									end
									
									local function refreshButton()
										if packsList == modColorsLibrary.Packs and activePartColor == packData.List[a].Id then
											selectedLabel.Visible = true;
											styleButton.ImageColor3 = selectedColor3;
										elseif packsList == modSkinsLibrary.Packs and activePartTexture == packData.List[a].Id then
											selectedLabel.Visible = true;
											styleButton.ImageColor3 = selectedColor3;
										else
											selectedLabel.Visible = false;
											styleButton.ImageColor3 = Color3.fromRGB(255, 255, 255);
										end
									end
									table.insert(refreshButtonFuncs, refreshButton);
									refreshButton();

									local function previewStyle()
										canPreview = true;
										if packsList == modColorsLibrary.Packs then
											modColorsLibrary.SetColor(itemPartSelected, packData.List[a].Id, false);

										elseif packsList == modSkinsLibrary.Packs then
											modSkinsLibrary.SetTexture(itemPartSelected, packData.List[a].Id, false);

										end
									end

									styleButton.MouseEnter:Connect(previewStyle);
									styleButton.MouseMoved:Connect(function()
										if not canPreview then return end;
										previewStyle()
									end);

									styleButton.MouseLeave:Connect(function()
										revertPartColor();
									end)

									styleButton.MouseButton1Click:Connect(function()
										interface:PlayButtonClick();
										if packsList == modColorsLibrary.Packs then
											if activePartColor == packData.List[a].Id then
												textureLabel.BackgroundColor3 = defaultPartColor;
												remoteSetAppearance:FireServer(binds.InteractPart , 3, storageItem.ID, dataKey);
												activePartColor = nil;
												canPreview = false;
											else
												textureLabel.BackgroundColor3 = packData.List[a].Color;
												remoteSetAppearance:FireServer(binds.InteractPart , 1, storageItem.ID, dataKey, packData.List[a].Id);
												activePartColor = packData.List[a].Id;
											end
											modColorsLibrary.SetColor(itemPartSelected, activePartColor);

										elseif packsList == modSkinsLibrary.Packs then
											if activePartTexture == packData.List[a].Id then
												remoteSetAppearance:FireServer(binds.InteractPart , 4, storageItem.ID, dataKey);
												textureLabel.Image = "";
												activePartTexture = nil;
												canPreview = false;

											else
												if packData.List[a].Icon == nil then
													remoteSetAppearance:FireServer(binds.InteractPart , 2, storageItem.ID, dataKey, packData.List[a].Id);
													textureLabel.Image = packData.List[a].Image;
													textureLabel.ImageColor3 = packData.List[a].Color;
													textureLabel.TileSize = UDim2.new(packData.List[a].StudsPerTile.X, 0, packData.List[a].StudsPerTile.Y, 0);
												else
													textureLabel.Image = packData.List[a].Icon;
												end
												activePartTexture = packData.List[a].Id;
											end
											modSkinsLibrary.SetTexture(itemPartSelected, activePartTexture);

										end
										for b=1, #refreshButtonFuncs do
											if type(refreshButtonFuncs[b]) == "function" then
												refreshButtonFuncs[b]();
											end
										end
										--Interface.RefreshNavigations();
										--Interface.SetPage(listMenu.Menu);
									end)

									if packsList == modColorsLibrary.Packs then
										txrLabel.BackgroundColor3 = packData.List[a].Color;
										txrLabel.BackgroundTransparency = 0;
										
									elseif packsList == modSkinsLibrary.Packs then
										if packData.List[a].Icon == nil then
											txrLabel.Image = packData.List[a].Image;
											txrLabel.BackgroundTransparency = 1;
											txrLabel.ImageColor3 = packData.List[a].Color;
											local scale = packData.List[a].StudsPerTile;
											txrLabel.TileSize = UDim2.new(scale.X*5, 0, scale.Y*5, 0);
										else
											txrLabel.Image = packData.List[a].Icon;
										end
										
									end
									styleButton.LayoutOrder = packData.List[a].Order or a;
									styleButton.Name = packData.List[a].Name;
									styleButton.Parent = stylesList;
									listMenuAppearance:AddSearchIndex(styleButton, {packData.List[a].Id; packData.List[a].Name; "custom"});
								end
								newPackFrame.Parent = listFrame;
							end
						end
						
						--= Set empty
						do
							local styleButton = styleButtonTemplate:Clone();
							local txrLabel = styleButton:WaitForChild("TextureLabel");
							local selectedLabel = styleButton:WaitForChild("SelectedLabel");
							
							txrLabel.Visible = false;
							
							local textLabel = styleButton:WaitForChild("TextLabel");
							textLabel.Visible = true;
							styleButton.Size = UDim2.new(1, 0, 0, 30);
							styleButton.ImageColor3 = Color3.fromRGB(205, 255, 211)
							
							local function refreshButton()
								if activePartTexture == 0 then
									selectedLabel.Visible = true;
									styleButton.ImageColor3 = selectedColor3;
								else
									selectedLabel.Visible = false;
									styleButton.ImageColor3 = Color3.fromRGB(255, 255, 255);
								end
							end
							refreshButton();
							
							local function previewStyle()
								canPreview = true;
								modSkinsLibrary.SetTexture(itemPartSelected, 0, false);
							end

							styleButton.MouseEnter:Connect(previewStyle);
							styleButton.MouseMoved:Connect(function()
								if not canPreview then return end;
								previewStyle();
								
							end);

							styleButton.MouseLeave:Connect(function()
								revertPartColor();
								
							end)

							styleButton.MouseButton1Click:Connect(function()
								interface:PlayButtonClick();

								remoteSetAppearance:FireServer(binds.InteractPart , 2, storageItem.ID, dataKey, 0);
								modSkinsLibrary.SetTexture(itemPartSelected, activePartTexture);
								activePartTexture = 0;
								
								updateUi();
							end)

							styleButton.LayoutOrder = 0;
							styleButton.Name = "Clear";
							
							listMenuAppearance:AddSearchIndex(styleButton, {"Clear";});
							
							local basicList = listMenuAppearance:NewBasicList();
							basicList.Size = UDim2.new(1, 0, 0, 30);
							listMenuAppearance:Add(basicList, 0);
							styleButton.Parent = basicList.list;
						end
						
						-- ToggleVisibility
						if true then--partData.ToggleVisibility == true or shared.gameConfig.BranchName == "Dev" then
							do
								local styleButton = styleButtonTemplate:Clone();
								local txrLabel = styleButton:WaitForChild("TextureLabel");

								txrLabel.Visible = false;

								local textLabel = styleButton:WaitForChild("TextLabel");
								textLabel.Text = "Toggle Visibility";
								textLabel.Visible = true;
								styleButton.Size = UDim2.new(1, 0, 0, 30);
								styleButton.ImageColor3 = Color3.fromRGB(100, 100, 100)

								local function previewStyle()
									canPreview = true;
									if itemPartSelected:GetAttribute("DefaultTransparency") == nil then
										itemPartSelected:SetAttribute("DefaultTransparency", itemPartSelected.Transparency);
									end
									
									local invis = itemValues.PartAlpha and itemValues.PartAlpha[dataKey]
									if invis == true then
										itemPartSelected.Transparency = 0;
									else
										itemPartSelected.Transparency = 1;
									end
								end

								styleButton.MouseEnter:Connect(previewStyle);
								styleButton.MouseMoved:Connect(function()
									if not canPreview then return end;
									previewStyle()
								end);

								styleButton.MouseLeave:Connect(function()
									revertPartColor();
								end)

								styleButton.MouseButton1Click:Connect(function()
									interface:PlayButtonClick();

									remoteSetAppearance:FireServer(binds.InteractPart , 6, storageItem.ID, dataKey);
									
									local invis = itemValues.PartAlpha and itemValues.PartAlpha[dataKey]
									if invis == true then
										if itemPartSelected:GetAttribute("DefaultTransparency") then
											itemPartSelected.Transparency = itemPartSelected:GetAttribute("DefaultTransparency");
										end
										
										itemValues.PartAlpha[dataKey] = nil;
									else
										itemPartSelected.Transparency = 1;
										
										if itemValues.PartAlpha == nil then
											itemValues.PartAlpha = {};
										end
										itemValues.PartAlpha[dataKey] = true;
									end
									
									updateUi();
								end)

								styleButton.LayoutOrder = 0;
								styleButton.Name = "Toggle Visibility";

								listMenuAppearance:AddSearchIndex(styleButton, {"Visibility";});

								local basicList = listMenuAppearance:NewBasicList();
								basicList.Size = UDim2.new(1, 0, 0, 30);
								listMenuAppearance:Add(basicList, 0);
								styleButton.Parent = basicList.list;
							end
							
						end
						

						local categoryColors = modColorsLibrary.Packs;
						local colorsList = listMenuAppearance:NewBasicList();
						local newCateTabColors = listMenuAppearance:NewTab(colorsList);
						newCateTabColors.titleLabel.Text = "Colors";
						listMenuAppearance:Add(newCateTabColors, 4);

						listMenuAppearance:Add(colorsList, 5);
						loadPackList(categoryColors, colorsList.list);

						local categoryTextures = modSkinsLibrary.Packs;
						local texturesList = listMenuAppearance:NewBasicList();
						local newCateTabTextures = listMenuAppearance:NewTab(texturesList);
						newCateTabTextures.titleLabel.Text = "Textures";
						listMenuAppearance:Add(newCateTabTextures, 7);
						listMenuAppearance:Add(texturesList, 8);
						loadPackList(categoryTextures, texturesList.list);

						return listMenuAppearance;
					end

					binds.ClearPages("appearancePicker");
					pickerMenu = newAppearancePicker();
					binds.RefreshNavigations();
					binds.SetPage(pickerMenu.Menu);

					task.wait(0.1);
					styleButtonDebounce = false;
				end)

				newListing.MouseEnter:Connect(function()
					for a=1, #appearanceListingFrames do
						if appearanceListingFrames[a] ~= newListing then
							TweenService:Create(appearanceListingFrames[a], TweenInfo.new(0.2), {BackgroundColor3=Color3.new(10/255, 10/255, 10/255)}):Play();
						end
					end
					if previousPart then highlightPart() end;
					TweenService:Create(newListing, TweenInfo.new(0.2), {BackgroundColor3=Color3.new(20/255, 20/255, 20/255)}):Play();
					highlightPart(partInstance);
				end)

				newListing.MouseLeave:Connect(function()
					TweenService:Create(newListing, TweenInfo.new(0.2), {BackgroundColor3=Color3.new(10/255, 10/255, 10/255)}):Play();
					highlightPart();
				end)

				listMenu:Add(newListing);
				table.insert(appearanceListingFrames, newListing);
			end
			
			local newHint = templateHintLabel:Clone();
			
			if UserInputService.TouchEnabled and UserInputService.MouseEnabled == false then
				newHint.Text = "Tap to set, Hold to clear";
			end
			
			listMenu:Add(newHint);
			
			
			local unlockablesList = listMenu:NewBasicList();
			local newCateTab = listMenu:NewTab(unlockablesList);
			newCateTab.titleLabel.Text = "Skins";
			listMenu:Add(newCateTab, 3);
			listMenu:Add(unlockablesList, 4);

			local weaponSkins = itemValues.Skins or {};
			local refreshButtonFuncs = {};
			for a=1, #weaponSkins do
				local skinId = weaponSkins[a];
				local skinLib = modSkinsLibrary.Get(tostring(skinId));
				if skinLib == nil then continue end;
				
				local skinName = skinLib.Name;
				
				local unlockButton = unlockButtonTemplate:Clone();
				local txrLabel = unlockButton:WaitForChild("TextureLabel");
				local selectedLabel = unlockButton:WaitForChild("SelectedLabel");
				local titleLabel = unlockButton:WaitForChild("TitleLabel");

				txrLabel.Image = "";
				titleLabel.Text = skinName;
				unlockButton.LayoutOrder = a;
				selectedLabel.Visible = false;

				local function refreshButton()
					if itemValues.ActiveSkin == skinId then
						selectedLabel.Visible = true;
					else
						selectedLabel.Visible = false;
					end
				end
				table.insert(refreshButtonFuncs, refreshButton);
				refreshButton();

				unlockButton.MouseButton1Click:Connect(function()
					interface:PlayButtonClick();

					local oldActiveId = itemValues.ActiveSkin;
					if itemValues.ActiveSkin == skinId then
						remoteSetAppearance:FireServer(binds.InteractPart , 9, storageItem.ID, "WeaponSkinId");
					else
						remoteSetAppearance:FireServer(binds.InteractPart , 9, storageItem.ID, "WeaponSkinId", skinId);
					end
					canPreview = false;
					
					for a=1, 10, 0.1 do
						storageItem = modData.GetItemById(storageItem.ID);
						itemValues = storageItem.Values;
						if itemValues.ActiveSkin ~= oldActiveId then break; end;
						task.wait(0.1);
					end

					if prefab then
						for a=1, #sortedAppearLib do
							local partName = sortedAppearLib[a];
							local partInstance = prefab:FindFirstChild(partName);

							modSkinsLibrary.SetTexture(partInstance, skinId);
						end
					end
					for b=1, #refreshButtonFuncs do
						if type(refreshButtonFuncs[b]) == "function" then
							refreshButtonFuncs[b]();
						end
					end
				end)

				listMenu:AddSearchIndex(unlockButton, {skinName});
				unlockButton.Parent = unlockablesList.list;
			end

		end
		
		return listMenu;
	end



	return WorkbenchClass;
end

return WorkbenchClass;