
--- PIXOES 
mobs:spawn({
	name = "ethereal_bosses:pixies_red",
	nodes = "air",
	neighbors = {"group:flower"},
	max_light = 7,
	chance = 4000,
	interval = 60,
	min_height = 0,
	max_height = 40,
	active_object_count = 4,
})


mobs:spawn({
	name = "ethereal_bosses:pixies_green",
	nodes = "air",
	neighbors = {"group:flower"},
	max_light = 7,
	chance = 4000,
	interval = 60,
	min_height = 0,
	max_height = 40,
	active_object_count = 4,
})


mobs:spawn({
	name = "ethereal_bosses:pixies_blue",
	nodes = "air",
	neighbors = {"group:flower"},
	max_light = 7,
	interval = 60,
	chance = 4000,
	min_height = 0,
	max_height = 40,
	active_object_count = 4,
})



--[[
mobs:spawn({
	name = "ethereal_bosses:elder",
	nodes = "group:soil",
	--neighbors = {"ethereal:illumishroom3"},
	max_light = 7,
	interval = 60,
	chance = 320000,
	min_height = 0,
	max_height = 200,
	active_object_count = 1,
})
--]]

-- SPAWNS DEF : ========================================

if core.get_modpath("ethereal") then

mobs:spawn({
	name = "ethereal_bosses:crazymushroom",
	nodes = {"ethereal:mushroom_dirt", "ethereal:mushroom"},
	max_light = 14,
	interval = 60,
	chance = 10000,
	max_height = 200,
	min_height = 0,
	active_object_count = 1,
})


mobs:spawn({
	name = "ethereal_bosses:heated",
	nodes = {"ethereal:fiery_dirt", "default:dry_dirt_with_dry_grass"},
	max_light = 10,
	interval = 90,
	chance = 10000,
	max_height = 200,
	min_height = 0,
	active_object_count = 1,
})


mobs:spawn({
	name = {"ethereal_bosses:frostyqueen"},
	nodes = {"ethereal:crystal", "ethereal:frost_leaves", "default:snow"},
	max_light = 14,
	interval = 60,
	chance = 10000,
	max_height = 200,
	min_height = 0,
	active_object_count = 1,
})


mobs:spawn({
	name = {"ethereal_bosses:icemonster"},
	nodes = {"ethereal:crystal", "ethereal:frost_leaves", "default:snow"},
	max_light = 14,
	interval = 60,
	chance = 5000,
	max_height = 200,
	min_height = 0,
	active_object_count = 1,
})



-- DEPTHS EYE
mobs:spawn({
	name = "ethereal_bosses:depthseye",
	nodes = {"air"},
	max_light = 7,
	interval = 60,
	chance = 5000,
	active_object_count = 1,
	max_height = -100,
})



-- FUNGS
mobs:spawn({
	name = "ethereal_bosses:fungs",
	nodes = {"ethereal:mushroom_dirt", "ethereal:mushroom", "group:mushroom"},
	min_light = 8,
	max_light = 14,
	interval = 60,
	chance = 1000,
	min_height = 0,
	max_height = 200,
	active_object_count = 4,
	
})



minetest.register_abm({
	label = "Gumba",
	nodenames = { "flowers:mushroom_brown" },
	interval = 5,
	chance = 10,
	action = function(pos)
	minetest.remove_node(pos)
	mobs:add_mob(pos, {
		name = "ethereal_bosses:fungs",
		child = true,
		--nametag = "Gumba",
		ignore_count = false -- ignores mob count per map area
	})
	end,
})



--- NATURE 
mobs:spawn({
	name = "ethereal_bosses:nature_guardian",
	nodes = "group:wood",
	min_light = 8,
	max_light = 14,
	chance = 5000,
	interval = 60,
	min_height = 0,
	max_height = 200,
	active_object_count = 1,
})



end



--- SUP MCL : ==============================================================
if core.get_modpath("mcl_core") then

mobs:spawn({
	name = "ethereal_bosses:crazymushroom",
	nodes = {"mcl_core:mycelium"},
	max_light = 7,
	interval = 60,
	chance = 300000,
	max_height = 200,
	min_height = 0,
})


mobs:spawn({
	name = "ethereal_bosses:heated",
	nodes = {"mcl_nether:netherrack","mcl_blackstone:blackstone"},
	max_light = 7,
	interval = 60,
	chance = 300000,
	--max_height = 200,
	min_height = -2500,
})


mobs:spawn({
	name = {"ethereal_bosses:frostyqueen"},
	nodes = {"mcl_core:snowblock"},
	max_light = 7,
	interval = 60,
	chance = 300000,
	max_height = 200,
})


-- DEPTHS EYE
mobs:spawn({
	name = "ethereal_bosses:depthseye",
	nodes = {"air"},
	max_light = 7,
	chance = 80000,
	active_object_count = 1,
	max_height = -10,
})



-- FUNGS
mobs:spawn({
	name = "ethereal_bosses:fungs",
	nodes = {"mcl_core:mycelium"},
	min_light = 8,
	max_light = 14,
	interval = 60,
	chance = 20000,
	min_height = 0,
	max_height = 200,
	
})





--- NATURE 
mobs:spawn({
	name = "ethereal_bosses:nature_guardian",
	nodes = "mcl_lush_caves:moss",
	min_light = 8,
	--max_light = 14,
	chance = 15000,
	min_height = -10,
	--max_height = 200,
})



end
