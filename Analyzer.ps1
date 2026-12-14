[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
[Console]::InputEncoding  = [System.Text.Encoding]::UTF8
$OutputEncoding           = [System.Text.Encoding]::UTF8
chcp 65001 | Out-Null
Clear-Host

$currentFont = (Get-ItemProperty "HKCU:\Console" -ErrorAction SilentlyContinue).FaceName
if ($currentFont -notmatch "NSimSun|Gothic|Noto") {
    Write-Host "  Tip: Also check the verified mods." -ForegroundColor DarkRed
    Write-Host
}

$Banner = @"

  ██████╗ ██╗   ██╗██╗     ██╗  ██╗ █████╗ ███████╗
  ██╔══██╗╚██╗ ██╔╝██║     ╚██╗██╔╝██╔══██╗██╔════╝
  ██████╔╝ ╚████╔╝ ██║      ╚███╔╝ ███████║███████╗
  ██╔══██╗  ╚██╔╝  ██║      ██╔██╗ ██╔══██║╚════██║
  ██████╔╝   ██║   ███████╗██╔╝ ██╗██║  ██║███████║
  ╚═════╝    ╚═╝   ╚══════╝╚═╝  ╚═╝╚═╝  ╚═╝╚══════╝

"@

Write-Host $Banner -ForegroundColor Magenta
Write-Host ""
Write-Host "                Made with " -ForegroundColor Gray -NoNewline
Write-Host "♥ " -ForegroundColor Red -NoNewline
Write-Host "by " -ForegroundColor Gray -NoNewline
Write-Host "Bylxas" -ForegroundColor Cyan
Write-Host ""
Write-Host ("━" * 76) -ForegroundColor Magenta
Write-Host

Write-Host "Enter path to the mods folder: " -NoNewline
Write-Host "(press Enter to use default)" -ForegroundColor DarkGray
$modsPath = Read-Host "PATH"
Write-Host

if ([string]::IsNullOrWhiteSpace($modsPath)) {
    $modsPath = "$env:USERPROFILE\AppData\Roaming\.minecraft\mods"
    Write-Host "Continuing with " -NoNewline
    Write-Host $modsPath -ForegroundColor White
    Write-Host
}

if (-not (Test-Path $modsPath -PathType Container)) {
    Write-Host "❌ Invalid Path!" -ForegroundColor Red
    Write-Host "The directory does not exist or is not accessible." -ForegroundColor Yellow
    Write-Host
    Write-Host "Tried to access: $modsPath" -ForegroundColor Gray
    Write-Host
    Write-Host "Press any key to exit..." -ForegroundColor Gray
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    exit 1
}

Write-Host "📁 Scanning directory: $modsPath" -ForegroundColor Green
Write-Host

$mcProcess = Get-Process javaw -ErrorAction SilentlyContinue
if (-not $mcProcess) {
    $mcProcess = Get-Process java -ErrorAction SilentlyContinue
}

if ($mcProcess) {
    try {
        $startTime = $mcProcess.StartTime
        $uptime = (Get-Date) - $startTime
        Write-Host "🕒 { Minecraft Uptime }" -ForegroundColor DarkCyan
        Write-Host "   $($mcProcess.Name) PID $($mcProcess.Id) started at $startTime" -ForegroundColor Gray
        Write-Host "   Running for: $($uptime.Hours)h $($uptime.Minutes)m $($uptime.Seconds)s" -ForegroundColor Gray
        Write-Host ""
    } catch { }
}

Add-Type -AssemblyName System.IO.Compression.FileSystem

$script:MaxPathsShown = 2
$script:MaxPathLength = 64

function Format-HitPath {
    param([string]$Path)
    if ($Path.Length -le $script:MaxPathLength) { return $Path }
    $half = [math]::Floor(($script:MaxPathLength - 3) / 2)
    return $Path.Substring(0, $half) + "..." + $Path.Substring($Path.Length - $half)
}

$suspiciousPatterns = @(
    "AimAssist", "AnchorTweaks", "AutoAnchor", "AutoCrystal", "AutoDoubleHand",
    "JDWP.VirtualMachine.AllModules", "AutoHitCrystal", "AutoPot", "AutoTotem", "AutoArmor",
    "InventoryTotem", "LegitTotem", "PingSpoof", "SelfDestruct", "ShieldBreaker", "TriggerBot",
    "AxeSpam", "WebMacro", "FastPlace", "WalskyOptimizer", "WalksyOptimizer", "walsky.optimizer",
    "WalksyCrystalOptimizerMod", "Donut", "Replace Mod", "ShieldDisabler", "SilentAim",
    "Totem Hit", "Wtap", "FakeLag", "BlockESP", "dev.krypton", "dev/krypton", "skid.krypton",
    "skid/krypton", "AntiMissClick", "LagReach", "PopSwitch", "SprintReset", "ChestSteal",
    "AntiBot", "ElytraSwap", "FastXP", "FastExp", "Refill", "AirAnchor", "jnativehook", "FakeInv",
    "HoverTotem", "AutoClicker", "AutoFirework", "PackSpoof", "Antiknockback", "catlean",
    "AuthBypass", "Asteria", "Prestige", "AutoEat", "AutoMine", "MaceSwap", "Macro198", "StunSlam",
    "SafeAnchor", "DoubleAnchor", "AutoTPA", "BaseFinder", "Xenon", "gypsy", "AutoPotRefill",
    "WalksyOptimizer", "KeyPearl", "AimAssist", "AutoNethPot", "AutoDtap", "TriggerBot", "AutoWeb",
    "AnchorAction", "org.chainlibs.module.impl.modules.Crystal.Y",
    "org.chainlibs.module.impl.modules.Crystal.bF", "org.chainlibs.module.impl.modules.Crystal.bM",
    "org.chainlibs.module.impl.modules.Crystal.bY", "org.chainlibs.module.impl.modules.Crystal.bq",
    "org.chainlibs.module.impl.modules.Crystal.cv", "org.chainlibs.module.impl.modules.Crystal.o",
    "org.chainlibs.module.impl.modules.Blatant.I", "org.chainlibs.module.impl.modules.Blatant.bR",
    "org.chainlibs.module.impl.modules.Blatant.bx", "org.chainlibs.module.impl.modules.Blatant.cj",
    "org.chainlibs.module.impl.modules.Blatant.dk", "imgui.gl3", "imgui.glfw", "BowAim",
    "Criticals", "Fakenick", "FakeItem", "invsee", "ItemExploit", "Hellion", "hellion",
    "LicenseCheckMixin", "ClientPlayerInteractionManagerAccessor", "ClientPlayerEntityMixim",
    "dev.gambleclient", "obfuscatedAuth", "phantom-refmap.json", "xyz.greaj", "じ.class", "ふ.class",
    "ぶ.class", "ぷ.class", "た.class", "ね.class", "そ.class", "な.class", "ど.class", "ぐ.class",
    "ず.class", "で.class", "つ.class", "べ.class", "せ.class", "と.class", "み.class", "び.class",
    "す.class", "の.class", "ModuleStorageEsp", "AutismMacro.class", "AutismBlinkFakePlayer.class",
    "wurstclient", "COMBAT", "Francium", "ZenithDLC", "ZenithClient",
    "AdvancedStashFinder$1.class", "ChunkFinder.class", "BreachSwap.class", "AnchorMacro.class",
    "KeyPearl.class", "SwordPlaceObsidian.class", "meteorplus", "AntiBotPlus", "ElytraFlyPlus",
    "NoFallPlus", "NoSlowPlus", "XrayBruteforce", "Meteor+", "SafeMine", "VelocityPlus",
    "FastLadderPlus", "SpiderPlus", "SpeedPlus", "ItemFrameEsp", "ItemHighlightPlus",
    "AntiVanish.class", "ArrowDmg.class", "ChorusExploit.class", "KnockbackPlus.class",
    "SkeletonEsp.class", "FDPClient", "liquidbounce.features", "baritone", "aresclient",
    "SCAFFOLD", "SELF_TRAP", "ANTI_BED_AURA", "Ares", "NoBreakDelay.class",
    "GlowingEntities.class", "ElytraSwitch.class", "RailSwap.class", "MACROS", "FoureClient.class",
    "NameProtect", "RegionMap", "water.client", "Water Client", "Fake Payments", "Paper Rig",
    "zelith", "Zelith Client", "AntiCheatProfile", "ScreenshareBypass", "SilentAim.class",
    "Essence Client", "EssenceClient.", "essenceclient", "prestige.client", "dev.virel", "orchard",
    "Ranush", "CartOptimizer", "cartoptimizer", "CartOptimizerClient", "cyemer", "Nyrex Client",
    "dev.nyrex", "LIQUIDIFY", "CrystalMacro", "Panic", "AnchorMacroModule", "AutoCrystalModule",
    "AutoInventoryTotemModule", "AutoToolModule", "AutoTotemModule", "BlockEntityEspModule",
    "DoubleAnchorModule", "ElytraSwapModule", "FakePayModule", "FakeStatsModule",
    "HoverTotemModule", "LightDebugModule", "MaceBomberModule", "MaceSwapModule",
    "NameProtectModule", "PrimeChunkFinderModule", "ShieldBreakerModule", "SkinProtectModule",
    "SpawnerProtectModule", "StorageEspModule", "TriggerbotModule", "donutmacros", "fakeName",
    "AntiTrap", "StaffList", "kova", "base-finding"

)

$cheatStrings = @(
    "AutoCrystal", "autocrystal", "auto crystal", "cw crystal", "JDWP.VirtualMachine.AllModules",
    "dontPlaceCrystal", "dontBreakCrystal", "AutoHitCrystal", "autohitcrystal",
    "canPlaceCrystalServer", "healPotSlot", "ＡｕｔｏＣｒｙｓｔａｌ", "Ａｕｔｏ Ｃｒｙｓｔａｌ", "ＡｕｔｏＨｉｔＣｒｙｓｔａｌ",
    "AutoAnchor", "autoanchor", "auto anchor", "DoubleAnchor", "HasAnchor", "anchortweaks",
    "anchor macro", "safe anchor", "safeanchor", "SafeAnchor", "AirAnchor", "ＡｕｔｏＡｎｃｈｏｒ",
    "Ａｕｔｏ Ａｎｃｈｏｒ", "ＤｏｕｂｌｅＡｎｃｈｏｒ", "Ｄｏｕｂｌｅ Ａｎｃｈｏｒ", "ＳａｆｅＡｎｃｈｏｒ", "Ｓａｆｅ Ａｎｃｈｏｒ", "Ａｎｃｈｏｒ Ｍａｃｒｏ",
    "anchorMacro", "AutoTotem", "autototem", "auto totem", "InventoryTotem", "inventorytotem",
    "HoverTotem", "hover totem", "legittotem", "ＡｕｔｏＴｏｔｅｍ", "Ａｕｔｏ Ｔｏｔｅｍ", "ＨｏｖｅｒＴｏｔｅｍ",
    "Ｈｏｖｅｒ Ｔｏｔｅｍ", "ＩｎｖｅｎｔｏｒｙＴｏｔｅｍ", "Ａｕｔｏ Ｉｎｖｅｎｔｏｒｙ Ｔｏｔｅｍ", "Ａｕｔｏ Ｔｏｔｅｍ Ｈｉｔ", "AutoPot",
    "autopot", "auto pot", "speedPotSlot", "strengthPotSlot", "AutoArmor", "autoarmor",
    "auto armor", "ＡｕｔｏＰｏｔ", "Ａｕｔｏ Ｐｏｔ", "Ａｕｔｏ Ｐｏｔ Ｒｅｆｉｌｌ", "AutoPotRefill", "ＡｕｔｏＡｒｍｏｒ",
    "Ａｕｔｏ Ａｒｍｏｒ", "preventSwordBlockBreaking", "preventSwordBlockAttack", "ShieldDisabler",
    "ShieldBreaker", "ＳｈｉｅｌｄＤｉｓａｂｌｅｒ", "Ｓｈｉｅｌｄ Ｄｉｓａｂｌｅｒ", "Breaking shield with axe...",
    "AutoDoubleHand", "autodoublehand", "auto double hand", "ＡｕｔｏＤｏｕｂｌｅＨａｎｄ", "Ａｕｔｏ Ｄｏｕｂｌｅ Ｈａｎｄ",
    "AutoClicker", "ＡｕｔｏＣｌｉｃｋｅｒ", "Failed to switch to mace after axe!", "AutoMace", "MaceSwap",
    "SpearSwap", "ＡｕｔｏＭａｃｅ", "Ａｕｔｏ Ｍａｃｅ", "ＭａｃｅＳｗａｐ", "Ｍａｃｅ Ｓｗａｐ", "Ｓｐｅａｒ Ｓｗａｐ",
    "Ａｕｔｏｍａｔｉｃａｌｌｙ ａｘｅ ａｎｄ ｍａｃｅ ｓｈｉｅｌｄｅｄ ｐｌａｙｅｒｓ", "Ｓｔｕｎ Ｓｌａｍ", "StunSlam", "Donut", "JumpReset",
    "axespam", "axe spam", "findKnockbackSword", "attackRegisteredThisClick", "AimAssist",
    "aimassist", "aim assist", "triggerbot", "trigger bot", "ＡｉｍＡｓｓｉｓｔ", "Ａｉｍ Ａｓｓｉｓｔ",
    "ＴｒｉｇｇｅｒＢｏｔ", "Ｔｒｉｇｇｅｒ Ｂｏｔ", "Silent Rotations", "SilentRotations", "Ｓｉｌｅｎｔ Ｒｏｔａｔｉｏｎｓ",
    "FakeInv", "swapBackToOriginalSlot", "FakeLag", "pingspoof", "ping spoof", "ＦａｋｅＬａｇ",
    "Ｆａｋｅ Ｌａｇ", "fakePunch", "Fake Punch", "Ｆａｋｅ Ｐｕｎｃｈ", "mace_swap", "quick_strike", "macro_198",
    "stun_slam", "safe_anchor", "double_anchor", "auto_pot_refill", "walksy_optimizer",
    "key_pearl", "aim_assist", "auto_neth_pot", "auto_dtap", "trigger_bot", "auto_web",
    "DOUBLE_ESCAPE", "DOUBLE_RIGHTCLICK_FIRST", "DOUBLE_RIGHTCLICK_SECOND", "POST_CYCLE_DELAY",
    "PLACE_OBI", "WAIT_OBI", "PLACE_CRYSTAL", "BREAK_CRYSTAL", "ROTATING_DOWN", "ROTATING_BACK",
    "REFILLING", "PLANTING", "BONEMEALING", "AnchorAction",
    "Places two anchors for massive damage", "REOFFHAND_TOTEM", "webmacro", "web macro", "AntiWeb",
    "AutoWeb", "Ａｎｔｉ Ｗｅｂ", "ＡｕｔｏＷｅｂ", "Ｐｌａｃｅｓ Ｗｅｂｓ Ｏｎ Ｅｎｅｍｉｅｓ", "lvstrng", "dqrkis",
    "selfdestruct", "self destruct", "WalksyCrystalOptimizerMod", "WalksyOptimizer",
    "WalskyOptimizer", "Ｗａｌｋｓｙ Ｏｐｔｉｍｉｚｅｒ", "autoCrystalPlaceClock", "AutoFirework", "ElytraSwap",
    "FastXP", "FastExp", "NoJumpDelay", "ＥｌｙｔｒａＳｗａｐ", "Ｅｌｙｔｒａ Ｓｗａｐ", "PackSpoof", "Antiknockback",
    "catlean", "AuthBypass", "obfuscatedAuth", "LicenseCheckMixin", "BaseFinder", "invsee",
    "ItemExploit", "FreezePlayer", "Ｆｒｅｅｃａｍ", "Ｍｏｖｅ ｆｒｅｅｌｙ ｔｈｒｏｕｇｈ ｗａｌｌｓ", "Ｎｏ Ｃｌｉｐ",
    "Ｆｒｅｅｚｅ Ｐｌａｙｅｒ", "LWFH Crystal", "JDWP.VirtualMachine.AllModules", "ＬＷＦＨ Ｃｒｙｓｔａｌ", "KeyPearl",
    "LootYeeter", "ＫｅｙＰｅａｒｌ", "Ｋｅｙ Ｐｅａｒｌ", "Ｌｏｏｔ Ｙｅｅｔｅｒ", "FastPlace", "Ｆａｓｔ Ｐｌａｃｅ",
    "Ｐｌａｃｅ ｂｌｏｃｋｓ ｆａｓｔｅｒ", "AutoBreach", "Ａｕｔｏ Ｂｒｅａｃｈ", "setBlockBreakingCooldown",
    "getBlockBreakingCooldown", "blockBreakingCooldown", "onBlockBreaking", "setItemUseCooldown",
    "invokeDoAttack", "invokeDoItemUse", "invokeOnMouseButton", "onPushOutOfBlocks", "onIsGlowing",
    "Automatically switches to sword when hitting with totem", "arrayOfString", "POT_CHEATS",
    "Dqrkis Client", "Entity.isGlowing", "Activate Key", "Ａｃｔｉｖａｔｅ Ｋｅｙ", "Click Simulation",
    "Ｃｌｉｃｋ Ｓｉｍｕｌａｔｉｏｎ", "On RMB", "Ｏｎ ＲＭＢ", "No Count Glitch", "Ｎｏ Ｃｏｕｎｔ Ｇｌｉｔｃｈ", "No Bounce",
    "NoBounce", "Ｎｏ Ｂｏｕｎｃｅ", "ＮｏＢｏｕｎｃｅ", "Ｒｅｍｏｖｅｓ ｔｈｅ ｃｒｙｓｔａｌ ｂｏｕｎｃｅ ａｎｉｍａｔｉｏｎ", "Place Delay",
    "Ｐｌａｃｅ Ｄｅｌａｙ", "Break Delay", "Ｂｒｅａｋ Ｄｅｌａｙ", "Ｆａｓｔ Ｍｏｄｅ", "Place Chance", "Ｐｌａｃｅ Ｃｈａｎｃｅ",
    "Break Chance", "Ｂｒｅａｋ Ｃｈａｎｃｅ", "Stop On Kill", "Ｓｔｏｐ Ｏｎ Ｋｉｌｌ", "Ｄａｍａｇｅ Ｔｉｃｋ", "damagetick",
    "Anti Weakness", "Ａｎｔｉ Ｗｅａｋｎｅｓｓ", "Particle Chance", "Ｐａｒｔｉｃｌｅ Ｃｈａｎｃｅ", "Trigger Key",
    "Ｔｒｉｇｇｅｒ Ｋｅｙ", "Switch Delay", "Ｓｗｉｔｃｈ Ｄｅｌａｙ", "Totem Slot", "Ｔｏｔｅｍ Ｓｌｏｔ", "Silent Rotations",
    "Ｓｉｌｅｎｔ Ｒｏｔａｔｉｏｎｓ", "Smooth Rotations", "Ｓｍｏｏｔｈ Ｒｏｔａｔｉｏｎｓ", "Rotation Speed", "Ｒｏｔａｔｉｏｎ Ｓｐｅｅｄ",
    "Use Easing", "Ｕｓｅ Ｅａｓｉｎｇ", "Easing Strength", "Ｅａｓｉｎｇ Ｓｔｒｅｎｇｔｈ", "While Use", "Ｗｈｉｌｅ Ｕｓｅ",
    "Stop on Kill", "Ｓｔｏｐ ｏｎ Ｋｉｌｌ", "Click Simulation", "Ｃｌｉｃｋ Ｓｉｍｕｌａｔｉｏｎ", "Glowstone Delay",
    "Ｇｌｏｗｓｔｏｎｅ Ｄｅｌａｙ", "Glowstone Chance", "Ｇｌｏｗｓｔｏｎｅ Ｃｈａｎｃｅ", "Explode Delay", "Ｅｘｐｌｏｄｅ Ｄｅｌａｙ",
    "Explode Chance", "Ｅｘｐｌｏｄｅ Ｃｈａｎｃｅ", "Explode Slot", "Ｅｘｐｌｏｄｅ Ｓｌｏｔ", "Only Charge",
    "Ｏｎｌｙ Ｃｈａｒｇｅ", "Anchor Macro", "Ａｎｃｈｏｒ Ｍａｃｒｏ", "Reach Distance", "Ｒｅａｃｈ Ｄｉｓｔａｎｃｅ",
    "Min Height", "Ｍｉｎ Ｈｅｉｇｈｔ", "Min Fall Speed", "Ｍｉｎ Ｆａｌｌ Ｓｐｅｅｄ", "Attack Delay", "Ａｔｔａｃｋ Ｄｅｌａｙ",
    "Breach Delay", "Ｂｒｅａｃｈ Ｄｅｌａｙ", "Require Elytra", "Ｒｅｑｕｉｒｅ Ｅｌｙｔｒａ", "Auto Switch Back",
    "Ａｕｔｏ Ｓｗｉｔｃｈ Ｂａｃｋ", "Check Line of Sight", "Ｃｈｅｃｋ Ｌｉｎｅ ｏｆ Ｓｉｇｈｔ", "Only When Falling",
    "Ｏｎｌｙ Ｗｈｅｎ Ｆａｌｌｉｎｇ", "Require Crit", "Ｒｅｑｕｉｒｅ Ｃｒｉｔ", "Show Status Display",
    "Ｓｈｏｗ Ｓｔａｔｕｓ Ｄｉｓｐｌａｙ", "Stop On Crystal", "Ｓｔｏｐ Ｏｎ Ｃｒｙｓｔａｌ", "Check Shield", "Ｃｈｅｃｋ Ｓｈｉｅｌｄ",
    "On Pop", "Ｏｎ Ｐｏｐ", "Predict Damage", "Ｐｒｅｄｉｃｔ Ｄａｍａｇｅ", "On Ground", "Ｏｎ Ｇｒｏｕｎｄ",
    "Check Players", "Ｃｈｅｃｋ Ｐｌａｙｅｒｓ", "Predict Crystals", "Ｐｒｅｄｉｃｔ Ｃｒｙｓｔａｌｓ", "Check Aim",
    "Ｃｈｅｃｋ Ａｉｍ", "Check Items", "Ｃｈｅｃｋ Ｉｔｅｍｓ", "Activates Above", "Ａｃｔｉｖａｔｅｓ Ａｂｏｖｅ", "Blatant",
    "Ｂｌａｔａｎｔ", "Force Totem", "Ｆｏｒｃｅ Ｔｏｔｅｍ", "Stay Open For", "Ｓｔａｙ Ｏｐｅｎ Ｆｏｒ",
    "Auto Inventory Totem", "Ａｕｔｏ Ｉｎｖｅｎｔｏｒｙ Ｔｏｔｅｍ", "Only On Pop", "Ｏｎｌｙ Ｏｎ Ｐｏｐ", "Vertical Speed",
    "Ｖｅｒｔｉｃａｌ Ｓｐｅｅｄ", "Hover Totem", "Ｈｏｖｅｒ Ｔｏｔｅｍ", "Swap Speed", "Ｓｗａｐ Ｓｐｅｅｄ", "Strict One-Tick",
    "Ｓｔｒｉｃｔ Ｏｎｅ－Ｔｉｃｋ", "Mace Priority", "Ｍａｃｅ Ｐｒｉｏｒｉｔｙ", "Min Totems", "Ｍｉｎ Ｔｏｔｅｍｓ", "Min Pearls",
    "Ｍｉｎ Ｐｅａｒｌｓ", "Totem First", "Ｔｏｔｅｍ Ｆｉｒｓｔ", "Drop Interval", "Ｄｒｏｐ Ｉｎｔｅｒｖａｌ", "Random Pattern",
    "Ｒａｎｄｏｍ Ｐａｔｔｅｒｎ", "Loot Yeeter", "Ｌｏｏｔ Ｙｅｅｔｅｒ", "Horizontal Aim Speed", "Ｈｏｒｉｚｏｎｔａｌ Ａｉｍ Ｓｐｅｅｄ",
    "Vertical Aim Speed", "Ｖｅｒｔｉｃａｌ Ａｉｍ Ｓｐｅｅｄ", "Include Head", "Ｉｎｃｌｕｄｅ Ｈｅａｄ", "Web Delay",
    "Ｗｅｂ Ｄｅｌａｙ", "Holding Web", "Ｈｏｌｄｉｎｇ Ｗｅｂ", "Not When Affects Player",
    "Ｎｏｔ Ｗｈｅｎ Ａｆｆｅｃｔｓ Ｐｌａｙｅｒ", "Hit Delay", "Ｈｉｔ Ｄｅｌａｙ", "Ｓｗｉｔｃｈ Ｂａｃｋ", "Require Hold Axe",
    "Ｒｅｑｕｉｒｅ Ｈｏｌｄ Ａｘｅ", "Fake Punch", "Ｆａｋｅ Ｐｕｎｃｈ", "placeInterval", "breakInterval", "stopOnKill",
    "activateOnRightClick", "holdCrystal", "ｐｌａｃｅＩｎｔｅｒｖａｌ", "ｂｒｅａｋＩｎｔｅｒｖａｌ", "ｓｔｏｐＯｎＫｉｌｌ",
    "ａｃｔｉｖａｔｅＯｎＲｉｇｈｔＣｌｉｃｋ", "ｄａｍａｇｅｔｉｃｋ", "ｈｏｌｄＣｒｙｓｔａｌ", "ｆａｋｅＰｕｎｃｈ",
    "Ｒｅｆｉｌｌｓ ｙｏｕｒ ｈｏｔｂａｒ ｗｉｔｈ ｐｏｔｉｏｎｓ", "Ｋｅｐｓ ｙｏｕ ｓｐｒｉｎｔｉｎｇ ａｔ ａｌｌ ｔｉｍｅｓ",
    "Ｐｌａｃｅｓ ａｎｃｈｏｒ， ｃｈａｒｇｅｓ ｉｔ， ｐｒｏｔｅｃｔｓ ｙｏｕ， ａｎｄ ｅｘｐｌｏｄｅｓ", "Ａｕｔｏ ｓｗａｐ ｔｏ ｓｐｅａｒ ｏｎ ａｔｔａｃｋ",
    "Macro Key", "Ａｕｔｏ Ｐｏｔ", "Ｍａｃｒｏ Ｋｅｙ", "KillAura", "ClickAura", "MultiAura", "ForceField",
    "LegitAura", "AimBot", "AutoAim", "SilentAim", "AimLock", "HeadSnap", "CrystalAura",
    "AnchorAura", "AnchorFill", "AnchorPlace", "BedAura", "AutoBed", "BedBomb", "BedPlace",
    "BowAimbot", "BowSpam", "AutoBow", "AutoCrit", "CritBypass", "AlwaysCrit", "CriticalHit",
    "ReachHack", "ExtendReach", "LongReach", "HitboxExpand", "AntiKB", "NoKnockback",
    "GrimVelocity", "GrimDisabler", "VelocitySpoof", "KBReduce", "OffhandTotem", "TotemSwitch",
    "AutoWeapon", "AutoSword", "AutoCity", "Burrow", "SelfTrap", "HoleFiller", "AntiSurround",
    "AntiBurrow", "WTap", "TargetStrafe", "AutoGap", "AutoPearl", "FlyHack", "CreativeFlight",
    "BoatFly", "PacketFly", "AirJump", "SpeedHack", "BHop", "BunnyHop", "AntiFall", "NoFallDamage",
    "SafeFall", "StepHack", "FastClimb", "AutoStep", "HighStep", "WaterWalk", "LiquidWalk",
    "LavaWalk", "NoSlow", "NoSlowdown", "NoWeb", "NoSoulSand", "WallHack", "ElytraSpeed",
    "InstantElytra", "ScaffoldWalk", "FastBridge", "BuildHelper", "AutoBridge", "Nuker",
    "NukerLegit", "InstantBreak", "GhostHand", "NoSwing", "PlaceAssist", "AirPlace", "AutoPlace",
    "InstantPlace", "PlayerESP", "MobESP", "ItemESP", "StorageESP", "ChestESP", "Tracers",
    "NameTagsHack", "XRayHack", "OreFinder", "CaveFinder", "OreESP", "NewChunks", "ChunkBorders",
    "TunnelFinder", "TargetHUD", "ReachDisplay", "DoubleClicker", "JitterClick", "ButterflyClick",
    "CPSBoost", "ChestStealer", "InvManager", "InvMovebypass", "AutoSprint", "AntiAFK",
    "AutoRespawn", "PopSwitch", "FakeLatency", "FakePing", "SpoofRotation", "PositionSpoof",
    "GameSpeed", "SpeedTimer", "GrimBypass", "VulcanBypass", "MatrixBypass", "AACBypass",
    "VerusDisabler", "IntaveBypass", "WatchdogBypass", "PacketMine", "PacketWalk", "PacketSneak",
    "PacketCancel", "PacketDupe", "PacketSpam", "SelfDestruct", "HideClient", "SessionStealer",
    "TokenLogger", "TokenGrabber", "DiscordToken", "RemoteAccess", "ReverseShell", "C2Server",
    "Backdoor", "KeyLogger", "StashFinder", "TrailFinder", "imgui.binding", "JNativeHook",
    "GlobalScreen", "NativeKeyListener", "client-refmap.json", "cheat-refmap.json",
    "aHR0cDovL2FwaS5ub3ZhY2xpZW50LmxvbC93ZWJob29rLnR4dA==", "meteordevelopment", "cc/novoline",
    "com/alan/clients", "club/maxstats", "wtf/moonlight", "me/zeroeightsix/kami", "net/ccbluex",
    "today/opai", "net/minecraft/injection", "org/chainlibs/module/impl/modules", "xyz/greaj",
    "com/cheatbreaker", "com/moonsworth", "doomsdayclient", "DoomsdayClient", "doomsday.jar",
    "novaclient", "api.novaclient.lol", "WalksyOptimizer", "LWFH Crystal", "vape.gg", "vapeclient",
    "VapeClient", "VapeLite", "intent.store", "IntentClient", "rise.today", "riseclient.com",
    "meteor-client", "meteorclient", "meteordevelopment.meteorclient", "liquidbounce",
    "fdp-client", "net.ccbluex", "novoware", "novoclient", "aristois", "impactclient", "azura",
    "pandaware", "skilled", "moonClient", "astolfo", "futureClient", "konas", "rusherhack",
    "inertia", "exhibition", "dev.krypton", "dev/krypton", "skid.krypton", "skid/krypton",
    "VirginClient", "virgin client", "catlean", "CatleanClient", "catlean client", "ArgonClient",
    "argon client", "Asteria", "AsteriaClient", "asteria client", "Prestige", "PrestigeClient",
    "prestige client", "prestigeclient.vip", "gypsy", "GypsyClient", "gypsy client", "Xenon",
    "XenonClient", "xenon client", "GrimClient", "grim client", "phantom-refmap.json",
    "dqrkis.xyz", "Dqrkis Client", "clickcrystals", "ｃｌｉｃｋｃｒｙｓｔａｌｓ", "KrLoader", "ＫｒＬｏａｄｅｒ",
    "pedroisgayv", "ｐｅｄｒｏｉｓｇａｙｖ", "pedroisgayf", "ｐｅｄｒｏｉｓｇａｙｆ", "STORAGE_ESP_FILL",
    "ＳＴＯＲＡＧＥ＿ＥＳＰ＿ＦＩＬＬ", "TRACER_ESP_LINES", "ＴＲＡＣＥＲ＿ＥＳＰ＿ＬＩＮＥＳ", "autism_tracer_esp_lines",
    "ａｕｔｉｓｍ＿ｔｒａｃｅｒ＿ｅｓｐ＿ｌｉｎｅｓ", "AutismDupeRadar", "ＡｕｔｉｓｍＤｕｐｅＲａｄａｒ", "WurstClient", "ＷｕｒｓｔＣｌｉｅｎｔ",
    "InputFaker", "ＩｎｐｕｔＦａｋｅｒ", "target-info", "ｔａｒｇｅｔ－ｉｎｆｏ", "auto pearl", "ａｕｔｏ　ｐｅａｒｌ",
    "Middle Click Pearl", "Ｍｉｄｄｌｅ　Ｃｌｉｃｋ　Ｐｅａｒｌ", "Auto Retotem", "Ａｕｔｏ　Ｒｅｔｏｔｅｍ", "forceTotem",
    "ｆｏｒｃｅＴｏｔｅｍ", "Auto WTap", "Ａｕｔｏ　ＷＴａｐ", "Self Destruct", "Ｓｅｌｆ　Ｄｅｓｔｒｕｃｔ", "Auto Dtap",
    "Ａｕｔｏ　Ｄｔａｐ", "Ｂｌｉｎｋ", "EntityESP", "ＥｎｔｉｔｙＥＳＰ", "AutoTool", "ＡｕｔｏＴｏｏｌ", "InvisEsp", "ＩｎｖｉｓＥｓｐ",
    "LamaEsp", "ＬａｍａＥｓｐ", "PistonEsp", "ＰｉｓｔｏｎＥｓｐ", "SkeletonEsp", "ＳｋｅｌｅｔｏｎＥｓｐ", "VineEsp",
    "ＶｉｎｅＥｓｐ", "radium.loader", "ｒａｄｉｕｍ．ｌｏａｄｅｒ", "radium/loader", "ｒａｄｉｕｍ／ｌｏａｄｅｒ",
    "xraybruteforce", "ｘｒａｙｂｒｕｔｅｆｏｒｃｅ", "auto-bed-trap", "ａｕｔｏ－ｂｅｄ－ｔｒａｐ", "auto-pot", "ａｕｔｏ－ｐｏｔ",
    "auto-tnt", "ａｕｔｏ－ｔｎｔ", "boat-phase", "ｂｏａｔ－ｐｈａｓｅ", "knockback-plus", "ｋｎｏｃｋｂａｃｋ－ｐｌｕｓ", "Ｅｓｐ",
    "obsidian-switch", "ｏｂｓｉｄｉａｎ－ｓｗｉｔｃｈ", "AntiTrap", "ＡｎｔｉＴｒａｐ", "ChunkFinder", "ＣｈｕｎｋＦｉｎｄｅｒ",
    "FakeRoles", "ＦａｋｅＲｏｌｅｓ", "Fast Place", "Ｆａｓｔ　Ｐｌａｃｅ", "SpawnerProtect", "ＳｐａｗｎｅｒＰｒｏｔｅｃｔ",
    "ＳｐｅａｒＳｗａｐ", "TabDetector", "ＴａｂＤｅｔｅｃｔｏｒ", "Anti Trap", "Ａｎｔｉ　Ｔｒａｐ", "Chunk Finder",
    "Ｃｈｕｎｋ　Ｆｉｎｄｅｒ", "Fake Pay", "Ｆａｋｅ　Ｐａｙ", "Fake Roles", "Ｆａｋｅ　Ｒｏｌｅｓ", "Fake Scoreboard",
    "Ｆａｋｅ　Ｓｃｏｒｅｂｏａｒｄ", "Growth Finder", "Ｇｒｏｗｔｈ　Ｆｉｎｄｅｒ", "Region Map", "Ｒｅｇｉｏｎ　Ｍａｐ",
    "Spawner Finder", "Ｓｐａｗｎｅｒ　Ｆｉｎｄｅｒ", "Stash Finder", "Ｓｔａｓｈ　Ｆｉｎｄｅｒ", "Sus Chunk Finder",
    "Ｓｕｓ　Ｃｈｕｎｋ　Ｆｉｎｄｅｒ", "Name Protect", "Ｎａｍｅ　Ｐｒｏｔｅｃｔ", "Amethyst ESP", "Ａｍｅｔｈｙｓｔ　ＥＳＰ",
    "AutoWindcharge", "ＡｕｔｏＷｉｎｄｃｈａｒｇｅ", "automine", "ａｕｔｏｍｉｎｅ", "ｆｒｅｅｃａｍ", "hitboxes", "ｈｉｔｂｏｘｅｓ",
    "autoTotem", "ａｕｔｏＴｏｔｅｍ", "ｒｅａｃｈ", "nameProtect", "ｎａｍｅＰｒｏｔｅｃｔ", "autoMaceCounter",
    "ａｕｔｏＭａｃｅＣｏｕｎｔｅｒ", "pearlCatch", "ｐｅａｒｌＣａｔｃｈ", "bypassModule", "ｂｙｐａｓｓＭｏｄｕｌｅ",
    "findTotemSlots", "ｆｉｎｄＴｏｔｅｍＳｌｏｔｓ", "By HitsOnly", "Ｂｙ　ＨｉｔｓＯｎｌｙ", "Aim Assist", "Ａｉｍ　Ａｓｓｉｓｔ",
    "dev.virel", "ｄｅｖ．ｖｉｒｅｌ", "orchard", "ｏｒｃｈａｒｄ", "ｔｒｉｇｇｅｒ＿ｂｏｔ", "ａｉｍ＿ａｓｓｉｓｔ", "anchor_macro",
    "ａｎｃｈｏｒ＿ｍａｃｒｏ", "auto_obsidian", "ａｕｔｏ＿ｏｂｓｉｄｉａｎ", "shield_break_no_cooldown",
    "ｓｈｉｅｌｄ＿ｂｒｅａｋ＿ｎｏ＿ｃｏｏｌｄｏｗｎ", "auto_mace", "ａｕｔｏ＿ｍａｃｅ", "ｓｔｕｎ＿ｓｌａｍ", "auto_swap_anchor",
    "ａｕｔｏ＿ｓｗａｐ＿ａｎｃｈｏｒ", "Ｋ．ｅｙｂｉｎｄ", "Ｃ．ｏｍｂ｡ｔ", "Ｐ．ｅｎｄｅｒ", "Ｍ．ｉｓｃ", "Ｐ．ｏｔ Ｃｈｅａｔｓ", "Ｐ．ｏｔ　Ｃｈｅａｔｓ",
    "Ｄ．ｏｎｕｔ", "Ｄ．ｅｌａｙ", "Ｈ．ｏｔｂａｒ", "Ｔ．ｏｔｅｍ Ｓｌｏｔ", "Ｔ．ｏｔｅｍ　Ｓｌｏｔ", "Ａ．ｕｔｏ Ｓｗｉｔｃｈ", "Ａ．ｕｔｏ　Ｓｗｉｔｃｈ",
    "Ｏ．ｎｌｙ Ｏｎ． Ｐｏｐ", "Ｏ．ｎｌｙ　Ｏｎ．　Ｐｏｐ", "Ａ．ｕｔｏ Ｉｎｖｅｎｔｏｒｙ", "Ａ．ｕｔｏ　Ｉｎｖｅｎｔｏｒｙ", "Ａ．ｕｔｏＷｅｂ",
    "Ｎ．ｏｔ Ｗｈｅｎ Ａｆｆｅｃｔｓ Ｐｌａｙｅｒ", "Ｎ．ｏｔ　Ｗｈｅｎ　Ａｆｆｅｃｔｓ　Ｐｌａｙｅｒ", "Ｂ．ｒｅａｋ Ｂｌｏｃｋｓ", "Ｂ．ｒｅａｋ　Ｂｌｏｃｋｓ",
    "Ｈ．ｏｒｉｚｏｎｔａｌ Ａｉｍ Ｓｐｅｅｄ", "Ｈ．ｏｒｉｚｏｎｔａｌ　Ａｉｍ　Ｓｐｅｅｄ", "Ｖ．ｅｒｔｉｃａｌ Ａｉｍ Ｓｐｅｅｄ", "Ｖ．ｅｒｔｉｃａｌ　Ａｉｍ　Ｓｐｅｅｄ",
    "Ａ．ｕｔｏ", "Ｍ．ａｃｅ Ｐｒｉｏｒｉｔｙ", "Ｍ．ａｃｅ　Ｐｒｉｏｒｉｔｙ", "Ａ．ｕｔｏ ＤＴＡＰ", "Ａ．ｕｔｏ　ＤＴＡＰ", "Ｓ．ｔｏｐ ｏｎ ｋｉｌｌ",
    "Ｓ．ｔｏｐ　ｏｎ　ｋｉｌｌ", "Ｂ．ｒｅａｋ ｄｅｌａｙ", "Ｂ．ｒｅａｋ　ｄｅｌａｙ", "Ａ．ｉｍ Ａｓｓｉｓｔ", "Ａ．ｉｍ　Ａｓｓｉｓｔ",
    "Ｖ．ｉｓｉｂｉｌｉｔｙ Ｃｈｅｃｋ", "Ｖ．ｉｓｉｂｉｌｉｔｙ　Ｃｈｅｃｋ", "AimTarget", "ＡｉｍＴａｒｇｅｔ", "FLY", "ＦＬＹ", "MaceTpAura",
    "ＭａｃｅＴｐＡｕｒａ", "PearlCatchMacro", "ＰｅａｒｌＣａｔｃｈＭａｃｒｏ", "PingSpoof", "ＰｉｎｇＳｐｏｏｆ", "ThemisNoFall",
    "ＴｈｅｍｉｓＮｏＦａｌｌ", "SpearMace", "ＳｐｅａｒＭａｃｅ", "ShieldDrain$Target", "ＳｈｉｅｌｄＤｒａｉｎ＄Ｔａｒｇｅｔ",
    "noinvleak", "ｎｏｉｎｖｌｅａｋ", "Krispy Client", "Ｋｒｉｓｐｙ　Ｃｌｉｅｎｔ", "DONUT", "ＤＯＮＵＴ", "panicPay",
    "ｐａｎｉｃＰａｙ", "stopBaritone", "ｓｔｏｐＢａｒｉｔｏｎｅ", "DONUT_STAFF", "ＤＯＮＵＴ＿ＳＴＡＦＦ", "ＳｅｌｆＤｅｓｔｒｕｃｔ",
    "AnchorMacro", "ＡｎｃｈｏｒＭａｃｒｏ", "ＫｉｌｌＡｕｒａ", "TriggerBot", "NoFall", "ＮｏＦａｌｌ", "Auto*crystal",
    "Ａｕｔｏ＊ｃｒｙｓｔａｌ", "PrimeChunkFinder", "ＰｒｉｍｅＣｈｕｎｋＦｉｎｄｅｒ", "RTPBaseFinder", "ＲＴＰＢａｓｅＦｉｎｄｅｒ",
    "SeedChunkFinder", "ＳｅｅｄＣｈｕｎｋＦｉｎｄｅｒ", "SusChunkFinder", "ＳｕｓＣｈｕｎｋＦｉｎｄｅｒ", "MaceBomber",
    "ＭａｃｅＢｏｍｂｅｒ", "StaffAlarm", "ＳｔａｆｆＡｌａｒｍ", "Staffalarm", "Ｓｔａｆｆａｌａｒｍ", "staffalarm",
    "ｓｔａｆｆａｌａｒｍ", "killaura", "ｋｉｌｌａｕｒａ", "TotemAura", "ＴｏｔｅｍＡｕｒａ", "mizu.client", "ｍｉｚｕ．ｃｌｉｅｎｔ",
    "Kova Client", "Ｋｏｖａ　Ｃｌｉｅｎｔ"

)

$patternRegex = [regex]::new(
    '(?<![A-Za-z])(' + ($suspiciousPatterns -join '|') + ')(?![A-Za-z])',
    [System.Text.RegularExpressions.RegexOptions]::Compiled
)

$cheatStringSet = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
foreach ($s in $cheatStrings) { [void]$cheatStringSet.Add($s) }

function Get-FileSHA1 {
    param([string]$Path)
    return (Get-FileHash -Path $Path -Algorithm SHA1).Hash
}


$knownCheatHashes = @{
    "Meteorclient" = @("647caeafcce5ae6898905ba45b18c677f9f02450", "546564546546", "5465645654565")
    "Aurora Client" = @("891070c09403e3ac210678a262e088db37255b56", "f519a4841f0d51b12f7b65f517a7ff36ba7c2d55")
    "Krypton old" = @("465a8cf0d8b11e012f7fada513a3f58e1a3d2965", "9397af4da5b6d7c74c27a66ba1695b82cef52893", "a5ce1c63eb7b1e1160f362550cedfb303378e9a1", "6735a42c80eb891a58d33f524475ec317f466188", "17857feb931ef5d4a4fd18d5656d1e9a37983949")
    "Krypton New" = @("0c6084ee99db6838a3a4eb18e8e5624810678a6f", "199eb61aac10288bb9ecad1c6d7a0a9a619e6ce0", "f6790fc833d6a9a3f3aec02ec182768593f9c90a", "9f7a09d2c2db9732a559ebac2958a862c364bf2c")
    "Noir Cracked" = @("768255b7c6cf71972fc866c3e86bb46cbf9a1bfb", "fd4549ce81fb43e3313c29b7a902951bf269c0ff", "6b09fae593a92c53dd7de795e0992b21635720c3", "df73ef6364b46381000b202459dd58a4e499a53e")
    "Autism Client" = @("ae6f1720b8dc4118c74bd6206dead4344f1280fb", "8c2b66146f6b9c14fba86dfeff3a445128e0de6d", "073213174d247a48d236d07e9fd17b155b053346", "15bd3b0fdeda96189467913b51f4b66c52d04bf6", "9655d6afa952c71b9dfd5e012af1e5ad5db457e1")
    "Doomsday Client" = @("45f736bdad93b5f6786100327a3e40c064bed00e", "e728a9cb2bb5ef12e07d42ed20c8ec5dd23cea0b")
    "Wurst Client" = @("f0c3aea35823a2ab20f0535c5629e450af6993b8", "ba427ddaf559f27395bcfc827d8a0302722894b9", "44afb665b8bd35f1dba4fa26fa09e6ff154ea0a7", "aae55dd5be012e1d4f506bb40cde12afbcc37280", "7fa4cdd5f8b8b5be0d92afaa66c4adbbe7b2ff00")
    "LumiClient" = @("4326ffc04a1ba084e3ddec486d0378918412382e", "5aff23b38f14836e5799c75468c0571387094750", "f0813fc212b9025610069de3ded0af1311b44a8e", "b3a73b99f0c15d25b0f688495c40783a23201038", "acfeafade2280417317b81242aaf0d4de44d62c2", "94cf185b57f61b21663a19346c8a9ba54dde1fcc")
    "Remnant Client" = @("b51dc67adcab830ebe5c48c6f535e4cf1ee98ca1", "25db8ebeaca95acb27d20537f654587355162aa5", "7942b7f3fc5dc6a8038ae56eb3fe63bea09ee454", "706e93e360249453296d662564a8404e7bd54cb4")
    "Argon Client" = @("d01426a92e78e6d773344e35a864691da047402c", "715d06a93d0147337bf835effd49e0989310fb53", "c3858b5fe41e6b7dbd4c9187857303a522932a96", "3e9a92a39e270a75be60d78c63992c7845e9f594", "117f329e147a66c774e0e3a1485e79435f3785fe", "8252fb6012530966ec964ae84efae9febabc31c5", "a2382ce8b7da52ecdfd145a7409e6e9be1cd2ac0", "b0e06d0561b58b686d35c21f5abbdd95df966c02", "27519c7235ab614d8135a0c3183956c32d4d924e")
    "Chorus Client" = @("0a355f4ee4b95ff39e708917b488add85758eead", "5cb4683ed1433a657303f99c411ca402435f19f3", "3b86190997237c5ada6c261a26cc1475272faff3", "2e5610bb6c2ea9726616bdb79ab07a479fb7ab0c")
    "Francium Client" = @("d07b0f10ae2c59fb05501d6ae623f3b4b18bd853", "ba82650c9a4b17032b9ca7513172c9304472b5b3", "8da73a4594d15f9c5a15fbdc902736f6869aa69a", "15ca4e629742f98ed9d4b8d19431fbbc624086f1")
    "Asteria" = @("722bbc22613142a0dab3683b46dcfeb26cccd943", "df35295c8d1e6783ff6bc73d91562249f28b01c0", "cec910c0c648413b2584d57d207b3198e2307262", "56b59e4b542cb049ea52e6e7a0a4963b9ef1e7d9", "a02af93800a8358fdac3baa61188a6e1bd1c37ba")
    "Zenith Client" = @("923678e0731b498a5ecc30db2d1de13dbab589a3", "5c5003a69851e4774c9d4f9c76bb1f699ac29ee2", "3167ea05f6e51631ef8767fbb818055ac5ee396c", "0fe442df22a794290af078d15bc2e166acf250b6", "e67107b3f1cb7e5fd5d8e0de9a874051ac229cdb", "7760e0aa866138c7693e6b581a1407e8ab4ae84a", "5a42b03fb1d8aac85f3021e12e9d7a040fcc1ea7")
    "Anubis Client" = @("f029129485bb9757127323d116e0e891f47bd5e5", "c4ad9978db5423a9ab16c0337d65de7956495d63", "f9df7b5f134b66f64ba00b78594d1e261fc96eda", "b2d11b36cdfbb487b0c9c7f2224347e7a1ec4eed", "134aa228e2fa0ab1cce55ca41ddb8c6093c4c1fa")
    "Meteor Client 1.21.4" = @("45600ee92c1b5d52792a2e16641c3364e501e427", "8eb882fa3ff18b746d2a8de7af2d6c64ca28dba4", "e5052d71ad1d2fb20bf376da0ce2dcd7e7e74413", "e67cf8567f69ff583ab73fc596d055372d4c0873")
    "Meteor Client 1.21.5" = @("9453352782817b5be5b809fa4a344e295de4819e", "62be09f9a5c56030b488172147795d425d31da72", "e0a10ffaaac1e05647f08834a04704f2a1c13165", "65a1b87120ff05530b2d6d939a054e7a0dba4367")
    "Meteor Client 1.21.6" = @("7f50417bd5e613c54421b4babdd4ba75ddbd65b0", "f654caae09ab78bd792124bb85a9716b07576b0f", "5a9cc50fca5f24ba4054b2370ddef7bf104d48bf")
    "Meteor Client 1.21.7" = @("7faa11a3e05a4e282482e33350f250559cbc778b", "befba540fe4a191266fa2a941214648a8364e67f")
    "Meteor Client 1.21.8" = @("883e441aa91b3985d89de827e4557ebe3b76656a", "d00cdb56e85a66d07fd34950c44dd85d69672c4a", "5fe041bc0f95fc0ade881145fa6056fd2af4caef")
    "Meteor Client 1.21.10" = @("5649180b82382d45667edcb8b1e7b89a92907d72", "ce0be221bbbafa6bc7d47a828594d381a06c2426", "f1fcc9166bf0a912dc50a5f68cb59be887d83896", "bd257d7d95f6aeaf2027446c1337d35dcf165489")
    "Meteor Client 1.21.11" = @("bb9e80e46de13e133ab779d55d7863321eee19c4", "11bc5ca12d328d321d2ba93562c26b19696f3fe4", "f39a8fad92c70e851da11299e081a53978975112")
    "Meteor Client 26.1.2" = @("4c7e8cd0c5f6c6dcb29e478c05471504d5e05f75", "69df82b1a4ec75fc6bacbabd20802bbcd0d2962e", "74590c4e2a173965a72647d786645977f6127db7", "bb9a28f4964e323231941ab92baf3bac11f47792")
    "Glazed Addon 1.21.4" = @("94dbdd004f95dd26e5f1b12d91604ab0d69ea25e", "e091cf5cfcb3a933fc12d93175ddb675386ebf64", "2fcd146d89113207322cbc90b4c3645b99e9786b")
    "Glazed Addon 1.21.11" = @("8edbe9f3b8806f4ad4e8b90ea9f9050fe8d7dde9", "d9f25bca32dcdf1c2fdb2436fccac74b95f34c66", "fb330cebaae7e485baaab37e199d1cf2d5e35c19")
    "Glazed Addon 26.1.2" = @("5c1d070f385aa40036d902b018b08a9bb8bfb1ec", "0764180a5b1fde455db4760d9b2469986f572e92", "cfea7cb10b767c369bec606c32d45d9446925736", "c47e990ab8b09eedb7be71addccdb173090a93e9")
    "Glazed Addon 26.2" = @("f505b2fa11013ccb6f8abfd4a4b56b06be45e409", "6bfa810387060abb1c4c964d754f18159e860d91", "68bf4d14561fb68d5d3049bbff8d51d701859f11", "bf16ec51ba6dcfea0e51c840125572eb99262979", "9f9137a86d1f3c2502d8e661e7afb54bbf965f11")
    "PearlCatch (HitsOnly)" = @("98156c214bff7b0c7034d4dcdefcb05d38606b53", "44902294714ec967d58926efb54fe0cd76f3f27b")
    "Gundi Client 1.21.11" = @("b40438dd91e4fc0a601e5da98c7edc842a7b1710", "786e422afe5d0cf4fa1fa7b3ee5c5f1dc0d65608", "8a989c6385910a9b2a89e9ad7f4410de7c6af7eb")
    "Gundi Client 1.21.4" = @("74f2aaf0ed5dcc0bb99712ffd1593aa7b8790339", "ea7787021f3f9ae99063bcefa6399e244c728c10", "769b37a630f5684614e7f38d9557da58ffc94916")
    "Kova Client" = @("337020e525b7c86b553154a24dfe2a65daf7eec5", "a8a1b137b13a96be3e762bef7b3da438bcecaf2f", "8e3c10133d918f4dc1c032d7712b68a730633c56")
    "Anubis Beta 9.9.3" = @("4b8ed94c09e969652fc3735f485783a341ebab21", "a654c4ca96b819d74c23a4a6eb0503f8ac6c600e", "7f6a4a1aeb3e0a424ebf708e97d41ad3956a197f")
    "KrispyClient" = @("2cee36adcc2c5adffb3db6b69c7fc282b9c47928", "d3509b8ae70c168872f1d1d53bf97830d025e057", "2c537b0fd88a31aeff806be7479e38618d3697ca")
    "NexonClient" = @("88517dba86a6d9301be0a6ab3117a1a240e97beb", "44fe04bcdf56a52f13ffa66c7a67c3c0716d3417", "fc84b01b0b8bdeae8adc2acf2b47f89722379869")
    "Plutora Client" = @("656f20f667bd38c0df55b0acaae744bae0334185", "04c033461f647575d5de2cd1f20a2c200a9d33cf")
    "Mizu Client" = @("99a2fa42f187888d828b1e1bf1392a18ff09f844", "210afb937c32ca8e39328cfa264c89fbd36fc73b", "2ac3d44071e9d507d091d90822e9ddd306174543")
    "Kuzi Client" = @("eb9d4f33a244f7cc2b97dc6fa14b355f3a095cdd", "18027157eb7ecb7c0ee890741ab24738508bc22c")

}

# Flaches Lookup (Hash -> Client-Name) für O(1)-Prüfung pro JAR, einmalig aus obiger Liste gebaut
$cheatHashLookup = @{}
foreach ($entry in $knownCheatHashes.GetEnumerator()) {
    foreach ($h in $entry.Value) {
        $cheatHashLookup[$h] = $entry.Key
    }
}

function Get-DownloadSource {
    param([string]$Path)
    $zoneData = Get-Content -Raw -Stream Zone.Identifier $Path -ErrorAction SilentlyContinue
    if ($zoneData -match "HostUrl=(.+)") {
        $url = $matches[1].Trim()
        if ($url -match "mediafire\.com")                                        { return "MediaFire" }
        elseif ($url -match "discord\.com|discordapp\.com|cdn\.discordapp\.com") { return "Discord" }
        elseif ($url -match "dropbox\.com")                                      { return "Dropbox" }
        elseif ($url -match "drive\.google\.com")                                { return "Google Drive" }
        elseif ($url -match "mega\.nz|mega\.co\.nz")                             { return "MEGA" }
        elseif ($url -match "github\.com")                                       { return "GitHub" }
        elseif ($url -match "modrinth\.com")                                     { return "Modrinth" }
        elseif ($url -match "curseforge\.com")                                   { return "CurseForge" }
        elseif ($url -match "anydesk\.com")                                      { return "AnyDesk" }
        elseif ($url -match "doomsdayclient\.com")                               { return "DoomsdayClient" }
        elseif ($url -match "prestigeclient\.vip")                               { return "PrestigeClient" }
        elseif ($url -match "198macros\.com")                                    { return "198Macros" }
        elseif ($url -match "dqrkis\.xyz")                                       { return "Dqrkis" }
        else {
            if ($url -match "https?://(?:www\.)?([^/]+)") { return $matches[1] }
            return $url
        }
    }
    return $null
}

function Query-Modrinth {
    param([string]$Hash)
    try {
        $versionInfo = Invoke-RestMethod -Uri "https://api.modrinth.com/v2/version_file/$Hash" -Method Get -UseBasicParsing -ErrorAction Stop
        if ($versionInfo.project_id) {
            $projectInfo = Invoke-RestMethod -Uri "https://api.modrinth.com/v2/project/$($versionInfo.project_id)" -Method Get -UseBasicParsing -ErrorAction Stop
            return @{ Name = $projectInfo.title; Slug = $projectInfo.slug }
        }
    } catch { }
    return @{ Name = ""; Slug = "" }
}

function Query-Megabase {
    param([string]$Hash)
    try {
        $result = Invoke-RestMethod -Uri "https://megabase.vercel.app/api/query?hash=$Hash" -Method Get -UseBasicParsing -ErrorAction Stop
        if (-not $result.error) { return $result.data }
    } catch { }
    return $null
}

$fullwidthRegex = [regex]::new(
    "[\uFF21-\uFF3A\uFF41-\uFF5A\uFF10-\uFF19]{2,}",
    [System.Text.RegularExpressions.RegexOptions]::Compiled
)


function Add-Hit {
    param(
        [System.Collections.Generic.Dictionary[string,System.Collections.Generic.List[string]]]$Dict,
        [string]$Key,
        [string]$Path
    )
    if (-not $Dict.ContainsKey($Key)) {
        $Dict[$Key] = [System.Collections.Generic.List[string]]::new()
    }
    if (-not $Dict[$Key].Contains($Path)) {
        [void]$Dict[$Key].Add($Path)
    }
}

function Invoke-ModScan {
    param([string]$FilePath)


    $foundPatterns     = [System.Collections.Generic.Dictionary[string,System.Collections.Generic.List[string]]]::new()
    $foundStrings      = [System.Collections.Generic.Dictionary[string,System.Collections.Generic.List[string]]]::new()
    $foundFullwidthRaw = [System.Collections.Generic.List[object]]::new()
    $foundHashMatches  = [System.Collections.Generic.Dictionary[string,System.Collections.Generic.List[string]]]::new()

    try {
        $archive = [System.IO.Compression.ZipFile]::OpenRead($FilePath)

        $allEntries    = [System.Collections.Generic.List[object]]::new()
        $innerArchives = [System.Collections.Generic.List[object]]::new()

        foreach ($e in $archive.Entries) {
            $allEntries.Add([PSCustomObject]@{ Entry = $e; Path = $e.FullName })
        }

        foreach ($nj in ($archive.Entries | Where-Object { $_.FullName -match "^META-INF/jars/.+\.jar$" })) {
            try {
                $ns = $nj.Open()
                $ms = New-Object System.IO.MemoryStream
                $ns.CopyTo($ms); $ns.Close()
                $ms.Position = 0
                $iz = [System.IO.Compression.ZipArchive]::new($ms, [System.IO.Compression.ZipArchiveMode]::Read)
                $innerArchives.Add($iz)
                $njName = [System.IO.Path]::GetFileName($nj.FullName)
                foreach ($ie in $iz.Entries) {
                    $allEntries.Add([PSCustomObject]@{ Entry = $ie; Path = "$njName!$($ie.FullName)" })
                }
            } catch { }
        }

        
        foreach ($item in $allEntries) {
            foreach ($m in $patternRegex.Matches($item.Path)) {
                Add-Hit $foundPatterns $m.Value $item.Path
            }
        }

        foreach ($item in $allEntries) {
            $entry = $item.Entry
            $name  = $item.Path

            if ($name -match '\.(class|json)$' -or $name -match 'MANIFEST\.MF') {
                try {
                    $st = $entry.Open()
                    $ms2 = New-Object System.IO.MemoryStream
                    $st.CopyTo($ms2); $st.Close()
                    $bytes = $ms2.ToArray(); $ms2.Dispose()

                    $ascii = [System.Text.Encoding]::ASCII.GetString($bytes)
                    $utf8  = [System.Text.Encoding]::UTF8.GetString($bytes)

                    foreach ($m in $patternRegex.Matches($ascii)) { Add-Hit $foundPatterns $m.Value $name }

                    foreach ($s in $cheatStringSet) {
                        if ($ascii.Contains($s)) { Add-Hit $foundStrings $s $name; continue }
                        if ($utf8.Contains($s))  { Add-Hit $foundStrings $s $name }
                    }

                    foreach ($m in $fullwidthRegex.Matches($utf8)) {
                        $foundFullwidthRaw.Add([PSCustomObject]@{ Value = $m.Value; Path = $name })
                    }
                } catch { }
            }
        }

        # Datei-Hash-Check: jede einzelne Datei in der JAR (auch in verschachtelten JARs) gegen
        # $cheatHashLookup prüfen — erkennt umbenannte/neu gepackte Cheat-Module, auch wenn der
        # Gesamt-Hash der äußeren JAR nicht mehr matcht.
        if ($cheatHashLookup.Count -gt 0) {
            $sha1Alg = [System.Security.Cryptography.SHA1]::Create()
            foreach ($item in $allEntries) {
                $entry = $item.Entry
                $name  = $item.Path
                if ($entry.Length -eq 0) { continue }
                try {
                    $es = $entry.Open()
                    $entryHashBytes = $sha1Alg.ComputeHash($es)
                    $es.Close()
                    $entryHash = [BitConverter]::ToString($entryHashBytes) -replace '-', ''
                    if ($cheatHashLookup.ContainsKey($entryHash)) {
                        Add-Hit $foundHashMatches $cheatHashLookup[$entryHash] $name
                    }
                } catch { }
            }
            $sha1Alg.Dispose()
        }

        foreach ($ia in $innerArchives) { try { $ia.Dispose() } catch { } }
        $archive.Dispose()
    } catch { }

    $fwCheatPool = @($script:cheatStrings | Where-Object {
        $_ -cmatch "[\uFF21-\uFF3A\uFF41-\uFF5A\uFF10-\uFF19]"
    })

    $resolvedFullwidth = [System.Collections.Generic.Dictionary[string,System.Collections.Generic.List[string]]]::new()
    foreach ($item in $foundFullwidthRaw) {
        $fw = $item.Value
        if ($fw.Length -lt 3) { continue }
        $bestMatch = $null
        foreach ($cs in $fwCheatPool) {
            if ($cs.Contains($fw)) {
                if ($null -eq $bestMatch -or $cs.Length -lt $bestMatch.Length) {
                    $bestMatch = $cs
                }
            }
        }
        $key = $null
        if ($null -ne $bestMatch) {
            $key = $bestMatch
        } elseif ($fw.Length -ge 6) {
            $key = $fw
        }
        if ($key) { Add-Hit $resolvedFullwidth $key $item.Path }
    }

   
    $keys = @($resolvedFullwidth.Keys)
    $finalFullwidth = [System.Collections.Generic.Dictionary[string,System.Collections.Generic.List[string]]]::new()
    foreach ($fw in $keys) {
        $isRedundant = $false
        foreach ($other in $keys) {
            if ($fw -ne $other -and $fw.Length -lt $other.Length -and $other.Contains($fw)) {
                $isRedundant = $true; break
            }
        }
        if (-not $isRedundant) {
            $finalFullwidth[$fw] = $resolvedFullwidth[$fw]
        }
    }

    return @{ Patterns = $foundPatterns; Strings = $foundStrings; Fullwidth = $finalFullwidth; HashMatches = $foundHashMatches }
}

function Invoke-ObfuscationScan {
    param([string]$FilePath)

    $flags = [System.Collections.Generic.List[string]]::new()

    try {
        $archive = [System.IO.Compression.ZipFile]::OpenRead($FilePath)

        $totalClass    = 0
        $numericCount  = 0
        $unicodeCount  = 0
        $fullwidthCount= 0
        $japaneseCount = 0
        $singleLetterCount = 0
        $twoLetterCount    = 0
        $gibberishCount    = 0
        $noVowelCount      = 0
        $confusionCount    = 0
        $singleCharPkg     = 0
        $contentSample     = [System.Text.StringBuilder]::new()
        $sampleSize        = 0

        $cheatObfuscators = @{
            "Skidfuscator"   = @("dev/skidfuscator", "Skidfuscator", "skidfuscator.dev")
            "Paramorphism"   = @("Paramorphism", "paramorphism-", "dev/paramorphism")
            "Radon"          = @("ItzSomebody/Radon", "me/itzsomebody/radon", "Radon Obfuscator")
            "Caesium"        = @("sim0n/Caesium", "Caesium Obfuscator", "dev/sim0n/caesium")
            "Bozar"          = @("vimasig/Bozar", "Bozar Obfuscator", "com/bozar")
            "Branchlock"     = @("Branchlock", "branchlock.dev")
            "Binscure"       = @("Binscure", "com/binscure")
            "SuperBlaubeere" = @("superblaubeere", "superblaubeere27")
            "Qprotect"       = @("Qprotect", "QProtect", "mdma.dev/qprotect")
            "Zelix"          = @("ZKMFLOW", "ZKM", "ZelixKlassMaster", "com/zelix")
            "Stringer"       = @("StringerJavaObfuscator", "com/licel/stringer")
            "JNIC"           = @("JNIC", "jnic.obf", "jnic-obfuscator")
            "Scuti"          = @("ScutiObf", "scuti.obf")
            "Smoke"          = @("SmokeObf", "smoke.obf")
        }

        foreach ($entry in $archive.Entries) {
            $name = $entry.FullName

            if ($name -match "\.class$") {
                $totalClass++
                $className = [System.IO.Path]::GetFileNameWithoutExtension(($name -split "/")[-1])

                if ($className -match "^\d+$")                          { $numericCount++ }
                if ($className -match "[^\x00-\x7F]")                   { $unicodeCount++ }
                if ($className -match "[\uFF21-\uFF3A\uFF41-\uFF5A\uFF10-\uFF19]") { $fullwidthCount++ }
                if ($className -match "[\u3040-\u309F\u30A0-\u30FF]")  { $japaneseCount++ }
                if ($className -match "^[a-zA-Z]$")                     { $singleLetterCount++ }
                if ($className -match "^[a-zA-Z]{2}$")                  { $twoLetterCount++ }
                if ($className -match "^[Il1O0]+$" -or $className -match "^[_]+$") { $confusionCount++ }

                if ($className.Length -ge 3 -and $className.Length -le 8 -and $className -match "^[a-zA-Z]+$") {
                    $vowels = ($className.ToCharArray() | Where-Object { $_ -match "[aeiouAEIOU]" }).Count
                    if ($vowels -eq 0) { $noVowelCount++ }
                    $hasCluster = $className -match "[bcdfghjklmnpqrstvwxyzBCDFGHJKLMNPQRSTVWXYZ]{3,}"
                    if ($hasCluster -and ($vowels / $className.Length) -lt 0.3) { $gibberishCount++ }
                }

                $segs = ($name -replace "\.class$", "") -split "/"
                foreach ($seg in $segs[0..($segs.Count - 2)]) {
                    if ($seg.Length -eq 1) { $singleCharPkg++ }
                }

                if ($sampleSize -lt 150000 -and $entry.Length -lt 100000 -and $entry.Length -gt 100) {
                    try {
                        $st = $entry.Open()
                        $ms = New-Object System.IO.MemoryStream
                        $st.CopyTo($ms); $st.Close()
                        $ascii = [System.Text.Encoding]::ASCII.GetString($ms.ToArray())
                        $ms.Dispose()
                        [void]$contentSample.Append($ascii)
                        $sampleSize += $ascii.Length
                    } catch { }
                }
            }
        }

        $archive.Dispose()

        if ($totalClass -lt 5) { return $flags }

        $pct = { param($n) [math]::Round(($n / $totalClass) * 100) }

        $numPct   = & $pct $numericCount
        $uniPct   = & $pct $unicodeCount
        $fwPct    = & $pct $fullwidthCount
        $jpPct    = & $pct $japaneseCount
        $s1Pct    = & $pct $singleLetterCount
        $s2Pct    = & $pct $twoLetterCount
        $gibPct   = & $pct $gibberishCount
        $novPct   = & $pct $noVowelCount
        $confPct  = & $pct $confusionCount

        if ($numPct   -ge 20) { $flags.Add("Numeric class names — $numPct% of classes have numeric-only names") }
        if ($uniPct   -ge 10) { $flags.Add("Unicode class names — $uniPct% of classes use non-ASCII characters") }
        if ($fwPct    -gt  0) { $flags.Add("Fullwidth Unicode class names — $fwPct% use ａｂｃ/ＡＢＣ/０１２ chars ($fullwidthCount classes)") }
        if ($jpPct    -gt  0) { $flags.Add("Japanese obfuscation — $jpPct% use hiragana/katakana class names ($japaneseCount classes)") }
        if ($s1Pct    -ge 15) { $flags.Add("Single-letter class names — $s1Pct% ($singleLetterCount classes)") }
        if ($s2Pct    -ge 20) { $flags.Add("Two-letter class names — $s2Pct% ($twoLetterCount classes)") }
        if ($gibPct   -ge  5) { $flags.Add("Gibberish class names — $gibPct% have no vowels / consonant clusters ($gibberishCount classes)") }
        if ($novPct   -ge  8) { $flags.Add("No-vowel class names — $novPct% ($noVowelCount classes)") }
        if ($confPct  -ge  3) { $flags.Add("Confusion-char names (Il1O0/_) — $confPct% ($confusionCount classes)") }
        if ($singleCharPkg -ge 6) { $flags.Add("Single-char package paths — $singleCharPkg path segments like a/b/c") }

        $fwStringMatches = [regex]::Matches($contentSample.ToString(), "[\uFF21-\uFF3A\uFF41-\uFF5A\uFF10-\uFF19]{2,}")
        if ($fwStringMatches.Count -gt 0) {
            $examples = ($fwStringMatches | Select-Object -First 3 | ForEach-Object { $_.Value }) -join ", "
            $flags.Add("Fullwidth strings in class content — $($fwStringMatches.Count) occurrences (e.g. $examples)")
        }

        $sampleStr = $contentSample.ToString()
        foreach ($obfName in $cheatObfuscators.Keys) {
            foreach ($pat in $cheatObfuscators[$obfName]) {
                if ($sampleStr.Contains($pat)) {
                    $flags.Add("Known cheat obfuscator detected — $obfName (matched: $pat)")
                    break
                }
            }
        }

    } catch { }

    return $flags
}

function Invoke-BypassScan {
    param([string]$FilePath)

    $flags = [System.Collections.Generic.List[string]]::new()

    $mavenPrefixes = @(
        "com_","org_","net_","io_","dev_","gs_","xyz_",
        "app_","me_","tv_","uk_","be_","fr_","de_"
    )

    function Test-SuspiciousJarName {
        param([string]$JarName)
        $base = [System.IO.Path]::GetFileNameWithoutExtension($JarName)
        if ($base -match '\d')                                          { return $false }
        foreach ($pfx in $mavenPrefixes) {
            if ($base.ToLower().StartsWith($pfx))                       { return $false }
        }
        if ($base.Length -gt 20)                                        { return $false }
        return $true
    }

    try {
        $zip = [System.IO.Compression.ZipFile]::OpenRead($FilePath)

        $nestedJars   = @($zip.Entries | Where-Object { $_.FullName -match "^META-INF/jars/.+\.jar$" })
        $outerClasses = @($zip.Entries | Where-Object { $_.FullName -match "\.class$" })

        $suspiciousNestedJars = @()
        foreach ($nj in $nestedJars) {
            $njBase = [System.IO.Path]::GetFileName($nj.FullName)
            if (Test-SuspiciousJarName -JarName $njBase) {
                $suspiciousNestedJars += $njBase
            }
        }
        foreach ($sj in $suspiciousNestedJars) {
            $flags.Add("Suspicious nested JAR — no version, unknown dependency: $sj")
        }

        if ($nestedJars.Count -eq 1 -and $outerClasses.Count -lt 3) {
            $njName = [System.IO.Path]::GetFileName(($nestedJars | Select-Object -First 1).FullName)
            $flags.Add("Hollow shell — only $($outerClasses.Count) own class(es), wraps: $njName")
        }

        $outerModId = ""
        $fmje = $zip.Entries | Where-Object { $_.FullName -eq "fabric.mod.json" } | Select-Object -First 1
        if ($fmje) {
            try {
                $s = $fmje.Open()
                $r = New-Object System.IO.StreamReader($s)
                $t = $r.ReadToEnd(); $r.Close(); $s.Close()
                if ($t -match '"id"\s*:\s*"([^"]+)"') { $outerModId = $matches[1] }
            } catch { }
        }

        $allEntries    = [System.Collections.Generic.List[object]]::new()
        foreach ($e in $zip.Entries) { $allEntries.Add($e) }

        $innerZips = [System.Collections.Generic.List[object]]::new()
        foreach ($nj in $nestedJars) {
            try {
                $ns = $nj.Open()
                $ms = New-Object System.IO.MemoryStream
                $ns.CopyTo($ms); $ns.Close()
                $ms.Position = 0
                $iz = [System.IO.Compression.ZipArchive]::new($ms, [System.IO.Compression.ZipArchiveMode]::Read)
                $innerZips.Add($iz)
                foreach ($ie in $iz.Entries) { $allEntries.Add($ie) }
            } catch { }
        }

        $runtimeExecFound  = $false
        $httpDownloadFound = $false
        $httpExfilFound    = $false
        $obfuscatedCount   = 0
        $numericClassCount = 0
        $unicodeClassCount = 0
        $totalClassCount   = 0

        foreach ($entry in $allEntries) {
            $name = $entry.FullName

            if ($name -match "\.class$") {
                $totalClassCount++
                $className = [System.IO.Path]::GetFileNameWithoutExtension(($name -split "/")[-1])

                if ($className -match "^\d+$") { $numericClassCount++ }
                if ($className -match "[^\x00-\x7F]") { $unicodeClassCount++ }

                $segs = ($name -replace "\.class$","") -split "/"
                $consecutiveSingle = 0
                $maxConsecutive    = 0
                foreach ($seg in $segs) {
                    if ($seg.Length -eq 1) {
                        $consecutiveSingle++
                        if ($consecutiveSingle -gt $maxConsecutive) { $maxConsecutive = $consecutiveSingle }
                    } else {
                        $consecutiveSingle = 0
                    }
                }
                if ($maxConsecutive -ge 3) { $obfuscatedCount++ }

                try {
                    $st = $entry.Open()
                    $ms2 = New-Object System.IO.MemoryStream
                    $st.CopyTo($ms2)
                    $st.Close()
                    $rawBytes = $ms2.ToArray()
                    $ms2.Dispose()
                    $ct = [System.Text.Encoding]::ASCII.GetString($rawBytes)

                    if ($ct -match "java/lang/Runtime" -and
                        $ct -match "getRuntime" -and
                        $ct -match "exec") {
                        $runtimeExecFound = $true
                    }

                    if ($ct -match "openConnection" -and
                        $ct -match "HttpURLConnection" -and
                        $ct -match "FileOutputStream") {
                        $httpDownloadFound = $true
                    }

                    if ($ct -match "openConnection" -and
                        $ct -match "setDoOutput" -and
                        $ct -match "getOutputStream" -and
                        $ct -match "getProperty") {
                        $httpExfilFound = $true
                    }

                } catch { }
            }
        }

        foreach ($iz in $innerZips) { try { $iz.Dispose() } catch { } }
        $zip.Dispose()

        $obfPct = if ($totalClassCount -ge 10) { [math]::Round(($obfuscatedCount   / $totalClassCount) * 100) } else { 0 }
        $numPct = if ($totalClassCount -ge 5)  { [math]::Round(($numericClassCount / $totalClassCount) * 100) } else { 0 }
        $uniPct = if ($totalClassCount -ge 5)  { [math]::Round(($unicodeClassCount / $totalClassCount) * 100) } else { 0 }

        if ($runtimeExecFound -and $obfPct -ge 25) {
            $flags.Add("Runtime.exec() in obfuscated code — can run arbitrary OS commands")
        }
        if ($httpDownloadFound) {
            $flags.Add("HTTP file download — fetches and writes files from a remote server at runtime")
        }
        if ($httpExfilFound) {
            $flags.Add("HTTP POST exfiltration — sends system data to an external server")
        }
        if ($totalClassCount -ge 10 -and $obfPct -ge 25) {
            $flags.Add("Heavy obfuscation — $obfPct% of classes use single-letter path segments (a/b/c style)")
        }
        if ($numPct -ge 20) {
            $flags.Add("Numeric class names — $numPct% of classes have numeric-only names (e.g. 1234.class)")
        }
        if ($uniPct -ge 10) {
            $flags.Add("Unicode class names — $uniPct% of classes use non-ASCII characters")
        }

        $knownLegitModIds = @(
            "vmp-fabric","vmp","lithium","sodium","iris","fabric-api",
            "modmenu","ferrite-core","lazydfu","starlight","entityculling",
            "memoryleakfix","krypton","c2me-fabric","smoothboot-fabric",
            "immediatelyfast","noisium","threadtweak"
        )
        $dangerCount = ($flags | Where-Object {
            $_ -match "Runtime\.exec|HTTP file download|HTTP POST|Heavy obfuscation|Suspicious nested JAR"
        }).Count
        if ($outerModId -and ($knownLegitModIds -contains $outerModId) -and $dangerCount -gt 0) {
            $flags.Add("Fake mod identity — claims to be '$outerModId' but contains dangerous code")
        }

    } catch { }

    return $flags
}

function Invoke-JvmScan {
    $results = [System.Collections.Generic.List[string]]::new()

    $javaProc = Get-Process javaw -ErrorAction SilentlyContinue
    if (-not $javaProc) { $javaProc = Get-Process java -ErrorAction SilentlyContinue }
    if (-not $javaProc) { return $results }

    $javaPid = ($javaProc | Select-Object -First 1).Id

    try {
        $wmi     = Get-WmiObject Win32_Process -Filter "ProcessId = $javaPid" -ErrorAction Stop
        $cmdLine = $wmi.CommandLine

        if ($cmdLine) {
            $agentMatches = [regex]::Matches($cmdLine, '-javaagent:([^\s"]+)')
            foreach ($m in $agentMatches) {
                $agentPath = $m.Groups[1].Value.Trim('"').Trim("'")
                $agentName = [System.IO.Path]::GetFileName($agentPath)
                $legitAgents = @("jmxremote","yjp","jrebel","newrelic","jacoco","theseus")
                $isLegit = $false
                foreach ($la in $legitAgents) { if ($agentName -match $la) { $isLegit = $true; break } }
                if (-not $isLegit) {
                    $results.Add("JVM Agent — -javaagent:$agentName (path: $agentPath)")
                }
            }

            $suspiciousFlags = @(
                @{ Flag = "-Xbootclasspath/p:"; Desc = "prepends to bootstrap classpath, overrides core Java classes" },
                @{ Flag = "-Xbootclasspath/a:"; Desc = "appends to bootstrap classpath, injects below classloader" },
                @{ Flag = "-agentlib:jdwp";     Desc = "JDWP debug agent, remote debugging enabled" },
                @{ Flag = "-agentpath:";         Desc = "native agent loaded, bypasses Java sandbox" }
            )
            foreach ($sf in $suspiciousFlags) {
                if ($cmdLine -match [regex]::Escape($sf.Flag)) {
                    $results.Add("Suspicious JVM flag — $($sf.Flag) ($($sf.Desc))")
                }
            }
        }
    } catch { }

    return $results
}

function Write-Rule {
    param([string]$Char = "─", [int]$Width = 76, [ConsoleColor]$Color = "DarkGray")
    Write-Host ($Char * $Width) -ForegroundColor $Color
}

function Write-SectionHeader {
    param(
        [string]$Title,
        [int]$Count,
        [ConsoleColor]$DotColor,
        [ConsoleColor]$CountColor
    )
    Write-Host ""
    Write-Host "  " -NoNewline
    Write-Host "●" -ForegroundColor $DotColor -NoNewline
    Write-Host "  $Title  " -ForegroundColor White -NoNewline
    Write-Host "($Count)" -ForegroundColor $CountColor
    Write-Host ""
}


function Write-HitLine {
    param(
        [string]$Label,
        [System.Collections.Generic.List[string]]$Paths,
        [ConsoleColor]$LabelColor,
        [ConsoleColor]$BarColor
    )
    Write-Host "  │    " -ForegroundColor $BarColor -NoNewline
    Write-Host $Label -ForegroundColor $LabelColor

    $shown = $Paths | Select-Object -First $script:MaxPathsShown
    foreach ($p in $shown) {
        Write-Host "  │       ↳ " -ForegroundColor DarkGray -NoNewline
        Write-Host (Format-HitPath $p) -ForegroundColor Gray
    }
    if ($Paths.Count -gt $script:MaxPathsShown) {
        $rest = $Paths.Count - $script:MaxPathsShown
        Write-Host "  │       ↳ " -ForegroundColor DarkGray -NoNewline
        Write-Host "... +$rest more location(s)" -ForegroundColor DarkGray
    }
}

function Write-SuspiciousCard {
    param($Mod)

    
    $totalLocations = 0
    foreach ($k in $Mod.Patterns.Keys)  { $totalLocations += $Mod.Patterns[$k].Count }
    foreach ($k in $Mod.Strings.Keys)   { if (-not $Mod.Patterns.ContainsKey($k)) { $totalLocations += $Mod.Strings[$k].Count } }
    if ($Mod.Fullwidth) {
        foreach ($k in $Mod.Fullwidth.Keys) { $totalLocations += $Mod.Fullwidth[$k].Count }
    }

    Write-Host ("  " + ("─" * 70)) -ForegroundColor DarkRed
    Write-Host "  │ " -ForegroundColor DarkRed -NoNewline
    Write-Host " FLAGGED " -ForegroundColor White -BackgroundColor DarkRed -NoNewline
    Write-Host "  " -NoNewline
    Write-Host $Mod.FileName -ForegroundColor Yellow -NoNewline
    Write-Host "  ($totalLocations location(s))" -ForegroundColor DarkGray
    Write-Host ("  │ " + ("─" * 66)) -ForegroundColor DarkRed

    if ($Mod.Patterns.Count -gt 0) {
        Write-Host "  │" -ForegroundColor DarkRed
        Write-Host "  │  " -ForegroundColor DarkRed -NoNewline
        Write-Host "PATTERNS" -ForegroundColor DarkGray
        foreach ($key in ($Mod.Patterns.Keys | Sort-Object)) {
            Write-HitLine -Label $key -Paths $Mod.Patterns[$key] -LabelColor Red -BarColor DarkRed
        }
    }

    $uniqueStringKeys = @($Mod.Strings.Keys | Where-Object { -not $Mod.Patterns.ContainsKey($_) } | Sort-Object)
    if ($uniqueStringKeys.Count -gt 0) {
        Write-Host "  │" -ForegroundColor DarkRed
        Write-Host "  │  " -ForegroundColor DarkRed -NoNewline
        Write-Host "STRINGS" -ForegroundColor DarkGray
        foreach ($key in $uniqueStringKeys) {
            Write-HitLine -Label $key -Paths $Mod.Strings[$key] -LabelColor DarkYellow -BarColor DarkRed
        }
    }

    if ($Mod.Fullwidth -and $Mod.Fullwidth.Count -gt 0) {
        Write-Host "  │" -ForegroundColor DarkRed
        Write-Host "  │  " -ForegroundColor DarkRed -NoNewline
        Write-Host "FULLWIDTH UNICODE" -ForegroundColor DarkGray
        foreach ($key in ($Mod.Fullwidth.Keys | Sort-Object)) {
            Write-HitLine -Label "FULLWIDTH: $key" -Paths $Mod.Fullwidth[$key] -LabelColor Cyan -BarColor DarkRed
        }
    }

    Write-Host "  │" -ForegroundColor DarkRed
    Write-Host ("  " + ("─" * 70)) -ForegroundColor DarkRed
    Write-Host ""
}

function Write-InjectionCard {
    param($Mod)

    Write-Host ("  " + ("─" * 70)) -ForegroundColor DarkMagenta
    Write-Host "  │ " -ForegroundColor DarkMagenta -NoNewline
    Write-Host " INJECTION " -ForegroundColor White -BackgroundColor DarkMagenta -NoNewline
    Write-Host "  " -NoNewline
    Write-Host $Mod.FileName -ForegroundColor Yellow
    Write-Host ("  │ " + ("─" * 66)) -ForegroundColor DarkMagenta

    foreach ($flag in $Mod.Flags) {
        if ($flag -match "^(.+?) — (.+)$") {
            $flagTitle = $matches[1]
            $flagDesc  = $matches[2]
        } else {
            $flagTitle = $flag
            $flagDesc  = ""
        }

        Write-Host "  │" -ForegroundColor DarkMagenta
        Write-Host "  │  " -ForegroundColor DarkMagenta -NoNewline
        Write-Host "◉ " -ForegroundColor Magenta -NoNewline
        Write-Host $flagTitle -ForegroundColor White

        if ($flagDesc -ne "") {
            Write-Host "  │    " -ForegroundColor DarkMagenta -NoNewline
            Write-Host $flagDesc -ForegroundColor Gray
        }
    }

    Write-Host "  │" -ForegroundColor DarkMagenta
    Write-Host ("  " + ("─" * 70)) -ForegroundColor DarkMagenta
    Write-Host ""
}

function Write-ObfuscationCard {
    param($Mod)

    Write-Host ("  " + ("─" * 70)) -ForegroundColor DarkYellow
    Write-Host "  │ " -ForegroundColor DarkYellow -NoNewline
    Write-Host " OBFUSCATED " -ForegroundColor Black -BackgroundColor DarkYellow -NoNewline
    Write-Host "  " -NoNewline
    Write-Host $Mod.FileName -ForegroundColor Yellow
    Write-Host ("  │ " + ("─" * 66)) -ForegroundColor DarkYellow

    foreach ($flag in $Mod.Flags) {
        if ($flag -match "^(.+?) — (.+)$") {
            $flagTitle = $matches[1]
            $flagDesc  = $matches[2]
        } else {
            $flagTitle = $flag
            $flagDesc  = ""
        }

        Write-Host "  │" -ForegroundColor DarkYellow
        Write-Host "  │  " -ForegroundColor DarkYellow -NoNewline
        Write-Host "⚑ " -ForegroundColor Yellow -NoNewline
        Write-Host $flagTitle -ForegroundColor White

        if ($flagDesc -ne "") {
            Write-Host "  │    " -ForegroundColor DarkYellow -NoNewline
            Write-Host $flagDesc -ForegroundColor Gray
        }
    }

    Write-Host "  │" -ForegroundColor DarkYellow
    Write-Host ("  " + ("─" * 70)) -ForegroundColor DarkYellow
    Write-Host ""
}

$knownCheatMods  = @()
$verifiedMods    = @()
$unknownMods     = @()
$suspiciousMods  = @()
$bypassMods      = @()
$obfuscatedMods  = @()

try {
    $jarFiles = Get-ChildItem -Path $modsPath -Filter *.jar -ErrorAction Stop
} catch {
    Write-Host "❌ Error accessing directory: $_" -ForegroundColor Red
    Write-Host "Press any key to exit..." -ForegroundColor Gray
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    exit 1
}

if ($jarFiles.Count -eq 0) {
    Write-Host "⚠️  No JAR files found in: $modsPath" -ForegroundColor Yellow
    Write-Host "Press any key to exit..." -ForegroundColor Gray
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    exit 0
}

$fileWord    = if ($jarFiles.Count -eq 1) { "file" } else { "files" }
Write-Host "🔍 Found $($jarFiles.Count) JAR $fileWord to analyze" -ForegroundColor Green
Write-Host

$spinnerFrames = @("⣾","⣽","⣻","⢿","⡿","⣟","⣯","⣷")
$totalFiles    = $jarFiles.Count
$idx           = 0

Write-Host "🔍 Pass 1 — Hash verification (Modrinth + Megabase)..." -ForegroundColor Cyan

foreach ($jar in $jarFiles) {
    $idx++
    $spinner = $spinnerFrames[$idx % $spinnerFrames.Length]
    Write-Host "`r[$spinner] Verifying: $idx/$totalFiles - $($jar.Name)" -ForegroundColor Yellow -NoNewline

    $hash = Get-FileSHA1 -Path $jar.FullName

    if ($hash -and $cheatHashLookup.ContainsKey($hash)) {
        $knownCheatMods += [PSCustomObject]@{
            CheatName = $cheatHashLookup[$hash]
            FileName  = $jar.Name
            FilePath  = $jar.FullName
            Hash      = $hash
        }
        continue
    }

    if ($hash) {
        $modrinthData = Query-Modrinth -Hash $hash
        if ($modrinthData.Slug) {

            $modrinthWhitelistedSlugs = @("viafabricplus", "viafabricversion")
            $isModrinthWhitelisted = $modrinthWhitelistedSlugs -contains $modrinthData.Slug.ToLower()

            $verifiedMods += [PSCustomObject]@{
                ModName             = $modrinthData.Name
                FileName            = $jar.Name
                FilePath            = $jar.FullName
                ModrinthWhitelisted = $isModrinthWhitelisted
            }
            continue
        }
        $megabaseData = Query-Megabase -Hash $hash
        if ($megabaseData.name) {
            $verifiedMods += [PSCustomObject]@{
                ModName             = $megabaseData.Name
                FileName            = $jar.Name
                FilePath            = $jar.FullName
                ModrinthWhitelisted = $false
            }
            continue
        }
    }

    $src = Get-DownloadSource $jar.FullName
    $unknownMods += [PSCustomObject]@{ FileName = $jar.Name; FilePath = $jar.FullName; DownloadSource = $src }
}

Write-Host "`r$(' ' * 100)`r" -NoNewline

$modWord = if ($totalFiles -eq 1) { "mod" } else { "mods" }
Write-Host "🔬 Pass 2 — Deep-scanning all $totalFiles $modWord..." -ForegroundColor Cyan
$idx = 0

foreach ($jar in $jarFiles) {
    $idx++
    $spinner = $spinnerFrames[$idx % $spinnerFrames.Length]
    Write-Host "`r[$spinner] Scanning: $idx/$totalFiles - $($jar.Name)" -ForegroundColor Yellow -NoNewline


    $verifiedEntry = $verifiedMods | Where-Object { $_.FileName -eq $jar.Name } | Select-Object -First 1
    if ($verifiedEntry -and $verifiedEntry.ModrinthWhitelisted -eq $true) {
        continue
    }

    if ($knownCheatMods | Where-Object { $_.FileName -eq $jar.Name }) {
        continue
    }

    $result = Invoke-ModScan -FilePath $jar.FullName

    if ($result.HashMatches.Count -gt 0) {
        foreach ($cheatName in $result.HashMatches.Keys) {
            $knownCheatMods += [PSCustomObject]@{
                CheatName = $cheatName
                FileName  = $jar.Name
                FilePath  = $jar.FullName
                Hash      = ""
            }
        }
        $verifiedMods = @($verifiedMods | Where-Object { $_.FileName -ne $jar.Name })
        $suspiciousMods = @($suspiciousMods | Where-Object { $_.FileName -ne $jar.Name })
        continue
    }

    if ($result.Patterns.Count -gt 0 -or $result.Strings.Count -gt 0 -or $result.Fullwidth.Count -gt 0) {
        $suspiciousMods += [PSCustomObject]@{
            FileName  = $jar.Name
            Patterns  = $result.Patterns
            Strings   = $result.Strings
            Fullwidth = $result.Fullwidth
        }
        $verifiedMods = @($verifiedMods | Where-Object { $_.FileName -ne $jar.Name })
    }
}

Write-Host "`r$(' ' * 100)`r" -NoNewline

Write-Host "🛡️  Pass 3 — Bypass/injection scan on all $totalFiles $modWord..." -ForegroundColor Magenta
$idx = 0

foreach ($jar in $jarFiles) {
    $idx++
    $spinner = $spinnerFrames[$idx % $spinnerFrames.Length]
    Write-Host "`r[$spinner] Bypass scan: $idx/$totalFiles - $($jar.Name)" -ForegroundColor Yellow -NoNewline


    $verifiedEntry = $verifiedMods | Where-Object { $_.FileName -eq $jar.Name } | Select-Object -First 1
    if ($verifiedEntry -and $verifiedEntry.ModrinthWhitelisted -eq $true) {
        continue
    }

    $bypassFlags = Invoke-BypassScan -FilePath $jar.FullName

    if ($bypassFlags.Count -gt 0) {
        $bypassMods += [PSCustomObject]@{
            FileName = $jar.Name
            Flags    = $bypassFlags
        }
        $verifiedMods = @($verifiedMods | Where-Object { $_.FileName -ne $jar.Name })
        $unknownMods = @($unknownMods | Where-Object { $_.FileName -ne $jar.Name })
    }
}

Write-Host "`r$(' ' * 100)`r" -NoNewline

Write-Host "🔎 Pass 4 — Obfuscation analysis on all $totalFiles $modWord..." -ForegroundColor DarkCyan
$idx = 0

foreach ($jar in $jarFiles) {
    $idx++
    $spinner = $spinnerFrames[$idx % $spinnerFrames.Length]
    Write-Host "`r[$spinner] Obf scan: $idx/$totalFiles - $($jar.Name)" -ForegroundColor Yellow -NoNewline

    $obfFlags = Invoke-ObfuscationScan -FilePath $jar.FullName

    if ($obfFlags.Count -gt 0) {
        $alreadyFlagged = ($suspiciousMods | Where-Object { $_.FileName -eq $jar.Name }).Count -gt 0 -or
                          ($bypassMods     | Where-Object { $_.FileName -eq $jar.Name }).Count -gt 0
        if (-not $alreadyFlagged) {
            $obfuscatedMods += [PSCustomObject]@{
                FileName = $jar.Name
                Flags    = $obfFlags
            }
            $verifiedMods = @($verifiedMods | Where-Object { $_.FileName -ne $jar.Name })
        }
    }
}

Write-Host "`r$(' ' * 100)`r" -NoNewline

$jvmFlags = @()
Write-Host "⚡ Pass 5 — Scanning JVM for agents and injections..." -ForegroundColor DarkYellow
$jvmFlags = Invoke-JvmScan
if ($jvmFlags.Count -gt 0) {
    Write-Host "   ⚠️  JVM issues found!" -ForegroundColor Yellow
} else {
    Write-Host "   ✓  JVM looks clean" -ForegroundColor DarkGray
}

Write-Host "`r$(' ' * 100)`r" -NoNewline

if ($verifiedMods.Count -gt 0) {
    Write-SectionHeader -Title "VERIFIED MODS" -Count $verifiedMods.Count -DotColor Green -CountColor Green
    Write-Rule "─" 76 DarkGray
    foreach ($mod in $verifiedMods) {
        Write-Host "  ✓ " -ForegroundColor Green -NoNewline
        Write-Host "$($mod.ModName)" -ForegroundColor White -NoNewline
        Write-Host " → " -ForegroundColor Gray -NoNewline
        Write-Host "$($mod.FileName)" -ForegroundColor DarkGray
    }
    Write-Host ""
}

if ($unknownMods.Count -gt 0) {
    Write-SectionHeader -Title "UNKNOWN MODS" -Count $unknownMods.Count -DotColor Yellow -CountColor Yellow
    Write-Rule "─" 76 DarkGray
    foreach ($mod in $unknownMods) {
        $name = $mod.FileName
        if ($name.Length -gt 50) { $name = $name.Substring(0,47) + "..." }
        $topLine    = "  ╔═ ? " + $name + " " + ("═" * (65 - $name.Length)) + "╗"
        $sourceText = if ($mod.DownloadSource) { "Source: $($mod.DownloadSource)" } else { "Source: ?" }
        $bottomLine = "  ╚═ " + $sourceText + " " + ("═" * (67 - $sourceText.Length)) + "╝"
        Write-Host $topLine    -ForegroundColor Yellow
        Write-Host $bottomLine -ForegroundColor Yellow
        Write-Host ""
    }
}

if ($suspiciousMods.Count -gt 0) {
    Write-SectionHeader -Title "SUSPICIOUS MODS" -Count $suspiciousMods.Count -DotColor Red -CountColor Red
    Write-Rule "─" 76 DarkGray
    Write-Host ""
    foreach ($mod in $suspiciousMods) {
        Write-SuspiciousCard -Mod $mod
    }
}

if ($bypassMods.Count -gt 0) {
    Write-SectionHeader -Title "BYPASS / INJECTION DETECTED" -Count $bypassMods.Count -DotColor Magenta -CountColor Magenta
    Write-Rule "─" 76 DarkGray
    Write-Host ""
    foreach ($mod in $bypassMods) {
        Write-InjectionCard -Mod $mod
    }
}

if ($obfuscatedMods.Count -gt 0) {
    Write-SectionHeader -Title "OBFUSCATED MODS" -Count $obfuscatedMods.Count -DotColor DarkYellow -CountColor Yellow
    Write-Rule "─" 76 DarkGray
    Write-Host ""
    foreach ($mod in $obfuscatedMods) {
        Write-ObfuscationCard -Mod $mod
    }
}

if ($jvmFlags.Count -gt 0) {
    Write-SectionHeader -Title "JVM / RUNTIME INJECTION" -Count $jvmFlags.Count -DotColor Yellow -CountColor Yellow
    Write-Rule "─" 76 DarkGray
    Write-Host ""
    Write-Host ("  " + ("─" * 70)) -ForegroundColor DarkYellow
    Write-Host "  │ " -ForegroundColor DarkYellow -NoNewline
    Write-Host " JVM " -ForegroundColor Black -BackgroundColor Yellow -NoNewline
    Write-Host "  javaw / java process" -ForegroundColor Yellow
    Write-Host ("  │ " + ("─" * 66)) -ForegroundColor DarkYellow
    foreach ($flag in $jvmFlags) {
        $ft = $flag; $fd = ""; $fpath = ""
        if ($flag -match "^(.+?) — (.+) \(path: (.+)\)$") {
            $ft = $matches[1]; $fd = $matches[2]; $fpath = $matches[3]
        } elseif ($flag -match "^(.+?) — (.+)$") {
            $ft = $matches[1]; $fd = $matches[2]
        }
        Write-Host "  │" -ForegroundColor DarkYellow
        Write-Host "  │  " -ForegroundColor DarkYellow -NoNewline
        Write-Host "◉ " -ForegroundColor Yellow -NoNewline
        Write-Host $ft -ForegroundColor White
        if ($fd -ne "") {
            Write-Host "  │    " -ForegroundColor DarkYellow -NoNewline
            Write-Host $fd -ForegroundColor Gray
        }
        if ($fpath -ne "") {
            $display = if ($fpath.Length -gt 60) { "..." + $fpath.Substring($fpath.Length - 57) } else { $fpath }
            Write-Host "  │    " -ForegroundColor DarkYellow -NoNewline
            Write-Host $display -ForegroundColor DarkGray
        }
    }
    Write-Host "  │" -ForegroundColor DarkYellow
    Write-Host ("  " + ("─" * 70)) -ForegroundColor DarkYellow
    Write-Host ""
}

if ($knownCheatMods.Count -gt 0) {
    Write-SectionHeader -Title "KNOWN CHEAT (HASH MATCH)" -Count $knownCheatMods.Count -DotColor Red -CountColor Red
    Write-Rule "─" 76 DarkGray
    foreach ($mod in $knownCheatMods) {
        Write-Host "  ⚠  " -ForegroundColor Red -NoNewline
        Write-Host "$($mod.CheatName)" -ForegroundColor White -NoNewline
        Write-Host " → " -ForegroundColor Gray -NoNewline
        Write-Host "$($mod.FileName)" -ForegroundColor DarkGray
    }
    Write-Host ""
}

Write-Host "📊 SUMMARY" -ForegroundColor Cyan
Write-Rule "━" 76 Blue
Write-Host "  Total files scanned: " -ForegroundColor Gray -NoNewline; Write-Host "$totalFiles"                   -ForegroundColor White
Write-Host "  Known cheat hashes:  " -ForegroundColor Gray -NoNewline; Write-Host "$($knownCheatMods.Count)"      -ForegroundColor Red
Write-Host "  Verified mods:       " -ForegroundColor Gray -NoNewline; Write-Host "$($verifiedMods.Count)"        -ForegroundColor Green
Write-Host "  Unknown mods:        " -ForegroundColor Gray -NoNewline; Write-Host "$($unknownMods.Count)"         -ForegroundColor Yellow
Write-Host "  Suspicious mods:     " -ForegroundColor Gray -NoNewline; Write-Host "$($suspiciousMods.Count)"      -ForegroundColor Red
Write-Host "  Bypass/Injected:     " -ForegroundColor Gray -NoNewline; Write-Host "$($bypassMods.Count)"          -ForegroundColor Magenta
Write-Host "  Obfuscated mods:     " -ForegroundColor Gray -NoNewline; Write-Host "$($obfuscatedMods.Count)"      -ForegroundColor Yellow
Write-Host "  JVM issues:          " -ForegroundColor Gray -NoNewline; Write-Host "$($jvmFlags.Count)"            -ForegroundColor Yellow
Write-Host
Write-Rule "━" 76 Blue
Write-Host ""
Write-Host "  ✨ Analysis complete! Thanks for using Bylxas Mod Analyzer✨ " -ForegroundColor Cyan
Write-Host ""
Write-Host "  👤 Created by: " -ForegroundColor White -NoNewline
Write-Host "🌟 " -ForegroundColor Cyan -NoNewline
Write-Host "Bylxas" -ForegroundColor Cyan
Write-Host "  📱 My Socials: " -ForegroundColor White -NoNewline
Write-Host "💬 " -ForegroundColor Blue -NoNewline
Write-Host "Discord  : " -ForegroundColor Blue -NoNewline
Write-Host "Bylxas187" -ForegroundColor Blue
Write-Host "                 " -NoNewline
Write-Host "🔗 " -ForegroundColor DarkGray -NoNewline
Write-Host "GitHub   : " -ForegroundColor DarkGray -NoNewline
Write-Host "https://github.com/bylxas" -ForegroundColor DarkGray
Write-Host "                 " -NoNewline
Write-Host ""
Write-Rule "━" 76 Blue
Write-Host ""
Write-Host "Press any key to exit..." -ForegroundColor DarkGray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
