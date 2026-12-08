export type GAME_EVENT_KEY_ROTD =
    | "Boss_BindDefeated"
    | "Dialogue_BindMedicHeal"
    | "EventPass_BindLevelUp"
    | "EventPass_BindPuzzleInvoke"
    | "ElderVexeron_BindEaten"
    | "Farming_BindWaterPlanter"
    | "GameModeManager_BindDisconnectPlayer"
    | "GameModeManager_BindGameModeStart"
    | "GameModeManager_BindGameModeComplete"
    | "GameModeManager_BindGameModeEvent"
    | "Interactables_BindCollectibleInteract"
    | "Interactables_BindMakeshiftBuilt"
    | "Skills_BindResourceGatherers"
    | "Shop_BindActionEvent"
    | "Survivor_BindInventoryChanged"
    | "Survival_BindWaveReached"
    | "WorkbenchService_BindInterfaceToggle"
    | "WorkbenchService_BindItemSelect"
    | "WorkbenchService_BindModEquip"
    | "WorkbenchService_BindStartBuild"
    | "WorkbenchService_BindClaimBuild"
    | "WorkbenchService_BindCheckBlueprintCost"
    | "WorkbenchService_BindItemUpgraded"
    ;

export type DAMAGE_TYPE_ROTD =
    | "Bleed"
    | "Crit"
    | "Explosive"
    | "Fire"
    | "Frost"
    | "Electric"
    | "Toxic"
    | "Thorn"
    ;

export type HUMANOID_TYPE_ROTD =
    | "Bandit"
    | "Cultist"
    | "Military"
    | "Rat"
    | "Zombie"
    ;

--MARK: ProfileRotd
export type ProfileRotd = Profile & {
    ItemUnlockables: anydict;
    Trader: anydict;
    Safehome: anydict;
    BattlePassSave: anydict;
    NpcTaskData: anydict;
    Faction: anydict;
}

--MARK: GameSaveRotd
export type GameSaveRotd = GameSave & {
    Spawn: string;
    LastHealth: number;
    
    Wardrobe: Storage;
    Masteries: anydict;
    Blueprints: anydict;

    -- @methods
    GetMasteries: (GameSaveRotd, itemId: string) -> number;
    SetMasteries: (GameSaveRotd, itemId: string, amount: number) -> nil;

    CalculateLevel: (GameSaveRotd) -> nil;
}

--MARK: EquipmentClass
export type EquipmentClassRotd = EquipmentClass & {
};


--MARK: 