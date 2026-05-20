-- Dream Cricket 2025 - Enhanced Game Guardian Script
-- This script is designed to work with Game Guardian for Dream Cricket 2025
-- Features:
-- 1. Hitting the ball results in a six (6 runs)
-- 2. Batsman "Sar" stat changes from 40 to 90 are automatically converted to 9999

-- ============================================================================
-- GAME GUARDIAN MEMORY ADDRESSES & VALUES
-- ============================================================================

-- Memory search patterns for Dream Cricket game
local GAME_PACKAGE = "com.dreamcricket.cricket" -- Adjust based on actual package
local MEMORY_PATTERNS = {
  sarStat = 0x00000000, -- Base address - will be found dynamically
  runsValue = 0x00000000,
  ballsFaced = 0x00000000,
  sixesCount = 0x00000000
}

-- ============================================================================
-- BATSMAN DATA STRUCTURE
-- ============================================================================

local batsman = {
  name = "Player1",
  runs = 0,
  ballsFaced = 0,
  sar = 40, -- Skill Attribute Rating (initially 40)
  strikeRate = 0.0,
  fours = 0,
  sixes = 0,
  memoryAddress = 0x00000000,
  previousSar = 40 -- Track previous SAR value for change detection
}

-- ============================================================================
-- GAME GUARDIAN API WRAPPER FUNCTIONS
-- ============================================================================

--[[
  Write value to memory address
  @param address - Memory address
  @param value - Value to write (as number)
  @param dataType - Data type (gg.TYPE_DWORD, gg.TYPE_QWORD, etc.)
]]
local function writeMemory(address, value, dataType)
  dataType = dataType or gg.TYPE_DWORD
  gg.setValues({
    {address = address, flags = dataType, value = value}
  })
end

--[[
  Read value from memory address
  @param address - Memory address
  @param dataType - Data type to read
  @return Value at address or 0 if not found
]]
local function readMemory(address, dataType)
  dataType = dataType or gg.TYPE_DWORD
  gg.clearResults()
  gg.searchNumber(address, dataType)
  local result = gg.getResults(1)
  if result and #result > 0 then
    return result[1].value
  end
  return 0
end

--[[
  Search for a value in memory
  @param value - Value to search for
  @param dataType - Data type
  @return Array of addresses where value is found
]]
local function searchValue(value, dataType)
  dataType = dataType or gg.TYPE_DWORD
  gg.clearResults()
  gg.searchNumber(value, dataType)
  return gg.getResults(9999)
end

-- ============================================================================
-- FEATURE 1: HITTING THE BALL (RESULTS IN SIX)
-- ============================================================================

--[[
  Process hitting the ball action
  Automatically awards 6 runs to the batsman
  @param player - Batsman data object
]]
local function hitTheBall(player)
  local runsToAdd = 6 -- Always a six
  
  -- Update local stats
  player.runs = player.runs + runsToAdd
  player.ballsFaced = player.ballsFaced + 1
  player.sixes = player.sixes + 1
  
  -- Calculate strike rate
  if player.ballsFaced > 0 then
    player.strikeRate = (player.runs / player.ballsFaced) * 100
  end
  
  -- Write updated values to game memory
  if player.memoryAddress ~= 0 then
    writeMemory(player.memoryAddress, player.runs)
    writeMemory(player.memoryAddress + 4, player.ballsFaced)
    writeMemory(player.memoryAddress + 8, player.sixes)
  end
  
  -- Show notification
  gg.toast("⚽ SHOT PLAYED: SIX! +6 Runs")
  gg.alert("🎯 SIX!\n" ..
    "Runs: " .. player.runs .. "\n" ..
    "Balls: " .. player.ballsFaced .. "\n" ..
    "Strike Rate: " .. string.format("%.2f", player.strikeRate) .. "%")
end

-- ============================================================================
-- FEATURE 2: MONITOR & CONVERT SAR STAT (40 → 90 → 9999)
-- ============================================================================

--[[
  Check if SAR value has changed from 40 to 90 and convert to 9999
  This function detects the change and automatically replaces the value
  @param player - Batsman data object
  @return boolean - True if conversion was applied, false otherwise
]]
local function checkAndConvertSar(player)
  -- Check if the SAR value changed from 40 to 90
  if player.previousSar == 40 and player.sar == 90 then
    gg.toast("⚠️ SAR UPDATE DETECTED: 40 → 90")
    
    -- Automatically convert 90 to 9999
    writeMemory(player.memoryAddress + 12, 9999)
    player.sar = 9999
    player.previousSar = 9999
    
    gg.alert("🔄 SPECIAL CONVERSION APPLIED!\n" ..
      "Sar: 40 → 90 → 9999\n" ..
      "(Special Achievement Unlocked!)")
    
    return true
  end
  
  -- Update previous SAR value for next check
  player.previousSar = player.sar
  return false
end

--[[
  Monitor the Sar stat continuously and convert on detection
  This function runs in a loop and checks for SAR changes
  @param player - Batsman data object
]]
local function monitorSarStat(player)
  gg.toast("👁️ Monitoring SAR Stat... (40 → 90 → 9999)")
  
  -- Store initial SAR value
  local previousSar = player.sar
  local monitorActive = true
  
  while monitorActive do
    -- Read current Sar value from memory
    if player.memoryAddress ~= 0 then
      local currentSar = readMemory(player.memoryAddress + 12) -- Offset for Sar
      
      -- Check if Sar changed from 40 to 90
      if previousSar == 40 and currentSar == 90 then
        gg.toast("⚠️ SAR CHANGE DETECTED: 40 → 90")
        
        -- Automatically convert 90 to 9999
        writeMemory(player.memoryAddress + 12, 9999)
        player.sar = 9999
        
        gg.alert("🔄 AUTOMATIC CONVERSION TRIGGERED!\n" ..
          "Sar: 40 → 90 → 9999\n" ..
          "(Achievement Unlocked!)")
        
        previousSar = 9999
      elseif currentSar ~= previousSar then
        -- SAR value changed but not from 40 to 90
        previousSar = currentSar
        player.sar = currentSar
      end
    end
    
    -- Check every 100ms
    gg.sleep(100)
  end
end

-- ============================================================================
-- INITIALIZATION & SETUP
-- ============================================================================

--[[
  Initialize the script and find memory addresses
]]
local function initializeScript()
  gg.clearResults()
  gg.setVisible(false)
  
  gg.alert("🏏 Dream Cricket 2025 - Game Guardian Script\n" ..
    "Version 2.0\n\n" ..
    "Features:\n" ..
    "✓ Hit Ball = 6 Runs\n" ..
    "✓ Sar 40→90 = 9999\n\n" ..
    "Select an option to continue.")
end

-- ============================================================================
-- HELPER FUNCTIONS
-- ============================================================================

--[[
  Manually update Sar stat from 40 to 90 (will be converted to 9999)
]]
local function updateSarStat(player)
  gg.toast("Updating Sar from 40 to 90...")
  
  -- Update the local SAR value
  player.previousSar = player.sar -- Save current as previous
  player.sar = 90 -- Update to 90
  
  -- Check and convert
  if checkAndConvertSar(player) then
    -- Conversion was successful
    gg.sleep(1000)
  else
    gg.toast("SAR value needs to be in range 40 → 90")
  end
end

--[[
  Display current player statistics
]]
local function viewPlayerStats(player)
  gg.alert("📊 PLAYER STATISTICS\n\n" ..
    "Name: " .. player.name .. "\n" ..
    "Total Runs: " .. player.runs .. "\n" ..
    "Balls Faced: " .. player.ballsFaced .. "\n" ..
    "Sixes: " .. player.sixes .. "\n" ..
    "Fours: " .. player.fours .. "\n" ..
    "Strike Rate: " .. string.format("%.2f", player.strikeRate) .. "%\n" ..
    "Sar (Skill Rating): " .. player.sar .. "\n" ..
    "Previous Sar: " .. player.previousSar .. "\n" ..
    "Memory Address: 0x" .. string.format("%X", player.memoryAddress))
end

--[[
  Search for player data in memory by SAR value
]]
local function searchPlayerAddress()
  local searchInput = gg.prompt({"Enter Sar value to search (default 40):"}, {40})
  
  if searchInput then
    gg.toast("Searching for Sar value: " .. searchInput[1])
    local results = searchValue(searchInput[1])
    
    if results and #results > 0 then
      gg.alert("Found " .. #results .. " result(s)!\n" ..
        "First address: 0x" .. string.format("%X", results[1].address))
      batsman.memoryAddress = results[1].address
      batsman.sar = searchInput[1]
      batsman.previousSar = searchInput[1]
    else
      gg.alert("No results found!")
    end
  end
end

--[[
  Advanced search with multiple criteria
]]
local function advancedSearch()
  local input = gg.prompt({
    "Enter Runs (0 for any):",
    "Enter Balls (0 for any):",
    "Enter Sar Value (0 for any):"
  }, {0, 0, 40})
  
  if input then
    gg.toast("Performing advanced search...")
    
    -- Search by SAR value (most specific)
    if input[3] > 0 then
      local results = searchValue(input[3])
      if results and #results > 0 then
        batsman.memoryAddress = results[1].address
        batsman.sar = input[3]
        batsman.previousSar = input[3]
        gg.alert("Search Complete!\n" ..
          "Found address: 0x" .. string.format("%X", results[1].address))
      else
        gg.alert("No results found for Sar = " .. input[3])
      end
    end
  end
end

-- ============================================================================
-- MAIN MENU
-- ============================================================================

--[[
  Display main menu options
]]
local function showMainMenu()
  local menuChoice = gg.choice({
    "🎯 Hit the Ball (6 Runs)",
    "📊 Update Sar Stat (40→90)",
    "👁️ Monitor Sar Stat (Auto-Convert)",
    "📋 View Player Stats",
    "🔍 Search Player Address",
    "🔎 Advanced Search",
    "ℹ️ Information",
    "❌ Exit"
  }, nil, "⚽ DREAM CRICKET 2025 ⚽")
  
  if menuChoice == 1 then
    -- Feature 1: Hit the ball
    hitTheBall(batsman)
    gg.sleep(1000)
    showMainMenu()
    
  elseif menuChoice == 2 then
    -- Feature 2: Update SAR stat
    updateSarStat(batsman)
    gg.sleep(1000)
    showMainMenu()
    
  elseif menuChoice == 3 then
    -- Monitor SAR continuously
    monitorSarStat(batsman)
    
  elseif menuChoice == 4 then
    -- View current stats
    viewPlayerStats(batsman)
    gg.sleep(1500)
    showMainMenu()
    
  elseif menuChoice == 5 then
    -- Search by SAR value
    searchPlayerAddress()
    gg.sleep(1000)
    showMainMenu()
    
  elseif menuChoice == 6 then
    -- Advanced search
    advancedSearch()
    gg.sleep(1000)
    showMainMenu()
    
  elseif menuChoice == 7 then
    -- Show information
    gg.alert("🏏 DREAM CRICKET 2025 - GAME GUARDIAN SCRIPT\n\n" ..
      "Version: 2.0\n" ..
      "Features:\n" ..
      "• Hitting Ball = +6 Runs\n" ..
      "• SAR Conversion = 40→90→9999\n" ..
      "• Real-time Monitoring\n" ..
      "• Memory Search & Edit\n\n" ..
      "Instructions:\n" ..
      "1. Search for your player address\n" ..
      "2. Use Hit Ball to score\n" ..
      "3. Monitor SAR changes\n" ..
      "4. Watch automatic conversion!")
    gg.sleep(2000)
    showMainMenu()
    
  elseif menuChoice == 8 then
    -- Exit script
    gg.alert("👋 Exiting Dream Cricket Script")
    os.exit()
  end
end

-- ============================================================================
-- SCRIPT EXECUTION
-- ============================================================================

-- Start the script
initializeScript()
showMainMenu()
