local base_pixie = {
    type = "npc",
    passive = true,
    attack_type = "dogfight",
    owner_loyal = true,
    pathfinding = true,
    reach = 1,
    hp_min = 80,
    hp_max = 80,
    armor = 100,
    collisionbox = {-0.3, -0.5, -0.3, 0.3, 0.1, 0.3},
    visual = "mesh",
    visual_size = {x = 7, y = 7},
    mesh = "pixies.b3d",
    makes_footstep_sound = false,
    sounds = {
        random = "pixies",
    },
    fly = true,
    fly_in = "air",
    walk_velocity = 2,
    run_velocity = 4,
    jump_height = 3,
    stepheight = 1.1,
    floats = 0,
    view_range = 35,
    drops = {},
    water_damage = 1,
    lava_damage = 2,
    light_damage = 0,
    glow = 8,
    owner = "",
    order = "follow",
    animation = {
        speed_normal = 30,
        stand_start = 1,
        stand_end = 8,
        fly_start = 1,
        fly_end = 8,
        walk_start = 1,
        walk_end = 8,
        run_start = 1,
        run_end = 8,
    },
    follow = {"ethereal_bosses:nectar"},
    flower_nodes = {"group:flower"},
    -- Максимальная высота полёта над поверхностью
    max_flight_height = 32,

    do_custom = function(self, dtime)
        local pos = self.object:get_pos()
        if not pos then return end

        -- === ВАЖНО: Совместимость со старыми мобами ===
        -- Если пикси уже существует в мире, у неё может не быть этого поля.
        -- Используем локальную переменную со значением по умолчанию.
        local max_flight_height = self.max_flight_height or 32

        -- === 1. ПРОВЕРКА ВЫСОТЫ (OPTIMIZATION) ===
        -- Проверяем землю не каждый кадр, а раз в секунду
        self.ground_check_timer = (self.ground_check_timer or 0) + dtime
        if self.ground_check_timer > 1.0 then
            self.ground_check_timer = 0

            -- Ищем землю вниз лучом (raycast)
            local ray = minetest.raycast(
                {x=pos.x, y=pos.y, z=pos.z},
                {x=pos.x, y=pos.y - max_flight_height - 5, z=pos.z},
                false,
                true
            )
            local ground_y = nil

            for pointed_thing in ray do
                if pointed_thing.type == "node" then
                    local node = minetest.get_node(pointed_thing.under)
                    local def = minetest.registered_nodes[node.name]
                    if def and def.walkable then
                        ground_y = pointed_thing.under.y
                        break
                    end
                end
            end

            if ground_y then
                self.last_ground_y = ground_y
            else
                -- Если земли нет совсем, сбрасываем
                self.last_ground_y = nil
            end
        end

        -- Расчет предельной высоты
        local max_y
        if self.last_ground_y then
            max_y = self.last_ground_y + max_flight_height
        else
            -- Если земля не найдена, плавно снижаемся
            max_y = pos.y - 1
        end

        -- Если пикси выше крыши - принудительно опускаем
        if pos.y > max_y then
            local vel = self.object:get_velocity()
            if vel.y > -2 then
                self.object:set_velocity({x = vel.x, y = -2, z = vel.z})
            end
            self:set_animation("fly")
            return
        end

        -- === 2. ЛОГИКА РАЗЛЕТА (ANTI-STACKING) ===
        local objects = minetest.get_objects_inside_radius(pos, 1.5)
        local separation_vel = {x = 0, y = 0, z = 0}
        local neighbors_count = 0

        for _, obj in ipairs(objects) do
            local ent = obj:get_luaentity()
            if ent and ent.name == self.name and obj ~= self.object then
                local opos = obj:get_pos()
                local dir = vector.direction(opos, pos)
                separation_vel.x = separation_vel.x + dir.x
                separation_vel.y = separation_vel.y + dir.y
                separation_vel.z = separation_vel.z + dir.z
                neighbors_count = neighbors_count + 1
            end
        end

        if neighbors_count > 0 then
            separation_vel = vector.normalize(separation_vel)
            self.object:add_velocity({
                x = separation_vel.x * 0.5,
                y = separation_vel.y * 0.5,
                z = separation_vel.z * 0.5
            })
        end

        -- === 3. ПРИРУЧЕННЫЕ (СЛЕДОВАНИЕ) ===
        if self.tamed and self.owner and self.owner ~= "" then
            local owner = minetest.get_player_by_name(self.owner)
            if owner then
                local opos = owner:get_pos()
                if opos then
                    local dist = vector.distance(pos, opos)

                    if dist > 4 then
                        local target_pos = {
                            x = opos.x + math.random(-2, 2),
                            y = opos.y + 1.5 + math.random(-1, 1),
                            z = opos.z + math.random(-2, 2)
                        }

                        -- ОГРАНИЧЕНИЕ ВЫСОТЫ
                        if target_pos.y > max_y then
                            target_pos.y = max_y - 1
                        end

                        if dist > self.view_range then
                            target_pos = opos
                            if target_pos.y > max_y then target_pos.y = max_y - 1 end
                        end

                        self:yaw_to_pos(target_pos)
                        self:set_velocity(self.run_velocity)
                        self:set_animation("fly")

                        local vel = self.object:get_velocity()
                        if target_pos.y > pos.y + 0.5 and vel.y < 1 then
                            vel.y = 2
                            self.object:set_velocity(vel)
                        end
                    else
                        self:set_animation("stand")
                        if math.random(50) == 1 then
                            local new_y = pos.y + math.random(-1, 1)
                            if new_y > max_y then new_y = max_y - 1 end

                            self.object:add_velocity({
                                x = math.random(-1, 1),
                                y = new_y - pos.y,
                                z = math.random(-1, 1)
                            })
                        end
                    end
                end
            end
            return
        end

        -- === 4. НЕПРИРУЧЕННЫЕ (ЦВЕТЫ) ===
        local flower_nodes = self.flower_nodes or {"group:flower"}
        local flower_pos = minetest.find_node_near(pos, 20, flower_nodes)

        if flower_pos then
            local dist_to_flower = vector.distance(pos, flower_pos)

            if dist_to_flower > 3 then
                local target_pos = {
                    x = flower_pos.x + math.random(-1, 1),
                    y = flower_pos.y + 1.0 + math.random(-0.5, 0.5),
                    z = flower_pos.z + math.random(-1, 1)
                }

                -- ОГРАНИЧЕНИЕ ВЫСОТЫ
                if target_pos.y > max_y then
                    target_pos.y = max_y - 1
                end

                self:yaw_to_pos(target_pos)
                self:set_velocity(self.walk_velocity)
                self:set_animation("fly")

                local vel = self.object:get_velocity()
                if target_pos.y > pos.y + 0.2 and vel.y < 1 then
                    vel.y = 1
                    self.object:set_velocity(vel)
                end
            else
                -- Порхание у цветка
                if math.random(100) <= 20 then
                    local vy = math.random(-1, 1)
                    if pos.y + vy > max_y then vy = -1 end

                    self.object:add_velocity({
                        x = math.random(-1, 1),
                        y = vy,
                        z = math.random(-1, 1)
                    })
                    self:set_animation("fly")
                else
                    self:set_velocity(0)
                    self:set_animation("stand")
                end
            end
        else
            -- Удаление если нет игроков
            local players = minetest.get_connected_players()
            local too_far = true
            for _, player in ipairs(players) do
                if vector.distance(pos, player:get_pos()) <= self.view_range * 2 then
                    too_far = false
                    break
                end
            end
            if too_far then
                mobs:remove(self, true)
                return false
            end
        end
    end,

    on_rightclick = function(self, clicker)
        if mobs:feed_tame(self, clicker, 8, true, true) then return end
        if mobs:protect(self, clicker) then return end
        if mobs:capture_mob(self, clicker, 50, 50, 90, false, nil) then return end

        if self.owner and self.owner == clicker:get_player_name() then
            if self.order ~= "stand" then
                self.order = "stand"
                self.state = "stand"
                self.object:set_velocity({x = 0, y = 0, z = 0})
                mobs:set_animation(self, "stand")
            else
                self.order = ""
                mobs:set_animation(self, "fly")
            end
        end
    end
}

-- Вспомогательная функция глубокого копирования таблицы
local function deep_copy(orig)
    local copy = {}
    for k, v in pairs(orig) do
        if type(v) == "table" then
            copy[k] = deep_copy(v)
        else
            copy[k] = v
        end
    end
    return copy
end

-- Синяя пикси
local pixie_blue = deep_copy(base_pixie)
pixie_blue.textures = {{"pixies.png"}}
pixie_blue.damage = 3

mobs:register_mob("ethereal_bosses:pixies_blue", pixie_blue)
mobs:register_egg("ethereal_bosses:pixies_blue", "Pixies Blue", "pixies_blue_egg.png", 0)

-- Красная пикси
local pixie_red = deep_copy(base_pixie)
pixie_red.textures = {{"pixies_vermelho.png"}}
pixie_red.damage = 2

mobs:register_mob("ethereal_bosses:pixies_red", pixie_red)
mobs:register_egg("ethereal_bosses:pixies_red", "Pixies Red", "pixies_red_egg.png", 0)

-- Зелёная пикси
local pixie_green = deep_copy(base_pixie)
pixie_green.textures = {{"pixies_verde.png"}}
pixie_green.damage = 2

mobs:register_mob("ethereal_bosses:pixies_green", pixie_green)
mobs:register_egg("ethereal_bosses:pixies_green", "Pixies Green", "pixies_green_egg.png", 0)
