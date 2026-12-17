RegisterBuff({
	Name = "buff_overpower",
	PrintName = "Overpower",
	Icon = "icon16/lightning.png",
	Category = "combat",
	Duration = 5,
	Desc = function(Power) return "Next melee hit is a critical hit and deals " .. Power .. "% more damage" end,
})

RegisterBuff({
	Name = "buff_bloodrush",
	PrintName = "Bloodrush",
	Icon = "icon16/fire.png",
	Category = "combat",
	Duration = 8,
	Desc = function(Power) return Power .. "% more melee damage" end,
	Hooks = {
		damage_mod = function(ply, Power, Damage)
			if ply:IsMelee() then Damage = Damage * (1 + Power / 100) end
			return Damage
		end,
	},
})

RegisterBuff({
	Name = "buff_huntersfocus",
	PrintName = "Hunter's Focus",
	Icon = "icon16/star.png",
	Category = "combat",
	Duration = 8,
	Desc = function(Power) return Power .. "% more ranged damage" end,
	Hooks = {
		damage_mod = function(ply, Power, Damage)
			if not ply:IsMelee() then Damage = Damage * (1 + Power / 100) end
			return Damage
		end,
	},
})

RegisterBuff({
	Name = "buff_skirmisher",
	PrintName = "Skirmisher",
	Icon = "icon16/weather_lightning.png",
	Category = "combat",
	Duration = 4,
	MoveSpeed = 1,
	Desc = function(Power) return "+" .. Power .. " movement speed" end,
})

RegisterBuff({
	Name = "buff_bladedancer",
	PrintName = "Blade Dancer",
	Icon = "icon16/arrow_rotate_clockwise.png",
	Category = "combat",
	Duration = 4,
	Desc = function(Power) return "Attacking " .. Power .. "% faster" end,
	Hooks = {
		firerate_mod = function(ply, Power, FireRate)
			if FireRate then FireRate = FireRate * (1 + Power / 100) end
			return FireRate
		end,
	},
})

RegisterBuff({
	Name = "buff_laststand",
	PrintName = "Last Stand",
	Icon = "icon16/exclamation.png",
	Category = "combat",
	Duration = 5,
	Desc = function() return "Taking half damage" end,
	Hooks = {
		damage_taken_mod = function(ply, Power, Damage, entAttacker)
			if Damage then Damage = Damage * 0.5 end
			return Damage, entAttacker
		end,
	},
})

RegisterBuff({
	Name = "buff_warbanner",
	PrintName = "War Banner",
	Icon = "icon16/transmit.png",
	Category = "combat",
	Duration = 6,
	Desc = function(Power) return Power .. "% more damage" end,
	Hooks = {
		damage_mod = function(ply, Power, Damage)
			return Damage * (1 + Power / 100)
		end,
	},
})

RegisterBuff({
	Name = "buff_gravenwall",
	PrintName = "The Gravenmark Wall",
	Icon = "icon16/building.png",
	Category = "combat",
	Duration = 8,
	Desc = function(Power) return "Taking " .. Power .. "% less damage. Blocks, parries and dodges heal 5% health" end,
	Hooks = {
		damage_taken_mod = function(ply, Power, Damage, entAttacker)
			if Damage then Damage = Damage * (1 - Power / 100) end
			return Damage, entAttacker
		end,
		on_avoid = function(ply, Power, strKind, entAttacker)
			if SERVER then ply:HealPercent(5) end
			return strKind, entAttacker
		end,
	},
})

RegisterBuff({
	Name = "buff_windstep",
	PrintName = "Wind Step",
	Icon = "icon16/weather_clouds.png",
	Category = "combat",
	Duration = 6,
	Desc = function(Power) return "+" .. Power .. "% dodge chance and attacking " .. Power .. "% faster" end,
	Hooks = {
		dodge_chance_mod = function(ply, Power, flChance)
			return flChance + Power
		end,
		firerate_mod = function(ply, Power, FireRate)
			if FireRate then FireRate = FireRate * (1 + Power / 100) end
			return FireRate
		end,
	},
})

RegisterBuff({
	Name = "buff_gravenmarkeye",
	PrintName = "Eye of the Gravenmark",
	Icon = "icon16/eye.png",
	Category = "combat",
	Duration = 8,
	Desc = function(Power) return "Every ranged hit is a critical hit and ranged attacks are " .. Power .. "% faster" end,
	Hooks = {
		crit_chance_mod = function(ply, Power, flChance, entVictim)
			if not ply:IsMelee() then flChance = 100 end
			return flChance, entVictim
		end,
		firerate_mod = function(ply, Power, FireRate)
			if FireRate and not ply:IsMelee() then FireRate = FireRate * (1 + Power / 100) end
			return FireRate
		end,
	},
})

RegisterBuff({
	Name = "buff_bannerrally",
	PrintName = "Rallied",
	Icon = "icon16/flag_red.png",
	Category = "combat",
	Duration = 10,
	Desc = function(Power) return Power .. "% more damage" end,
	Hooks = {
		damage_mod = function(ply, Power, Damage)
			return Damage * (1 + Power / 100)
		end,
	},
})
