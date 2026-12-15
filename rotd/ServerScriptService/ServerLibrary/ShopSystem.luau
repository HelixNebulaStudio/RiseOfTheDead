
local Debugger = require(game.ReplicatedStorage.Library.Debugger).new(script);
--==
local modGlobalVars = shared.require(game.ReplicatedStorage:WaitForChild("GlobalVariables"));
local modRemotesManager = shared.require(game.ReplicatedStorage.Library.RemotesManager);
local modShopLibrary = shared.require(game.ReplicatedStorage.Library.GeneralShopLibrary);
local modBranchConfigurations = shared.require(game.ReplicatedStorage.Library.BranchConfigurations);
local modItemsLibrary = shared.require(game.ReplicatedStorage.Library.ItemsLibrary);
local modBattlePassLibrary = shared.require(game.ReplicatedStorage.Library.BattlePassLibrary);
local modInteractables = shared.require(game.ReplicatedStorage.Library.Interactables);
local modBlueprintLibrary = shared.require(game.ReplicatedStorage.Library.BlueprintLibraryRotd);
local modAudio = shared.require(game.ReplicatedStorage.Library.Audio);

local modEvents = shared.require(game.ServerScriptService.ServerLibrary.Events);
local modMission = shared.require(game.ServerScriptService.ServerLibrary.Mission);
local modStorage = shared.require(game.ServerScriptService.ServerLibrary.Storage);
local modItemDrops = shared.require(game.ServerScriptService.ServerLibrary.ItemDrops);
local modAnalyticsService = shared.require(game.ServerScriptService.ServerLibrary.AnalyticsService);

local ShopSystem = {};
--==

function IsInShopRange(player, storeObject)
	if storeObject == nil then return modShopLibrary.PurchaseReplies.TooFar; end;
    if not workspace:IsAncestorOf(storeObject) then return modShopLibrary.PurchaseReplies.ShopClosed; end;

    if player:DistanceFromCharacter(storeObject.Position) > 17 then
        return modShopLibrary.PurchaseReplies.TooFar;
    end
        
    return nil;
end


local ShopActionHandlers = {};
ShopSystem.ShopActionHandlers = ShopActionHandlers;

function ShopSystem.RegisterActionHandler(actionName: string, func)
    ShopActionHandlers[actionName] = func;
end

function ShopSystem.onRequire()

    --MARK: iteminfo
    ShopSystem.RegisterActionHandler("iteminfo", function(player, ...)
        local itemId = ...;
        
        local r = modItemDrops.Info(itemId);
        --r.SourceText = nil;
        return r;
    end)


    --MARK: sellitem
    ShopSystem.RegisterActionHandler("sellitem", function(player, ...)
        local storeObject, id, amt = ...;

        amt = shared.IsNan(amt) and 1 or amt;
        local inRange = IsInShopRange(player, storeObject); 
        if inRange ~= nil then return inRange end;

        local playerClass: PlayerClass = shared.modPlayers.get(player);
        local profile: ProfileRotd = shared.modProfile:Get(player) :: ProfileRotd;
        local gameSave: GameSaveRotd = profile:GetActiveSave() :: GameSaveRotd;
        local inventory: Storage = gameSave.Inventory;

        local storageItem = inventory ~= nil and inventory:Find(id) or nil;
        local itemLib = storageItem and modItemsLibrary:Find(storageItem.ItemId) or nil;
        local bpLib = itemLib and modBlueprintLibrary.Get(itemLib.Id) or nil;

        if itemLib then
            local price = modShopLibrary.SellPrice[itemLib.Id]
                or bpLib and (bpLib.SellPrice or (bpLib.Tier and modShopLibrary.SellPrice["Tier"..bpLib.Tier])) or nil;
            if price then
                local sellAmt = math.clamp(amt or 1, 1, storageItem.Quantity);
                local sellPrice = sellAmt * price;

                inventory:Remove(id, sellAmt, function()
                    shared.Notify(player, ("Sold $Amt $Item for $$Price."):gsub("$Amt", sellAmt):gsub("$Item", itemLib.Name):gsub("$Price", sellPrice), "Reward");
                    Debugger:Log("Player (",player.Name,") sold a",itemLib.Name,"for $"..sellPrice);

                    if gameSave:AddStat("Money", sellPrice) > 0 then
                        modAnalyticsService:Source{
                            Player = player;
                            Currency = modAnalyticsService.Currency.Money;
                            Amount = sellPrice;
                            EndBalance = gameSave:GetStat("Money");
                            ItemSKU = `SellItem:{storageItem.ItemId}`;
                        };

                        profile:GuiAction("hint_moneyreward", `<b>+${sellPrice}</b> Sold {itemLib.Name}`);
                    end

                end);
                

                local bonus = 0;
                if shared.WorldName == "Safehome" then
                    bonus = math.ceil(sellPrice*0.15);
                    shared.Notify(player, ("You got $"..bonus.." bonus for selling in safehome.") , "Reward");
                    
                    if gameSave:AddStat("Money", bonus) > 0 then
                        modAnalyticsService:Source{
                            Player=player;
                            Currency=modAnalyticsService.Currency.Money;
                            Amount=bonus;
                            EndBalance=gameSave:GetStat("Money");
                            ItemSKU="SellItem:SafehomeBonus";
                        };

                        profile:GuiAction("hint_moneyreward", `<b>+${bonus}</b> Safehome sell bonus`);
                    end
                end

                
                local finalPrice = sellPrice + bonus;
                if finalPrice > 0 then
                    shared.modEventService:ServerInvoke("Generic_BindTrigger", {ReplicateTo={player}}, "ShopService_Sell", {
                        Player = player;
                        FinalPrice = finalPrice;
                        StorageItem = storageItem;
                    });
                end

                profile:AddPlayPoints(sellPrice/300, "Source:Money");
                modAudio.Play("MoneyPickup", playerClass.Head);
                
                return modShopLibrary.PurchaseReplies.Success;
            else
                return modShopLibrary.PurchaseReplies.InvalidItem;
            end
        else
            return modShopLibrary.PurchaseReplies.InvalidItem;
        end
    end)
    

    --MARK: buyitem

    ShopSystem.RegisterActionHandler("buyitem", function(player, ...)
        local storeObject, productId = ...;

        local inRange = IsInShopRange(player, storeObject); 
        if inRange ~= nil then return inRange end;

        local productInfo = modShopLibrary.Products:Find(productId);
        if productInfo == nil then return modShopLibrary.PurchaseReplies.InvalidProduct end;

        local playerClass: PlayerClass = shared.modPlayers.get(player);
        local profile: ProfileRotd = shared.modProfile:Get(player) :: ProfileRotd;
        local gameSave: GameSaveRotd = profile:GetActiveSave() :: GameSaveRotd;
        local inventory: Storage = gameSave.Inventory;

        local itemLib = modItemsLibrary:Find(productInfo.Id);

        local currency = productInfo.Currency;
        local price = productInfo.Price;

        if inventory and gameSave.GetStat and gameSave:GetStat(currency) >= price then
            if inventory:SpaceCheck{{ItemId=itemLib.Id; Data={Quantity=(productInfo.Amount or 1)};}} then

                gameSave:AddStat(currency, -price);
                inventory:Add(itemLib.Id, {Quantity=(productInfo.Amount or 1);}, function(queueEvent, storageItem)
                    task.spawn(function()
                        shared.Notify(player, "You purchased ".. ((productInfo.Amount or 1) > 1 and productInfo.Amount or "a").." ".. itemLib.Name, "Reward");
                        Debugger:Log("Player (",player.Name,") purchased a",itemLib.Name);
                        
                        modStorage.OnItemSourced:Fire(nil, storageItem,  storageItem.Quantity);
                    end)
                end);
            else
                return modShopLibrary.PurchaseReplies.InventoryFull;
            end
            
            modAnalyticsService:Sink{
                Player=player;
                Currency=modAnalyticsService.Currency[currency];
                Amount=price;
                EndBalance=gameSave:GetStat(currency);
                ItemSKU=`BuyItem:{itemLib.Id}`;
            };

            profile:AddPlayPoints(price/300, "Sink:Money");
            modAudio.Play("Purchase", playerClass.Head);
            
            shared.modEventService:ServerInvoke("Shop_BindActionEvent", {ReplicateTo={player}}, "BuyItem", {
                ItemId = itemLib.Id;
                Cost = price;
            });

            return modShopLibrary.PurchaseReplies.Success;
        else
            return modShopLibrary.PurchaseReplies.InsufficientCurrency;
        end
    end)


    --MARK: buyammo
    ShopSystem.RegisterActionHandler("buyammo", function(player, ...)
        local packet = ...;

        local interactConfig = packet.InteractConfig;
        local supplierSiid = packet.SupplierSiid;

        local siid = packet.Siid;
        local storageId = packet.StorageId;

        local ammoPouchData;
        local interactable: InteractableInstance;

        if supplierSiid then
            local ammoPouchStorageItem = modStorage.FindIdFromStorages(supplierSiid, player);
            if ammoPouchStorageItem == nil then return modShopLibrary.PurchaseReplies.InvalidProduct; end;

            ammoPouchData = modEvents:GetEvent(player, "AmmoPouchData") or {
                Id="AmmoPouchData";
                Charges=3;
            };

            if ammoPouchData.Charges <= 0 then
                return modShopLibrary.PurchaseReplies.ExhaustedUses;
            end

        else
            interactable = modInteractables.getOrNew(interactConfig);
            if interactable == nil then return modShopLibrary.PurchaseReplies.InvalidProduct; end;

            local interactPart = interactable.Part;
            local inRange = IsInShopRange(player, interactPart);
            if inRange ~= nil then return inRange end;

            if (shared:: any).modAntiCheatService:GetLastTeleport(player) <= 3 then
                return modShopLibrary.PurchaseReplies.TooFar; 
            end;
        end

        local playerClass: PlayerClass = shared.modPlayers.get(player);
        local profile: ProfileRotd = shared.modProfile:Get(player) :: ProfileRotd;
        local gameSave: GameSaveRotd = profile:GetActiveSave() :: GameSaveRotd;
        local inventory: Storage = gameSave.Inventory;

        local storage;
        
        if storageId == "portableautoturret" then
            storage = gameSave.Storages[storageId];
        else
            storage = inventory;
        end
        if storage == nil then 
            Debugger:Warn("PurchaseAmmunition>> Missing storage");
            return modShopLibrary.PurchaseReplies.InvalidProduct;
        end;
        
        local storageItem = storage:Find(siid);
        if storageItem == nil then
            Debugger:Warn("PurchaseAmmunition>> Missing storage item.");
            return modShopLibrary.PurchaseReplies.InvalidProduct;
        end
        
        local equipmentClass: EquipmentClass = playerClass.WieldComp:GetEquipmentClass(siid, storageItem.ItemId, storageItem);
        if equipmentClass == nil or equipmentClass.Class ~= "Gun" then
            Debugger:Warn("PurchaseAmmunition>> Missing equipment class.");
            return modShopLibrary.PurchaseReplies.InvalidProduct;
        end

        local ammoCurrency = modShopLibrary.AmmunitionCurrency or "Money";
        local playerCurrency = gameSave and gameSave.GetStat and gameSave:GetStat(ammoCurrency);
        local price, mags = modShopLibrary.CalculateAmmoPrice(
            storageItem.ItemId, 
            storageItem.Values, 
            equipmentClass.Configurations, 
            playerCurrency, 
            (profile :: any).Punishment == modGlobalVars.Punishments.AmmoCostPenalty
        );

        if playerCurrency < price then
            return modShopLibrary.PurchaseReplies.InsufficientCurrency;
        end
        
        if interactable then
            if interactable.Values.UseLimit then
                local playerUses = (interactable.Values.PlayerUses[player.Name] or 0);
                
                if playerUses >= interactable.Values.UseLimit then
                    return modShopLibrary.PurchaseReplies.ExhaustedUses;
                end
                
                interactable.Values.PlayerUses[player.Name] = playerUses +1;
                interactable:Sync({player});
            end
        end

        gameSave:AddStat(ammoCurrency, -price);

        equipmentClass.ClassSelf:RefillAmmo(equipmentClass, storageItem);

        if ammoPouchData then
            local ammoPouchEquipmentClass: EquipmentClass = playerClass.WieldComp:GetEquipmentClass(supplierSiid);
            local maxCharges = ammoPouchEquipmentClass.Configurations.RefillCharge;
            
            ammoPouchData.Charges = math.clamp(ammoPouchData.Charges -1, 0, maxCharges);
            modEvents:NewEvent(player, ammoPouchData, true);
        end

        if price > 0 then
            modAnalyticsService:Sink{
                Player=player;
                Currency=modAnalyticsService.Currency[ammoCurrency];
                Amount=price;
                EndBalance=gameSave:GetStat(ammoCurrency);
                ItemSKU=`BuyAmmo:{storageItem.ItemId}`;
            };
            
        end

        shared.modEventService:ServerInvoke("Shop_BindActionEvent", {ReplicateTo={player}}, "BuyAmmo", {
            StorageItem = storageItem;
            Cost = price;
        });

        profile:AddPlayPoints(price/300, "Sink:Money");
        modAudio.Play("Purchase", playerClass.Head);
        
        shared.Notify(player, `{storageItem.Library.Name} ammunition refilled.`, "Inform");
        
        return modShopLibrary.PurchaseReplies.Success;
    end)
    

    --MARK: buyrepair
    ShopSystem.RegisterActionHandler("buyrepair", function(player, ...)
        local storeObject, storageItemID = ...;

        local inRange = IsInShopRange(player, storeObject); if inRange ~= nil then return inRange end;
        
        if (shared:: any).modAntiCheatService:GetLastTeleport(player) <= 3 then
            return modShopLibrary.PurchaseReplies.TooFar; 
        end;

        local storageItem, storage = modStorage.FindIdFromStorages(storageItemID, player);
        if storage == nil then 
            Debugger:Warn("BuyRepair>> Missing storage");
            return modShopLibrary.PurchaseReplies.InvalidProduct;
        end;
        if storageItem == nil then 
            Debugger:Warn("BuyRepair>> Missing storage");
            return modShopLibrary.PurchaseReplies.InvalidProduct;
        end;

        local playerClass: PlayerClass = shared.modPlayers.get(player);
        local profile: ProfileRotd = shared.modProfile:Get(player) :: ProfileRotd;
        local gameSave: GameSaveRotd = profile:GetActiveSave() :: GameSaveRotd;

        local playerCurrency = gameSave and gameSave.GetStat and gameSave:GetStat("Money")
        local repairPrice = modShopLibrary.RepairPrice[storageItem.ItemId];
        if playerCurrency < repairPrice then
            return modShopLibrary.PurchaseReplies.InsufficientCurrency;
        end

        gameSave:AddStat("Money", -repairPrice);
        storageItem:DeleteValues("Health");
        storageItem:Sync({"Health"});

        gameSave.AppearanceData:Update(gameSave.Clothing);

        if repairPrice > 0 then
            modAnalyticsService:Sink{
                Player=player;
                Currency=modAnalyticsService.Currency.Money;
                Amount=repairPrice;
                EndBalance=gameSave:GetStat("Money");
                ItemSKU=`Repair:{storageItem.ItemId}`;
            };
        end

        local itemLib = modItemsLibrary:Find(storageItem.ItemId);
        shared.Notify(player, itemLib.Name.." repaired.", "Inform");

        profile:AddPlayPoints(repairPrice/300, "Sink:Money");
        modAudio.Play("Crafting1", playerClass.Head);
        
        return modShopLibrary.PurchaseReplies.Success;
    end)


    --MARK: refillcharges
    ShopSystem.RegisterActionHandler("refillcharges", function(player, ...)
        local storeObject, storageItemID = ...;

        local inRange = IsInShopRange(player, storeObject); 
        if inRange ~= nil then return inRange end;
        
        if (shared :: any).modAntiCheatService:GetLastTeleport(player) <= 3 then
            return modShopLibrary.PurchaseReplies.TooFar; 
        end;
        
        local storageItem, storage = modStorage.FindIdFromStorages(storageItemID, player);
        if storage == nil then 
            Debugger:Warn("BuyRepair>> Missing storage");
            return modShopLibrary.PurchaseReplies.InvalidProduct;
        end;
        if storageItem == nil then 
            Debugger:Warn("BuyRepair>> Missing storage");
            return modShopLibrary.PurchaseReplies.InvalidProduct;
        end;

        local itemId = storageItem.ItemId;

        if itemId == "ammopouch" then
            local ammoPouchData = modEvents:GetEvent(player, "AmmoPouchData") or {
                Id="AmmoPouchData";
                Charges=3;
            };
            
            ammoPouchData.Charges = 3;
            modEvents:NewEvent(player, ammoPouchData, true);

            storageItem:DeleteValues("C");

            shared.Notify(player, "Ammo pouch refilled.", "Inform");
            
            return modShopLibrary.PurchaseReplies.Success;
        end
        
        return modShopLibrary.PurchaseReplies.InvalidProduct;
    end)


    --MARK: exchangefortoken
    ShopSystem.RegisterActionHandler("exchangefortoken", function(player, ...)
        local storeObject, storageItemID, amt = ...;
        amt = shared.IsNan(amt) and 1 or amt;

        local inRange = IsInShopRange(player, storeObject); if inRange ~= nil then return inRange end;
        
        if (shared :: any).modAntiCheatService:GetLastTeleport(player) <= 3 then
            return modShopLibrary.PurchaseReplies.TooFar; 
        end;

        local storageItem, storage = modStorage.FindIdFromStorages(storageItemID, player);
        if storage == nil then 
            Debugger:Warn("ExchangeForTokens>> Missing storage");
            return modShopLibrary.PurchaseReplies.InvalidProduct;
        end;
        if storageItem == nil then 
            Debugger:Warn("ExchangeForTokens>> Missing storage");
            return modShopLibrary.PurchaseReplies.InvalidProduct;
        end;

        local itemId = storageItem.ItemId;
        local isExchangable = modItemsLibrary:HasTag(itemId, "Skin Perm") or modItemsLibrary:HasTag(itemId, "Color Pack") or modItemsLibrary:HasTag(itemId, "Skin Pack");
        if not isExchangable then
            Debugger:Warn("ExchangeForTokens>> Missing storage");
            return modShopLibrary.PurchaseReplies.InvalidProduct;
        end

        local playerClass: PlayerClass = shared.modPlayers.get(player);
        local profile: ProfileRotd = shared.modProfile:Get(player) :: ProfileRotd;
        local gameSave: GameSaveRotd = profile:GetActiveSave() :: GameSaveRotd;
        local inventory: Storage = gameSave.Inventory;

        local battlePassSave = profile.BattlePassSave;
        local activeId = battlePassSave:GetCurActive();

        local passData = battlePassSave:GetPassData(activeId);
        if passData == nil then
            shared.Notify(player, `No available event pass.`, "Negative");
            return modShopLibrary.PurchaseReplies.ShopClosed;
        end

        local tokenValue = 1;
        local exchangeAmt = math.clamp(amt or 1, 1, storageItem.Quantity);
        local totalTokens = exchangeAmt * tokenValue;

        inventory:Remove(storageItem.ID, exchangeAmt, function()
            shared.Notify(player, `Exchanged {exchangeAmt} {storageItem.Library.Name} for {totalTokens} Gift Shop Tokens!`, "Reward");
        end);

        battlePassSave:AddTokens(activeId, totalTokens);
        profile:AddPlayPoints(totalTokens/10, "Source:Reward");
        modAudio.Play("Purchase", playerClass.Head);
        
        return modShopLibrary.PurchaseReplies.Success;
    end)


    local remoteShopService = modRemotesManager:Get("ShopService");
    function remoteShopService.OnServerInvoke(player, action, ...)
        if remoteShopService:Debounce(player) then return modShopLibrary.PurchaseReplies.TooSoon; end;
        
        if action ~= "iteminfo" then
            Debugger:Log(`OnServerInvoke>>`, player, action, ...);
        end
        local handler = ShopActionHandlers[action];
        if handler then
            return handler(player, ...);
        else
            Debugger:Warn("Missing handler for", action);
        end
        
        return ;
    end

end

return ShopSystem;