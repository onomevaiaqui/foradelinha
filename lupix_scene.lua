require "sprites"
local Scene = {}
local function sprite(path)
  local value = Sprites
  for part in string.gmatch(path or "", "[^/]+") do
    if type(value) ~= "table" then return nil end
    value = value[part]
  end
  return value
end
function Scene.draw(scene, camera_x, camera_y)
  camera_x, camera_y = camera_x or 0, camera_y or 0
  for _, entity in ipairs(scene.entities or {}) do
    if entity.visible ~= false then
      ui.camera(math.floor(camera_x * (entity.parallax_x or 1)),
        math.floor(camera_y * (entity.parallax_y or 1)))
      if entity.tilemap then
        for _, layer in ipairs(entity.tilemap.layer_order or {}) do
          local tilemap = entity.tilemap
          local data = tilemap[layer.name]
          if data and data.chunks then
            local origin_x, origin_y = entity.x or 0, entity.y or 0
            local camera_x = math.floor((camera_x or 0) * (entity.parallax_x or 1))
            local camera_y = math.floor((camera_y or 0) * (entity.parallax_y or 1))
            for _, chunk in ipairs(data.chunks) do
              local left = origin_x + chunk.x - camera_x
              local top = origin_y + chunk.y - camera_y
              local right = left + chunk.width * tilemap.metadata.tile_size
              local bottom = top + chunk.height * tilemap.metadata.tile_size
              if right > 0 and bottom > 0 and left < 480 and top < 270 then
                ui.map(chunk.data, origin_x + chunk.x, origin_y + chunk.y)
              end
            end
          elseif data then
            ui.map(data, entity.x or 0, entity.y or 0)
          end
        end
      end
      if entity.sprite then
        local ref = sprite(entity.sprite)
        if ref then ui.spr(ref, entity.x, entity.y) end
      end
    end
  end
  ui.camera(camera_x, camera_y)
end
function Scene.cell_index(map, x, y, origin_x, origin_y)
  local m = map and map.metadata
  if not m or m.tile_size <= 0 then return nil end
  local col = math.floor((x - (origin_x or 0)) / m.tile_size)
  local row = math.floor((y - (origin_y or 0)) / m.tile_size)
  if col < 0 or row < 0 or col >= m.width or row >= m.height then return nil end
  return row * m.width + col + 1
end
function Scene.solid_at(map, x, y, origin_x, origin_y)
  local index = Scene.cell_index(map, x, y, origin_x, origin_y)
  return index ~= nil and map.collision[index] == true or false
end
function Scene.area_at(map, x, y, origin_x, origin_y)
  local index = Scene.cell_index(map, x, y, origin_x, origin_y)
  return index and map.areas[index] or nil
end
function Scene.instantiate(prefab, x, y, id_prefix)
  local result, ids = {}, {}
  x, y, id_prefix = x or 0, y or 0, id_prefix or "instance_"
  for _, entity in ipairs(prefab.entities or {}) do ids[entity.id] = id_prefix .. tostring(entity.id) end
  for _, entity in ipairs(prefab.entities or {}) do
    local copy = {}
    for key, value in pairs(entity) do copy[key] = value end
    copy.id = ids[entity.id]
    copy.parent = entity.parent and ids[entity.parent] or nil
    if not entity.parent then copy.x, copy.y = (entity.x or 0) + x, (entity.y or 0) + y end
    result[#result + 1] = copy
  end
  return result
end
return Scene