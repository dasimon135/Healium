local CanCureMagic = false
local CanCureDisease = false
local CanCurePoison = false
local CanCureCurse = false

local Cures = { }
local OffensiveCures = { }
local CuresCount = 0

local function AddSpell(spellID)
	local name = Healium_GetSpellName(spellID)
	if name then
		for _, existingName in ipairs(Healium_Spell.BaseName) do
			if existingName == name then return end
		end
		table.insert(Healium_Spell.BaseName, name)
	end
end

-- Spells cast on an enemy, offered on the Arena frame's buttons only.
-- An unknown ID simply adds nothing, rather than leaving a nameless entry.
local function AddHostileSpell(spellID)
	local name = Healium_GetSpellName(spellID)
	if name then
		table.insert(Healium_HostileSpell.Name, name)
	end
end

-- An offensive dispel, keyed by spell name like Cures, mapping to the aura
-- dispel types it strips from an enemy.  Only the four types the Aura
-- Container filters understand are useful here, so Enrage-only removals
-- (Soothe, Shiv) are deliberately absent: they would never match.
local function AddOffensiveCure(spellID, dispelTypes)
	local name = Healium_GetSpellName(spellID)
	if name then
		OffensiveCures[name] = dispelTypes
	end
end

local function Count(tab)
	local cnt = 0
	
	for _, k in pairs(tab) do
		cnt = cnt + 1
	end
	
	return cnt
end

local function InitForeverClassSpells(class)
	if class == "DRUID" then
		AddSpell(5185)  -- Healing Touch
		AddSpell(774)   -- Rejuvenation
		AddSpell(8936)  -- Regrowth
		AddSpell(48438) -- Wild Growth
		AddSpell(8946)  -- Cure Poison
		AddSpell(2782)  -- Remove Curse
		AddSpell(2893)  -- Abolish Poison
		AddSpell(1126)  -- Mark of the Wild
		AddSpell(467)   -- Thorns
		AddSpell(29166) -- Innervate
		AddSpell(21849) -- Gift of the Wild
		AddSpell(20484) -- Rebirth
		AddSpell(50769) -- Revive

		local name = Healium_GetSpellName(2782)
		if name then Cures[name] = { CanCureCurse = true } end
		name = Healium_GetSpellName(2893)
		if name then Cures[name] = { CanCurePoison = true } end
		name = Healium_GetSpellName(8946)
		if name then Cures[name] = { CanCurePoison = true } end
		return true
	end

	if class == "PRIEST" then
		AddSpell(2050)  -- Lesser Heal
		AddSpell(139)   -- Renew
		AddSpell(2054)  -- Heal
		AddSpell(2061)  -- Flash Heal
		AddSpell(596)   -- Prayer of Healing
		AddSpell(2060)  -- Greater Heal
		AddSpell(32546) -- Binding Heal
		AddSpell(401859) -- Prayer of Mending
		AddSpell(47540) -- Penance
		AddSpell(528)   -- Cure Disease
		AddSpell(552)   -- Abolish Disease
		AddSpell(527)   -- Dispel Magic
		AddSpell(1243)  -- Power Word: Fortitude
		AddSpell(17)    -- Power Word: Shield
		AddSpell(14752) -- Divine Spirit
		AddSpell(21562) -- Prayer of Fortitude
		AddSpell(27681) -- Prayer of Spirit
		AddSpell(2006)  -- Resurrection

		local name = Healium_GetSpellName(527)
		if name then Cures[name] = { CanCureMagic = true } end
		name = Healium_GetSpellName(528)
		if name then Cures[name] = { CanCureDisease = true } end
		name = Healium_GetSpellName(552)
		if name then Cures[name] = { CanCureDisease = true } end
		return true
	end

	if class == "SHAMAN" then
		AddSpell(331)   -- Healing Wave
		AddSpell(8004)  -- Lesser Healing Wave
		AddSpell(1064)  -- Chain Heal
		AddSpell(408521) -- Riptide
		AddSpell(526)   -- Cure Poison
		AddSpell(2870)  -- Cure Disease
		AddSpell(2008)  -- Ancestral Spirit

		local name = Healium_GetSpellName(526)
		if name then Cures[name] = { CanCurePoison = true } end
		name = Healium_GetSpellName(2870)
		if name then Cures[name] = { CanCureDisease = true } end
		return true
	end

	if class == "PALADIN" then
		AddSpell(635)   -- Holy Light
		AddSpell(633)   -- Lay on Hands
		AddSpell(19750) -- Flash of Light
		AddSpell(20473) -- Holy Shock
		AddSpell(1152)  -- Purify
		AddSpell(4987)  -- Cleanse
		AddSpell(19740) -- Blessing of Might
		AddSpell(19742) -- Blessing of Wisdom
		AddSpell(19977) -- Blessing of Light
		AddSpell(1022)  -- Blessing of Protection
		AddSpell(1044)  -- Blessing of Freedom
		AddSpell(1038)  -- Blessing of Salvation
		AddSpell(19752) -- Divine Intervention
		AddSpell(6940)  -- Blessing of Sacrifice
		AddSpell(20217) -- Blessing of Kings
		AddSpell(25782) -- Greater Blessing of Might
		AddSpell(25894) -- Greater Blessing of Wisdom
		AddSpell(25890) -- Greater Blessing of Light
		AddSpell(25895) -- Greater Blessing of Salvation
		AddSpell(25898) -- Greater Blessing of Kings
		AddSpell(7328)  -- Redemption

		local name = Healium_GetSpellName(1152)
		if name then Cures[name] = { CanCurePoison = true, CanCureDisease = true } end
		name = Healium_GetSpellName(4987)
		if name then
			Cures[name] = { CanCurePoison = true, CanCureDisease = true, CanCureMagic = true }
		end
		return true
	end

	return false
end

-- These spellIDs are from wowhead
function Healium_InitSpells(class, race)
	local CureName
	Healium_DebugPrint("Healium_InitSpells class = " .. class .. " race = " .. race)
	
	-- clear cures
	Healium_Spell.BaseName = {}
	Healium_Spell.Name = {}
	Healium_Spell.Rank = {}
	Healium_Spell.DisplayName = {}
	Healium_Spell.Icon = {}
	Healium_Spell.ID = {}

	Healium_HostileSpell.Name = {}
	Healium_HostileSpell.Icon = {}
	Healium_HostileSpell.ID = {}

	Cures = {}
	OffensiveCures = {}

	-- Forever has its own lists and no Arena frame, so it returns before the
	-- hostile spells below are offered.
	if Healium_IsForever and InitForeverClassSpells(class) then
		if race == "Draenei" then AddSpell(59547) end
		CuresCount = Count(Cures)
		return
	end


	-- Init spell list
	if (class == "DRUID") then 
		AddSpell(774)		-- Rejuvenation
		AddSpell(8936)		-- Regrowth
		AddSpell(33763)		-- Lifebloom
		AddSpell(5185)		-- Healing Touch
		AddSpell(18562)		-- Swiftmend
		AddSpell(48438)		-- Wild Growth
		AddSpell(88423)		-- Nature's Cure
		AddSpell(102342)	-- Ironbark
		AddSpell(102351)	-- Cenarion Ward
		AddSpell(2782)		-- Remove Corruption
		AddSpell(20484)		-- Rebirth (battle rez)
		AddSpell(50769)		-- Revive (rez)
		AddSpell(50464)     -- Nourish
		AddSpell(203651)    -- Overgrowth
		AddSpell(29166)     -- Innervate	

		-- Druid Remove Corruption, retail version.. retail version can cure poision too?
		CureName = Healium_GetSpellName(2782) 
		if CureName then 
			Cures[CureName] = { 
				CanCurePoison = true, 
				CanCureCurse = true,
			}
		end
		
		-- Druid Nature's Cure		
		CureName = Healium_GetSpellName(88423)
		if CureName then 
			Cures[CureName] = { 
				CanCurePoison = true, 
				CanCureCurse = true,
				CanCureMagic = true,
			}
		end		
	end

	if (class == "PRIEST") then 
		AddSpell(527)		-- Purify		
		AddSpell(213634)	-- Purify Disease (shadow spec)
		AddSpell(139)		-- Renew
		AddSpell(2061)		-- Flash Heal
		AddSpell(2060)		-- Heal
		AddSpell(32546)		-- Binding Heal
		AddSpell(596)		-- Prayer of Healing
		AddSpell(33076)		-- Prayer of Mending
		AddSpell(200829)	-- Plea
		AddSpell(186263)	-- Shadow Mend
		AddSpell(34861)		-- Circle of Healing
		AddSpell(17)		-- Power Word: Shield
		AddSpell(152118)	-- Clarity of Will
		AddSpell(47788)		-- Guardian Spirit
		AddSpell(47540)		-- Penance
		AddSpell(2050)     	-- Holy Word: Serenity		
		AddSpell(121135)	-- Cascade (not sure if correct Cascade)
		AddSpell(2006)		-- Resurrection (rez)
		AddSpell(194509)    -- Power Word: Radiance
		AddSpell(33206)     -- Pain Suppression
		AddSpell(47536)     -- Rapture

		-- Priest Purify, retail version
		CureName = Healium_GetSpellName(527)
		if CureName then 
			Cures[CureName] = { 
				CanCureDisease = IsPlayerSpell(390632), -- Purify can only cure disease if the player has the "improved purify" talent
				CanCureMagic = true 
			}
		end					
		
		-- Priest Purify Disease, retail version
		CureName = Healium_GetSpellName(213634)
		if CureName then
			Cures[CureName] = {
				CanCureDisease = true,
			}
		end

	end

	if (class == "SHAMAN") then
		AddSpell(51886)		-- Cleanse Spirit	
		AddSpell(77130)		-- Purify Spirit
		AddSpell(8004)		-- Healing Surge
		AddSpell(77472)     -- Healing Wave		
		AddSpell(1064)		-- Chain Heal		
		AddSpell(61295)		-- Riptide		
		AddSpell(974)		-- Earth Shield
		AddSpell(16188)		-- Nature's Swiftness
		AddSpell(73685)		-- Unleash Life
		AddSpell(2008)		-- Ancestral Spirit (rez)
		
		-- Shaman Cleanse Spirit
		CureName = Healium_GetSpellName(51886)
		if CureName then 
			Cures[CureName] = { 
				CanCureCurse = true,
			} 
		end
		
		-- Shaman Purify Spirit
		CureName = Healium_GetSpellName(77130)
		if CureName then
			Cures[CureName] = {
				CanCureCurse = true,
				CanCureMagic = true
			}
		end		
	end

	if (class == "PALADIN") then
		AddSpell(19750) -- Flash of Light
		AddSpell(20473) -- Holy Shock
		AddSpell(633) 	-- Lay on Hands
		AddSpell(4987) 	-- Cleanse
		AddSpell(213644) -- Cleanse Toxins
		AddSpell(1022)	-- Hand of Protection
		AddSpell(1038)	-- Hand of Salvation
		AddSpell(1044)	-- Hand of Freedom
		AddSpell(6940) -- Blessing of Sacrifice		
		AddSpell(53563)	-- Beacon of Light
		AddSpell(200025) -- Beacon of Virtue
		AddSpell(20925)	-- Sacred Shield
		AddSpell(85673)	-- Word of Glory
		AddSpell(82326) -- Holy Light
		AddSpell(85222)	-- Light of Dawn
		AddSpell(82327)	-- Holy Radiance
		AddSpell(114163) -- Eternal Flame
		AddSpell(114039) -- Hand of Purity
		AddSpell(114165) -- Holy Prism
		AddSpell(114916) -- Execution Sentence
		AddSpell(7328) -- Redemption (rez)
		AddSpell(183998) -- Light of the Martyr
		AddSpell(391054) -- Intercession
		AddSpell(204018) -- blessing of spellwarding
		
		-- Paladin Cleanse Toxins
		CureName = Healium_GetSpellName(213644)
		if CureName then 
			Cures[CureName] = {
				CanCurePoison = true, 
				CanCureDisease = true,		
			}		
		end
		
		-- Paladin Cleanse -- classic and retail
		CureName = Healium_GetSpellName(4987)
		if CureName then 
			Cures[CureName] = {	
				CanCurePoison = true, 
				CanCureDisease = true,
				CanCureMagic = true
			}
		end
	end
	
	if (class == "MAGE") then
		AddSpell(475) -- Remove Curse

		CureName = Healium_GetSpellName(475)
		if CureName then 
			Cures[CureName] = {	
				CanCureCurse = true, 
			}
		end		
	end
	
	if (class == "EVOKER") then
		AddSpell(364343) -- Echo
		AddSpell(360995) -- Verdant Embrace
		AddSpell(355913) -- Emerald Blossom
		AddSpell(361469) -- Living Flame
		AddSpell(355936) -- Dream Breath
		AddSpell(360823) -- Naturalize
		AddSpell(361227) -- Return 
		AddSpell(365585) -- Expunge
		AddSpell(374251) -- Cauterizing Flame
		AddSpell(367226) -- Spiritbloom
		AddSpell(367364) -- Reversion
		AddSpell(357170) -- Time Dilation
		AddSpell(370665) -- Rescue
	
		-- Naturalize
		CureName = Healium_GetSpellName(360823)
		if CureName then 
			Cures[CureName] = {	
				CanCureMagic = true, 
				CanCurePoison = true, 					
			}
		end
		
		-- Expunge
		CureName = Healium_GetSpellName(365585)
		if CureName then 
			Cures[CureName] = {	
				CanCurePoison = true, 					
			}
		end

		-- Cauterizing Flame			
		CureName = Healium_GetSpellName(374251)
		if CureName then 
			Cures[CureName] = {	
				CanCurePoison = true, 
				CanCureDisease = true,
				CanCureCurse = true, 					
			}
		end				

	end	

	if (class == "MONK") then
		AddSpell(116694) 	-- Surging Mist
		AddSpell(115175)	-- Soothing Mist
		AddSpell(115151)	-- Renewing Mist
		AddSpell(116841)	-- Tiger's Lust
		AddSpell(116849)	-- Life Cocoon
		AddSpell(124682) 	-- Enveloping Mist
--		AddSpell(115310)	-- Revival (has cures, but is AOE)
		AddSpell(116670)	-- Vivify
		AddSpell(115450)	-- Detox 		
		AddSpell(115178)	-- Resuscitate (rez)
--		AddSpell(124081)	-- zen pulse now a passive
		AddSpell(197945)	-- mistwalk	
	
		-- Monk Detox
		CureName = Healium_GetSpellName(115450)
		if CureName then 
			Cures[CureName] = {
				CanCurePoison = true, 
				CanCureDisease = true,
				CanCureMagicFunc = function() return (Healium_GetSpecialization() == 2) end	-- if monk is mistweaver then Detox cures magic
			}
		end		
	end

	if (class == "DEATHKNIGHT") then
		AddSpell(61999) 		-- Raise Ally (battle rez)
	end
	
	if (race == "Draenei") then -- race isn't in all uppercase like class
		AddSpell(59547)		-- Gift of the Naaru
	end

	--[[
	Hostile spell list, offered on the Arena frame's buttons only.

	The rule for this list is deliberately narrow, and the same for every class:
	offensive dispel, interrupt, targeted crowd control, and the debuffs you
	apply to a second enemy.  Damage rotations belong on the action bars, and
	area effects have no unit to be cast on from a frame.  Anything left out can
	still be dragged from the spellbook onto a button, which works for any spell.

	Spell IDs checked against Wowhead for retail 12.1 on 2026-09-06.  A spell the
	character has not learned is skipped when the spellbook is scanned, so a
	spell that later moves or is removed just stops being offered.
	]]
	if (class == "DEATHKNIGHT") then
		AddHostileSpell(47528)		-- Mind Freeze
		AddHostileSpell(47476)		-- Strangulate
		AddHostileSpell(221562)		-- Asphyxiate
		AddHostileSpell(45524)		-- Chains of Ice
		AddHostileSpell(49576)		-- Death Grip
	end

	if (class == "DEMONHUNTER") then
		AddHostileSpell(183752)		-- Disrupt
		AddHostileSpell(278326)		-- Consume Magic
		AddHostileSpell(217832)		-- Imprison
		AddHostileSpell(211881)		-- Fel Eruption

		AddOffensiveCure(278326, { Magic = true })
	end

	if (class == "DRUID") then
		AddHostileSpell(106839)		-- Skull Bash
		AddHostileSpell(78675)		-- Solar Beam
		AddHostileSpell(2908)		-- Soothe (Enrage only, so no offensive cure entry)
		AddHostileSpell(33786)		-- Cyclone
		AddHostileSpell(339)		-- Entangling Roots
		AddHostileSpell(2637)		-- Hibernate
		AddHostileSpell(8921)		-- Moonfire
	end

	if (class == "EVOKER") then
		AddHostileSpell(351338)		-- Quell
		AddHostileSpell(360806)		-- Sleep Walk
		AddHostileSpell(358385)		-- Landslide
	end

	if (class == "HUNTER") then
		AddHostileSpell(147362)		-- Counter Shot
		AddHostileSpell(187707)		-- Muzzle
		AddHostileSpell(19801)		-- Tranquilizing Shot
		AddHostileSpell(19577)		-- Intimidation
		AddHostileSpell(1513)		-- Scare Beast
		AddHostileSpell(5116)		-- Concussive Shot

		-- Tranquilizing Shot removes an Enrage and a Magic effect; only the
		-- Magic half can be matched by an aura filter.
		AddOffensiveCure(19801, { Magic = true })
	end

	if (class == "MAGE") then
		AddHostileSpell(2139)		-- Counterspell
		AddHostileSpell(30449)		-- Spellsteal
		AddHostileSpell(118)		-- Polymorph

		AddOffensiveCure(30449, { Magic = true })
	end

	if (class == "MONK") then
		AddHostileSpell(116705)		-- Spear Hand Strike
		AddHostileSpell(115078)		-- Paralysis
		AddHostileSpell(116095)		-- Disable
	end

	if (class == "PALADIN") then
		AddHostileSpell(96231)		-- Rebuke
		AddHostileSpell(853)		-- Hammer of Justice
		AddHostileSpell(20066)		-- Repentance
		AddHostileSpell(10326)		-- Turn Evil
	end

	if (class == "PRIEST") then
		AddHostileSpell(528)		-- Dispel Magic
		AddHostileSpell(15487)		-- Silence
		AddHostileSpell(64044)		-- Psychic Horror
		AddHostileSpell(605)		-- Mind Control
		AddHostileSpell(589)		-- Shadow Word: Pain
		AddHostileSpell(34914)		-- Vampiric Touch
		AddHostileSpell(204197)		-- Purge the Wicked
		AddHostileSpell(375901)		-- Mindgames

		AddOffensiveCure(528, { Magic = true })
	end

	if (class == "ROGUE") then
		AddHostileSpell(1766)		-- Kick
		AddHostileSpell(2094)		-- Blind
		AddHostileSpell(6770)		-- Sap
		AddHostileSpell(1833)		-- Cheap Shot
		AddHostileSpell(408)		-- Kidney Shot
		AddHostileSpell(703)		-- Garrote
		AddHostileSpell(5938)		-- Shiv (Enrage only, so no offensive cure entry)
	end

	if (class == "SHAMAN") then
		AddHostileSpell(57994)		-- Wind Shear
		AddHostileSpell(370)		-- Purge
		AddHostileSpell(51514)		-- Hex
		AddHostileSpell(188389)		-- Flame Shock
		AddHostileSpell(196840)		-- Frost Shock

		AddOffensiveCure(370, { Magic = true })
	end

	if (class == "WARLOCK") then
		AddHostileSpell(5782)		-- Fear
		AddHostileSpell(710)		-- Banish
		AddHostileSpell(6789)		-- Mortal Coil
		AddHostileSpell(1714)		-- Curse of Tongues
		AddHostileSpell(702)		-- Curse of Weakness
		AddHostileSpell(172)		-- Corruption
		AddHostileSpell(980)		-- Agony
		AddHostileSpell(30108)		-- Unstable Affliction
	end

	if (class == "WARRIOR") then
		AddHostileSpell(6552)		-- Pummel
		AddHostileSpell(107570)		-- Storm Bolt
		AddHostileSpell(1715)		-- Hamstring
		AddHostileSpell(64382)		-- Shattering Throw
	end

	CuresCount = Count(Cures)
end


local function GetCanCureMagic(cure)
	local flag = nil
	
	if cure.CanCureMagic then 
		flag = true
	elseif cure.CanCureMagicFunc ~= nil then 	
		flag = cure.CanCureMagicFunc()
	end
	
	return flag
end

function Healium_UpdateCures()
	local Profile = Healium_GetProfile()
	
	-- Handle Cures
	CanCureMagic = false
	CanCureDisease = false
	CanCurePoison = false
	CanCureCurse = false	

	if CuresCount > 0 then
		for i=1, Profile.ButtonCount,1 do
			local spell = Profile.SpellNames[i]
			local cure = Cures[spell]
			if cure ~= nil then
				if GetCanCureMagic(cure) then CanCureMagic = true end
				if cure.CanCureDisease then CanCureDisease = true end
				if cure.CanCurePoison then CanCurePoison = true end
				if cure.CanCureCurse then CanCureCurse = true end
			end
		end
	end
	
end

--debuffType is expected to be a return value from the wow api UnitDebuff()
function Healium_CanCureDebuff(debuffType)
	if   ( (debuffType == "Curse") and CanCureCurse) or
	     ( (debuffType == "Disease") and CanCureDisease) or
		 ( (debuffType == "Magic") and CanCureMagic) or
		 ( (debuffType == "Poison") and CanCurePoison) then	
		 return true
	end
	
	return false
end

function Healium_ShowDebuffButtons(Profile, frame, debuffTypes)

	for i=1, Profile.ButtonCount,1 do
		local button = frame.buttons[i]	
		
		if button then 
			local spell = Profile.SpellNames[i]
			local cure = Cures[spell]
			local flag
			local debuffColor 
			
			if cure ~= nil then
				if debuffTypes["Curse"] and cure.CanCureCurse then
					flag = true
					debuffColor = Healium_DebuffTypeColor["Curse"] 
				elseif debuffTypes["Disease"] and cure.CanCureDisease then
					flag = true
					debuffColor = Healium_DebuffTypeColor["Disease"]
				elseif debuffTypes["Magic"] and GetCanCureMagic(cure) then
					flag = true
					debuffColor = Healium_DebuffTypeColor["Magic"]
				elseif debuffTypes["Poison"] and cure.CanCurePoison then
					flag = true
					debuffColor = Healium_DebuffTypeColor["Poison"]
				elseif debuffTypes["Secret"] then
					flag = true
					debuffColor = Healium_DebuffTypeColor["Secret"]
				else 
					flag = false
				end
			end
			
			local curseBar = button.CurseBar
			
			if flag then
				curseBar:SetBackdropBorderColor(debuffColor.r, debuffColor.g, debuffColor.b)
				curseBar:SetAlpha(1)
				curseBar.hasDebuf = true
			else
				if curseBar.hasDebuf then
					curseBar:SetAlpha(0)
					curseBar.hasDebuf = nil
				end
			end
		end
	end
end

function Healium_DebugCures()
	Healium_DebugPrint(Cures)
	Healium_Print("CanCureMagic = " .. tostring(CanCureMagic))
	Healium_Print("CanCureDisease = " .. tostring(CanCureDisease))
	Healium_Print("CanCurePoison = " .. tostring(CanCurePoison))
	Healium_Print("CanCureCurse = " .. tostring(CanCureCurse))
end

-- Returns the dispel types handled by a configured cure spell.  Retail 12.1
-- Aura Containers can consume this non-aura configuration safely, allowing
-- Blizzard to select the matching debuff without Healium reading aura data.
function Healium_GetCureDispelTypes(spellName)
	local cure = spellName and Cures[spellName]
	if not cure then return nil end

	local dispelTypes = {}
	if GetCanCureMagic(cure) then dispelTypes.Magic = true end
	if cure.CanCureDisease then dispelTypes.Disease = true end
	if cure.CanCurePoison then dispelTypes.Poison = true end
	if cure.CanCureCurse then dispelTypes.Curse = true end
	return dispelTypes
end

-- Returns the dispel types an offensive dispel removes from an enemy, for the
-- Arena frame's Aura Containers.  Mirrors Healium_GetCureDispelTypes.
function Healium_GetOffensiveDispelTypes(spellName)
	local cure = spellName and OffensiveCures[spellName]
	if not cure then return nil end

	local dispelTypes = {}
	for dispelType in pairs(cure) do dispelTypes[dispelType] = true end
	return dispelTypes
end
