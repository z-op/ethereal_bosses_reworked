-- SOUNDS :
-- https://freesound.org/people/MadamVicious/sounds/218185/ (CC0)
-- https://freesound.org/people/satchdev/sounds/325411/ (CC0)
-- https://freesound.org/people/MadamVicious/sounds/347339/  (CC0)
--https://freesound.org/people/Omiranda14/sounds/790466/ (CC BY 4.0)

local S = core.get_translator("ethereal_bosses")

ethereal_bosses.frosty_queen_particles = core.settings:get_bool("frosty_queen_particles", true)

local function frosty_queem_part (pos)
core.add_particlespawner({
amount = 10, 
time = 1, 		    
minpos = {x = pos.x + 0.7 , y = pos.y, z = pos.z + 0.7},
maxpos = {x = pos.x - 0.7, y = pos.y + 2, z = pos.z - 0.7},		    
minvel = {x = 0, y = 1, z = 0}, 
maxvel = {x = 0, y = 1, z = 0},  
minacc = {x = -1, y = -1, z = -1},
maxacc = {x = 1, y = 1, z = 1}, 		    
minexptime = 1, 
maxexptime = 1,		     
minsize = 2,
maxsize = 3,		    
collisiondetection = false,
vertical = true, 
texture = "fqp.png", 
glow = 4, 
})
end

mobs:register_mob("ethereal_bosses:frostyqueen", {
	--nametag = "Frosty Queen Boss",
	type = "monster",
	passive = false,
	attack_npcs = false,
	--attack_type = "shoot",
	attack_type = "dogshoot",
	dogshoot_switch = 1,
	dogshoot_count_max = 2, 
	dogshoot_count2_max = 2, 
	shoot_interval = 15,
	shoot_offset = -1,
	arrow = "ethereal_bosses:snowflake",
	pathfinding = true,
	reach = 5,
	damage = 7.5, -- 20
	hp_min = 1500,
	hp_max = 1500,
	armor = 80,
	collisionbox = {-0.4, -0.2, -0.4, 0.4, 2, 0.4},
	visual = "mesh",
	visual_size = {x = 9, y = 9},
	mesh = "frosty_queen.b3d",
	--rotate = 180,
	textures = {
		{"frosty_queen.png"},
	},
	glow = 8,
	blood_texture = "fqp.png",
	makes_footstep_sound = true,
	sounds = {
		random = "girlsmile",
		--damage = "golpeada",
		attack = "ice_colide",
		death = "gameover",	
	},
	
	walk_velocity = 2,
	run_velocity = 4,
	jump_height = 1,
	stepheight = 1.1,
	floats = 0,
	view_range = 35,
	knock_back = false,
	drops = {
		  {name = "ethereal_bosses:aurora_crystal", chance = 1, min = 9, max = 9},
		  {name = "ethereal_bosses:frostyqueen_trophy", chance = 1, min = 1, max = 1},
	},
	water_damage = 0,
	lava_damage = 0,
	light_damage = 0,
	animation = {
		speed_run = 15,
		stand_start = 1,
		stand_end = 39,
		walk_start = 1,
		walk_end = 39,
		run_start = 1,
		run_end = 39,
		punch_start = 130,
		punch_end = 150,
		punch_loop = false,
		shoot_start =50,
		shoot_end = 90,
		shoo_loop = false,
		--shoot_start =101,
		--shoot_end = 120,
		die_start = 160,
		die_end = 200,	
	},
	--[[
	after_activate = function(self, staticdata, def, dtime)	  
	  if core.get_modpath("mcl_armor") then
	   self.damage = 2
         end
	end,
	]]
	
	do_custom = function(self, dtime)
	 if not ethereal_bosses.frosty_queen_particles then return end
           local fq_pos = self.object:get_pos()
           local current_time = core.get_us_time()
           
	   self.last_part_q = self.last_part_q or 0
	   	
           if current_time - self.last_part_q >= 2 * (10^6) then
	      self.last_part_q = current_time
	         frosty_queem_part (fq_pos)
	   end	    
	end,

	custom_attack = function(self, to_attack) -- Custom attacks by: TenPlus1 and Duckgo (In progress)

	 self.attack_count = (self.attack_count or 0) + 1
	  if self.attack_count < 3 then return end
	     self.attack_count = 0
	
	 self:set_animation("punch", true)
	 
	 local pos = self.attack:get_pos()
	 

        core.add_particlespawner({
	    amount = 10,
	    time = 0.5,
	    minpos = {x=pos.x + 2, y=pos.y + -1, z=pos.z + 2},
	    maxpos = {x=pos.x - 2, y=pos.y + 2, z=pos.z - 2},
	    minvel = {x=0, y=-0.2, z=0},
	    maxvel = {x=0, y=-0.2, z=0},
	    minacc = {x=0, y=0, z=0},
	    maxacc = {x=0, y=0, z=0},
	    minexptime = 1.5,
	    maxexptime = 1.5,
	    minsize = 5,
	    maxsize = 3,
	    collisiondetection = true,
	    vertical = false,
	    texture = "fqp.png",   
	    glow = 14,
	   }) 
            
	    return true
	end,					
})


-- ARROW -----------------------------------------------------------
mobs:register_arrow("ethereal_bosses:snowflake", {
	visual = "sprite",
	visual_size = {x = 1.5, y = 1.5},
	collisionbox = {-0.5,-0.5,-0.5, 0.5,0.5,0.5},
	velocity = 25,
	textures = {"fq_shoot_blank.png"},
	glow = 2,
	expire = 0.25,
	
	--[[
	on_activate = function(self, staticdata, dtime_s)
	   self.object:set_armor_groups({immortal = 1, fleshy = 100})	
	        	   
	   self.damage = 22	   
	   
	   if core.get_modpath("mcl_armor") then
	    self.damage = 4	  
           end
          
	end,
	]]
	
	--[[
	hit_player = function(self, player)
		player:punch(self.object, 1.0, {
			full_punch_interval = 0.5,
			damage_groups = {fleshy = 4},
		}, nil)
	end,
	]]
	
	
	hit_node = function(self, pos, node)
	 frosty_queem_part (pos)
	 core.add_entity(pos, "ethereal_bosses:icemonster")
	 core.sound_play("ice_colide", {pos = pos, gain = 1.5})
	end,
	
	
})

mobs:register_egg("ethereal_bosses:frostyqueen", S("Frosty Queen"), "eggsfrostyqueen.png", 0)

