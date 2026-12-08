#Requires AutoHotkey v2.0+
#SingleInstance Force

#include Lib\OCR.ahk
#include Lib\ScreenGrab.ahk
#include Lib\RobuxPrompt.ahk
#include Lib\RobloxLogs.ahk
#include Lib\DisconnectDialog.ahk
#include Lib\TitleMatch.ahk
#include Lib\HotbarSlot.ahk
#include Lib\MenuCross.ahk
#include Lib\AbilityTimer.ahk

CoordMode("Mouse", "Screen")
CoordMode("Pixel", "Screen")
CoordMode("ToolTip", "Screen")
SendMode("Event")
SetMouseDelay(2)

global AppVersion := "5.0"
global IniPath := A_ScriptDir "\config.ini"
global IsRunning := false
global IsExecutingShop := false
global ManualAction := false

global ShopMode := "Boosts"
global ServerClockOffset := 7
global LastBoostCycle := -1
global LastSeleneCycle := -1
global SeleneDurationMinutes := 5
global SeleneClockOffsetSeconds := 0
global SeleneBuyAtSeconds := [30, 150]
global SeleneActive := false

global ClicksPerButton := 3
global ClickIntervalMs := 700
global ShopOpenDelay := 4000
global ScrollSettleMs := 450

global EnableAutoRebirth := 1
global RebirthIntervalMinutes := 60
global LastRebirthTick := A_TickCount
global RebirthNeed := ""
global RebirthNeedTries := 0
global RebirthRefused := false
global RebirthTryTick := 0
global RebirthCash := ""
global RebirthCashMisses := 0

global AutoSwitchDesktop := 0
global DesktopStepsRight := 2
global DesktopSwitchDelayMs := 350

global WaterRatioX := 0.324
global WaterRatioY := 0.556
global AntiAfkInterval := 180
global LastAntiAfkTick := A_TickCount
global EnableSoundBeep := 0

global EnableRodAbility := 1
global RodAbilityKey := "v"
global RodAbilityCooldownSeconds := 481
global RodAbilityReadyTick := A_TickCount
global AbilityDueTick := 0
global AbilitySyncTick := -60000

global EnableAutoFishWatchdog := 1
global AutoFishCheckSeconds := 5
global AutoFishColorTolerance := 60
global AutoFishOffCount := 0
global AutoFishHiddenCount := 0
global AutoFishRestarts := 0
global LastAutoFishTick := 0

global EnableHallowsEve := 1
global EventCharSlot := 2
global NormalCharSlot := 0
global CheckIntervalSeconds := 4
global EventRatioX := 0.35
global EventRatioY := 0.04
global EventRatioW := 0.30
global EventRatioH := 0.12
global IsHallowsEveActive := false
global EventCharOut := false
global HotbarSeen := false
global HotbarPricesSeen := false
global HallowsEndTick := 0
global HallowsEveMissCount := 0
global HallowsAwayUntil := 0
global BannerCache := {print: "", det: "", tick: 0}
global OcrRuns := 0
global OcrSkips := 0

global RobuxGuardEnabled := 1
global RobuxGuardTripped := false
global RobuxPromptClosed := false
global LastRobuxScanTick := 0
global ActionStartTick := 0
global MenuCrossKnown := 0
global LastCross := ""
global ShopFailStreak := 0

global EnableAutoRejoin := 1
global RejoinActive := false
global RejoinTimes := []
global LastConnectionCheckTick := 0
global LastDialogCheckTick := 0
global DisconnectSeen := 0
global OtherEvent := ""
global OtherEventTick := 0
global EventSeenTick := Map()
global EnableEventCaptures := 1
global LastCaptureTick := 0
global LastTitleScore := ""
global DiscordWebhook := ""
global NotifyRequests := []
global LastErrorNotifyTick := 0
global EnableUpdateCheck := 1
global LastUpdateCheckTick := 0
global OfferedVersion := ""
global DefaultPlaceId := "74729868188364"
global LogWatch := RobloxLogWatcher()
global LastOcrCheckTick := 0

global WizardRunning := false
global WizardActive := false
global WizardKey := ""
global WizardPrompt := ""
global WizardTicks := 0
global WizardScrollEnabled := false
global SetupGui := ""
global OptionsGui := ""
global DisclaimerText := "FAA Macro is a free, unofficial, fan-made tool, provided as is, without any warranty.`n`n"
    . "It clicks and buys in the game for you. A game update, lag, a changed shop layout or a bug can make it click the wrong button, buy the wrong item, spend your in-game currency or open a Robux purchase window.`n`n"
    . "By using the widget and the macro, you accept to do so at your own risk. The developer is not responsible for any unwanted purchase, any loss of items or currency, or any action taken against your account."

global DefaultPoints := Map(
    "Boost.Cash1", "0,0.2744,0.4653", "Boost.Cash2", "0,0.4541,0.4653", "Boost.Cash3", "0,0.6328,0.4653",
    "Boost.Gems1", "2,0.2744,0.4730", "Boost.Gems2", "2,0.4541,0.4730", "Boost.Gems3", "2,0.6328,0.4730",
    "Boost.Mutation", "4,0.2744,0.4960", "Boost.FastCatch", "4,0.4541,0.4960", "Boost.Luck", "4,0.6328,0.4960",
    "Boost.Close", "0,0.7871,0.2049",
    "Selene.Luck3", "0,0.274,0.470", "Selene.Heavens", "2,0.450,0.448",
    "Selene.Luck2", "2,0.635,0.448", "Selene.Food1", "2,0.450,0.680",
    "Selene.Close", "0,0.788,0.190",
    "Rebirth.Open", "0,0.034,0.408", "Rebirth.Confirm", "0,0.356,0.725", "Rebirth.Close", "0,0.754,0.174"
)

global BoostItems := [
    ShopItem("Boost.Cash1", "Cash Potion Lvl 1", "Potions_Row1", "Buy_Cash_Lvl1"),
    ShopItem("Boost.Cash2", "Cash Potion Lvl 2", "Potions_Row1", "Buy_Cash_Lvl2"),
    ShopItem("Boost.Cash3", "Cash Potion Lvl 3", "Potions_Row1", "Buy_Cash_Lvl3"),
    ShopItem("Boost.Gems1", "Gems Potion Lvl 1", "Potions_Row2", "Buy_Gems_Lvl1"),
    ShopItem("Boost.Gems2", "Gems Potion Lvl 2", "Potions_Row2", "Buy_Gems_Lvl2"),
    ShopItem("Boost.Gems3", "Gems Potion Lvl 3", "Potions_Row2", "Buy_Gems_Lvl3"),
    ShopItem("Boost.Mutation", "Mutation Potion", "Potions_Row3", "Buy_Mutation_Lvl1"),
    ShopItem("Boost.FastCatch", "Fast Catch Potion", "Potions_Row3", "Buy_FastCatch_Lvl1"),
    ShopItem("Boost.Luck", "Luck Potion Lvl 1", "Potions_Row3", "Buy_Luck_Lvl1")
]

global SeleneSlots := Map("Selene.Luck3", 1, "Selene.Heavens", 5, "Selene.Luck2", 6, "Selene.Food1", 8)

global SeleneItems := [
    ShopItem("Selene.Luck3", "Luck Potion Lvl 3", "Selene_Potions", "Buy_Luck_Lvl3", true),
    ShopItem("Selene.Heavens", "Heaven's Collide Potion", "Selene_Potions", "Buy_HeavensCollide", true),
    ShopItem("Selene.Luck2", "Luck Potion Lvl 2", "Selene_Potions", "Buy_Luck_Lvl2", true),
    ShopItem("Selene.Food1", "Food Potion Lvl 1", "Selene_Potions", "Buy_Food_Lvl1", true)
]

global UpdateRepo := "Kitsoune/kitsfaa-widget"
global UpdateRequest := ""
global ThemeId := "nino"
global Themes := Map(
    "nino", {name: "Nino Nakano", colors: Map()},
    "celestia", {name: "Celestia Ludenberg", colors: Map(
        "F7D4E8", "FFFFFF", "A88BB5", "8E8282", "C9A0C9", "C8BEBE", "BFAACF", "D9CFCF",
        "7EE8C8", "F2F2F2", "F49AC1", "FF4545", "C9A0FF", "B39A9A", "FFD166", "E3B65C",
        "FF9D00", "FF4545", "C490C4", "9A8C8C", "6E5A7A", "5C4E4E", "8C7799", "7D6E6E",
        "160F1E", "120A0B", "2A1D36", "2A1415", "B0569A", "BA0000", "F2E6F7", "F2EAEA")},
    "kaneki", {name: "Tokyo Ghoul · Kaneki", colors: Map(
        "F7D4E8", "FFFEFE", "A88BB5", "B4B4B4", "C9A0C9", "BDBDBD", "BFAACF", "D4D4D4",
        "7EE8C8", "FFFEFE", "F49AC1", "FC2A2A", "C9A0FF", "A6A6A6", "FFD166", "FF7070",
        "FF9D00", "FC2A2A", "C490C4", "8C8C8C", "6E5A7A", "4D4D4D", "8C7799", "707070",
        "160F1E", "0C0C0C", "2A1D36", "1C1C1C", "B0569A", "C80000", "F2E6F7", "F0F0F0")},
    "grandline", {name: "Grand Line (One Piece)", colors: Map(
        "F7D4E8", "FFF2D6", "A88BB5", "A9C2D2", "C9A0C9", "C9D8E0", "BFAACF", "D6E4EC",
        "7EE8C8", "7FE3FF", "F49AC1", "FFD36B", "C9A0FF", "9FC4DB", "FFD166", "FFD36B",
        "FF9D00", "FF6B4A", "C490C4", "9FB0BE", "6E5A7A", "4E6274", "8C7799", "8FA6B6",
        "160F1E", "0B1828", "2A1D36", "14304A", "B0569A", "C2362E", "F2E6F7", "EEF6FA")},
    "kessoku", {name: "Kessoku Band (Bocchi the Rock!)", colors: Map(
        "F7D4E8", "FFE3F0", "A88BB5", "C9AFC3", "C9A0C9", "E8BCD4", "BFAACF", "EAD7E4",
        "7EE8C8", "7FD3FF", "F49AC1", "FF7EB6", "C9A0FF", "B5A6D6", "FFD166", "FFD45A",
        "FF9D00", "FF5A5A", "C490C4", "B99AB0", "6E5A7A", "5E4A5A", "8C7799", "A08A9A",
        "160F1E", "161018", "2A1D36", "2E1D2C", "B0569A", "E2468A", "F2E6F7", "FBEFF6")},
    "unit01", {name: "Unit-01 (Evangelion)", colors: Map(
        "F7D4E8", "E8FFD8", "A88BB5", "AE9CCB", "C9A0C9", "C6B3E6", "BFAACF", "D9CDEE",
        "7EE8C8", "9CFF5C", "F49AC1", "FF9A3C", "C9A0FF", "B49CE0", "FFD166", "C8FF6A",
        "FF9D00", "FF5C3A", "C490C4", "A691C8", "6E5A7A", "4E3E66", "8C7799", "8A7CAA",
        "160F1E", "120A1E", "2A1D36", "26173E", "B0569A", "7A3DC0", "F2E6F7", "F0ECFA")},
    "leaf", {name: "Hidden Leaf (Naruto)", colors: Map("F7D4E8", "FFE4D7", "A88BB5", "CBA393", "C9A0C9", "FFC3A4", "BFAACF", "FFDAC6", "7EE8C8", "FE7A35", "F49AC1", "E9DC3F", "C9A0FF", "BFB866", "FFD166", "5AB45A", "FF9D00", "FF5C46", "C490C4", "BF846A", "6E5A7A", "66493D", "8C7799", "B48674", "160F1E", "060810", "2A1D36", "191B24", "B0569A", "FE7A35", "F2E6F7", "FFEFE7")},
    "waterbreath", {name: "Water Breathing (Demon Slayer)", colors: Map("F7D4E8", "DAEFE4", "A88BB5", "94B4A7", "C9A0C9", "ACDBC2", "BFAACF", "CBE9D9", "7EE8C8", "46B077", "F49AC1", "BA8CE2", "C9A0FF", "A58CC0", "FFD166", "4AA0D0", "FF9D00", "FF5C46", "C490C4", "6C9C88", "6E5A7A", "3E554C", "8C7799", "74998B", "160F1E", "0A0A0A", "2A1D36", "1D1D1D", "B0569A", "863841", "F2E6F7", "E9F6EF")},
    "cursed", {name: "Cursed Energy (Jujutsu Kaisen)", colors: Map("F7D4E8", "DEEBF5", "A88BB5", "9AADC1", "C9A0C9", "B6D2E9", "BFAACF", "D1E3F2", "7EE8C8", "5C9ACF", "F49AC1", "D79AA9", "C9A0FF", "B594A0", "FFD166", "CE5268", "FF9D00", "FF5C46", "C490C4", "7692B0", "6E5A7A", "42505F", "8C7799", "7B91AA", "160F1E", "050812", "2A1D36", "171B26", "B0569A", "1B3E90", "F2E6F7", "EBF3F9")},
    "walls", {name: "The Walls (Attack on Titan)", colors: Map("F7D4E8", "F6F3EF", "A88BB5", "BEBAB7", "C9A0C9", "EBE4DB", "BFAACF", "F2EEE8", "7EE8C8", "D2C4AE", "F49AC1", "FFECCF", "C9A0FF", "CBC1B5", "FFD166", "748370", "FF9D00", "FF5C46", "C490C4", "ACA5A1", "6E5A7A", "5C5958", "8C7799", "A4A09E", "160F1E", "0D0B0A", "2A1D36", "211F1D", "B0569A", "294023", "F2E6F7", "FAF8F5")},
    "moonprism", {name: "Moon Prism (Sailor Moon)", colors: Map("F7D4E8", "FFE6EC", "A88BB5", "CBA5B3", "C9A0C9", "FFC6D4", "BFAACF", "FFDBE4", "7EE8C8", "FF80A0", "F49AC1", "FFF666", "C9A0FF", "CBC67C", "FFD166", "858AFF", "FF9D00", "FF5C46", "C490C4", "C0879A", "6E5A7A", "664A55", "8C7799", "B4889A", "160F1E", "080815", "2A1D36", "1B1B2A", "B0569A", "FF2E51", "F2E6F7", "FFF0F4")},
    "saiyan", {name: "Saiyan Aura (Dragon Ball)", colors: Map("F7D4E8", "FFF7CC", "A88BB5", "CBBF83", "C9A0C9", "FFED8C", "BFAACF", "FFF4B8", "7EE8C8", "FFD700", "F49AC1", "F68F1E", "C9A0FF", "C68E54", "FFD166", "41A0E8", "FF9D00", "FF5C46", "C490C4", "C0AE52", "6E5A7A", "665E32", "8C7799", "B4A662", "160F1E", "0B0806", "2A1D36", "1F1B19", "B0569A", "F68F1E", "F2E6F7", "FFFAE0")},
    "chainsaw", {name: "Chainsaw (Chainsaw Man)", colors: Map("F7D4E8", "FCFBF7", "A88BB5", "C6C5C4", "C9A0C9", "F8F6ED", "BFAACF", "FBF9F4", "7EE8C8", "EFEAD7", "F49AC1", "C45659", "C9A0FF", "AB6E74", "FFD166", "87867C", "FF9D00", "FFB43C", "C490C4", "B9B6B3", "6E5A7A", "636261", "8C7799", "AFADAD", "160F1E", "0B0A0A", "2A1D36", "1F1D1D", "B0569A", "B52C2F", "F2E6F7", "FDFCFA")},
    "deathnote", {name: "Shinigami Notebook (Death Note)", colors: Map("F7D4E8", "FFFAEB", "A88BB5", "CBC3B1", "C9A0C9", "FFF3D1", "BFAACF", "FFF8E2", "7EE8C8", "FFE599", "F49AC1", "D63333", "C9A0FF", "B55B60", "FFD166", "BA8650", "FF9D00", "FFB43C", "C490C4", "C0B497", "6E5A7A", "666153", "8C7799", "B4AB97", "160F1E", "030305", "2A1D36", "161617", "B0569A", "CC0000", "F2E6F7", "FFFCF3")},
    "frieren", {name: "Mage's Journey (Frieren)", colors: Map("F7D4E8", "EDF4F6", "A88BB5", "B1BAC3", "C9A0C9", "D7E6EC", "BFAACF", "E6EFF3", "7EE8C8", "A6C7D4", "F49AC1", "D5CEE4", "C9A0FF", "B4B0C1", "FFD166", "BE6F5D", "FF9D00", "FF5C46", "C490C4", "98A7B2", "6E5A7A", "535A60", "8C7799", "95A1AC", "160F1E", "0A0A10", "2A1D36", "1D1D24", "B0569A", "794B82", "F2E6F7", "F4F8FA")},
    "volley", {name: "Crows on Court (Haikyuu!!)", colors: Map("F7D4E8", "FCE7D8", "A88BB5", "C6A796", "C9A0C9", "F8C9A8", "BFAACF", "FBDDC9", "7EE8C8", "EF863D", "F49AC1", "F3F0EE", "C9A0FF", "C5C3C6", "FFD166", "FFD232", "FF9D00", "FF5C46", "C490C4", "B9896E", "6E5A7A", "634C3F", "8C7799", "AF8A77", "160F1E", "0B0B0E", "2A1D36", "1F1F23", "B0569A", "EF863D", "F2E6F7", "FDF0E8")},
    "spyfamily", {name: "Secret Family (Spy x Family)", colors: Map("F7D4E8", "E8EEEB", "A88BB5", "A9B1B2", "C9A0C9", "CCD8D2", "BFAACF", "DFE7E3", "7EE8C8", "8DA99B", "F49AC1", "FAB3AD", "C9A0FF", "C8A1A3", "FFD166", "F0C850", "FF9D00", "FF5C46", "C490C4", "8C9998", "6E5A7A", "4D5354", "8C7799", "8C9698", "160F1E", "080A0A", "2A1D36", "1B1D1D", "B0569A", "57675C", "F2E6F7", "F1F5F3")},
    "comet", {name: "Twilight Comet (Your Name)", colors: Map("F7D4E8", "FAE5EF", "A88BB5", "C4A5B7", "C9A0C9", "F4C5DB", "BFAACF", "F8DBE8", "7EE8C8", "E77FAE", "F49AC1", "AEC0F8", "C9A0FF", "9FA9CC", "FFD166", "FFD278", "FF9D00", "FF5C46", "C490C4", "B586A1", "6E5A7A", "614A58", "8C7799", "AC879E", "160F1E", "080A13", "2A1D36", "1B1D28", "B0569A", "E77FAE", "F2E6F7", "FCF0F5")}
)

RotateLog()
OnError(LogUnexpectedError)
try TitleMatch.Load(A_ScriptDir "\assets\hallows_title.png")
LoadConfig()

global WidgetGui := Gui("-Caption +AlwaysOnTop +ToolWindow -DPIScale", "Fish an Anime RNG · KITS Progress Inc.")
WidgetGui.BackColor := "0x010101"
WidgetGui.MarginX := 0
WidgetGui.MarginY := 0

if FileExist(ThemeImage())
    WidgetGui.Add("Picture", "x0 y0 w452 h326", ThemeImage())

AddText("x106 y21 w196 h20 Center", "FISH AN ANIME RNG", "F7D4E8", "s10 bold")
AddText("x126 y41 w200 h14 Center", "KITS Progress Inc. · v" AppVersion, "A88BB5", "s7")
AddText("x304 y21 w18 h20 Center", "ⓘ", "C9A0C9", "s9 bold").OnEvent("Click", (*) => ShowInfo())
AddText("x322 y21 w20 h20 Center", "✕", "C9A0C9", "s9 bold").OnEvent("Click", (*) => ExitApp())

for rowIndex, rowLabel in ["BOOST SHOP", "SELENE", "ROD ABILITY", "HALLOWS EVE", "AUTO FISH"]
    AddText("x100 y" (RowY(rowIndex - 1) + 4) " w110 h16", rowLabel, "BFAACF", "s8 bold")

global TxtShopTimer := AddRowValue(0, "05:00", "7EE8C8")
global TxtSeleneTimer := AddRowValue(1, "AWAY · 30:00", "C9A0FF")
global TxtRodAbilityTimer := AddRowValue(2, FormatMMSS(RodAbilityCooldownSeconds), "FFD166")
global TxtHallowsEveStatus := AddRowValue(3, "● INACTIVE", "BFAACF", "s8 bold", "Segoe UI")
global TxtAutoFish := AddRowValue(4, "-", "BFAACF", "s8 bold", "Segoe UI")
TxtRodAbilityTimer.OnEvent("Click", (*) => ManualTriggerRodAbility())
TxtHallowsEveStatus.OnEvent("Click", (*) => ManualOcrCheck())

global TxtStatus := AddText("x82 y204 w288 h18 Center", "● PAUSED", "C490C4", "s9 bold")
TxtStatus.OnEvent("Click", (*) => ShowDiagnostics())
global BtnToggle := AddText("x82 y226 w288 h32 Center 0x200", "▶  START", "FFFFFF", "s11 bold")
BtnToggle.OnEvent("Click", (*) => ToggleMacroState())

global BtnModeBoost := AddText("x82 y266 w90 h24 Center 0x200", "BOOST", "7EE8C8", "s8 bold")
global BtnModeSelene := AddText("x172 y266 w90 h24 Center 0x200", "SELENE", "6E5A7A", "s8 bold")
BtnModeBoost.OnEvent("Click", (*) => SetShopMode("Boosts"))
BtnModeSelene.OnEvent("Click", (*) => SetShopMode("Selene"))

AddText("x270 y266 w100 h24 Center 0x200", "⚙  SETUP", "F7D4E8", "s8 bold").OnEvent("Click", (*) => ShowSetupMenu())
AddText("x82 y296 w288 h14 Center", "F1 Start · F4 Setup · F5 Shop · F9 Rebirth · F2 Quit", "8C7799", "s7")

SetShopMode(ShopMode, false)
RefreshAutoFishText()

OnMessage(0x0201, WM_LBUTTONDOWN)
OnExit(SaveWidgetPos)

WinSetTransColor("010101", WidgetGui)
WidgetGui.Show(InitialWidgetPos() " w452 h326 NoActivate")
RedrawWidget()
SetTimer(RedrawWidget, -1500)

if !IniInt("Widget", "DisclaimerAccepted", 0) {
    if (MsgBox(DisclaimerText "`n`nDo you accept these terms?", "FAA Macro · Disclaimer", "YesNo Icon! 0x40000") != "Yes")
        ExitApp()
    IniWrite(1, IniPath, "Widget", "DisclaimerAccepted")
}

Log("FAA Macro v" AppVersion " started · theme " ThemeId " · Robux guard " (RobuxGuardEnabled ? "on" : "off") " · auto rejoin " (EnableAutoRejoin ? "on" : "off"))
SetTimer(TimerSecondTick, 1000)
if EnableUpdateCheck {
    LastUpdateCheckTick := A_TickCount
    SetTimer(CheckForUpdate, -3000)
}

if (IniRead(IniPath, "Routine", "SetupShown", "0") = "0") {
    IniWrite(1, IniPath, "Routine", "SetupShown")
    SetTimer(() => ShowSetupMenu(true), -700)
}

ShopItem(id, label, section, key, guard := false) => {id: id, label: label, section: section, key: key, buy: 1, guard: guard}

RowY(i) => 72 + 26 * i

AddText(opts, text, color, font := "s8 bold", face := "Segoe UI") {
    ctrl := WidgetGui.Add("Text", opts " BackgroundTrans c" Tc(color), text)
    ctrl.SetFont(font, face)
    return ctrl
}

RedrawWidget() => DllCall("RedrawWindow", "Ptr", WidgetGui.Hwnd, "Ptr", 0, "Ptr", 0, "UInt", 0x181)

AddRowValue(row, text, color, font := "s9 bold", face := "Consolas") => AddText("x206 y" (RowY(row) + 3) " w156 h17 Right", text, color, font, face)

FormatMMSS(sec) => Format("{:02d}:{:02d}", sec // 60, Mod(sec, 60))

SetFontColor(ctrl, color, weight := "bold") => ctrl.SetFont("c" Tc(color) " " weight)

Tc(color) => Themes[ThemeId].colors.Has(color) ? Themes[ThemeId].colors[color] : color

ShowInfo() => MsgBox("FAA Macro v" AppVersion " · KITS Progress Inc.`nTheme: " Themes[ThemeId].name "`n`n" DisclaimerText, "FAA Macro · Info", "Iconi 0x40000")

ThemeImage() => A_ScriptDir "\assets\themes\" ThemeId "\widget_full.bmp"

ShowThemeMenu() {
    m := Menu()
    for id, theme in Themes {
        m.Add(theme.name, ApplyTheme.Bind(id))
        if (id = ThemeId)
            m.Check(theme.name)
    }
    m.Show()
}

ApplyTheme(id, *) {
    if (id = ThemeId || IsExecutingShop)
        return
    IniWrite(id, IniPath, "Widget", "Theme")
    Reload()
}

CheckForUpdate() {
    global UpdateRequest
    try {
        UpdateRequest := ComObject("WinHttp.WinHttpRequest.5.1")
        UpdateRequest.Open("GET", "https://api.github.com/repos/" UpdateRepo "/releases/latest", true)
        UpdateRequest.SetRequestHeader("User-Agent", "FAA-Macro")
        UpdateRequest.Send()
        SetTimer(PollUpdateCheck, 500)
    }
}

PollUpdateCheck() {
    static waited := 0
    try done := UpdateRequest.WaitForResponse(0)
    catch {
        SetTimer(PollUpdateCheck, 0)
        return
    }
    if !done {
        if ((waited += 500) >= 15000)
            SetTimer(PollUpdateCheck, 0)
        return
    }
    SetTimer(PollUpdateCheck, 0)
    try {
        if (UpdateRequest.Status != 200)
            return
        body := UpdateRequest.ResponseText
    } catch
        return
    if (RegExMatch(body, '"tag_name"\s*:\s*"v?([\d.]+)"', &m) && IsNewerVersion(m[1], AppVersion))
        OfferUpdate(m[1], body)
}

IsNewerVersion(remote, current) {
    r := StrSplit(remote, "."), c := StrSplit(current, ".")
    Loop Max(r.Length, c.Length) {
        a := A_Index <= r.Length && IsInteger(r[A_Index]) ? Integer(r[A_Index]) : 0
        b := A_Index <= c.Length && IsInteger(c[A_Index]) ? Integer(c[A_Index]) : 0
        if (a != b)
            return a > b
    }
    return false
}

OfferUpdate(version, body) {
    global OfferedVersion
    if (version = OfferedVersion)
        return
    OfferedVersion := version
    Log("Update available: v" version)
    intro := "FAA Macro v" version " is available (you have v" AppVersion ").`n`n"
    if DirExist(A_ScriptDir "\.git") {
        if (MsgBox(intro "This folder is a git clone, so it is not replaced. Open the release page?", "FAA Update", "YesNo Iconi") = "Yes")
            Run("https://github.com/" UpdateRepo "/releases/latest")
        return
    }
    if (MsgBox(intro "Download and install it now?`nYour config.ini and recorded routine are kept, then the macro restarts.", "FAA Update", "YesNo Iconi") != "Yes")
        return
    url := RegExMatch(body, '"browser_download_url"\s*:\s*"([^"]+\.zip)"', &z) ? z[1] : "https://github.com/" UpdateRepo "/raw/v" version "/releases/FAA-Macro-v" version ".zip"
    InstallUpdate(version, url)
}

InstallUpdate(version, url) {
    work := A_Temp "\faa-update"
    try {
        if DirExist(work)
            DirDelete(work, true)
        DirCreate(work)
        Download(url, work "\update.zip")
        RunWait("powershell -NoProfile -Command `"Expand-Archive -LiteralPath '" work "\update.zip' -DestinationPath '" work "\files' -Force`"", , "Hide")
        src := work "\files"
        Loop Files src "\*", "D"
            if FileExist(A_LoopFileFullPath "\FAA_Macro.ahk")
                src := A_LoopFileFullPath
        if !FileExist(src "\FAA_Macro.ahk")
            throw Error("FAA_Macro.ahk is missing from the downloaded zip")
        DirCopy(src, A_ScriptDir, 1)
    } catch as e {
        Log("Update failed: " e.Message)
        MsgBox("The update could not be installed:`n" e.Message "`n`nThe release page opens so you can download it by hand.", "FAA Update", "Icon!")
        Run("https://github.com/" UpdateRepo "/releases/latest")
        return
    }
    Log("Updated to v" version)
    Reload()
}

SetStatus(text, color) {
    TxtStatus.Text := text
    SetFontColor(TxtStatus, color)
}

InitialWidgetPos() {
    x := ParseIniInt(IniRead(IniPath, "Widget", "PosX", ""), A_ScreenWidth - 462)
    y := ParseIniInt(IniRead(IniPath, "Widget", "PosY", ""), 20)
    x := Max(0, Min(x, A_ScreenWidth - 120))
    y := Max(0, Min(y, A_ScreenHeight - 120))
    return "x" x " y" y
}

SaveWidgetPos(*) {
    try {
        WinGetPos(&x, &y, , , WidgetGui)
        IniWrite(x, IniPath, "Widget", "PosX")
        IniWrite(y, IniPath, "Widget", "PosY")
    }
}

WM_LBUTTONDOWN(wParam, lParam, msg, hwnd) {
    if (hwnd = WidgetGui.Hwnd)
        PostMessage(0xA1, 2, 0, , "ahk_id " WidgetGui.Hwnd)
}

PlayBeep(freq, dur) {
    if (EnableSoundBeep)
        SoundBeep(freq, dur)
}

RobloxClient() {
    hwnd := WinExist("ahk_exe RobloxPlayerBeta.exe") || WinExist("Roblox")
    if !hwnd
        return {hwnd: 0, x: 0, y: 0, w: 0, h: 0}
    WinGetClientPos(&x, &y, &w, &h, hwnd)
    return {hwnd: hwnd, x: x, y: y, w: w, h: h}
}

ActivateRoblox() {
    rc := RobloxClient()
    if rc.hwnd
        WinActivate("ahk_id " rc.hwnd)
}

ToScreen(rc, rx, ry) => ({x: rc.x + Integer(rc.w * rx), y: rc.y + Integer(rc.h * ry)})

MoveTo(rc, rx, ry) {
    p := ToScreen(rc, rx, ry)
    MouseMove(p.x, p.y, 3)
}

ClickAt(rc, rx, ry) {
    p := ToScreen(rc, rx, ry)
    MouseMove(p.x, p.y, 3)
    Sleep(150)
    Click(p.x, p.y)
}

SwitchDesktop(dir, steps) {
    Loop steps {
        Send("^#{" dir "}")
        Sleep(DesktopSwitchDelayMs)
    }
}

EnterRoblox() {
    didSwitch := false
    if (AutoSwitchDesktop && !WinActive("ahk_exe RobloxPlayerBeta.exe")) {
        SwitchDesktop("Right", DesktopStepsRight)
        didSwitch := true
    }
    ActivateRoblox()
    Sleep(400)
    return didSwitch
}

LeaveRoblox(didSwitch) {
    if didSwitch
        SwitchDesktop("Left", DesktopStepsRight)
}

BeginAction() {
    global IsExecutingShop, RobuxGuardTripped, RobuxPromptClosed, ActionStartTick
    if IsExecutingShop
        return false
    IsExecutingShop := true
    RobuxGuardTripped := false, RobuxPromptClosed := false
    ActionStartTick := A_TickCount
    WinSetExStyle("+0x20", WidgetGui)
    return true
}

EndAction() {
    global IsExecutingShop, ManualAction
    IsExecutingShop := false
    ManualAction := false
    WinSetExStyle("-0x20", WidgetGui)
    RedrawWidget()
}

ActionAlive() => IsExecutingShop && (IsRunning || ManualAction) && !RobuxPromptBlocks() && RobloxInFront()

RobloxInFront() {
    if (WizardRunning || RejoinActive || WinActive("ahk_exe RobloxPlayerBeta.exe"))
        return true
    ActivateRoblox()
    if WinWaitActive("ahk_exe RobloxPlayerBeta.exe", , 1)
        return true
    try Log("Roblox is no longer the active window ('" WinGetTitle("A") "'): the action stopped so no click lands in another window")
    return false
}

JsonText(s) => '"' StrReplace(StrReplace(StrReplace(StrReplace(s, "\", "\\"), '"', '\"'), "`r", ""), "`n", "\n") '"'

Notify(msg) {
    global NotifyRequests
    if !RegExMatch(DiscordWebhook, "^https://(?:ptb\.|canary\.)?discord(?:app)?\.com/api/webhooks/\d+/[\w-]+$")
        return false
    try {
        req := ComObject("WinHttp.WinHttpRequest.5.1")
        req.Open("POST", DiscordWebhook, true)
        req.SetRequestHeader("Content-Type", "application/json")
        req.Send('{"username":"KITS Progress","content":' JsonText("🎣 " msg) '}')
        NotifyRequests.Push(req)
        while (NotifyRequests.Length > 10)
            NotifyRequests.RemoveAt(1)
        return true
    } catch as e {
        Log("Discord notification failed: " e.Message)
        return false
    }
}

EditDiscordWebhook() {
    global DiscordWebhook
    input := InputBox("Discord webhook link for notifications (Hallows Eve, Hell's Gates, disconnects, Robux pop-up, macro paused).`nIn Discord: channel settings → Integrations → Webhooks → New Webhook → Copy Webhook URL.`nLeave empty to turn notifications off.", "FAA Setup", "w460 h170", DiscordWebhook)
    if (input.Result = "OK") {
        link := Trim(input.Value)
        if (link != "" && !RegExMatch(link, "^https://(?:ptb\.|canary\.)?discord(?:app)?\.com/api/webhooks/\d+/[\w-]+$")) {
            MsgBox("This is not a Discord webhook link (it starts with https://discord.com/api/webhooks/).`nNothing was changed.", "FAA Setup", "Icon!")
        } else {
            DiscordWebhook := link
            IniWrite(link, IniPath, "Notify", "DiscordWebhook")
            if (link != "")
                Notify("Notifications are on for this macro (" A_ComputerName ").")
        }
    }
    ShowSetupMenu()
}

Log(msg) {
    try FileAppend(FormatTime(, "yyyy-MM-dd HH:mm:ss") "  " msg "`n", A_ScriptDir "\macro.log", "UTF-8")
}

RotateLog() {
    try {
        if (FileGetSize(A_ScriptDir "\macro.log") > 2 * 1024 * 1024)
            FileMove(A_ScriptDir "\macro.log", A_ScriptDir "\macro.old.log", 1)
    }
}

LogUnexpectedError(e, mode) {
    global LastErrorNotifyTick
    try Log("ERROR " e.Message " · " e.What " · line " e.Line (e.Extra != "" ? " · " e.Extra : ""))
    try SetStatus("⚠ ERROR · SEE MACRO.LOG", "F85149")
    if (A_TickCount - LastErrorNotifyTick > 600000) {
        LastErrorNotifyTick := A_TickCount
        try Notify("⚠ Unexpected error: " e.Message " (line " e.Line "), see macro.log")
    }
    return 1
}

PauseMacro(reason) {
    global IsRunning := false
    BtnToggle.Text := "▶  START"
    SetStatus("■ " reason, "F85149")
    Log("Macro paused: " reason)
    Notify("⏸ Macro paused: " reason)
    PlayBeep(300, 300)
}

WaitAlive(ms) {
    start := A_TickCount
    while (A_TickCount - start < ms) {
        if !ActionAlive()
            return false
        Sleep(250)
    }
    return ActionAlive()
}

RobuxPromptBlocks() {
    global LastRobuxScanTick
    if RobuxGuardTripped
        return true
    if (!RobuxGuardEnabled || WizardRunning || A_TickCount - LastRobuxScanTick < 450)
        return false
    LastRobuxScanTick := A_TickCount
    rc := RobloxClient()
    if (!rc.hwnd || rc.w < 200 || rc.h < 150)
        return false
    try grab := ScreenGrab.Capture(rc.x, rc.y, rc.w, rc.h)
    catch
        return false
    btn := RobuxPrompt.Find(grab)
    if !IsObject(btn)
        return false
    CloseRobuxPrompt(rc, grab, btn)
    return true
}

CloseRobuxPrompt(rc, grab, btn) {
    global RobuxGuardTripped := true, RobuxPromptClosed
    Log("⚠ Robux pop-up detected (Buy button " btn.w "x" btn.h " at " btn.x "," btn.y "): every click stopped, closing it with its X, Buy is never clicked")
    Notify("🛡 Robux pop-up detected: clicks stopped, closing it with its X (Buy is never clicked).")
    SetStatus("⚠ ROBUX POP-UP · CLOSING IT", "F85149")
    Loop 3 {
        xy := RobuxPrompt.CloseButton(grab, btn)
        MouseMove(rc.x + xy.x, rc.y + xy.y, 3)
        Sleep(150)
        Click(rc.x + xy.x, rc.y + xy.y)
        Sleep(900)
        try grab := ScreenGrab.Capture(rc.x, rc.y, rc.w, rc.h)
        catch
            break
        if !IsObject(found := RobuxPrompt.Find(grab)) {
            RobuxPromptClosed := true
            Log("Robux pop-up closed (try " A_Index ")")
            SetStatus("ROBUX POP-UP CLOSED", "FFB347")
            return true
        }
        btn := found
    }
    PauseMacro("CLOSE THE ROBUX POP-UP (NOT BUY)")
    return false
}

FindMenuCross() {
    global MenuCrossKnown
    try cross := MenuCross.Find(ScreenGrab.CaptureWindow(RobloxClient().hwnd))
    catch
        return ""
    if (IsObject(cross) && !MenuCrossKnown) {
        MenuCrossKnown := 1
        IniWrite(1, IniPath, "Routine", "MenuCrossKnown")
    }
    return cross
}

CloseMenus() {
    Loop 8 {
        cross := FindMenuCross()
        if !IsObject(cross)
            return true
        Sleep(400)
        still := FindMenuCross()
        if (!IsObject(still) || Abs(still.x - cross.x) > 4 || Abs(still.y - cross.y) > 4)
            continue
        RobuxPromptBlocks()
        if (!IsExecutingShop || !(IsRunning || ManualAction) || (RobuxGuardTripped && !RobuxPromptClosed) || !RobloxInFront())
            return false
        rc := RobloxClient()
        Log("Closing an open menu with its red cross (" cross.x "," cross.y ")")
        MouseMove(rc.x + cross.x, rc.y + cross.y, 3)
        Sleep(150)
        Click(rc.x + cross.x, rc.y + cross.y)
        Sleep(900)
    }
    return !IsObject(FindMenuCross())
}

PrepareScreen() {
    global RobuxGuardTripped, RobuxPromptClosed
    if (!ActionAlive() && !RobuxPromptClosed)
        return false
    RobuxGuardTripped := false, RobuxPromptClosed := false
    if CloseMenus()
        return ActionAlive()
    Log("A menu is open and could not be closed, the action is skipped")
    return false
}

FinishAction(didSwitch) {
    CloseMenus()
    LeaveRoblox(didSwitch)
    EndAction()
    SetTimer(RestoreStatus, -8000)
    if IsObject(LastCross)
        SetTimer(CheckLeftoverMenu, -25000)
}

CheckLeftoverMenu() {
    if (!IsRunning || IsExecutingShop || !IsObject(LastCross))
        return
    cross := FindMenuCross()
    if (!IsObject(cross) || Abs(cross.x - LastCross.x) > 12 || Abs(cross.y - LastCross.y) > 12 || !BeginAction())
        return
    didSwitch := EnterRoblox()
    Log("The menu is back after the visit (cutscene?), closing it")
    try CloseMenus()
    finally {
        LeaveRoblox(didSwitch)
        EndAction()
    }
}

RestoreStatus() {
    if (IsRunning && !IsExecutingShop)
        ResumeFishing()
}

ResumeFishing() {
    if IsRunning
        SetStatus("● FISHING ACTIVE", "7EE8C8")
    else
        SetStatus("● PAUSED", "C490C4")
}

ParsePoint(str) {
    parts := StrSplit(str, ",", " `t")
    if (parts.Length = 2)
        parts.InsertAt(1, "0")
    if (parts.Length != 3 || !IsInteger(parts[1]) || !IsNumber(parts[2]) || !IsNumber(parts[3]))
        return ""
    return {t: Integer(parts[1]), x: Float(parts[2]), y: Float(parts[3])}
}

GetPoint(id) {
    p := ParsePoint(IniRead(IniPath, "Routine", id, ""))
    return IsObject(p) ? p : ParsePoint(DefaultPoints[id])
}

IsRecorded(section, key) => IniRead(IniPath, section, key, "") != ""

TimerSecondTick() {
    global LastBoostCycle, LastSeleneCycle, SeleneActive
    global LastOcrCheckTick, LastAntiAfkTick, LastAutoFishTick, LastConnectionCheckTick, IsExecutingShop, LastUpdateCheckTick

    curHour := Integer(A_Hour), curMin := Integer(A_Min), curSec := Integer(A_Sec)
    idle := IsRunning && !IsExecutingShop

    boostPos := Mod(curMin, 5) * 60 + curSec
    boostLeft := Mod(300 - boostPos, 300)
    TxtShopTimer.Text := FormatMMSS(boostLeft)
    SetFontColor(TxtShopTimer, boostLeft <= 10 ? "F85149" : boostLeft <= 45 ? "FFB347" : "7EE8C8")

    boostCycle := curHour * 12 + curMin // 5
    if (idle && ShopMode = "Boosts" && LastBoostCycle != boostCycle
        && boostPos >= ServerClockOffset && boostPos < ServerClockOffset + 45) {
        LastBoostCycle := boostCycle
        Log("Boost restock trigger (+" boostPos "s)")
        SetTimer(DoAutoBuySequence, -50)
    }

    selSecOfDay := curHour * 3600 + curMin * 60 + curSec - SeleneClockOffsetSeconds + 86400
    selPos := Mod(selSecOfDay, 1800)
    selCycle := selSecOfDay // 1800
    selDur := SeleneDurationMinutes * 60
    SeleneActive := selPos < selDur
    if SeleneActive {
        TxtSeleneTimer.Text := "ACTIVE · " FormatMMSS(selDur - selPos)
        SetFontColor(TxtSeleneTimer, "F49AC1")
        if (idle && ShopMode = "Selene") {
            for i, at in SeleneBuyAtSeconds {
                key := selCycle * 10 + i
                if ((LastSeleneCycle // 10 != selCycle || LastSeleneCycle < key) && selPos >= at && selPos < selDur - 20) {
                    LastSeleneCycle := key
                    Log("Selene trigger #" i " (" FormatMMSS(selPos) " after arrival)")
                    SetTimer(DoAutoBuySequence, -50)
                    break
                }
            }
        }
    } else {
        TxtSeleneTimer.Text := "AWAY · " FormatMMSS(1800 - selPos)
        SetFontColor(TxtSeleneTimer, "C9A0FF")
    }

    if EnableRodAbility
        UpdateRodAbility(idle, curSec)

    if (IsHallowsEveActive && HallowsEndTick)
        SetHallowsHud(true)

    if (Mod(curSec, 20) = 0 && !IsExecutingShop)
        RedrawWidget()

    nowTick := A_TickCount

    if (EnableHallowsEve && !IsExecutingShop && nowTick - LastOcrCheckTick >= CheckIntervalSeconds * 1000) {
        LastOcrCheckTick := nowTick
        CheckHallowsEveEvent()
    }

    if (EnableAutoFishWatchdog && idle && nowTick - LastAutoFishTick >= AutoFishCheckSeconds * 1000) {
        LastAutoFishTick := nowTick
        CheckAutoFish()
    }

    if (idle && nowTick - LastAntiAfkTick >= AntiAfkInterval * 1000) {
        LastAntiAfkTick := nowTick
        DoAntiAfkJump()
    }

    if (EnableAutoRebirth && idle && Mod(curSec, 10) = 5)
        CheckRebirth()

    if (EnableUpdateCheck && !IsRunning && !IsExecutingShop && nowTick - LastUpdateCheckTick >= 3 * 3600000) {
        LastUpdateCheckTick := nowTick
        CheckForUpdate()
    }

    if (nowTick - LastConnectionCheckTick >= 5000) {
        LastConnectionCheckTick := nowTick
        CheckConnection()
    }

    if (IsExecutingShop && !WizardRunning && !RejoinActive && nowTick - ActionStartTick > 180000) {
        IsExecutingShop := false
        WinSetExStyle("-0x20", WidgetGui)
        Log("Watchdog: an action was still running after 3 min, it was cancelled")
        ResumeFishing()
    }
}

RejoinUrl() {
    place := Trim(IniRead(IniPath, "Rejoin", "PlaceId", ""))
    if !RegExMatch(place, "^\d{5,}$")
        place := LogWatch.placeId != "" ? LogWatch.placeId : DefaultPlaceId
    link := Trim(IniRead(IniPath, "Rejoin", "ServerLink", ""))
    if RegExMatch(link, "i)privateServerLinkCode=([\w-]+)", &m)
        return "roblox://experiences/start?placeId=" place "&linkCode=" m[1]
    if RegExMatch(link, "i)share\?code=(\w+)", &m)
        return "roblox://navigation/share_links?code=" m[1] "&type=Server"
    return "roblox://experiences/start?placeId=" place
}

CheckConnection() {
    global LastDialogCheckTick, DisconnectSeen
    LogWatch.Poll()
    if (!EnableAutoRejoin || !IsRunning || IsExecutingShop || RejoinActive)
        return
    if !ProcessExist("RobloxPlayerBeta.exe") {
        if (LogWatch.file != "" && InStr("in joining disconnected", LogWatch.state) && LogWatch.state != "")
            StartRejoin("Roblox closed by itself")
        else
            PauseMacro("ROBLOX IS CLOSED")
        return
    }
    if (LogWatch.state != "disconnected" && A_TickCount - LastDialogCheckTick < 15000)
        return
    LastDialogCheckTick := A_TickCount
    DisconnectSeen := DisconnectScreenShown() ? DisconnectSeen + 1 : 0
    if (DisconnectSeen >= 2) {
        DisconnectSeen := 0
        StartRejoin(LogWatch.reason != "" ? "Disconnected screen, error " LogWatch.reason : "Disconnected screen")
    }
}

RobloxWindowAny() {
    DetectHiddenWindows(true)
    hwnd := WinExist("ahk_exe RobloxPlayerBeta.exe ahk_class WINDOWSCLIENT")
    DetectHiddenWindows(false)
    return hwnd
}

DisconnectScreenShown() {
    hwnd := RobloxWindowAny()
    if !hwnd
        return false
    try return IsObject(DisconnectDialog.FindReconnect(ScreenGrab.CaptureWindow(hwnd)))
    return false
}

EventName(det) {
    if RegExMatch(det.method, "^Hell's Gates")
        return "Hell's Gates"
    if RegExMatch(det.method, "^Other event \((.+)\)$", &m)
        return m[1]
    return ""
}

NoteOtherEvent(name) {
    global OtherEvent, OtherEventTick
    static announced := Map("Hell's Gates", "🔥", "Forgotten Ruins", "🏛", "Abyss", "🌊", "Starfall", "🌠")
    if (name = "")
        return
    if (!EventSeenTick.Has(name) || A_TickCount - EventSeenTick[name] > 60000) {
        Log("Event on screen: " name " (not Hallows Eve, the event character stays away)")
        if announced.Has(name)
            Notify(announced[name] " " name " started (the event character stays away).")
    }
    EventSeenTick[name] := A_TickCount
    OtherEvent := name, OtherEventTick := A_TickCount
}

CaptureEventFrame(eventName) {
    global LastCaptureTick
    if (!EnableEventCaptures || A_TickCount - LastCaptureTick < 3000)
        return
    LastCaptureTick := A_TickCount
    hwnd := RobloxWindowAny()
    if !hwnd
        return
    dir := A_ScriptDir "\captures"
    try {
        DirCreate(dir)
        ScreenGrab.CaptureWindow(hwnd).SaveJpeg(dir "\" RegExReplace(eventName, "[^A-Za-z]", "") "_" FormatTime(, "yyyyMMdd_HHmmss") ".jpg", 70)
        files := []
        Loop Files dir "\*.jpg"
            files.Push(A_LoopFileTimeModified "|" A_LoopFileFullPath)
        if (files.Length > 150) {
            sorted := ""
            for f in files
                sorted .= f "`n"
            for line in StrSplit(Sort(RTrim(sorted, "`n")), "`n") {
                if (A_Index > files.Length - 150)
                    break
                FileDelete(StrSplit(line, "|")[2])
            }
        }
    }
}

StartRejoin(why) {
    global RejoinTimes
    recent := []
    for tick in RejoinTimes
        if (A_TickCount - tick < 1800000)
            recent.Push(tick)
    RejoinTimes := recent
    if (RejoinTimes.Length >= 5) {
        PauseMacro("5 REJOINS IN 30 MIN · CHECK ROBLOX")
        return
    }
    RejoinTimes.Push(A_TickCount)
    Log("Connection lost (" why "): rejoining")
    Notify("🔁 Connection lost (" why "): rejoining.")
    SetTimer(RunRejoin, -10)
}

RunRejoin() {
    global RejoinActive := true
    if !BeginAction() {
        RejoinActive := false
        return
    }
    try {
        for i, waitS in [0, 20, 45, 90] {
            if (waitS) {
                SetStatus("REJOIN FAILED · RETRY IN " waitS " S", "FFB347")
                if !WaitAlive(waitS * 1000)
                    return
            }
            SetStatus("REJOINING · TRY " i "/4", "D29922")
            if RejoinOnce() {
                Log("Rejoined the game (try " i ")")
                Notify("✅ Back in the game (try " i "). Stand next to the shop NPC again for the shops.")
                ResetAfterRejoin()
                return
            }
            if !ActionAlive()
                return
            Log("Rejoin try " i " did not reach the game")
        }
        PauseMacro("REJOIN FAILED 4 TIMES")
    } finally {
        RejoinActive := false
        EndAction()
    }
}

PressReconnect() {
    rc := RobloxClient()
    if (!rc.hwnd || rc.w < 300)
        return false
    ActivateRoblox()
    Sleep(300)
    btn := ""
    try btn := DisconnectDialog.FindReconnect(ScreenGrab.CaptureWindow(rc.hwnd))
    if !IsObject(btn)
        return false
    Log("Rejoin: pressing Roblox's Reconnect button")
    ClickAt(rc, btn.x / rc.w, btn.y / rc.h)
    return true
}

WaitForGame(ms, oldFile, sinceUtc) {
    start := A_TickCount
    while (A_TickCount - start < ms) {
        if !WaitAlive(1000)
            return false
        LogWatch.Poll()
        if (LogWatch.state = "in" && ProcessExist("RobloxPlayerBeta.exe") && (LogWatch.file != oldFile || DateDiff(LogWatch.since, sinceUtc, "Seconds") >= -2))
            return WaitAlive(10000)
    }
    return false
}

RejoinOnce() {
    clickUtc := A_NowUTC
    if (PressReconnect() && WaitForGame(60000, LogWatch.file, clickUtc))
        return true
    if !ActionAlive()
        return false
    Log("Rejoin: restarting Roblox with " RejoinUrl())
    Loop 5 {
        if !ProcessExist("RobloxPlayerBeta.exe")
            break
        ProcessClose("RobloxPlayerBeta.exe")
        Sleep(800)
    }
    if !WaitAlive(3000)
        return false
    oldFile := LogWatch.file
    try Run(RejoinUrl())
    catch as e {
        Log("Rejoin: cannot open the Roblox link (" e.Message ")")
        return false
    }
    return WaitForGame(150000, oldFile, "20000101000000")
}

ResetAfterRejoin() {
    global EventCharOut := false, IsHallowsEveActive := false, HallowsEndTick := 0, HallowsEveMissCount := 0
    global AutoFishOffCount := 0, AutoFishHiddenCount := 0, LastAutoFishTick := 0, LastAntiAfkTick := A_TickCount
    global BannerCache := {print: "", det: "", tick: 0}
    SetHallowsHud(false)
    ResumeFishing()
    Log("After a rejoin the character is back at spawn: Click to Fish brings it to the water, stand next to the shop NPC again for the shops")
}

GetAutoFish() {
    parts := StrSplit(IniRead(IniPath, "Routine", "AutoFish", ""), ",", " `t")
    if (parts.Length != 4 || !IsNumber(parts[1]) || !IsNumber(parts[2]) || !IsInteger(parts[3]) || !IsInteger(parts[4]))
        return ""
    return {x: Float(parts[1]), y: Float(parts[2]), on: Integer(parts[3]), off: Integer(parts[4])}
}

ColorDist(a, b) {
    a := Integer(a), b := Integer(b)
    dr := ((a >> 16) & 0xFF) - ((b >> 16) & 0xFF)
    dg := ((a >> 8) & 0xFF) - ((b >> 8) & 0xFF)
    db := (a & 0xFF) - (b & 0xFF)
    return Sqrt(dr * dr + dg * dg + db * db)
}

SetAutoFishText(text, color) {
    TxtAutoFish.Text := text
    SetFontColor(TxtAutoFish, color)
}

GetClickToFish() {
    parts := StrSplit(IniRead(IniPath, "Routine", "ClickToFish", ""), ",", " `t")
    if (parts.Length != 3 || !IsNumber(parts[1]) || !IsNumber(parts[2]) || !IsInteger(parts[3]))
        return ""
    return {x: Float(parts[1]), y: Float(parts[2]), color: Integer(parts[3])}
}

ClickToFishVisible(rc, ctf) => IsObject(ctf) && ColorDist(SampleArea(rc, ctf), ctf.color) <= AutoFishColorTolerance

RefreshAutoFishText() {
    if !EnableAutoFishWatchdog
        SetAutoFishText("WATCHDOG OFF", "8C7799")
    else if !IsObject(GetClickToFish())
        SetAutoFishText("CLICK TO FISH · F4", "FFB347")
    else
        SetAutoFishText(AutoFishRestarts ? "● FISHING · " AutoFishRestarts "↻" : "● FISHING", "7EE8C8")
}

AutoFishState(rc, af) {
    if !IsObject(af)
        return "unknown"
    color := SampleArea(rc, af)
    dOn := ColorDist(color, af.on)
    dOff := ColorDist(color, af.off)
    tolerance := AutoFishTolerance(af)
    if (dOn <= tolerance && dOn <= dOff)
        return "on"
    return dOff <= tolerance ? "off" : "hidden"
}

CheckAutoFish() {
    global AutoFishOffCount, AutoFishHiddenCount, AutoFishRestarts
    af := GetAutoFish()
    ctf := GetClickToFish()
    if (!IsObject(af) && !IsObject(ctf)) {
        RefreshAutoFishText()
        return
    }
    rc := RobloxClient()
    if (!rc.hwnd || rc.w < 200 || !WinActive("ahk_id " rc.hwnd))
        return

    state := AutoFishState(rc, af)
    if (state = "on") {
        AutoFishOffCount := 0
        AutoFishHiddenCount := 0
        RefreshAutoFishText()
        return
    }
    if (state = "off") {
        AutoFishHiddenCount := 0
        AutoFishOffCount++
        SetAutoFishText("○ AUTO FISH OFF", "FFB347")
        if (AutoFishOffCount >= 2) {
            AutoFishOffCount := 0
            AutoFishRestarts++
            ClickAt(rc, af.x, af.y)
            Log("Watchdog: Auto Fish was OFF, clicked it")
            SetAutoFishText("↻ RESTARTED", "F49AC1")
        }
        return
    }

    AutoFishOffCount := 0
    ctfVisible := ClickToFishVisible(rc, ctf)
    if (state = "unknown" && !ctfVisible) {
        AutoFishHiddenCount := 0
        RefreshAutoFishText()
        return
    }

    AutoFishHiddenCount++
    SetAutoFishText(ctfVisible ? "○ NOT FISHING" : "? HIDDEN", ctfVisible ? "FFB347" : "BFAACF")
    if (ctfVisible && AutoFishHiddenCount >= 2) {
        AutoFishHiddenCount := 0
        AutoFishRestarts++
        ClickAt(rc, ctf.x, ctf.y)
        Log("Watchdog: not fishing, clicked Click to Fish")
        SetAutoFishText("↻ RESTARTED", "F49AC1")
    }
}

CaptureRoblox(x, y, w, h) {
    rc := RobloxClient()
    if (!rc.hwnd || WinGetProcessName(rc.hwnd) != "RobloxPlayerBeta.exe" && WinGetTitle(rc.hwnd) != "Roblox")
        throw Error("Roblox is not open")
    try {
        grab := ScreenGrab.CaptureWindow(rc.hwnd).Crop(x - rc.x, y - rc.y, w, h)
        if !grab.IsBlack()
            return grab
    }
    if !WinActive(rc.hwnd)
        throw Error("Roblox cannot be read behind another window")
    return ScreenGrab.Capture(x, y, w, h)
}

DetectHallowsEveInRect(screenX, screenY, screenW, screenH) {
    assetPath := A_ScriptDir "\assets\hallows_eve.png"
    if (FileExist(assetPath) && WinActive(RobloxClient().hwnd)) {
        if ImageSearch(&fX, &fY, screenX, screenY, screenX + screenW, screenY + screenH, "*40 " assetPath)
            return {found: true, method: "ImageSearch", text: "[Matched assets\hallows_eve.png]"}
    }

    try bitmap := CaptureRoblox(screenX, screenY, screenW, screenH).ToBitmap()
    catch as e
        return {found: false, method: e.Message, text: ""}
    allText := ""
    for opts in [{scale: 1.0}, {scale: 1.0, grayscale: 1}, {scale: 1.4}, {scale: 1.0, monochrome: 150}, {scale: 1.0, invertcolors: 1}] {
        try {
            r := OCR.FromBitmap(bitmap, opts)
            if (r && r.Text != "")
                allText .= r.Text " `n"
        }
    }
    DllCall("DeleteObject", "ptr", bitmap)
    return ClassifyEventText(allText)
}

HasBannerText(squashed) => RegExMatch(squashed, "dur[ae]t|tlmeleft|hlghe|mut[a-z]{0,2}ted|boosted|llkely|turned") > 0

ClassifyEventText(allText) {
    squashed := SquashOcr(allText)
    result(found, method) => {found: found, method: method, text: allText}

    if !HasBannerText(squashed)
        return result(false, "No event banner")

    if RegExMatch(squashed, "turnedl|beturn")
        return result(true, "OCR · be Turned into")
    if InStr(squashed, "hallows")
        return result(true, "OCR · Hallows title")

    if RegExMatch(squashed, "g[ae]tes", &hell)
        return result(false, "Hell's Gates (" hell[0] ")")
    if RegExMatch(squashed, "coll+de|heaven|angel")
        return result(false, "Other event (Heaven's Collide)")
    if (RegExMatch(squashed, "f[a-z]?[lt]{1,3}ng", &hell) && InStr(squashed, "hlghe"))
        return result(false, "Hell's Gates (" hell[0] ")")

    withoutMutations := RegExReplace(squashed, "hlghe.{0,120}?mut[a-z]{0,2}ted", " ")
    for ev in [
        ["hells", "Hell's Gates"], ["starfall", "Starfall"], ["star goddess", "Starfall"], ["descended", "Starfall"], ["every minute", "Starfall"],
        ["forgotten ruin", "Forgotten Ruins"], ["buried", "Forgotten Ruins"], ["remembers", "Forgotten Ruins"], ["abyss", "Abyss"],
        ["sakura", "Sakura"], ["sub zer", "Sub Zero"], ["blizzard", "Blizzard"], ["ng can get frozen", "Blizzard"], ["can get frozen", "Sub Zero"],
        ["thunder", "Thunder"], ["lightning turns", "Thunder"], ["sweet dream", "Sweet Dream"],
        ["slime rain", "Slime Rain"], ["slime shower", "Slime Rain"], ["turn party", "Party"], ["toxic waste", "Toxic Waste"],
        ["sad ending", "Sad Ending"], ["complex matrix", "Complex Matrix"], ["cyberspace", "Cyberspace"], ["dreamspace", "Dreamspace"], ["dreamer", "Dreamspace"],
        ["lucrative", "Lucrative Realization"], ["realization", "Realization"], ["realized", "Realization"], ["limerence", "Limerence"], ["broken thought", "Broken Thought"],
        ["eclipse", "Eclipse"], ["lunar", "Lunar"], ["solar", "Solar"], ["blood moon", "Blood Moon"], ["radioactive", "Radioactive"], ["foggy", "Foggy"],
        ["acid rain", "Acid Rain"], ["lucky river", "Lucky River"], ["river", "River"]
    ]
        if InStr(withoutMutations, SquashOcr(ev[1]))
            return result(false, "Other event (" ev[2] ")")

    if InStr(squashed, "artyfr")
        return result(false, "Other event (Lunar)")
    if InStr(squashed, "solar")
        return result(false, "Other event (Solar)")
    return result(false, "Multi-Pass OCR")
}

SquashOcr(text) => RegExReplace(RegExReplace(RegExReplace(StrLower(text), "[1i|!]", "l"), "0", "o"), "[^a-z]")

EventRect(rc) =>({x: rc.x + Integer(rc.w * EventRatioX), y: rc.y + Integer(rc.h * EventRatioY), w: Integer(rc.w * EventRatioW), h: Integer(rc.h * EventRatioH)})

HallowsActiveText() => "🎃 ACTIVE" (HallowsLeftSeconds() ? " · " FormatMMSS(HallowsLeftSeconds()) : IsRunning ? " (Slot " EventCharSlot ")" : "")

HallowsInactiveText() => (OtherEvent != "" && A_TickCount - OtherEventTick < 8000) ? (OtherEvent = "Hell's Gates" ? "🔥 " : "◌ ") StrUpper(OtherEvent) : (NormalCharSlot > 0 && NormalCharSlot != EventCharSlot) ? "● INACTIVE (Slot " NormalCharSlot ")" : "● INACTIVE"

SetHallowsHud(active) {
    TxtHallowsEveStatus.Text := active ? HallowsActiveText() : HallowsInactiveText()
    SetFontColor(TxtHallowsEveStatus, active ? "FF9D00" : "BFAACF")
}

ParseEventDuration(text) {
    best := 0
    pos := 1
    lower := StrLower(text)
    while (pos := RegExMatch(lower, "(?:dura\w*|left)\W{0,3}(\d{1,2})\s*[:.;]\s*(\d{2})", &m, pos)) {
        secs := Integer(m[1]) * 60 + Integer(m[2])
        if (Integer(m[2]) < 60 && secs > 0 && secs <= 900)
            best := Max(best, secs)
        pos += m.Len
    }
    return best
}

FocusRoblox() {
    rc := RobloxClient()
    if !rc.hwnd
        return false
    Loop 3 {
        WinActivate("ahk_id " rc.hwnd)
        if WinWaitActive("ahk_id " rc.hwnd, , 0.5)
            return true
    }
    try Log("Hallows Eve: Roblox is not in front ('" WinGetTitle("A") "'), key not sent")
    return false
}

EventKey(wantOut) => (wantOut || NormalCharSlot <= 0) ? EventCharSlot : NormalCharSlot

PressEventKey(slotNum) {
    Loop 2 {
        if !FocusRoblox()
            return false
        Sleep(250)
        if WinActive("ahk_id " RobloxClient().hwnd) {
            PressHotbarSlot(slotNum)
            return true
        }
    }
    return false
}

HotbarSlotX() {
    global HotbarSeen, HotbarPricesSeen
    try grab := ScreenGrab.CaptureWindow(RobloxClient().hwnd)
    catch
        return -1
    slot := HotbarSlot.Find(grab)
    if !IsObject(slot)
        return (HotbarPricesSeen && !HotbarSlot.HasPrices(grab)) ? -1 : 0
    HotbarSeen := true
    HotbarPricesSeen := HotbarSlot.HasPrices(grab)
    return slot.x
}

SameSlot(a, b) => (a > 0) = (b > 0) && Abs(a - b) <= 20

StableSlotX() {
    last := HotbarSlotX()
    Loop 8 {
        Sleep(150)
        x := HotbarSlotX()
        if (x >= 0 && last >= 0 && SameSlot(x, last))
            return x
        last := x
    }
    return -1
}

WaitSlotChange(before) {
    start := A_TickCount
    while (A_TickCount - start < 2500) {
        x := StableSlotX()
        if (x >= 0 && !SameSlot(x, before))
            return x
    }
    return StableSlotX()
}

SetEventChar(wantOut) {
    static busy := false
    if busy
        return "busy"
    busy := true
    try
        return MoveEventChar(wantOut)
    finally
        busy := false
}

MoveEventChar(wantOut) {
    global EventCharOut
    key := EventKey(wantOut)
    holdSlot := wantOut || key != EventCharSlot
    switching := wantOut != EventCharOut
    if (!switching && !wantOut && (holdSlot || A_TickCount >= HallowsAwayUntil))
        return "idle"
    label := "Hallows Eve: event character " (wantOut ? "OUT" : "AWAY")
    x := StableSlotX()
    if (x < 0 && HotbarSeen)
        return "failed"
    x := Max(x, 0)
    if (!switching && (!HotbarSeen || (x > 0) = holdSlot))
        return "idle"
    if (HotbarSeen && !holdSlot && x = 0) {
        EventCharOut := false
        Log(label " (already, seen on the hotbar)")
        return "seen"
    }
    Loop 4 {
        if (!IsRunning || !PressEventKey(key))
            return "failed"
        before := x
        x := WaitSlotChange(before)
        if !HotbarSeen {
            EventCharOut := wantOut
            Log(label " (no selected slot seen on the hotbar, key pressed once)")
            return "blind"
        }
        if (x < 0)
            return "failed"
        if (holdSlot ? x > 0 && !SameSlot(x, before) : x = 0) {
            EventCharOut := wantOut
            Log(label " (seen on the hotbar" (A_Index > 1 ? " after " A_Index " presses)" : ")"))
            return "seen"
        }
    }
    if !wantOut
        EventCharOut := true
    Log("Hallows Eve: the event character is still " (wantOut ? "away" : "out") " after 4 key presses, trying again at the next check")
    return "failed"
}

EventCharReport(wantOut, result) {
    switch result {
        case "paused": return "the macro is paused, the event character was not touched."
        case "seen": return "the event character is " (wantOut ? "out" : "put away") " (checked on the hotbar)."
        case "idle": return "the event character was already " (wantOut ? "out." : "away.")
        case "blind": return "its key was pressed once, but the hotbar could not be checked."
        default: return "the event character is not " (wantOut ? "out yet, the macro keeps trying." : "put away yet, the macro keeps trying for 1 minute.")
    }
}

HallowsLeftSeconds() => HallowsEndTick ? Max(0, (HallowsEndTick - A_TickCount) // 1000) : 0

CheckHallowsEveEvent() {
    global IsHallowsEveActive, HallowsEveMissCount, HallowsEndTick, HallowsAwayUntil
    static awayPending := false
    if (!EnableHallowsEve || IsExecutingShop)
        return

    rc := RobloxClient()
    if (!rc.hwnd || rc.w < 200 || rc.h < 200)
        return
    r := EventRect(rc)
    if (r.w <= 10 || r.h <= 10)
        return

    det := DetectHallowsEveCached(r)
    NoteOtherEvent(EventName(det))
    if (det.found || EventName(det) = "Hell's Gates")
        CaptureEventFrame(det.found ? "Hallows Eve" : "Hell's Gates")
    if (!IsHallowsEveActive && !det.found)
        SetHallowsHud(false)

    if det.found {
        HallowsEveMissCount := 0
        secs := det.cached ? 0 : ParseEventDuration(det.text)
        if secs
            HallowsEndTick := A_TickCount + (secs + 3) * 1000
        awayPending := false
        starting := !IsHallowsEveActive
        if starting {
            IsHallowsEveActive := true
            SetHallowsHud(true)
            Log("Hallows Eve detected via " det.method (secs ? " (" FormatMMSS(secs) " left)" : "") " | OCR: " SubStr(RegExReplace(det.text, "\s+", " "), 1, 300))
        }
        result := IsRunning ? SetEventChar(true) : "paused"
        if starting
            Notify("🎃 Hallows Eve started" (secs ? ", " FormatMMSS(secs) " left" : "") ": " EventCharReport(true, result))
        return
    }

    if !IsHallowsEveActive {
        if (IsRunning && A_TickCount < HallowsAwayUntil) {
            if (SetEventChar(false) = "failed")
                awayPending := awayPending || EventCharOut
            else if (awayPending && !EventCharOut) {
                awayPending := false
                Notify("🎃 The event character is now put away.")
            }
        } else if (awayPending && A_TickCount >= HallowsAwayUntil) {
            awayPending := false
            Log("Hallows Eve: the event character could not be put away")
            Notify("⚠ The event character could not be put away: check your hotbar.")
        }
        return
    }
    if (HallowsLeftSeconds() > 0)
        return
    HallowsEveMissCount++
    if (HallowsEveMissCount < (HallowsEndTick ? 1 : 3))
        return
    IsHallowsEveActive := false
    HallowsEveMissCount := 0
    HallowsEndTick := 0
    HallowsAwayUntil := A_TickCount + 60000
    SetHallowsHud(false)
    Log("Hallows Eve ended")
    result := IsRunning ? SetEventChar(false) : "paused"
    awayPending := result = "failed" || result = "busy"
    Notify("🎃 Hallows Eve ended: " EventCharReport(false, result))
}

DetectHallowsEveCached(r) {
    global BannerCache, OcrRuns, OcrSkips
    static titleTick := -10000
    print := ""
    try print := CaptureRoblox(r.x, r.y, r.w, r.h).Fingerprint(12, 4)
    if (IsObject(BannerCache.det) && BannerCache.det.method != "Multi-Pass OCR" && A_TickCount - BannerCache.tick < (BannerCache.det.method = "No event banner" ? 10000 : 30000) && ScreenGrab.SameFingerprint(print, BannerCache.print)) {
        OcrSkips++
        det := BannerCache.det.Clone()
        det.cached := true
        return det
    }
    det := DetectHallowsEveInRect(r.x, r.y, r.w, r.h)
    if (det.method = "Multi-Pass OCR" && A_TickCount - titleTick > 10000) {
        titleTick := A_TickCount
        det := TitleShapeBackup(det)
    }
    det.cached := false
    OcrRuns++
    BannerCache := {print: print, det: det, tick: A_TickCount}
    return det
}

TitleShapeBackup(det) {
    global LastTitleScore
    rc := RobloxClient()
    if (!rc.hwnd || rc.w < 300 || !IsObject(TitleMatch.Mask))
        return det
    reg := TitleMatch.Region(rc.w, rc.h)
    try score := TitleMatch.ScoreRegion(CaptureRoblox(rc.x + reg.x, rc.y + reg.y, reg.w, reg.h), reg.s)
    catch
        return det
    LastTitleScore := Round(score, 2)
    if (score < TitleMatch.Threshold)
        return det
    return {found: true, method: "Backup · Hallows title shape (" Round(score, 2) ")", text: det.text}
}

ShowOcrResult(title, header, rect, det) {
    MsgBox(
        header "`n`n"
        "Zone: X=" rect.x " Y=" rect.y " W=" rect.w " H=" rect.h "`n"
        "Method: " det.method "`n"
        "Hallows Eve detected: " (det.found ? "YES 🎃" : "NO") "`n`n"
        "Recognized text:`n`"" Trim(det.text) "`"",
        title, "Iconi"
    )
}

ManualOcrCheck() {
    rc := RobloxClient()
    if (!rc.hwnd || rc.w < 200) {
        MsgBox("Roblox is not open.", "OCR Check", "Icon!")
        return
    }
    r := EventRect(rc)
    ShowOcrResult("OCR Check", "✦ OCR EVENT CHECK ✦", r, DetectHallowsEveInRect(r.x, r.y, r.w, r.h))
}

SetShopMode(mode, save := true) {
    global ShopMode := mode
    SetFontColor(BtnModeBoost, mode = "Boosts" ? "7EE8C8" : "6E5A7A")
    SetFontColor(BtnModeSelene, mode = "Selene" ? "F49AC1" : "6E5A7A")
    BtnModeBoost.Text := (mode = "Boosts" ? "● " : "") "BOOST"
    BtnModeSelene.Text := (mode = "Selene" ? "● " : "") "SELENE"
    if save {
        IniWrite(mode, IniPath, "Shop_Settings", "ShopMode")
        PlayBeep(650, 100)
    }
}

PressRodKey() {
    Send("{" RodAbilityKey " down}")
    Sleep(80)
    Send("{" RodAbilityKey " up}")
}

TriggerRodAbility() {
    if (!IsRunning || IsExecutingShop)
        return
    if !(WinActive("ahk_exe RobloxPlayerBeta.exe") || WinActive("Roblox")) {
        ActivateRoblox()
        Sleep(120)
    }
    PressRodKey()
}

RestartRodCooldown() {
    global RodAbilityReadyTick := A_TickCount + RodAbilityCooldownSeconds * 1000
}

GetAbilityButton() {
    parts := StrSplit(IniRead(IniPath, "Routine", "AbilityButton", ""), ",", " `t")
    if (parts.Length != 3 || !IsNumber(parts[1]) || !IsNumber(parts[2]) || !IsInteger(parts[3]))
        return ""
    return {x: Float(parts[1]), y: Float(parts[2]), color: Integer(parts[3])}
}

AbilityButtonReady() {
    ab := GetAbilityButton()
    rc := RobloxClient()
    if (!IsObject(ab) || !rc.hwnd || rc.w < 200 || !WinActive("ahk_id " rc.hwnd))
        return false
    return ColorDist(SampleArea(rc, ab), ab.color) <= AutoFishColorTolerance
}

SyncAbilityTimer() {
    global RodAbilityReadyTick, AbilityDueTick, AbilitySyncTick
    rc := RobloxClient()
    if (!rc.hwnd || rc.w < 200)
        return false
    ab := GetAbilityButton()
    x := IsObject(ab) ? ab.x : 0.9604, y := IsObject(ab) ? ab.y : 0.8185
    try seen := AbilityTimer.Read(CaptureRoblox(rc.x + Integer(rc.w * (x - 0.04)), rc.y + Integer(rc.h * (y - 0.035)), Integer(rc.w * 0.08), Integer(rc.h * 0.07)))
    catch
        return false
    if !IsObject(seen)
        return false
    if seen.ready
        return WinActive("ahk_id " rc.hwnd) != 0
    due := A_TickCount + (seen.seconds + 1) * 1000
    if (Abs(due - AbilityDueTick) <= 2500) {
        AbilitySyncTick := A_TickCount
        if (Abs(due - RodAbilityReadyTick) > 1500)
            RodAbilityReadyTick := due
    }
    AbilityDueTick := due
    return false
}

AbilityTimerLive() => A_TickCount - AbilitySyncTick < 12000 && RodAbilityReadyTick > A_TickCount

UpdateRodAbility(idle, second) {
    seenReady := !IsExecutingShop && Mod(second, 4) = 0 && SyncAbilityTimer()
    left := Max(0, (RodAbilityReadyTick - A_TickCount) // 1000)
    ready := left = 0 || seenReady || (Mod(second, 2) = 0 && !AbilityTimerLive() && AbilityButtonReady())
    if (ready && idle) {
        TriggerRodAbility()
        RestartRodCooldown()
        TxtRodAbilityTimer.Text := "ABILITY !"
        SetFontColor(TxtRodAbilityTimer, "FF9D00")
        return
    }
    TxtRodAbilityTimer.Text := ready ? "READY" : FormatMMSS(left)
    SetFontColor(TxtRodAbilityTimer, ready || left <= 15 ? "FF9D00" : "FFD166")
}

ManualTriggerRodAbility() {
    ActivateRoblox()
    Sleep(120)
    PressRodKey()
    RestartRodCooldown()
    TxtRodAbilityTimer.Text := "ACTIVATED !"
    SetFontColor(TxtRodAbilityTimer, "FF9D00")
    PlayBeep(850, 100)
}

PressHotbarSlot(slotNum) {
    if (slotNum <= 0)
        return
    key := Format("sc{:03X}", slotNum + 1)
    Send("{" key " down}")
    Sleep(150)
    Send("{" key " up}")
}

StartFishingClick() {
    rc := RobloxClient()
    if (rc.w <= 100)
        return
    state := AutoFishState(rc, GetAutoFish())
    if (state = "on" || state = "off")
        return
    ctf := GetClickToFish()
    if ClickToFishVisible(rc, ctf)
        ClickAt(rc, ctf.x, ctf.y)
    else if !IsObject(ctf)
        ClickAt(rc, WaterRatioX, WaterRatioY)
}

DoAntiAfkJump() {
    if (!IsRunning || IsExecutingShop)
        return
    didSwitch := EnterRoblox()
    Send("{Space down}")
    Sleep(100)
    Send("{Space up}")
    Sleep(250)
    LeaveRoblox(didSwitch)
}

ParseMoney(text) {
    static exponents := Map("K", 3, "M", 6, "B", 9, "T", 12, "Qa", 15, "Qd", 15, "Qi", 18, "Qn", 18, "Sx", 21, "Sp", 24, "Oc", 27, "No", 30, "Dc", 33)
    text := RegExReplace(text, "i)(ash\s*[:;.•']*)\s+(?=\d)", "$1$$")
    text := RegExReplace(text, "\s")
    text := RegExReplace(text, "\*(?=\d)", "$$")
    text := RegExReplace(text, "i)(?<=[\dOoIil|])Sw", "Sx")
    pos := 1
    while (pos := RegExMatch(text, "(?<=[$S{}])[\dOoIil|]+(?:[.,'][\dOoIil|]{1,2})?(?=(?i:Qa|Qd|Qi|Qn|Sx|Sp|Oc|No|Dc|K|M|B|T)(?![a-z]))", &m, pos)) {
        digits := RegExReplace(RegExReplace(m[0], "[Oo]", "0"), "[Iil|]", "1")
        text := SubStr(text, 1, pos - 1) digits SubStr(text, pos + m.Len)
        pos += m.Len
    }
    if !RegExMatch(text, "i)(?:[$S{}][^\dA-Z]{0,2}(\d{1,3})|(?<!\d)\d(\d{3})(?=[.,']))(?:[.,'](\d{1,2}))?[^\dA-Z]{0,2}(Qa|Qd|Qi|Qn|Sx|Sp|Oc|No|Dc|K|M|B|T)(?![^\dA-Z]{0,2}[\dA-Z])", &m)
        return ""
    amount := Float((m[1] != "" ? m[1] : m[2]) "." (m[3] != "" ? m[3] : "0"))
    unit := StrTitle(m[4])
    power := 10.0 ** exponents[unit]
    return amount > 0 ? {value: amount * power, amount: amount, unit: unit, power: power, text: MoneyText(amount, unit)} : ""
}

MoneyText(amount, unit) => "$" RTrim(RTrim(Format("{:.3f}", amount), "0"), ".") unit

MoneyInBitmap(bitmap, zoom, label := "") {
    votes := Map(), best := Map(), winner := ""
    passes := label = "" ? [{scale: 2}, {scale: 1.5}, {scale: 2, invertcolors: 1}, {scale: 3}, {scale: 3, grayscale: 1}]
        : [{scale: 1}, {scale: 1.25}, {scale: 2}, {scale: 1, grayscale: 1}, {scale: 4}]
    for opts in passes {
        opts.scale *= zoom
        text := ""
        try text := OCR.FromBitmap(bitmap, opts).Text
        money := (label = "" || InStr(SquashOcr(text), label)) ? ParseMoney(text) : ""
        if !IsObject(money)
            continue
        key := StrReplace(money.text, ".")
        votes[key] := votes.Get(key, 0) + 1
        if (!best.Has(key) || InStr(money.text, ".") && !InStr(best[key].text, "."))
            best[key] := money
        if (votes[key] >= 2 && (winner = "" || votes[key] > votes[winner]))
            winner := key
    }
    return winner = "" ? "" : best[winner]
}

ReadMoney(rx, ry, rw, rh, label := "") {
    rc := RobloxClient()
    if (!rc.hwnd || rc.w < 200 || rc.h < 200)
        return ""
    try {
        shot := CaptureRoblox(rc.x + Integer(rc.w * rx), rc.y + Integer(rc.h * ry), Integer(rc.w * rw), Integer(rc.h * rh))
        bitmap := (label = "" ? shot.GreenText() : shot).ToBitmap()
    } catch
        return ""
    money := MoneyInBitmap(bitmap, 1080 / rc.h, label)
    DllCall("DeleteObject", "ptr", bitmap)
    return money
}

ReadCash() => ReadMoney(0, 0.948, 0.20, 0.052)

ReadRebirthPrice() => ReadMoney(0.38, 0.45, 0.24, 0.10, "rements")

ReadSteady(read, tolerance) {
    last := ""
    Loop 6 {
        money := read()
        if IsObject(money) {
            if (IsObject(last) && Abs(money.value / last.value - 1) <= tolerance)
                return money
            last := money
        }
        if !WaitAlive(300)
            return ""
    }
    return ""
}

ReadRebirthNeed() {
    need := ReadSteady(ReadRebirthPrice, 0)
    return IsObject(need) ? AddRebirthMargin(need) : ""
}

AddRebirthMargin(need) {
    RegExMatch(Format("{:.3f}", need.amount), "\.(\d*?)0*$", &shown)
    goal := Round(need.amount + 10.0 ** Min(StrLen(Floor(need.amount)) - 3, -StrLen(shown[1])), 3)
    need.target := goal * need.power * (1 - 1e-9)
    need.targetText := MoneyText(goal, need.unit)
    return need
}

CheckRebirth() {
    global RebirthCash, RebirthCashMisses, RebirthTryTick, LastRebirthTick
    cash := ReadCash()
    if !IsRunning || IsExecutingShop
        return
    nowTick := A_TickCount
    enough := false
    if IsObject(cash) {
        enough := IsObject(RebirthNeed) && cash.value >= RebirthNeed.target && IsObject(RebirthCash) && RebirthCash.value >= RebirthNeed.target * 0.8 && cash.value <= RebirthCash.value * 2
        RebirthCash := cash
    }
    RebirthCashMisses := IsObject(cash) ? 0 : RebirthCashMisses + 1
    interval := RebirthIntervalMinutes * 60000
    wanted := IsObject(RebirthNeed) ? enough : IsObject(cash)
    blind := nowTick - LastRebirthTick >= interval && (RebirthCashMisses >= 30 || RebirthNeedTries >= 3)
    if !(blind || wanted && nowTick - RebirthTryTick >= 300000)
        return
    RebirthTryTick := nowTick
    if blind
        LastRebirthTick := nowTick
    SetTimer(() => DoAutoRebirthSequence(blind), -50)
}

DoAutoRebirthSequence(blind := true) {
    global LastRebirthTick, LastCross, RebirthNeed, RebirthNeedTries, RebirthRefused, RebirthTryTick
    if !BeginAction()
        return
    didSwitch := EnterRoblox()
    LastCross := ""
    try {
        rc := RobloxClient()
        if (rc.w < 200 || rc.h < 200 || !PrepareScreen())
            return
        SetStatus("AUTO-REBIRTH...", "FF9D00")

        p := GetPoint("Rebirth.Open")
        ClickAt(rc, p.x, p.y)
        Sleep(700)
        LastCross := FindMenuCross()

        need := ReadRebirthNeed()
        cash := IsObject(need) ? ReadSteady(ReadCash, 0.01) : ""
        RebirthNeed := need
        RebirthNeedTries := IsObject(need) ? 0 : RebirthNeedTries + 1
        known := IsObject(cash)
        enough := known && cash.value >= need.target
        after := ""

        p := GetPoint("Rebirth.Confirm")
        clicks := enough || (blind && !known) ? 2 : 0
        Loop clicks {
            if !ActionAlive()
                break
            ClickAt(rc, p.x, p.y)
            if !enough {
                Sleep(250)
                continue
            }
            if !WaitAlive(2000)
                break
            after := ReadSteady(ReadCash, 0.5)
            if (!IsObject(after) || after.value < need.value)
                break
        }
        alive := WaitAlive(clicks ? 2500 : 250)
        RebirthRefused := enough && (RobuxGuardTripped || IsObject(after) && after.value >= need.value)
        if (RobuxGuardTripped ? !RobuxPromptClosed : !alive)
            return
        done := enough && IsObject(after) && after.value < need.value
        if enough
            RebirthNeed := ReadRebirthNeed()
        if done
            RebirthTryTick := 0
        else if RebirthRefused
            RebirthTryTick := A_TickCount
        else if known
            RebirthTryTick := A_TickCount - 240000

        p := GetPoint("Rebirth.Close")
        Loop 3 {
            ClickAt(rc, p.x, p.y)
            Sleep(350)
        }

        LastRebirthTick := A_TickCount
        if RobuxGuardTripped
            Log("Rebirth: the Robux pop-up was closed and nothing was bought (usually not enough cash yet), closing the rebirth menu")
        else if done
            Log("Rebirth done: cash " cash.text " → " after.text " (price " need.text ")" (IsObject(RebirthNeed) ? ", next price " RebirthNeed.text : ""))
        else if RebirthRefused
            Log("Rebirth: not accepted with " cash.text " (price " need.text "), next try in 5 min")
        else if enough
            Log("Rebirth: clicked with " cash.text " (price " need.text "), the cash could not be read afterwards")
        else if known
            Log("Rebirth price " need.text ", cash " cash.text ": nothing clicked, the macro waits for " need.targetText)
        else if !blind
            Log("Rebirth: the price or the cash could not be read, nothing clicked")
        else
            Log("Rebirth clicked without reading the price and the cash" (MenuCrossKnown && !IsObject(LastCross) ? " (its menu was not seen)" : ""))
        ResumeFishing()
        if (IsRunning && known && !enough)
            SetStatus("REBIRTH AT " need.targetText, "7EE8C8")
    } finally {
        FinishAction(didSwitch)
    }
}

ShopSignature(rc) {
    sig := []
    for pt in [[0.35, 0.42], [0.50, 0.55], [0.65, 0.42]]
        sig.Push(SampleArea(rc, {x: pt[1], y: pt[2]}))
    return sig
}

ShopLooksOpen(rc, before) {
    changed := 0
    for i, color in ShopSignature(rc)
        changed += ColorDist(color, before[i]) > 45
    return changed >= 2
}

ShopTextShown() {
    rc := RobloxClient()
    try bitmap := CaptureRoblox(rc.x + Integer(rc.w * 0.2), rc.y + Integer(rc.h * 0.25), Integer(rc.w * 0.6), Integer(rc.h * 0.5)).ToBitmap()
    catch
        return false
    text := ""
    try text := OCR.FromBitmap(bitmap, {scale: 1.0}).Text
    DllCall("DeleteObject", "ptr", bitmap)
    return RegExMatch(text, "i)out\s*of\s*st|limited\s*st|\bminutes\b|\bx\s?\d{1,2}\s?left") > 0
}

ShopShown() {
    global LastCross
    cross := FindMenuCross()
    if IsObject(cross)
        LastCross := cross
    return IsObject(cross) || ShopTextShown()
}

WaitShopOpen(rc, before) {
    start := A_TickCount
    while (A_TickCount - start < Max(ShopOpenDelay, 8000)) {
        if !ActionAlive()
            return false
        Sleep(250)
        if (MenuCrossKnown ? ShopShown() : ShopLooksOpen(rc, before))
            return true
    }
    return false
}

ShopStillOpen() {
    start := A_TickCount
    while (!ShopShown() && MenuCrossKnown) {
        if !ActionAlive()
            return false
        if (A_TickCount - start > 30000 || A_TickCount - ActionStartTick > 150000) {
            Log("Shop: no longer on screen, the visit is stopped (nothing more is clicked)")
            return false
        }
        Sleep(500)
    }
    if (A_TickCount - start > 2000) {
        Log("Shop: hidden for " Round((A_TickCount - start) / 1000) " s (cutscene?), continuing")
        Sleep(1000)
    }
    return ActionAlive()
}

ResetCameraZoom(rc) {
    Log("Shop: still closed after 4 tries, resetting the camera zoom")
    MoveTo(rc, 0.50, 0.38)
    Sleep(150)
    Loop 15 {
        Send("{WheelUp}")
        Sleep(60)
    }
    Sleep(300)
    Loop 7 {
        Send("{WheelDown}")
        Sleep(120)
    }
    Sleep(800)
}

OpenShop(rc) {
    global ShopFailStreak, LastCross
    LastCross := ""
    tries := MenuCrossKnown ? 6 : 2
    opened := false
    Loop tries {
        if (A_Index > 1 && !CloseMenus())
            return false
        if (A_Index = 5)
            ResetCameraZoom(rc)
        if !ActionAlive()
            return false
        MoveTo(rc, 0.50, 0.38)
        Sleep(150)
        before := ShopSignature(rc)
        Send("{e down}")
        Sleep(150)
        Send("{e up}")
        if (opened := WaitShopOpen(rc, before))
            break
        if !ActionAlive()
            return false
    }
    Log(opened ? "Shop opened" : "Shop DID NOT open after " tries " x E")
    if !opened {
        SetStatus("SHOP DID NOT OPEN", "F85149")
        if (++ShopFailStreak = 2)
            Notify("⚠ The shop could not be opened twice in a row: check that your character is next to the shop NPC.")
        return false
    }
    ShopFailStreak := 0
    Sleep(800)
    if !ShopStillOpen()
        return false
    MoveTo(rc, 0.50, 0.38)
    Sleep(150)
    Loop 15 {
        Send("{WheelUp}")
        Sleep(60)
    }
    Sleep(ScrollSettleMs)
    return ActionAlive()
}

ScrollShop(rc, delta) {
    if (delta = 0)
        return
    MoveTo(rc, 0.50, 0.38)
    Sleep(80)
    Loop Abs(delta) {
        if (!ActionAlive() && !WizardRunning)
            return
        Send(delta > 0 ? "{WheelDown}" : "{WheelUp}")
        Sleep(150)
    }
    Sleep(ScrollSettleMs)
}

BuyButton(rc, pt) {
    p := ToScreen(rc, pt.x, pt.y)
    MouseMove(p.x, p.y, 3)
    Sleep(250)
    Loop ClicksPerButton {
        if !ActionAlive()
            return
        Click(p.x, p.y, "Down")
        Sleep(60)
        Click(p.x, p.y, "Up")
        Sleep(ClickIntervalMs)
    }
    Sleep(200)
}

DoAutoBuySequence() {
    global LastCross
    if !BeginAction()
        return
    didSwitch := EnterRoblox()
    LastCross := ""
    try {
        rc := RobloxClient()
        if (rc.w < 200 || !PrepareScreen())
            return
        isSelene := ShopMode = "Selene"
        SetStatus(isSelene ? "OPENING SELENE..." : "OPENING SHOP...", "D29922")
        if !OpenShop(rc)
            return

        scrolled := 0
        summary := ""
        shifted := false
        if isSelene {
            first := GetPoint("Selene.Luck3")
            ScrollShop(rc, first.t)
            scrolled := first.t
            if (shifted := RegExMatch(CardText(rc, first), "i)exclusive|obtained"))
                Log("Selene: character card in slot 1, every potion shifted by one slot")
        }
        for it in (isSelene ? SeleneItems : BoostItems) {
            if !it.buy
                continue
            if !ShopStillOpen()
                return
            p := shifted ? ShiftedSelenePoint(it.id) : GetPoint(it.id)
            ScrollShop(rc, p.t - scrolled)
            scrolled := p.t
            TxtStatus.Text := it.label "..."
            if it.guard {
                summary .= it.label ": " GuardedBuy(rc, it, p) " · "
                continue
            }
            BuyButton(rc, p)
            Log("  bought " it.label " at " Round(p.x, 3) "," Round(p.y, 3) " (scroll " p.t ")")
        }

        if (summary != "")
            Log("Selene summary: " RTrim(summary, " ·"))
        if !ShopStillOpen()
            return
        TxtStatus.Text := "CLOSING SHOP..."
        p := GetPoint(isSelene ? "Selene.Close" : "Boost.Close")
        ClickAt(rc, p.x, p.y)
        Sleep(600)
        ResumeFishing()
    } finally {
        FinishAction(didSwitch)
    }
}

ToggleMacroState() {
    global IsRunning
    global ManualAction
    if WizardRunning
        return
    if IsExecutingShop {
        IsRunning := false
        ManualAction := false
        SetStatus("■ STOPPED", "F85149")
        BtnToggle.Text := "▶  START"
        PlayBeep(300, 200)
        return
    }
    IsRunning := !IsRunning
    if !IsRunning {
        SetStatus("● PAUSED", "C490C4")
        BtnToggle.Text := "▶  START"
        PlayBeep(450, 200)
        return
    }

    SetStatus("● FISHING ACTIVE", "7EE8C8")
    BtnToggle.Text := "⏸  PAUSE"
    PlayBeep(750, 150)

    didSwitch := EnterRoblox()
    if EnableRodAbility {
        TriggerRodAbility()
        RestartRodCooldown()
    }
    SetHallowsHud(IsHallowsEveActive)
    SetEventChar(IsHallowsEveActive)
    StartFishingClick()
    LeaveRoblox(didSwitch)
}

CalibrateEventArea() {
    global EventRatioX, EventRatioY, EventRatioW, EventRatioH, IsHallowsEveActive

    didSwitch := EnterRoblox()
    rc := RobloxClient()
    if (rc.w <= 0 || rc.h <= 0) {
        MsgBox("Roblox is not open.", "Event Calibration", "Icon!")
        LeaveRoblox(didSwitch)
        return
    }

    ToolTip("Drag a box around the event banner · ESC to cancel", rc.x + 12, rc.y + 12)
    while !GetKeyState("LButton", "P") {
        if GetKeyState("Escape", "P") {
            ToolTip()
            LeaveRoblox(didSwitch)
            return
        }
        Sleep(20)
    }
    ToolTip()

    MouseGetPos(&startX, &startY)
    SelectGui := Gui("-Caption +AlwaysOnTop +ToolWindow -DPIScale +E0x20")
    SelectGui.BackColor := "0xEC78B0"
    WinSetTransparent(90, SelectGui)

    while GetKeyState("LButton", "P") {
        if GetKeyState("Escape", "P") {
            SelectGui.Destroy()
            LeaveRoblox(didSwitch)
            return
        }
        MouseGetPos(&curX, &curY)
        SelectGui.Show("x" Min(startX, curX) " y" Min(startY, curY) " w" Max(Abs(curX - startX), 1) " h" Max(Abs(curY - startY), 1) " NoActivate")
        Sleep(15)
    }

    MouseGetPos(&endX, &endY)
    SelectGui.Destroy()

    minX := Min(startX, endX), minY := Min(startY, endY)
    w := Abs(endX - startX), h := Abs(endY - startY)
    if (w < 15 || h < 15) {
        MsgBox("Selection too small, calibration cancelled.", "Event Calibration", "Icon!")
        LeaveRoblox(didSwitch)
        return
    }

    topY := Max(rc.y, minY - Integer(h * 0.35))
    fullH := minY + h - topY

    EventRatioX := Round((minX - rc.x) / rc.w, 3)
    EventRatioY := Round((topY - rc.y) / rc.h, 3)
    EventRatioW := Round(w / rc.w, 3)
    EventRatioH := Round(fullH / rc.h, 3)

    IniWrite(EventRatioX, IniPath, "Hallows_Eve", "EventRatioX")
    IniWrite(EventRatioY, IniPath, "Hallows_Eve", "EventRatioY")
    IniWrite(EventRatioW, IniPath, "Hallows_Eve", "EventRatioW")
    IniWrite(EventRatioH, IniPath, "Hallows_Eve", "EventRatioH")

    det := DetectHallowsEveInRect(minX, topY, w, fullH)
    IsHallowsEveActive := det.found
    SetHallowsHud(det.found)
    ShowOcrResult("Event Calibration", "Event box saved!", {x: minX, y: topY, w: w, h: fullH}, det)
    LeaveRoblox(didSwitch)
}

SetWizardKey(key) {
    global WizardKey := key
}

ShowWizardTip() {
    rc := RobloxClient()
    text := "✦ FAA SETUP ✦`n`n" WizardPrompt "`n`n"
    if WizardScrollEnabled
        text .= "↓ / ↑   scroll the shop   (scrolled: " WizardTicks ")`n"
    text .= "ENTER  confirm   ·   BACKSPACE  skip   ·   ESC  cancel`nThe macro never clicks while you aim."
    ToolTip(text, rc.x + 12, rc.y + 12)
}

WaitWizardKey(prompt) {
    global WizardKey, WizardActive, WizardPrompt
    WizardPrompt := prompt
    WizardKey := ""
    ShowWizardTip()
    WizardActive := true
    while (WizardKey = "")
        Sleep(30)
    WizardActive := false
    ToolTip()
    return WizardKey
}

WizardScroll(dir) {
    global WizardTicks
    if (!WizardScrollEnabled || (dir < 0 && WizardTicks <= 0))
        return
    MouseGetPos(&mx, &my)
    ScrollShop(RobloxClient(), dir)
    WizardTicks += dir
    MouseMove(mx, my, 0)
    ShowWizardTip()
}

CapturePoint(prompt) {
    Loop {
        key := WaitWizardKey(prompt)
        if (key != "enter")
            return key
        rc := RobloxClient()
        MouseGetPos(&mx, &my)
        rx := Round((mx - rc.x) / rc.w, 4)
        ry := Round((my - rc.y) / rc.h, 4)
        if (rx >= 0 && rx <= 1 && ry >= 0 && ry <= 1)
            return {x: rx, y: ry}
        SoundBeep(300, 150)
    }
}

Cancelled(result) => !IsObject(result) && result = "cancel"

SetupInfo(text) => MsgBox(text, "FAA Setup", "OKCancel Iconi") != "Cancel"

RecordWater() {
    global WaterRatioX, WaterRatioY
    r := CapturePoint("WATER SPOT`nAim at the water where you cast your rod, then press ENTER.")
    if !IsObject(r)
        return !Cancelled(r)
    WaterRatioX := r.x, WaterRatioY := r.y
    IniWrite(r.x, IniPath, "Fishing_Settings", "WaterRatioX")
    IniWrite(r.y, IniPath, "Fishing_Settings", "WaterRatioY")
    return true
}

SampleArea(rc, pt) {
    center := ToScreen(rc, pt.x, pt.y)
    r := 0, g := 0, b := 0, n := 0
    Loop 5 {
        dx := Integer((A_Index - 3) * rc.w * 0.012)
        Loop 3 {
            c := Integer(PixelGetColor(center.x + dx, center.y + Integer((A_Index - 2) * rc.h * 0.012)))
            r += (c >> 16) & 0xFF, g += (c >> 8) & 0xFF, b += c & 0xFF, n++
        }
    }
    return Format("0x{:06X}", ((r // n) << 16) | ((g // n) << 8) | (b // n))
}

SampleButton(rc, pt, waitMs) {
    MoveTo(rc, 0.50, 0.20)
    Sleep(waitMs)
    return SampleArea(rc, pt)
}

AutoFishTolerance(af) => Max(AutoFishColorTolerance, ColorDist(af.on, af.off) * 0.45)

RecordAutoFish() {
    r := CapturePoint("AUTO FISH BUTTON`nMake sure Auto Fish is ON, aim at the coloured part of its button, then press ENTER.`nThe macro will toggle it OFF and back ON to learn both colours.")
    if !IsObject(r)
        return !Cancelled(r)
    rc := RobloxClient()
    onColor := SampleButton(rc, r, 400)
    ClickAt(rc, r.x, r.y)
    offColor := SampleButton(rc, r, 1000)
    ClickAt(rc, r.x, r.y)
    backColor := SampleButton(rc, r, 1000)

    if (ColorDist(onColor, offColor) < 30 || ColorDist(backColor, onColor) > ColorDist(backColor, offColor)) {
        MsgBox("Could not tell Auto Fish ON from OFF at that spot.`n`nON " onColor "  ·  OFF " offColor "  ·  back ON " backColor "`n`nCheck that Auto Fish is ON right now, then record it again from SETUP while aiming at the middle of the button.", "FAA Setup", "Icon!")
        return true
    }
    IniWrite(r.x "," r.y "," onColor "," offColor, IniPath, "Routine", "AutoFish")
    RefreshAutoFishText()
    return true
}

RecordShop(isSelene) {
    global WizardTicks, WizardScrollEnabled
    items := isSelene ? SeleneItems : BoostItems
    name := isSelene ? "SELENE'S SHOP" : "BOOST SHOP"

    if (isSelene && !SeleneActive
        && MsgBox("Selene is AWAY right now (see the widget).`nRecord her shop anyway?", "FAA Setup", "YesNo Icon?") = "No")
        return true
    if !SetupInfo(name "`n`nStand right next to the shop NPC, then press OK.`n`nThe macro opens the shop with E and scrolls it to the top, exactly like when farming. Then aim at each BUY button and press ENTER. Nothing is bought while you aim.")
        return false

    ActivateRoblox()
    Sleep(300)
    rc := RobloxClient()
    if !OpenShop(rc)
        return false

    WizardTicks := 0
    WizardScrollEnabled := true
    try {
        for i, it in items {
            r := CapturePoint(name " · " i "/" items.Length "`n" it.label "`nAim at its BUY button (press ↓ to scroll if it is hidden), then press ENTER.")
            if Cancelled(r)
                return false
            if !IsObject(r)
                continue
            IniWrite(WizardTicks "," r.x "," r.y, IniPath, "Routine", it.id)
        }
    } finally {
        WizardScrollEnabled := false
    }

    r := CapturePoint(name " · last step`nAim at the red ✕ that closes the shop, then press ENTER. The macro clicks it for you.")
    if !IsObject(r)
        return !Cancelled(r)
    IniWrite("0," r.x "," r.y, IniPath, "Routine", isSelene ? "Selene.Close" : "Boost.Close")
    ClickAt(rc, r.x, r.y)
    Sleep(600)
    return true
}

RecordClickToFish() {
    r := CapturePoint("CLICK TO FISH BUTTON`nStop fishing (walk one step) so the green 'Click to Fish!' button appears, aim at its middle, then press ENTER.`nThe macro clicks it afterwards to start fishing again.")
    if !IsObject(r)
        return !Cancelled(r)
    rc := RobloxClient()
    color := SampleButton(rc, r, 400)
    IniWrite(r.x "," r.y "," color, IniPath, "Routine", "ClickToFish")
    ClickAt(rc, r.x, r.y)
    Sleep(500)
    RefreshAutoFishText()
    return true
}

RecordAbilityButton() {
    r := CapturePoint("ROD ABILITY BUTTON`nWait until your ability button (e.g. 'Forgotten Call [V]') is GREEN / ready, aim at its middle, then press ENTER.`nThe macro then uses the ability once.")
    if !IsObject(r)
        return !Cancelled(r)
    rc := RobloxClient()
    IniWrite(r.x "," r.y "," SampleButton(rc, r, 400), IniPath, "Routine", "AbilityButton")
    PressRodKey()
    RestartRodCooldown()
    return true
}

ParseDuration(text) {
    text := Trim(text)
    if RegExMatch(text, "^(\d+):(\d{1,2})$", &m)
        return Integer(m[1]) * 60 + Integer(m[2])
    return IsInteger(text) ? Integer(text) : 0
}

EditAbilityCooldown() {
    global RodAbilityCooldownSeconds
    input := InputBox("Backup cooldown, as m:ss or in seconds, used when the timer on the ability button cannot be read.`nCurrent: " FormatMMSS(RodAbilityCooldownSeconds) " (" RodAbilityCooldownSeconds " s)", "FAA Setup", "w360 h170", FormatMMSS(RodAbilityCooldownSeconds))
    seconds := ParseDuration(input.Value)
    if (input.Result = "OK" && seconds >= 5) {
        RodAbilityCooldownSeconds := seconds
        IniWrite(seconds, IniPath, "Rod_Ability", "RodAbilityCooldownSeconds")
        RestartRodCooldown()
    }
    ShowSetupMenu()
}

CardText(rc, pt) {
    x := rc.x + Integer(rc.w * (pt.x - 0.045)), y := rc.y + Integer(rc.h * (pt.y - 0.19))
    w := Integer(rc.w * 0.175), h := Integer(rc.h * 0.165)
    for opts in [{scale: 1.0}, {scale: 1.0, grayscale: 1}] {
        try result := OCR.FromRect(x, y, w, h, opts)
        catch
            continue
        text := Trim(RegExReplace(result.Text, "\s+", " "))
        if (text != "")
            return text
    }
    return ""
}

ShiftedSelenePoint(id) {
    target := SeleneSlots[id]
    row := target // 3, col := Mod(target, 3)
    h := GetPoint("Selene.Heavens"), l := GetPoint("Selene.Luck2")
    colStep := (h.t = l.t && Abs(h.y - l.y) < 0.03) ? l.x - h.x : 0.1865
    for refId, slot in SeleneSlots {
        if ((slot - 1) // 3 = row) {
            ref := GetPoint(refId)
            return {t: ref.t, x: ref.x + (col - Mod(slot - 1, 3)) * colStep, y: ref.y}
        }
    }
    return GetPoint(id)
}

StockText(card) =>RegExMatch(card, "i)[o0]ut\s*of\s*st[o0]ck") ? "OUT OF STOCK" : RegExMatch(card, "i)x\s?\S{1,3}\s?left", &m) ? m[0] : "stock ?"

WrongCard(card) => RegExMatch(card, "i)exclusive|obtained|unlocks|abilit")

GuardedBuy(rc, it, p) {
    card := CardText(rc, p)
    snippet := SubStr(card, 1, 90)
    if WrongCard(card) {
        Log("  ⚠ " it.label ": the card under the button is NOT this potion ('" snippet "'), layout shifted? nothing clicked")
        return "skipped (wrong card)"
    }
    if (StockText(card) = "OUT OF STOCK") {
        Log("  " it.label ": out of stock, nothing clicked")
        return "0 (out of stock)"
    }
    BuyButton(rc, p)
    Sleep(400)
    after := StockText(CardText(rc, p))
    Log("  " it.label ": clicked " ClicksPerButton "x · stock " StockText(card) " → " after " · card '" snippet "'")
    return after = "OUT OF STOCK" ? "bought, now sold out" : "clicked, " after
}

RecordBoostShop() => RecordShop(false)

RecordSeleneShop() => RecordShop(true)

RecordRebirth() {
    rc := RobloxClient()
    r := CapturePoint("REBIRTH · 1/3`nAim at the Rebirth icon in the left sidebar, then press ENTER. The macro opens it.")
    if !IsObject(r)
        return !Cancelled(r)
    IniWrite("0," r.x "," r.y, IniPath, "Routine", "Rebirth.Open")
    ClickAt(rc, r.x, r.y)
    Sleep(800)

    r := CapturePoint("REBIRTH · 2/3`nAim at the GREEN cash Rebirth button (never the Robux one), then press ENTER.`nIt is NOT clicked now.")
    if Cancelled(r)
        return false
    if IsObject(r)
        IniWrite("0," r.x "," r.y, IniPath, "Routine", "Rebirth.Confirm")

    r := CapturePoint("REBIRTH · 3/3`nAim at the red ✕ that closes the Rebirth window, then press ENTER. The macro closes it.")
    if !IsObject(r)
        return !Cancelled(r)
    IniWrite("0," r.x "," r.y, IniPath, "Routine", "Rebirth.Close")
    ClickAt(rc, r.x, r.y)
    Sleep(400)
    return true
}

RunSetup(steps*) {
    global WizardRunning, IsExecutingShop, ManualAction
    if (WizardRunning || IsExecutingShop) {
        MsgBox("The macro is busy (shop or rebirth running). Try again in a few seconds.", "FAA Setup", "Icon! T4")
        return
    }
    if IsRunning
        ToggleMacroState()
    if (!RobloxClient().hwnd || RobloxClient().w < 200) {
        MsgBox("Open Roblox and join Fish an Anime RNG first.", "FAA Setup", "Icon!")
        return
    }
    if IsObject(SetupGui)
        SetupGui.Hide()

    WizardRunning := true, IsExecutingShop := true, ManualAction := true
    WidgetGui.Hide()
    try {
        ActivateRoblox()
        Sleep(300)
        for step in steps
            if !step()
                break
    } finally {
        ToolTip()
        WizardRunning := false, IsExecutingShop := false, ManualAction := false
        WidgetGui.Show("NoActivate")
        RedrawWidget()
        ShowSetupMenu()
    }
}

SetupHandler(steps*) => (*) => RunSetup(steps*)

SetupRows() => [
    ["🎣   Water spot", IsRecorded("Fishing_Settings", "WaterRatioX"), RecordWater],
    ["🟩   Click to Fish button", IsRecorded("Routine", "ClickToFish"), RecordClickToFish],
    ["🟢   Auto Fish button", IsRecorded("Routine", "AutoFish"), RecordAutoFish],
    ["⚡   Ability button (ready colour)", IsRecorded("Routine", "AbilityButton"), RecordAbilityButton],
    ["🛒   Boost shop", IsRecorded("Routine", "Boost.Close"), RecordBoostShop],
    ["🌙   Selene's shop", IsRecorded("Routine", "Selene.Close"), RecordSeleneShop],
    ["♻   Rebirth", IsRecorded("Routine", "Rebirth.Confirm"), RecordRebirth]
]

ShowSetupMenu(welcome := false) {
    if !IsObject(SetupGui)
        BuildSetupMenu()
    SetupGui["Title"].Text := welcome ? "✦ Welcome!" : "✦ Setup your routine"
    for i, row in SetupRows()
        SetupGui["Row" i].Text := "   " row[1] (row[2] ? "    ✓" : "    · default")
    SetupGui["Cooldown"].Text := "   ⏱   Backup ability cooldown    " FormatMMSS(RodAbilityCooldownSeconds) "  ✎"
    SetupGui["Discord"].Text := "   💬   Discord notifications    " (DiscordWebhook != "" ? "on" : "off") "  ✎"
    SetupGui["Rejoin"].Text := "   🔁   Rejoin server    " (IniRead(IniPath, "Rejoin", "ServerLink", "") != "" ? "private link" : "public") "  ✎"
    SetupGui.Show("AutoSize Center")
}

BuildSetupMenu() {
    global SetupGui
    SetupGui := Gui("+AlwaysOnTop +ToolWindow -DPIScale", "FAA Setup")
    SetupGui.BackColor := Tc("160F1E")
    SetupGui.MarginX := 18
    SetupGui.MarginY := 16
    SetupGui.SetFont("s12 bold c" Tc("F7D4E8"), "Segoe UI")
    SetupGui.Add("Text", "w384 vTitle")
    SetupGui.SetFont("s9 norm c" Tc("BFAACF"))
    SetupGui.Add("Text", "w384 y+6", "Record your own buttons once: the macro then works on any screen. Each part can be redone at any time. Items you skip keep their default position.")

    SetupGui.SetFont("s10 norm c" Tc("F2E6F7"))
    for i, row in SetupRows()
        SetupGui.Add("Text", "w384 h32 y+8 0x200 vRow" i " Background" Tc("2A1D36")).OnEvent("Click", SetupHandler(row[3]))
    SetupGui.Add("Text", "w384 h32 y+8 0x200 vCooldown Background" Tc("2A1D36")).OnEvent("Click", (*) => (SetupGui.Hide(), EditAbilityCooldown()))
    SetupGui.Add("Text", "w384 h32 y+8 0x200 Background" Tc("2A1D36"), "   🎃   Hallows Eve banner (drag a box)").OnEvent("Click", (*) => (SetupGui.Hide(), CalibrateEventArea()))
    SetupGui.Add("Text", "w384 h32 y+8 0x200 Background" Tc("2A1D36"), "   🎨   Widget theme    " Themes[ThemeId].name "  ▸").OnEvent("Click", (*) => ShowThemeMenu())
    SetupGui.Add("Text", "w384 h32 y+8 0x200 Background" Tc("2A1D36"), "   🔧   Options && potions to buy  ▸").OnEvent("Click", (*) => (SetupGui.Hide(), ShowOptions()))
    SetupGui.Add("Text", "w384 h32 y+8 0x200 vRejoin Background" Tc("2A1D36")).OnEvent("Click", (*) => (SetupGui.Hide(), EditServerLink()))
    SetupGui.Add("Text", "w384 h32 y+8 0x200 vDiscord Background" Tc("2A1D36")).OnEvent("Click", (*) => (SetupGui.Hide(), EditDiscordWebhook()))
    SetupGui.Add("Text", "w384 h32 y+8 0x200 Background" Tc("2A1D36"), "   🩺   What the macro sees right now  ▸").OnEvent("Click", (*) => ShowDiagnostics())

    SetupGui.SetFont("s10 bold cFFFFFF")
    SetupGui.Add("Text", "w384 h36 y+14 Center 0x200 Background" Tc("B0569A"), "▶  Record everything").OnEvent("Click", SetupHandler(RecordWater, RecordAutoFish, RecordClickToFish, RecordBoostShop, RecordSeleneShop, RecordRebirth))
    SetupGui.SetFont("s9 norm c" Tc("8C7799"))
    SetupGui.Add("Text", "w384 h26 y+8 Center 0x200", "Close").OnEvent("Click", (*) => SetupGui.Hide())
    SetupGui.SetFont("s8 norm")
    SetupGui.Add("Text", "w384 y+6 Center", "⚠ You use this macro at your own risk.  ⓘ Read the terms").OnEvent("Click", (*) => ShowInfo())
}

ShortLabel(label) => Trim(RegExReplace(RegExReplace(label, "Potion|Lvl", ""), "\s+", " "))

PaintToggle(ctrl, label, on) {
    ctrl.Text := "  " (on ? "✓" : "✗") "   " label
    ctrl.SetFont("c" Tc(on ? "7EE8C8" : "8C7799"))
}

FlipToggle(ctrl, label, section, key, def) {
    on := !IniInt(section, key, def)
    IniWrite(on ? 1 : 0, IniPath, section, key)
    LoadConfig()
    PaintToggle(ctrl, label, on)
    RefreshAutoFishText()
}

AddToggle(gui, opts, label, section, key, def := 1) {
    ctrl := gui.Add("Text", opts " 0x200 Background" Tc("2A1D36"))
    PaintToggle(ctrl, label, IniInt(section, key, def))
    ctrl.OnEvent("Click", (*) => FlipToggle(ctrl, label, section, key, def))
}

ShowOptions() {
    global OptionsGui
    if IsObject(OptionsGui) {
        OptionsGui.Show()
        return
    }

    OptionsGui := Gui("+AlwaysOnTop +ToolWindow -DPIScale", "FAA Options")
    OptionsGui.BackColor := Tc("160F1E")
    OptionsGui.MarginX := 18
    OptionsGui.MarginY := 16
    OptionsGui.SetFont("s12 bold c" Tc("F7D4E8"), "Segoe UI")
    OptionsGui.Add("Text", "w330", "✦ Options")
    OptionsGui.SetFont("s9 norm c" Tc("BFAACF"))
    OptionsGui.Add("Text", "w330 y+6", "Click a line to turn it on or off. Changes apply right away.")

    OptionsGui.SetFont("s10 norm")
    for row in [
        ["♻   Auto rebirth (as soon as the cash is enough)", "Auto_Rebirth", "EnableAutoRebirth", 1],
        ["🎃   Hallows Eve event character", "Hallows_Eve", "EnableHallowsEve", 1],
        ["⚡   Rod ability", "Rod_Ability", "EnableRodAbility", 1],
        ["🟢   Fishing watchdog", "Auto_Fish", "EnableWatchdog", 1],
        ["🔁   Auto rejoin after a disconnect", "Rejoin", "EnableAutoRejoin", 1],
        ["🛡   Robux pop-up guard", "Safety", "RobuxGuard", 1],
        ["📸   Save event screenshots (captures folder)", "Capture", "EventScreenshots", 1],
        ["🔔   Check for updates (launch + every 3 h paused)", "Updates", "CheckOnStart", 1],
        ["🔊   Sound beeps", "Sound_Settings", "EnableSoundBeep", 0]
    ]
        AddToggle(OptionsGui, "xm w330 h30 y+6", row[1], row[2], row[3], row[4])

    OptionsGui.SetFont("s10 bold c" Tc("F7D4E8"))
    OptionsGui.Add("Text", "xm w330 y+16", "🛒 Boost potions to buy")
    OptionsGui.SetFont("s9 norm")
    for i, it in BoostItems
        AddToggle(OptionsGui, "w106 h28 " (Mod(i - 1, 3) ? "x+6 yp" : "xm y+6"), ShortLabel(it.label), it.section, it.key)

    OptionsGui.SetFont("s10 bold c" Tc("F7D4E8"))
    OptionsGui.Add("Text", "xm w330 y+16", "🌙 Selene potions to buy")
    OptionsGui.SetFont("s9 norm")
    for i, it in SeleneItems
        AddToggle(OptionsGui, "w162 h28 " (Mod(i - 1, 2) ? "x+6 yp" : "xm y+6"), ShortLabel(it.label), it.section, it.key)

    OptionsGui.SetFont("s9 norm c" Tc("8C7799"))
    OptionsGui.Add("Text", "xm w330 h26 y+12 Center 0x200", "Close").OnEvent("Click", (*) => OptionsGui.Hide())
    OptionsGui.Show("AutoSize Center")
}

F1:: ToggleMacroState()

F2:: {
    PlayBeep(300, 250)
    ExitApp()
}

F3:: {
    global ServerClockOffset
    promptMsg := "Shop restocks every 5 min (:00, :05...).`nTime now: " A_Min ":" A_Sec "`nCurrent offset: +" ServerClockOffset "s`n`nNew offset (seconds):"
    inputVal := InputBox(promptMsg, "Server Offset", "w340 h200", String(ServerClockOffset))
    if (inputVal.Result != "Cancel" && IsInteger(Trim(inputVal.Value))) {
        ServerClockOffset := Integer(Trim(inputVal.Value))
        IniWrite(ServerClockOffset, IniPath, "Shop_Settings", "ServerClockOffsetSeconds")
        PlayBeep(600, 100)
    }
}

F4:: ShowSetupMenu()

F5:: {
    global ManualAction
    if IsExecutingShop
        return
    ManualAction := true
    DoAutoBuySequence()
}

F6:: ManualOcrCheck()
F7:: CalibrateEventArea()
F8:: RunSetup(RecordWater)

F9:: {
    global ManualAction
    if IsExecutingShop
        return
    ManualAction := true
    DoAutoRebirthSequence()
}

#HotIf WizardActive
Enter::
NumpadEnter::SetWizardKey("enter")
Backspace::SetWizardKey("skip")
Escape::SetWizardKey("cancel")
Down::WizardScroll(1)
Up::WizardScroll(-1)
WheelDown::
WheelUp::return
#HotIf

ParseIniInt(val, defaultVal := 0) {
    cleaned := Trim(RegExReplace(val, "^[ =]+", ""))
    return (cleaned != "" && IsInteger(cleaned)) ? Integer(cleaned) : defaultVal
}

ParseIniFloat(val, defaultVal := 0.0) {
    cleaned := Trim(RegExReplace(val, "^[ =]+", ""))
    return (cleaned != "" && IsNumber(cleaned)) ? Float(cleaned) : defaultVal
}

IniInt(section, key, def) => ParseIniInt(IniRead(IniPath, section, key, def), def)

IniFloat(section, key, def) => ParseIniFloat(IniRead(IniPath, section, key, def), def)

LoadConfig() {
    global
    if (!FileExist(IniPath) && FileExist(A_ScriptDir "\config.example.ini"))
        FileCopy(A_ScriptDir "\config.example.ini", IniPath)
    if !FileExist(IniPath)
        return

    ThemeId := IniRead(IniPath, "Widget", "Theme", "nino")
    if !Themes.Has(ThemeId)
        ThemeId := "nino"
    for it in BoostItems
        it.buy := IniInt(it.section, it.key, 1)
    for it in SeleneItems
        it.buy := IniInt(it.section, it.key, 1)

    ShopMode := IniRead(IniPath, "Shop_Settings", "ShopMode", "Boosts") = "Selene" ? "Selene" : "Boosts"
    ServerClockOffset := IniInt("Shop_Settings", "ServerClockOffsetSeconds", 7)
    ShopOpenDelay := IniInt("Shop_Settings", "ShopOpenDelayMs", 4000)
    ClicksPerButton := IniInt("Shop_Settings", "ClicksPerButton", 3)
    ClickIntervalMs := IniInt("Shop_Settings", "ClickIntervalMs", 700)
    ScrollSettleMs := IniInt("Shop_Settings", "ScrollSettleMs", 450)

    AutoSwitchDesktop := IniInt("Virtual_Desktop", "AutoSwitchDesktop", 0)
    DesktopStepsRight := IniInt("Virtual_Desktop", "DesktopStepsRight", 2)
    DesktopSwitchDelayMs := IniInt("Virtual_Desktop", "DesktopSwitchDelayMs", 350)

    WaterRatioX := IniFloat("Fishing_Settings", "WaterRatioX", 0.324)
    WaterRatioY := IniFloat("Fishing_Settings", "WaterRatioY", 0.556)
    AntiAfkInterval := IniInt("Fishing_Settings", "AntiAfkIntervalSeconds", 180)
    EnableSoundBeep := IniInt("Sound_Settings", "EnableSoundBeep", 0)

    EnableAutoFishWatchdog := IniInt("Auto_Fish", "EnableWatchdog", 1)
    AutoFishCheckSeconds := Max(2, IniInt("Auto_Fish", "CheckIntervalSeconds", 5))
    AutoFishColorTolerance := IniInt("Auto_Fish", "ColorTolerance", 60)

    EnableHallowsEve := IniInt("Hallows_Eve", "EnableHallowsEve", 1)
    MenuCrossKnown := IniInt("Routine", "MenuCrossKnown", 0)
    EventCharSlot := IniInt("Hallows_Eve", "EventCharSlot", 2)
    NormalCharSlot := IniInt("Hallows_Eve", "NormalCharSlot", 0)
    CheckIntervalSeconds := IniInt("Hallows_Eve", "CheckIntervalSeconds", 4)
    EventRatioX := IniFloat("Hallows_Eve", "EventRatioX", 0.35)
    EventRatioY := IniFloat("Hallows_Eve", "EventRatioY", 0.04)
    EventRatioW := IniFloat("Hallows_Eve", "EventRatioW", 0.30)
    EventRatioH := IniFloat("Hallows_Eve", "EventRatioH", 0.12)

    SeleneDurationMinutes := IniInt("Selene_Settings", "SeleneDurationMinutes", 5)
    SeleneClockOffsetSeconds := IniInt("Selene_Settings", "SeleneClockOffsetSeconds", 0)
    SeleneBuyAtSeconds := []
    for part in StrSplit(IniRead(IniPath, "Selene_Settings", "BuyAtSeconds", "30,150"), ",", " `t")
        if IsInteger(part)
            SeleneBuyAtSeconds.Push(Integer(part))
    if !SeleneBuyAtSeconds.Length
        SeleneBuyAtSeconds := [30, 150]

    EnableRodAbility := IniInt("Rod_Ability", "EnableRodAbility", 1)
    RodAbilityKey := IniRead(IniPath, "Rod_Ability", "RodAbilityKey", "v")
    RodAbilityCooldownSeconds := IniInt("Rod_Ability", "RodAbilityCooldownSeconds", 481)

    EnableAutoRebirth := IniInt("Auto_Rebirth", "EnableAutoRebirth", 1)
    RebirthIntervalMinutes := IniInt("Auto_Rebirth", "RebirthIntervalMinutes", 60)

    EnableAutoRejoin := IniInt("Rejoin", "EnableAutoRejoin", 1)
    RobuxGuardEnabled := IniInt("Safety", "RobuxGuard", 1)
    EnableEventCaptures := IniInt("Capture", "EventScreenshots", 1)
    EnableUpdateCheck := IniInt("Updates", "CheckOnStart", 1)
    DiscordWebhook := Trim(IniRead(IniPath, "Notify", "DiscordWebhook", ""))
}

EditServerLink() {
    current := IniRead(IniPath, "Rejoin", "ServerLink", "")
    input := InputBox("Private server link used when the macro rejoins after a disconnect.`nLeave empty to rejoin a public server.", "FAA Setup", "w420 h150", current)
    if (input.Result = "OK") {
        link := Trim(input.Value)
        if (link != "" && !RegExMatch(link, "i)privateServerLinkCode=|share\?code="))
            MsgBox("This does not look like a private server link (it needs privateServerLinkCode= or share?code=).`nNothing was changed.", "FAA Setup", "Icon!")
        else
            IniWrite(link, IniPath, "Rejoin", "ServerLink")
    }
    ShowSetupMenu()
}

ShowDiagnostics() {
    rc := RobloxClient()
    LogWatch.Poll()
    lines := ["FAA Macro v" AppVersion " · " Themes[ThemeId].name " theme · " (IsRunning ? "running" : "paused")]
    if !rc.hwnd {
        lines.Push(ProcessExist("RobloxPlayerBeta.exe") ? "Roblox: running, but its window is not visible here (minimized or on another virtual desktop), colour checks are skipped" : "Roblox: not running")
        lines.Push("Disconnected screen: " (DisconnectScreenShown() ? "SHOWN (Reconnect button found)" : "none"))
    } else {
        front := WinActive("ahk_id " rc.hwnd)
        lines.Push("Roblox window: " rc.w "x" rc.h (front ? ", in front" : ", NOT in front (colour checks need it in front)"))
        t := A_TickCount
        prompt := ""
        try prompt := RobuxPrompt.Find(ScreenGrab.CaptureWindow(rc.hwnd))
        lines.Push("Robux pop-up: " (IsObject(prompt) ? "OPEN, the macro will not click" : "none") " (checked in " (A_TickCount - t) " ms, guard " (RobuxGuardEnabled ? "on" : "off") ")")
        lines.Push("Disconnected screen: " (DisconnectScreenShown() ? "SHOWN (Reconnect button found)" : "none"))
        af := GetAutoFish(), ctf := GetClickToFish(), ab := GetAbilityButton(), slotX := HotbarSlotX()
        lines.Push("Auto Fish button: " (IsObject(af) ? AutoFishState(rc, af) : "not recorded"))
        lines.Push("Click to Fish button: " (IsObject(ctf) ? (ClickToFishVisible(rc, ctf) ? "visible (not fishing)" : "not visible") : "not recorded"))
        lines.Push("Ability button: " (IsObject(ab) ? (ColorDist(SampleArea(rc, ab), ab.color) <= AutoFishColorTolerance ? "ready" : "not ready") : "not recorded") " · timer " FormatMMSS(Max(0, (RodAbilityReadyTick - A_TickCount) // 1000)) (AbilityTimerLive() ? " (read on screen)" : " (backup cooldown)"))
        cash := ReadCash()
        lines.Push("Rebirth: cash " (IsObject(cash) ? cash.text : "not readable") " · " (IsObject(RebirthNeed) ? "price " RebirthNeed.text ", rebirth at " RebirthNeed.targetText : "price not read yet"))
        lines.Push("Event character: " (slotX > 0 ? "a hotbar slot is selected" : slotX = 0 ? "no hotbar slot selected" : "hotbar not readable") " · macro thinks " (EventCharOut ? "out" : "away"))
    }
    lines.Push("Connection: " LogWatch.Describe() (LogWatch.placeId != "" ? " · place " LogWatch.placeId : "") " · auto rejoin " (EnableAutoRejoin ? "on" : "off") " · " RejoinTimes.Length " rejoin(s) recently")
    lines.Push("Other event on screen: " ((OtherEvent != "" && A_TickCount - OtherEventTick < 8000) ? OtherEvent : "none") " · event captures " (EnableEventCaptures ? "on (captures folder)" : "off"))
    lines.Push("Hallows Eve: " (IsHallowsEveActive ? "ACTIVE" (HallowsLeftSeconds() ? ", " FormatMMSS(HallowsLeftSeconds()) " left" : "") : "not active") " · banner OCR " OcrRuns " run(s), " OcrSkips " skipped (screen unchanged) · title shape backup " (IsObject(TitleMatch.Mask) ? (LastTitleScore != "" ? "last score " LastTitleScore " (needs " TitleMatch.Threshold ")" : "ready, not needed yet") : "template missing"))
    lines.Push("Shop mode: " ShopMode " · Boost points " (IsRecorded("Routine", "Boost.Close") ? "recorded" : "default") " · Selene points " (IsRecorded("Routine", "Selene.Close") ? "recorded" : "default"))
    try lines.Push("macro.log: " Round(FileGetSize(A_ScriptDir "\macro.log") / 1024) " KB")
    text := ""
    for line in lines
        text .= line "`n"
    Log("Diagnostics: " StrReplace(RTrim(text, "`n"), "`n", " | "))
    MsgBox(text, "FAA · What the macro sees", "Iconi 0x40000")
}
