require "sprites"
local Scene = require "lupix_scene"
local Runtime = {}
local current_scene, entry_script, transition_data
local frame_scripts = {}
local ready_scripts = setmetatable({}, { __mode = "k" })
local run_entity_ready_callbacks
local focused_ui_id = nil
local camera_x, camera_y = 0, 0
local camera_initialized = false
local camera_manual = false
world = { entities = {}, maps = {} }
input = {}
animation = {}
-- Keep Preview watch calls source-compatible; the console has no debugger UI.
debugger = { watch = function(name, value) end }
camera = {}
function camera.visible_size() return 480, 270 end
scene = {}
local actions = {
  ["move_left"] = { (LEFT or 4), },
  ["move_right"] = { (RIGHT or 2), },
  ["move_up"] = { (UP or 1), },
  ["move_down"] = { (DOWN or 3), },
  ["jump"] = { (BTN_Z or 7), },
  ["run"] = { (BTN_E or 8), },
  ["dash"] = { (BTN_G or 11), },
  ["interact"] = { (BTN_X or 6), },
  ["pause"] = { (BTN_START or 15), },
}
local animation_sets = {
  ["animations/Player_anim.animations.json"] = require("anm_player__10347491"),
}
local scenes = {
  ["scenes/Main.scene.json"] = require("scn_main_e5d44358"),
}
local sprite_sizes = {
  ["sprites/lx_3524e2a73b0a"] = { 15, 16 },
  ["sprites/lx_638228889b85"] = { 14, 17 },
  ["sprites/lx_0ce2e115b898"] = { 14, 16 },
  ["sprites/lx_d9bb4ca7768e"] = { 15, 16 },
  ["sprites/lx_f47503f2865e"] = { 15, 16 },
  ["sprites/lx_dc8a71d87dee"] = { 14, 17 },
  ["sprites/lx_227847d6446e"] = { 14, 16 },
  ["sprites/lx_a67151272758"] = { 15, 16 },
  ["sprites/lx_78fe4db393c1"] = { 15, 16 },
  ["sprites/lx_04f0c4621cce"] = { 13, 15 },
  ["sprites/lx_b3be80aa2b25"] = { 14, 16 },
  ["sprites/lx_dddb4bd0e249"] = { 15, 16 },
  ["sprites/lx_1e40583d5b02"] = { 14, 16 },
  ["sprites/lx_b432831784e5"] = { 14, 17 },
  ["sprites/lx_7f4d8f61a7ea"] = { 15, 15 },
  ["sprites/lx_e3305a91f065"] = { 14, 16 },
  ["sprites/lx_cd12460450db"] = { 14, 16 },
  ["sprites/lx_89017c620eb9"] = { 15, 17 },
  ["sprites/lx_507f8f6fa21f"] = { 13, 15 },
  ["sprites/lx_cd0899ad9409"] = { 14, 15 },
  ["sprites/lx_565204f1f188"] = { 15, 16 },
  ["sprites/lx_bf973ce94fcc"] = { 14, 16 },
  ["sprites/lx_bf92e5f1464f"] = { 14, 17 },
  ["sprites/lx_d5a026eb1a9f"] = { 15, 16 },
  ["sprites/lx_15c7dddd388e"] = { 14, 15 },
  ["sprites/lx_1c019cc71f8e"] = { 15, 17 },
  ["sprites/lx_55937a7ebfcf"] = { 32, 48 },
  ["sprites/lx_121302fc7d6c"] = { 256, 144 },
  ["sprites/lx_25f429ecdf25"] = { 256, 144 },
}

local function find_sprite(path)
  local value = Sprites
  for part in string.gmatch((path or ""):gsub("\\\\", "/"), "[^/]+") do
    if type(value) ~= "table" then return nil end
    value = value[part]
  end
  return value
end
local function action_down(name, pressed)
  local list = actions[name]
  if not list then return false end
  for _, button in ipairs(list) do
    if (pressed and ui.btnp(button)) or (not pressed and ui.btn(button)) then return true end
  end
  return false
end
function input.down(name) return action_down(name, false) end
function input.pressed(name) return action_down(name, true) end
function camera.set(x, y)
  camera_x, camera_y = x or 0, y or 0
  camera_initialized = true
  camera_manual = true
  ui.camera(camera_x, camera_y)
end
ui.sprite = function(path, x, y, flip)
  local sprite = find_sprite(path)
  if not sprite then error("ui.sprite: sprite ausente: " .. tostring(path)) end
  ui.spr(sprite, x, y, flip or false)
end
ui.sprite_region = function(path, sx, sy, sw, sh, x, y, w, h, flip)
  local sprite = find_sprite(path)
  if not sprite then error("ui.sprite_region: sprite ausente: " .. tostring(path)) end
  -- The Lupi SDK only draws a whole sprite via ui.spr. Arbitrary
  -- source rectangles and scaling exist in Preview, not on device.
  -- Animation exports are already one cropped PNG per pose, so
  -- their valid calls have a full-image source rectangle here.
  -- Lupi sprite handles do not expose width or height. The exporter
  -- records the dimensions of the PNG actually written to the package.
  local key = (path or ""):gsub("\\\\", "/")
  local size = sprite_sizes[key]
  local source_width, source_height = size and size[1], size and size[2]
  if not source_width or not source_height then
    error("ui.sprite_region: dimensoes do sprite indisponiveis: " .. tostring(path))
  end
  sx, sy = tonumber(sx) or 0, tonumber(sy) or 0
  sw, sh = tonumber(sw) or source_width, tonumber(sh) or source_height
  w, h = tonumber(w) or sw, tonumber(h) or sh
  if sx ~= 0 or sy ~= 0 or sw ~= source_width or sh ~= source_height
    or w ~= source_width or h ~= source_height then
    error("Lupi nao suporta recorte ou escala arbitraria em ui.sprite_region; use um PNG ja recortado. Quadros do recurso de animacao sao preparados automaticamente.")
  end
  ui.spr(sprite, x, y, flip or false)
end
function animation.frame(resource, clip_name, index)
  local set = animation_sets[(resource or ""):gsub("\\\\", "/")]
  local clip = set and set.clips and set.clips[clip_name]
  local frame = clip and clip.frames and clip.frames[index]
  if not frame then return nil end
  return { sprite = frame.sprite, x = frame.export_x, y = frame.export_y,
    width = frame.width, height = frame.height, offset_x = frame.offset_x,
    offset_y = frame.offset_y, frame_width = clip.frame_width,
    frame_height = clip.frame_height, frame_count = clip.frame_count,
    fps = clip.fps, loop = clip.loop, index = index }
end
local function clone_entity(entity)
  local copy = {}
  for key, value in pairs(entity) do copy[key] = value end
  if type(entity.components) == "table" then
    copy.components = {}
    for _, component in ipairs(entity.components) do
      local component_copy = {}
      for key, value in pairs(component) do component_copy[key] = value end
      if type(component_copy.script_factory) == "function" then
        component_copy.script = component_copy.script_factory()
      end
      copy.components[#copy.components + 1] = component_copy
    end
  end
  return copy
end
local function setup_world(scene, preserved_entities)
  local entities = {}
  for _, source_entity in ipairs(scene.entities or {}) do
    local replaced = false
    for _, kept in ipairs(preserved_entities or {}) do
      if source_entity.id == kept.id or source_entity.name == kept.name then replaced = true; break end
    end
    if not replaced then entities[#entities + 1] = clone_entity(source_entity) end
  end
  for _, entity in ipairs(preserved_entities or {}) do entities[#entities + 1] = entity end
  world.entities, world.maps, frame_scripts = entities, {}, {}
  focused_ui_id = nil
  world.camera = nil
  camera_initialized = false
  camera_x, camera_y = 0, 0
  for _, entity in ipairs(world.entities) do
    if entity.tilemap then
      world.maps[#world.maps + 1] = { data = entity.tilemap, x = entity.x or 0, y = entity.y or 0 }
    end
    for _, component in ipairs(entity.components or {}) do
      if component.script then frame_scripts[#frame_scripts + 1] = { entity = entity, script = component.script } end
      if component.type == "Camera2D" and component.settings and not world.camera then
        world.camera = { owner = entity, settings = component.settings }
      end
    end
  end
end
local function update_camera()
  if camera_manual or not world.camera then return end
  local owner, settings = world.camera.owner, world.camera.settings
  local target = owner
  if settings.target_id and settings.target_id ~= "" then
    for _, entity in ipairs(world.entities) do if entity.id == settings.target_id then target = entity; break end end
  end
  local cx = (target.x or 0) + (target.width or 0) / 2 + (settings.offset_x or 0)
  local cy = (target.y or 0) + (target.height or 0) / 2 + (settings.offset_y or 0)
  local dw, dh = math.max(0, settings.dead_zone_width or 0), math.max(0, settings.dead_zone_height or 0)
  local left_x, right_x = camera_x + (480 - dw) / 2, camera_x + (480 + dw) / 2
  local top_y, bottom_y = camera_y + (270 - dh) / 2, camera_y + (270 + dh) / 2
  local next_x, next_y = camera_x, camera_y
  if cx < left_x then next_x = cx - (480 - dw) / 2 elseif cx > right_x then next_x = cx - (480 + dw) / 2 end
  if cy < top_y then next_y = cy - (270 - dh) / 2 elseif cy > bottom_y then next_y = cy - (270 + dh) / 2 end
  if dw <= 0 then next_x = cx - 240 end
  if dh <= 0 then next_y = cy - 135 end
  if settings.follow_x == false then next_x = camera_x end
  if settings.follow_y == false then next_y = camera_y end
  local l, t, r, b
  if settings.limits_to_scene then
    for _, map in ipairs(world.maps or {}) do
      local meta = map.data and map.data.metadata
      if meta and meta.width and meta.height and meta.tile_size then
        local ml, mt = map.x or 0, map.y or 0
        local mr, mb = ml + meta.width * meta.tile_size, mt + meta.height * meta.tile_size
        if mr > ml and mb > mt then
          l, t = l and math.min(l, ml) or ml, t and math.min(t, mt) or mt
          r, b = r and math.max(r, mr) or mr, b and math.max(b, mb) or mb
        end
      end
    end
  elseif settings.limits_enabled then
    l, t = settings.limit_left or 0, settings.limit_top or 0
    r, b = settings.limit_right or l + 480, settings.limit_bottom or t + 270
  end
  if l and t and r and b then
    next_x = r - l <= 480 and l + (r - l - 480) / 2 or math.max(l, math.min(r - 480, next_x))
    next_y = b - t <= 270 and t + (b - t - 270) / 2 or math.max(t, math.min(b - 270, next_y))
  end
  local smooth = math.max(0, settings.smoothing_seconds or 0)
  local alpha = smooth <= 0 and 1 or (1 - math.exp(-1 / (60 * smooth)))
  if not camera_initialized then
    camera_x, camera_y, camera_initialized = next_x, next_y, true
  else
    camera_x = camera_x + (next_x - camera_x) * alpha
    camera_y = camera_y + (next_y - camera_y) * alpha
  end
end
function scene.current() return current_scene end
function scene.take_data()
  local data = transition_data
  transition_data = nil
  return data
end
function scene.change(path, data)
  if type(path) ~= "string" then error("scene.change espera o caminho relativo de uma cena") end
  if data ~= nil and type(data) ~= "table" then error("scene.change espera dados de transição em uma tabela Lua") end
  path = path:gsub("\\\\", "/")
  local next_scene = scenes[path]
  if not next_scene then error("cena não exportada ou inexistente: " .. path) end
  if path == current_scene then return false end
  local previous_scene = current_scene
  if entry_script and type(entry_script.on_scene_exit) == "function" then entry_script.on_scene_exit(path) end
  current_scene = path
  local preserved_entities, kept_ids = {}, {}
  for _, entity in ipairs(world.entities or {}) do
    if entity.persistent then kept_ids[entity.id] = true end
  end
  local changed = true
  while changed do
    changed = false
    for _, entity in ipairs(world.entities or {}) do
      if entity.parent and kept_ids[entity.parent] and not kept_ids[entity.id] then
        kept_ids[entity.id], changed = true, true
      end
    end
  end
  for _, entity in ipairs(world.entities or {}) do
    if kept_ids[entity.id] then preserved_entities[#preserved_entities + 1] = entity end
  end
  setup_world(next_scene, preserved_entities)
  run_entity_ready_callbacks()
  transition_data = data
  if entry_script and type(entry_script.on_scene_enter) == "function" then entry_script.on_scene_enter(previous_scene, data) end
  return true
end
local function map_cell(map, x, y)
  local meta = map.data and map.data.metadata
  if not meta or meta.tile_size <= 0 then return nil end
  local col, row = math.floor((x - map.x) / meta.tile_size), math.floor((y - map.y) / meta.tile_size)
  if col < 0 or row < 0 or col >= meta.width or row >= meta.height then return nil end
  return row * meta.width + col + 1
end
function world.find(name_or_id)
  for _, entity in ipairs(world.entities) do
    if entity.id == name_or_id or entity.name == name_or_id then return entity end
  end
  return nil
end
function ui.focus(target)
  if target == nil then focused_ui_id = nil; return true end
  if type(target) == "string" then target = world.find(target) end
  if type(target) ~= "table" then return false end
  for _, component in ipairs(target.components or {}) do
    if component.type == "Botão UI" then focused_ui_id = target.id; return true end
  end
  return false
end
function ui.focused(target)
  if type(target) == "string" then target = world.find(target) end
  return type(target) == "table" and focused_ui_id ~= nil and target.id == focused_ui_id
end
function world.move(entity, x, y)
  if type(entity) == "string" then entity = world.find(entity) end
  if type(entity) ~= "table" or type(x) ~= "number" or type(y) ~= "number" then error("world.move espera entidade/nome e coordenadas x,y") end
  entity.x, entity.y = x, y
end
function world.overlap(a, b)
  if type(a) == "string" then a = world.find(a) end
  if type(b) == "string" then b = world.find(b) end
  if type(a) ~= "table" or type(b) ~= "table" then return false end
  return (a.x or 0) < (b.x or 0) + (b.width or 0) and (b.x or 0) < (a.x or 0) + (a.width or 0)
    and (a.y or 0) < (b.y or 0) + (b.height or 0) and (b.y or 0) < (a.y or 0) + (a.height or 0)
end
local function has_area_component(entity)
  for _, component in ipairs(entity.components or {}) do
    if component.type == "Area2D" then return true end
  end
  return false
end
local function area_matches(value, wanted)
  return wanted == nil or string.lower(tostring(value or "")) == string.lower(tostring(wanted))
end
function world.overlaps_area(entity, area_name)
  if type(entity) == "string" then entity = world.find(entity) end
  if type(entity) ~= "table" then return false end
  local left, top = entity.x or 0, entity.y or 0
  local width, height = entity.width or 0, entity.height or 0
  if width <= 0 or height <= 0 then return false end
  for _, map in ipairs(world.maps or {}) do
    local meta = map.data and map.data.metadata
    local tile_size = meta and meta.tile_size or 0
    if tile_size > 0 and meta.width > 0 and meta.height > 0 then
      local first_col = math.max(0, math.floor((left - (map.x or 0)) / tile_size))
      local last_col = math.min(meta.width - 1, math.floor((left + width - 0.0001 - (map.x or 0)) / tile_size))
      local first_row = math.max(0, math.floor((top - (map.y or 0)) / tile_size))
      local last_row = math.min(meta.height - 1, math.floor((top + height - 0.0001 - (map.y or 0)) / tile_size))
      for row = first_row, last_row do
        for col = first_col, last_col do
          local index = row * meta.width + col + 1
          local value = map.data.areas[index]
          if value ~= nil and area_matches(value, area_name) then return true end
        end
      end
    end
  end
  for _, target in ipairs(world.entities or {}) do
    if target ~= entity and has_area_component(target)
      and (area_name == nil or target.name == area_name or target.id == area_name)
      and world.overlap(entity, target) then return true end
  end
  return false
end
function world.solid_at(x, y)
  for _, map in ipairs(world.maps) do local index = map_cell(map, x, y); if index and map.data.collision[index] then return true end end
  return false
end
function world.solid_overlap(entity, x, y)
  if type(entity) == "string" then entity = world.find(entity) end
  if type(entity) ~= "table" then return false end
  x, y = x == nil and (entity.x or 0) or x, y == nil and (entity.y or 0) or y
  local collider = entity.collider or {}
  local shape = string.lower(tostring(collider.shape or "rectangle"))
  local offset_x, offset_y = collider.offset_x or 0, collider.offset_y or 0
  local width = collider.width and collider.width > 0 and collider.width or entity.width or 0
  local height = collider.height and collider.height > 0 and collider.height or entity.height or 0
  local left, top, right, bottom, center_x, center_y, radius
  if shape == "circle" then
    radius = collider.radius and collider.radius > 0 and collider.radius or math.min(width, height) / 2
    if radius <= 0 then return false end
    center_x, center_y = x + offset_x + width / 2, y + offset_y + height / 2
    left, top, right, bottom = center_x - radius, center_y - radius, center_x + radius, center_y + radius
  else
    if width <= 0 or height <= 0 then return false end
    left, top, right, bottom = x + offset_x, y + offset_y, x + offset_x + width, y + offset_y + height
  end
  for _, map in ipairs(world.maps or {}) do
    local meta = map.data and map.data.metadata
    local tile_size = meta and meta.tile_size or 0
    if tile_size > 0 and meta.width > 0 and meta.height > 0 then
      local map_x, map_y = map.x or 0, map.y or 0
      local first_col = math.max(0, math.floor((left - map_x) / tile_size))
      local last_col = math.min(meta.width - 1, math.floor((right - 0.0001 - map_x) / tile_size))
      local first_row = math.max(0, math.floor((top - map_y) / tile_size))
      local last_row = math.min(meta.height - 1, math.floor((bottom - 0.0001 - map_y) / tile_size))
      for row = first_row, last_row do
        for col = first_col, last_col do
          if map.data.collision[row * meta.width + col + 1] then
            if shape ~= "circle" then return true end
            local tile_left, tile_top = map_x + col * tile_size, map_y + row * tile_size
            local closest_x = math.max(tile_left, math.min(center_x, tile_left + tile_size))
            local closest_y = math.max(tile_top, math.min(center_y, tile_top + tile_size))
            local dx, dy = center_x - closest_x, center_y - closest_y
            if dx * dx + dy * dy < radius * radius then return true end
          end
        end
      end
    end
  end
  return false
end
function world.move_solid(entity, dx, dy)
  if type(entity) == "string" then entity = world.find(entity) end
  if type(entity) ~= "table" or type(dx) ~= "number" or type(dy) ~= "number"
    or dx ~= dx or dy ~= dy or math.abs(dx) > 480 or math.abs(dy) > 480 then
    error("world.move_solid espera entidade/nome e deslocamentos finitos entre -480 e 480 por quadro")
  end
  local start_x, start_y = entity.x or 0, entity.y or 0
  local x, y, hit_x, hit_y = start_x, start_y, false, false
  local function resolve_axis(delta, axis)
    if delta == 0 then return end
    local steps = math.max(1, math.ceil(math.abs(delta)))
    local amount = delta / steps
    for _ = 1, steps do
      local next_x, next_y = x, y
      if axis == "x" then next_x = x + amount else next_y = y + amount end
      if world.solid_overlap(entity, next_x, next_y) then
        if axis == "x" then hit_x = true else hit_y = true end
        break
      end
      x, y = next_x, next_y
    end
  end
  resolve_axis(dx, "x")
  resolve_axis(dy, "y")
  world.move(entity, x, y)
  return x - start_x, y - start_y, hit_x, hit_y
end
function world.area_at(x, y, area_name)
  local wanted = string.lower(tostring(area_name or ""))
  for _, map in ipairs(world.maps) do
    local index = map_cell(map, x, y)
    if index and string.lower(tostring(map.data.areas[index] or "")) == wanted then return true end
  end
  return false
end
local function draw_scene()
  for _, entity in ipairs(world.entities) do
    if entity.visible ~= false then
      -- Parallax is evaluated per entity by changing the hardware
      -- camera for that draw. Keep the entity in world coordinates;
      -- ui.map/ui.spr already subtract the active camera.
      local parallax_x = tonumber(entity.parallax_x) or 1
      local parallax_y = tonumber(entity.parallax_y) or 1
      local draw_camera_x = math.floor(camera_x * parallax_x)
      local draw_camera_y = math.floor(camera_y * parallax_y)
      ui.camera(draw_camera_x, draw_camera_y)
      if entity.tilemap then
        local tilemap = entity.tilemap
        if tilemap.render_layers then
          local origin_x, origin_y = entity.x or 0, entity.y or 0
          for _, layer in ipairs(tilemap.render_layers) do
            for _, chunk in ipairs(layer.chunks or {}) do
              local left = origin_x + chunk.x - draw_camera_x
              local top = origin_y + chunk.y - draw_camera_y
              local right = left + chunk.width * tilemap.metadata.tile_size
              local bottom = top + chunk.height * tilemap.metadata.tile_size
              if right > 0 and bottom > 0 and left < 480 and top < 270 then
                ui.map(chunk.data, origin_x + chunk.x, origin_y + chunk.y)
              end
            end
          end
        else
          -- Keep projects published with the original flat map
          -- shape readable by this runtime.
          for _, layer in ipairs(tilemap.layer_order or {}) do
            local data = tilemap[layer.name]
            if data then ui.map(data, entity.x or 0, entity.y or 0) end
          end
        end
      end
      local animated, animation_set = false, nil
      for _, component in ipairs(entity.components or {}) do
        if component.type == "Animação" then
          animated = true
          animation_set = component.animations
        end
      end
      local custom_animation_draw = false
      if animated then
        for _, behavior in ipairs(frame_scripts) do
          if behavior.entity == entity and behavior.script
            and type(behavior.script.draw) == "function" then
            custom_animation_draw = true
            break
          end
        end
      end
      -- A movement-only Lua behavior keeps component rendering.
      -- If an animated entity has its own draw(), that callback
      -- owns its pose; drawing the default pose too duplicates it.
      if entity.sprite and not animated then
        local sprite = find_sprite(entity.sprite)
        if sprite then ui.spr(sprite, entity.x or 0, entity.y or 0, false) end
      elseif animated and not custom_animation_draw then
        -- Match the editor's static pose preview: when an entity
        -- has animation metadata but no Lua drawing script yet,
        -- keep its first pose visible instead of hiding the sprite.
        -- Playback and state selection remain the user's Lua code.
        local clip_name = animation_set and animation_set.default_clip
        local clip = clip_name and animation_set.clips and animation_set.clips[clip_name]
        local frame = clip and clip.frames and clip.frames[1]
        local sprite = frame and find_sprite(frame.sprite)
        if sprite then
          ui.spr(sprite, (entity.x or 0) + (frame.offset_x or 0),
            (entity.y or 0) + (frame.offset_y or 0), false)
        elseif entity.sprite then
          sprite = find_sprite(entity.sprite)
          if sprite then ui.spr(sprite, entity.x or 0, entity.y or 0, false) end
        end
      end
      -- UI components draw in screen coordinates. Their rendering
      -- is automatic; button navigation/actions stay in user Lua.
      for _, component in ipairs(entity.components or {}) do
        if component.type == "Texto UI" then
          ui.camera()
          ui.print(component.text or "", entity.x or 0, entity.y or 0, 7)
        elseif component.type == "Botão UI" then
          local x, y = entity.x or 0, entity.y or 0
          local w, h = entity.width or 1, entity.height or 1
          local focused = entity.id == focused_ui_id
          ui.camera()
          ui.rectfill(x, y, x + w - 1, y + h - 1, 1)
          ui.rect(x, y, x + w - 1, y + h - 1, 7)
          if focused and w >= 4 and h >= 4 then ui.rect(x + 1, y + 1, x + w - 2, y + h - 2, 7) end
          ui.print(component.text or "", x + 4, y + math.max(0, math.floor((h - 8) / 2)), 7)
        end
      end
    end
  end
  -- Leave the normal camera active for the next Lua/UI drawing calls.
  ui.camera(camera_x, camera_y)
end
local function draw_script_callbacks(frame)
  -- Scripts may split simulation and rendering into update/draw.
  -- Keep draw after the scene's component pass so custom animation
  -- frames are visible over the static pose shown by the component.
  if entry_script and type(entry_script.draw) == "function" then entry_script.draw(frame) end
  for _, behavior in ipairs(frame_scripts) do
    if behavior.script and type(behavior.script.draw) == "function" then
      behavior.script.draw(frame, behavior.entity)
    end
  end
end
run_entity_ready_callbacks = function()
  -- Run only after the world helpers exist, matching Preview.
  -- Persistent entities keep their initialized state across rooms.
  for _, behavior in ipairs(frame_scripts) do
    local entity_ready = ready_scripts[behavior.entity]
    if not entity_ready then entity_ready = {}; ready_scripts[behavior.entity] = entity_ready end
    if not entity_ready[behavior.script] then
      entity_ready[behavior.script] = true
      if behavior.script and type(behavior.script.on_ready) == "function" then
        behavior.script.on_ready(behavior.entity)
      end
    end
  end
end
function Runtime.start(initial_scene, entry, initial_scene_path)
  entry_script = entry or {}
  current_scene = initial_scene_path
  setup_world(initial_scene)
  run_entity_ready_callbacks()
  if entry_script and type(entry_script.on_ready) == "function" then entry_script.on_ready() end
  if entry_script and type(entry_script.on_scene_enter) == "function" then
    entry_script.on_scene_enter(nil, nil)
  end
end
function Runtime.update(frame)
  camera_manual = false
  local drew_scene = false
  local native_cls = ui.cls
  ui.cls = function(color)
    if drew_scene then return end
    native_cls(color or 0)
    draw_scene()
    drew_scene = true
  end
  local ok, err = pcall(function()
    if entry_script and type(entry_script.update) == "function" then entry_script.update(frame) end
    for _, behavior in ipairs(frame_scripts) do
      if behavior.script and type(behavior.script.update) == "function" then behavior.script.update(frame, behavior.entity) end
    end
    update_camera()
    if not drew_scene then native_cls(0); draw_scene() end
    draw_script_callbacks(frame)
  end)
  ui.cls = native_cls
  if not ok then error(err) end
end
return Runtime