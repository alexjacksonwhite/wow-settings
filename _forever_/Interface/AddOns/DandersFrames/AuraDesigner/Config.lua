local addonName, DF = ...








DF.AuraDesigner = DF.AuraDesigner or {}











DF.AuraDesigner.SpecMap = {
    DRUID_4     = "RestorationDruid",
    SHAMAN_3    = "RestorationShaman",
    PRIEST_1    = "DisciplinePriest",
    PRIEST_2    = "HolyPriest",
    PALADIN_1   = "HolyPaladin",
    EVOKER_2    = "PreservationEvoker",
    EVOKER_3    = "AugmentationEvoker",
    MONK_2      = "MistweaverMonk",



    WARRIOR_1      = "ArmsWarrior",
    WARRIOR_2      = "FuryWarrior",
    WARRIOR_3      = "ProtectionWarrior",
    PALADIN_2      = "ProtectionPaladin",
    PALADIN_3      = "RetributionPaladin",
    HUNTER_1       = "BeastMasteryHunter",
    HUNTER_2       = "MarksmanshipHunter",
    HUNTER_3       = "SurvivalHunter",
    ROGUE_1        = "AssassinationRogue",
    ROGUE_2        = "OutlawRogue",
    ROGUE_3        = "SubtletyRogue",
    PRIEST_3       = "ShadowPriest",
    DEATHKNIGHT_1  = "BloodDeathKnight",
    DEATHKNIGHT_2  = "FrostDeathKnight",
    DEATHKNIGHT_3  = "UnholyDeathKnight",
    SHAMAN_1       = "ElementalShaman",
    SHAMAN_2       = "EnhancementShaman",
    MAGE_1         = "ArcaneMage",
    MAGE_2         = "FireMage",
    MAGE_3         = "FrostMage",
    WARLOCK_1      = "AfflictionWarlock",
    WARLOCK_2      = "DemonologyWarlock",
    WARLOCK_3      = "DestructionWarlock",
    MONK_1         = "BrewmasterMonk",
    MONK_3         = "WindwalkerMonk",
    DRUID_1        = "BalanceDruid",
    DRUID_2        = "FeralDruid",
    DRUID_3        = "GuardianDruid",
    DEMONHUNTER_1  = "HavocDemonHunter",
    DEMONHUNTER_2  = "VengeanceDemonHunter",
    DEMONHUNTER_3  = "DevourerDemonHunter",
    EVOKER_1       = "DevastationEvoker",
}





DF.AuraDesigner.SpecInfo = {
    PreservationEvoker  = { display = "Preservation Evoker",  class = "EVOKER"  },
    AugmentationEvoker  = { display = "Augmentation Evoker",  class = "EVOKER"  },
    RestorationDruid    = { display = "Restoration Druid",    class = "DRUID"   },
    DisciplinePriest    = { display = "Discipline Priest",    class = "PRIEST"  },
    HolyPriest          = { display = "Holy Priest",          class = "PRIEST"  },
    MistweaverMonk      = { display = "Mistweaver Monk",      class = "MONK"    },
    RestorationShaman   = { display = "Restoration Shaman",   class = "SHAMAN"  },
    HolyPaladin         = { display = "Holy Paladin",         class = "PALADIN" },

    ArmsWarrior           = { display = "Arms Warrior",             class = "WARRIOR"     },
    FuryWarrior           = { display = "Fury Warrior",             class = "WARRIOR"     },
    ProtectionWarrior     = { display = "Protection Warrior",       class = "WARRIOR"     },
    ProtectionPaladin     = { display = "Protection Paladin",       class = "PALADIN"     },
    RetributionPaladin    = { display = "Retribution Paladin",      class = "PALADIN"     },
    BeastMasteryHunter    = { display = "Beast Mastery Hunter",     class = "HUNTER"      },
    MarksmanshipHunter    = { display = "Marksmanship Hunter",      class = "HUNTER"      },
    SurvivalHunter        = { display = "Survival Hunter",          class = "HUNTER"      },
    AssassinationRogue    = { display = "Assassination Rogue",      class = "ROGUE"       },
    OutlawRogue           = { display = "Outlaw Rogue",             class = "ROGUE"       },
    SubtletyRogue         = { display = "Subtlety Rogue",           class = "ROGUE"       },
    ShadowPriest          = { display = "Shadow Priest",            class = "PRIEST"      },
    BloodDeathKnight      = { display = "Blood Death Knight",       class = "DEATHKNIGHT" },
    FrostDeathKnight      = { display = "Frost Death Knight",       class = "DEATHKNIGHT" },
    UnholyDeathKnight     = { display = "Unholy Death Knight",      class = "DEATHKNIGHT" },
    ElementalShaman       = { display = "Elemental Shaman",         class = "SHAMAN"      },
    EnhancementShaman     = { display = "Enhancement Shaman",       class = "SHAMAN"      },
    ArcaneMage            = { display = "Arcane Mage",              class = "MAGE"        },
    FireMage              = { display = "Fire Mage",                class = "MAGE"        },
    FrostMage             = { display = "Frost Mage",               class = "MAGE"        },
    AfflictionWarlock     = { display = "Affliction Warlock",       class = "WARLOCK"     },
    DemonologyWarlock     = { display = "Demonology Warlock",       class = "WARLOCK"     },
    DestructionWarlock    = { display = "Destruction Warlock",      class = "WARLOCK"     },
    BrewmasterMonk        = { display = "Brewmaster Monk",          class = "MONK"        },
    WindwalkerMonk        = { display = "Windwalker Monk",          class = "MONK"        },
    BalanceDruid          = { display = "Balance Druid",            class = "DRUID"       },
    FeralDruid            = { display = "Feral Druid",              class = "DRUID"       },
    GuardianDruid         = { display = "Guardian Druid",           class = "DRUID"       },
    HavocDemonHunter      = { display = "Havoc Demon Hunter",       class = "DEMONHUNTER" },
    VengeanceDemonHunter  = { display = "Vengeance Demon Hunter",   class = "DEMONHUNTER" },
    DevourerDemonHunter   = { display = "Devourer Demon Hunter",    class = "DEMONHUNTER" },
    DevastationEvoker     = { display = "Devastation Evoker",       class = "EVOKER"      },
}









DF.AuraDesigner.IconTextures = {

    Echo                = 4622456,
    Reversion           = 4630467,
    EchoReversion       = 4630469,
    DreamBreath         = 4622454,
    EchoDreamBreath     = 7439198,
    DreamFlight         = 4622455,
    Lifebind            = 4630453,
    TimeDilation        = 4622478,
    Rewind              = 4622474,
    VerdantEmbrace      = 4622471,

    Prescience          = 5199639,
    ShiftingSands       = 5199633,
    BlisteringScales    = 5199621,
    InfernosBlessing    = 5199632,
    SymbioticBloom      = 4554354,
    EbonMight           = 5061347,
    SourceOfMagic       = 4630412,
    SensePower          = 132160,

    Rejuvenation        = 136081,
    Regrowth            = 136085,
    Lifebloom           = 134206,
    Germination         = 1033478,
    WildGrowth          = 236153,
    SymbioticRelationship = 1408837,
    SymbioticBlooms     = 463540,
    IronBark            = 572025,

    PowerWordShield     = 135940,
    Atonement           = 458720,
    VoidShield          = 7514191,
    PrayerOfMending     = 135944,
    PainSuppression     = 135936,
    PowerInfusion       = 135939,

    Renew               = 135953,
    EchoOfLight         = 237537,
    GuardianSpirit      = 237542,

    RenewingMist        = 627487,
    EnvelopingMist      = 775461,
    SoothingMist        = 606550,
    AspectOfHarmony     = 5927638,
    LifeCocoon          = 627485,
    StrengthOfTheBlackOx = 615340,

    Riptide             = 252995,
    EarthShield         = 136089,
    AncestralVigor      = 237574,
    EarthlivingWeapon   = 237578,
    Hydrobubble         = 1320371,

    BeaconOfFaith       = 1030095,
    EternalFlame        = 135433,
    BeaconOfLight       = 236247,
    BeaconOfVirtue      = 1030094,
    BeaconOfTheSavior   = 7514188,
    BlessingOfProtection = 135964,
    HolyArmaments       = 5927636,
    BlessingOfSacrifice = 135966,
    BlessingOfFreedom   = 135968,
    Dawnlight           = 5927633,
}







DF.AuraDesigner.TooltipSpellIDs = DF.IS_FOREVER and {} or {
    VerdantEmbrace = 360995,
    EbonMight = 395296,
}





DF.AuraDesigner.SpellIDs = DF.IS_FOREVER and {} or {
    PreservationEvoker = {
        Echo = 364343, Reversion = 366155, EchoReversion = 367364,
        DreamBreath = 355941, EchoDreamBreath = 376788,
        DreamFlight = 363502, Lifebind = 373267,
        TimeDilation = 357170, Rewind = 363534, VerdantEmbrace = 409895,
    },
    AugmentationEvoker = {
        Prescience = 410089, ShiftingSands = 413984, BlisteringScales = 360827,
        InfernosBlessing = 410263, SymbioticBloom = 410686, EbonMight = 395152,
        SourceOfMagic = 369459,
        SensePower = 361022,
    },
    RestorationDruid = {
        Rejuvenation = 774, Regrowth = 8936, Lifebloom = 33763,
        Germination = 155777, WildGrowth = 48438, SymbioticRelationship = 474754,
        SymbioticBlooms = 439530, IronBark = 102342,
    },
    DisciplinePriest = {
        PowerWordShield = 17, Atonement = 194384,
        VoidShield = 1253593, PrayerOfMending = 41635,
        PainSuppression = 33206, PowerInfusion = 10060,
    },
    HolyPriest = {
        Renew = 139, EchoOfLight = 77489,
        PrayerOfMending = 41635,
        GuardianSpirit = 47788, PowerInfusion = 10060,
    },
    MistweaverMonk = {
        RenewingMist = 119611, EnvelopingMist = 124682, SoothingMist = 115175,
        AspectOfHarmony = 450769,
        LifeCocoon = 116849, StrengthOfTheBlackOx = 443113,
    },
    RestorationShaman = {
        Riptide = 61295, EarthShield = 383648,
        AncestralVigor = 207400,
        EarthlivingWeapon = 382024,
        Hydrobubble = 444490,
    },
    HolyPaladin = {
        BeaconOfFaith = 156910, EternalFlame = 156322, BeaconOfLight = 53563,
        BeaconOfTheSavior = 1244893, BeaconOfVirtue = 200025,
        BlessingOfProtection = 1022, HolyArmaments = 432502,
        BlessingOfSacrifice = 6940, BlessingOfFreedom = 1044,
        Dawnlight = 431381,
    },
}

















DF.AuraDesigner.SelfOnlySpellIDs = DF.IS_FOREVER and {} or {
    RestorationDruid = {

        [474754] = "SymbioticRelationship",
    },
}







DF.AuraDesigner.AlternateSpellIDs = DF.IS_FOREVER and {} or {
    RestorationShaman = {
        [974] = "EarthShield",
        [382021] = "EarthlivingWeapon",
        [382022] = "EarthlivingWeapon",
    },
    HolyPaladin = {




        [432496] = "HolyArmaments",
    },
}







DF.AuraDesigner.TrackableAuras = DF.IS_FOREVER and {} or {
    PreservationEvoker = {
        { name = "Echo",             display = "Echo",              color = {0.31, 0.76, 0.97} },
        { name = "Reversion",        display = "Reversion",         color = {0.51, 0.78, 0.52} },
        { name = "EchoReversion",    display = "Echo Reversion",    color = {0.40, 0.77, 0.74} },
        { name = "DreamBreath",      display = "Dream Breath",      color = {0.47, 0.87, 0.47} },
        { name = "EchoDreamBreath",  display = "Echo Dream Breath", color = {0.36, 0.82, 0.60} },
        { name = "DreamFlight",      display = "Dream Flight",      color = {0.81, 0.58, 0.93} },
        { name = "Lifebind",         display = "Lifebind",          color = {0.94, 0.50, 0.50} },
        { name = "TimeDilation",     display = "Time Dilation",     color = {0.94, 0.82, 0.31}, secret = true },
        { name = "Rewind",           display = "Rewind",            color = {0.74, 0.85, 0.40}, secret = true },
        { name = "VerdantEmbrace",   display = "Verdant Embrace",   color = {0.47, 0.87, 0.47}, secret = true },
    },
    AugmentationEvoker = {
        { name = "Prescience",       display = "Prescience",        color = {0.81, 0.58, 0.85} },
        { name = "ShiftingSands",    display = "Shifting Sands",    color = {1.00, 0.84, 0.28} },
        { name = "BlisteringScales", display = "Blistering Scales", color = {0.94, 0.50, 0.50} },
        { name = "InfernosBlessing", display = "Infernos Blessing", color = {1.00, 0.60, 0.28} },
        { name = "SymbioticBloom",   display = "Symbiotic Bloom",   color = {0.51, 0.78, 0.52} },
        { name = "EbonMight",        display = "Ebon Might",        color = {0.62, 0.47, 0.85} },
        { name = "SourceOfMagic",    display = "Source of Magic",   color = {0.31, 0.76, 0.97} },
        { name = "SensePower",       display = "Sense Power",      color = {0.94, 0.82, 0.31}, secret = true },
    },
    RestorationDruid = {
        { name = "Rejuvenation",           display = "Rejuvenation",           color = {0.51, 0.78, 0.52} },
        { name = "Regrowth",               display = "Regrowth",               color = {0.31, 0.76, 0.97} },
        { name = "Lifebloom",              display = "Lifebloom",              color = {0.56, 0.93, 0.56} },
        { name = "Germination",            display = "Germination",            color = {0.77, 0.89, 0.42} },
        { name = "WildGrowth",             display = "Wild Growth",            color = {0.81, 0.58, 0.93} },
        { name = "SymbioticRelationship",  display = "Symbiotic Relationship", color = {0.40, 0.77, 0.74} },
        { name = "SymbioticBlooms",        display = "Symbiotic Blooms",      color = {0.45, 0.82, 0.55} },
        { name = "IronBark",               display = "Ironbark",              color = {0.65, 0.47, 0.33}, secret = true },
    },
    DisciplinePriest = {
        { name = "PowerWordShield", display = "PW: Shield",         color = {1.00, 0.84, 0.28} },
        { name = "Atonement",       display = "Atonement",          color = {0.94, 0.50, 0.50} },
        { name = "VoidShield",      display = "Void Shield",        color = {0.62, 0.47, 0.85} },
        { name = "PrayerOfMending", display = "Prayer of Mending",  color = {0.56, 0.93, 0.56} },
        { name = "PainSuppression", display = "Pain Suppression",   color = {0.81, 0.58, 0.93}, secret = true },
        { name = "PowerInfusion",   display = "Power Infusion",     color = {0.94, 0.82, 0.31}, secret = true },
    },
    HolyPriest = {
        { name = "Renew",           display = "Renew",              color = {0.56, 0.93, 0.56} },
        { name = "EchoOfLight",     display = "Echo of Light",      color = {1.00, 0.84, 0.28} },
        { name = "PrayerOfMending", display = "Prayer of Mending",  color = {0.81, 0.58, 0.93} },
        { name = "GuardianSpirit",  display = "Guardian Spirit",    color = {0.94, 0.50, 0.50}, secret = true },
        { name = "PowerInfusion",   display = "Power Infusion",     color = {0.94, 0.82, 0.31}, secret = true },
    },
    MistweaverMonk = {
        { name = "RenewingMist",     display = "Renewing Mist",     color = {0.56, 0.93, 0.56} },
        { name = "EnvelopingMist",   display = "Enveloping Mist",   color = {0.31, 0.76, 0.97} },
        { name = "SoothingMist",     display = "Soothing Mist",     color = {0.47, 0.87, 0.47} },
        { name = "AspectOfHarmony",  display = "Aspect of Harmony", color = {0.81, 0.58, 0.93} },
        { name = "LifeCocoon",       display = "Life Cocoon",       color = {0.31, 0.76, 0.97}, secret = true },
        { name = "StrengthOfTheBlackOx", display = "Strength of the Black Ox", color = {0.40, 0.77, 0.74}, secret = true },
    },
    RestorationShaman = {
        { name = "Riptide",           display = "Riptide",            color = {0.31, 0.76, 0.97} },
        { name = "EarthShield",       display = "Earth Shield",       color = {0.65, 0.47, 0.33} },
        { name = "AncestralVigor",    display = "Ancestral Vigor",    color = {0.56, 0.93, 0.56} },
        { name = "EarthlivingWeapon", display = "Earthliving Weapon", color = {0.47, 0.87, 0.47} },
        { name = "Hydrobubble",       display = "Hydrobubble",        color = {0.31, 0.76, 0.97} },
    },
    HolyPaladin = {
        { name = "BeaconOfFaith",       display = "Beacon of Faith",       color = {1.00, 0.84, 0.28} },
        { name = "EternalFlame",        display = "Eternal Flame",         color = {1.00, 0.60, 0.28} },
        { name = "BeaconOfLight",       display = "Beacon of Light",       color = {1.00, 0.93, 0.47} },
        { name = "BeaconOfVirtue",      display = "Beacon of Virtue",      color = {1.00, 0.88, 0.37}, secret = false },
        { name = "BeaconOfTheSavior",   display = "Beacon of the Savior",  color = {0.93, 0.80, 0.47} },
        { name = "BlessingOfProtection", display = "Blessing of Protection", color = {0.94, 0.82, 0.31}, secret = true },
        { name = "HolyArmaments",        display = "Holy Armaments",         color = {0.81, 0.58, 0.93}, secret = true, warningKey = "HolyArmamentsMerge" },
        { name = "BlessingOfSacrifice",  display = "Blessing of Sacrifice",  color = {0.94, 0.50, 0.50}, secret = true },
        { name = "BlessingOfFreedom",    display = "Blessing of Freedom",    color = {0.56, 0.93, 0.56}, secret = true },
        { name = "Dawnlight",            display = "Dawnlight",              color = {1.00, 0.84, 0.28}, secret = true },
    },
}
