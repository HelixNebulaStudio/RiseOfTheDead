local modEquipmentClass = shared.require(game.ReplicatedStorage.Library.EquipmentClass);
--==
local attirePackage = {
	ItemId=script.Name;
	Class="Clothing";
	
	GroupName="HeadGroup";
	HideFacewear=true;
	
	Configurations={
		HasFlinchProtection = true;
		GasProtection = 0.1;
	};
	Properties={};

	KeyIdControls = {["KeyDisguiseKit"]={Index=1; WindowName="DisguiseKit";};};
};

function attirePackage.newClass()
	return modEquipmentClass.new(attirePackage);
end

return attirePackage;