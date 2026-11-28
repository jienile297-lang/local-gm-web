using GameServer.Core.Protocol.Instance;

/// <summary>A Watcher's Eye or a Sublime Vision with the aura mods you name, max rolled.
/// The game's own item crafter cannot do this: it drops a unique's art and its chosen mods, so the jewel came out a
/// plain Prismatic Jewel with no unique name, no unique icon, and random aura mods. Here the item is built directly,
/// the way the unique catalogue builds it: the base, the unique art, the unique name, the three implicits, then the
/// aura mods asked for, each at the top of its range.</summary>
public sealed class WatchfulEyes : IMod
{
    const string JewelBase = "Metadata/Items/Jewels/JewelPrismatic";
    const uint EyeName = 2892701768;
    const uint VisionName = 2272458560;
    static readonly string[] EyeImplicits =
        ["IncreasedEnergyShieldPercentUnique__2_", "MaximumLifeUnique__9", "MaximumManaUnique__4"];

    static readonly string[] EyeAuraMods =
    [
        "AngerFireDamageLifeLeech_", "AngerFirePenetration", "AngerIncreasedCriticalStrikeMultiplier", "AngerIncreasedFireDamage",
        "AngerPhysicalAddedAsFire", "AngerPhysicalConvertedToFire", "ClarityDamageTakenFromManaBeforeLife", "ClarityDamageTakenGainedAsMana",
        "ClarityManaAddedAsEnergyShield", "ClarityManaRecoveryRate", "ClarityRecoverManaOnSkillUse", "ClarityReducedManaCostNonChannelled",
        "DeterminationAdditionalArmour", "DeterminationAdditionalBlock", "DeterminationPhysicalDamageReduction", "DeterminationReducedExtraDamageFromCrits",
        "DeterminationReducedReflectedPhysicalDamage", "DeterminationUnaffectedByVulnerability", "DisciplineAdditionalSpellBlock", "DisciplineEnergyShieldPerHit",
        "DisciplineEnergyShieldRecoveryRate", "DisciplineEnergyShieldRegen", "DisciplineFasterStartOfRecharge", "GraceAdditionalChanceToEvade",
        "GraceBlindEnemiesWhenHit", "GraceChanceToDodge", "GraceIncreasedMovementSpeed", "GraceUnaffectedByEnfeeble",
        "HasteCooldownRecoveryForMovementSkills", "HasteDebuffsExpireFaster", "HasteGainOnslaughtOnKill", "HasteGainPhasing",
        "HasteUnaffectedByTemporalChains", "HatredAddedColdDamage", "HatredAdditionalCriticalStrikeChance", "HatredColdPenetration",
        "HatredIncreasedColdDamage", "HatredPhysicalConvertedToCold", "MalevolenceDamageOverTimeMultiplier", "MalevolenceLifeAndEnergyShieldRecoveryRate",
        "MalevolenceUnaffectedByBleeding_", "MalevolenceUnaffectedByPoison", "MalevolenceYourAilmentsDealDamageFaster__", "PrecisionCannotBeBlinded",
        "PrecisionFlaskChargeOnCrit_", "PrecisionIncreasedAttackDamage", "PrecisionIncreasedAttackSpeed", "PrecisionIncreasedCriticalStrikeMultiplier",
        "PrideChanceForDoubleDamage", "PrideChanceToImpale", "PrideImpaleAdditionalHits", "PrideIncreasedPhysicalDamage_",
        "PrideIntimidateOnHit", "PurityOfElementsChaosResistance", "PurityOfElementsMaximumElementalResistances", "PurityOfElementsReducedReflectedElementalDamage",
        "PurityOfElementsUnaffectedByElementalWeakness", "PurityOfFireColdAndLightningTakenAsFire", "PurityOfFireImmuneToIgnite", "PurityOfFireUnaffectedByBurningGround",
        "PurityOfFireUnaffectedByFlammability__", "PurityOfIceFireAndLightningTakenAsCold", "PurityOfIceImmuneToFreeze", "PurityOfIceUnaffectedByChilledGround",
        "PurityOfIceUnaffectedByFrostbite", "PurityOfLightningFireAndColdTakenAsLightning", "PurityOfLightningImmuneToShock_", "PurityOfLightningUnaffectedByConductivity_____",
        "PurityOfLightningUnaffectedByShockedGround", "VitalityDamageLifeLeech", "VitalityLifeGainPerHit", "VitalityLifeRecoveryFromFlasks_",
        "VitalityLifeRecoveryRate", "VitalityPercentLifeRegen", "WrathIncreasedCriticalStrikeChance", "WrathIncreasedLightningDamage",
        "WrathLightningDamageESLeech", "WrathLightningPenetration", "WrathPhysicalAddedAsLightning_", "WrathPhysicalConvertedToLightning",
        "ZealotryCastSpeed", "ZealotryConsecratedGroundEffectLingersForMsAfterLeavingTheArea", "ZealotryConsecratedGroundEnemyDamageTaken", "ZealotryCriticalStrikeChanceAgainstEnemiesOnConsecratedGround",
        "ZealotryCriticalStrikesPenetratesElementalResistances", "ZealotryGainArcaneSurgeFor4SecondsWhenYouCreateConsecratedGround", "ZealotryMaximumEnergyShieldPerSecondToMaximumEnergyShieldLeechRateNew",
    ];
    static readonly string[] VisionMods =
    [
        "SublimeVisionAnger", "SublimeVisionClarity", "SublimeVisionDetermination", "SublimeVisionDiscipline",
        "SublimeVisionGrace", "SublimeVisionHaste", "SublimeVisionHatred", "SublimeVisionMalevolence",
        "SublimeVisionPrecision", "SublimeVisionPride", "SublimeVisionPurityOfElements", "SublimeVisionPurityOfFire",
        "SublimeVisionPurityOfIce", "SublimeVisionPurityOfLightning", "SublimeVisionVitality", "SublimeVisionWrath",
        "SublimeVisionZealotry",
    ];

    public void Load(IModContext mod)
    {
        string id = mod.Manifest.Id;
        GameEvents.Command(id, "we", "/we <mod> <mod> [mod] | /we list (a Watcher\'s Eye with those aura mods, max rolled)",
            (conn, args) => Eye(conn, args));
        GameEvents.Command(id, "sv", "/sv <aura> | /sv list (a Sublime Vision for that aura, max rolled)",
            (conn, args) => Vision(conn, args));
    }

    static Task Eye(Player player, string[] args)
    {
        if (args.Length == 0 || (args.Length == 1 && args[0].Equals("list", StringComparison.OrdinalIgnoreCase)))
        {
            if (args.Length == 1) return Reply(player, EyeAuraMods, "Watcher\'s Eye aura mod");
            return player.Commands!.Reply("/we <mod> <mod> [mod]: mods are Mods.dat ids, /we list shows them");
        }
        if (args.Length is < 2 or > 3) return player.Commands!.Reply("A Watcher\'s Eye takes two aura mods, or three at item level 86");

        var mods = Resolve(player, args, EyeAuraMods);
        if (mods is null) return Task.CompletedTask;
        var item = Build(mods, true, out string? why);
        return item is null ? player.Commands!.Reply(why!) : Give(player, item, "Watcher\'s Eye");
    }

    static Task Vision(Player player, string[] args)
    {
        if (args.Length == 0 || (args.Length == 1 && args[0].Equals("list", StringComparison.OrdinalIgnoreCase)))
        {
            if (args.Length == 1) return Reply(player, VisionMods, "Sublime Vision mod");
            return player.Commands!.Reply("/sv <aura>: /sv list shows the auras");
        }
        if (args.Length != 1) return player.Commands!.Reply("/sv takes one aura");

        var mods = Resolve(player, ["SublimeVision" + args[0]], VisionMods);
        if (mods is null) return Task.CompletedTask;
        var item = Build(mods, false, out string? why);
        return item is null ? player.Commands!.Reply(why!) : Give(player, item, "Sublime Vision");
    }

    static List<ModCatalog.Mod>? Resolve(Player player, string[] words, string[] allowed)
    {
        var mods = new List<ModCatalog.Mod>();
        foreach (string word in words)
        {
            if (!allowed.Contains(word, StringComparer.OrdinalIgnoreCase))
            {
                player.Commands!.Reply($"{word} is not one of them: list shows the ids");
                return null;
            }
            if (Program.Items.Mods.ById(word) is not { Stats.Count: > 0 } found)
            {
                player.Commands!.Reply($"{word} is missing from the game data");
                return null;
            }
            if (!mods.Any(m => m.Hash == found.Hash)) mods.Add(found);
        }
        return mods;
    }

    static Item? Build(List<ModCatalog.Mod> mods, bool eye, out string? why)
    {
        if (Program.Items.Find(JewelBase) is not { } baseType) { why = "The Prismatic Jewel base is missing"; return null; }
        if (UniqueJewelVisuals.Of(eye ? "Watcher\'s Eye" : "Sublime Vision") is not ushort art) { why = "The unique art is missing"; return null; }

        var rolled = new List<ItemMod>();
        if (eye)
            foreach (string implicitId in EyeImplicits)
                if (Program.Items.Mods.ById(implicitId) is { } implicitMod)
                    rolled.Add(new ItemMod(ModSection.Implicit, implicitMod.Hash, [.. implicitMod.MaxValues()]));
        foreach (var m in mods) rolled.Add(new ItemMod(ModSection.Explicit, m.Hash, [.. m.MaxValues()]));

        why = null;
        return ItemCatalog.Create(baseType) with
        {
            Rarity = ItemRarity.Unique,
            ItemLevel = (byte)(eye ? 86 : 84),
            VisualIdentity = art,
            NameWords = [eye ? EyeName : VisionName],
            Identified = true,
            Mods = rolled,
        };
    }

    static async Task Give(Player player, Item item, string name)
    {
        if (PlayerInventories.Current(player.Character.Name) is not { } items) { await player.Commands!.Reply("No inventory"); return; }
        if (Program.Items.ByHash(item.TypeHash) is not { } type) { await player.Commands!.Reply("Unknown item type"); return; }
        if (FreeCell(items, type.Width, type.Height) is not var (x, y)) { await player.Commands!.Reply("No room in the inventory"); return; }

        const byte row = PlayerInventories.MainInventory;
        var placed = items.Add(row, x, y, item);
        await Program.Send(player,
            InstanceItems.InventoryChange(PlayerInventories.InventoryId(row), items.NextRevision(row), new List<uint>(), [placed]),
            $"0x00bf inventory 1: {name}");
        await player.Commands!.Reply($"{name}: {string.Join("; ", item.Mods.Select(Program.Items.Mods.Describe))}");
    }

    /// <summary>The first free cell of the main sheet (12 by 5), by the sizes of what is already in it.</summary>
    static (byte X, byte Y)? FreeCell(PlayerInventories items, int width, int height)
    {
        var used = new bool[12, 5];
        foreach (var it in items.Items(PlayerInventories.MainInventory))
        {
            var baseType = Program.Items.ByHash(it.Item.TypeHash);
            int w = baseType?.Width ?? 1, h = baseType?.Height ?? 1;
            for (int dx = 0; dx < w; dx++)
                for (int dy = 0; dy < h; dy++)
                {
                    int cx = it.X + dx, cy = it.Y + dy;
                    if (cx < 12 && cy < 5) used[cx, cy] = true;
                }
        }
        for (int y = 0; y + height <= 5; y++)
            for (int x = 0; x + width <= 12; x++)
            {
                bool free = true;
                for (int dx = 0; dx < width && free; dx++)
                    for (int dy = 0; dy < height && free; dy++)
                        if (used[x + dx, y + dy]) free = false;
                if (free) return ((byte)x, (byte)y);
            }
        return null;
    }

    static Task Reply(Player player, string[] ids, string what) =>
        player.Commands!.Reply($"{ids.Length} {what}(s): {string.Join(", ", ids)}");
}
