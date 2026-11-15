local M = { default_clip = "idle", clips = {
  ["idle"] = { sprite = "sprites/lx_1e40583d5b02", frame_width = 15, frame_height = 16, trim_x = 0, trim_y = 0, trim_width = 14, trim_height = 16, columns = 17, first_frame = 0, frame_count = 5, fps = 8, loop = true, frames = {
    { x = 8, y = 7, width = 14, height = 16, offset_x = 0, offset_y = 0, sprite = "sprites/lx_1e40583d5b02", export_x = 0, export_y = 0 },
    { x = 40, y = 7, width = 14, height = 16, offset_x = 0, offset_y = 0, sprite = "sprites/lx_227847d6446e", export_x = 0, export_y = 0 },
    { x = 72, y = 8, width = 14, height = 15, offset_x = 0, offset_y = 1, sprite = "sprites/lx_15c7dddd388e", export_x = 0, export_y = 0 },
    { x = 104, y = 8, width = 15, height = 15, offset_x = 0, offset_y = 1, sprite = "sprites/lx_7f4d8f61a7ea", export_x = 0, export_y = 0 },
    { x = 136, y = 8, width = 14, height = 15, offset_x = 0, offset_y = 1, sprite = "sprites/lx_cd0899ad9409", export_x = 0, export_y = 0 },
  } },
  ["run"] = { sprite = "sprites/lx_1e40583d5b02", frame_width = 15, frame_height = 17, trim_x = 0, trim_y = 0, trim_width = 14, trim_height = 17, columns = 17, first_frame = 0, frame_count = 8, fps = 14, loop = true, frames = {
    { x = 8, y = 38, width = 14, height = 17, offset_x = 0, offset_y = 0, sprite = "sprites/lx_dc8a71d87dee", export_x = 0, export_y = 0 },
    { x = 40, y = 39, width = 14, height = 16, offset_x = 0, offset_y = 1, sprite = "sprites/lx_bf973ce94fcc", export_x = 0, export_y = 0 },
    { x = 72, y = 38, width = 14, height = 17, offset_x = 0, offset_y = 0, sprite = "sprites/lx_638228889b85", export_x = 0, export_y = 0 },
    { x = 104, y = 37, width = 15, height = 16, offset_x = 0, offset_y = 1, sprite = "sprites/lx_dddb4bd0e249", export_x = 0, export_y = 0 },
    { x = 136, y = 38, width = 14, height = 17, offset_x = 0, offset_y = 0, sprite = "sprites/lx_bf92e5f1464f", export_x = 0, export_y = 0 },
    { x = 168, y = 39, width = 14, height = 16, offset_x = 0, offset_y = 1, sprite = "sprites/lx_0ce2e115b898", export_x = 0, export_y = 0 },
    { x = 200, y = 38, width = 14, height = 17, offset_x = 0, offset_y = 0, sprite = "sprites/lx_b432831784e5", export_x = 0, export_y = 0 },
    { x = 232, y = 37, width = 15, height = 16, offset_x = 0, offset_y = 1, sprite = "sprites/lx_78fe4db393c1", export_x = 0, export_y = 0 },
  } },
  ["jump"] = { sprite = "sprites/lx_1e40583d5b02", frame_width = 15, frame_height = 16, trim_x = 0, trim_y = 0, trim_width = 14, trim_height = 16, columns = 17, first_frame = 0, frame_count = 2, fps = 8, loop = true, frames = {
    { x = 8, y = 167, width = 14, height = 16, offset_x = 0, offset_y = 0, sprite = "sprites/lx_e3305a91f065", export_x = 0, export_y = 0 },
    { x = 40, y = 168, width = 15, height = 16, offset_x = 0, offset_y = 0, sprite = "sprites/lx_d5a026eb1a9f", export_x = 0, export_y = 0 },
  } },
  ["dash"] = { sprite = "sprites/lx_1e40583d5b02", frame_width = 15, frame_height = 16, trim_x = 0, trim_y = 0, trim_width = 15, trim_height = 16, columns = 17, first_frame = 0, frame_count = 4, fps = 8, loop = true, frames = {
    { x = 7, y = 135, width = 15, height = 16, offset_x = 0, offset_y = 0, sprite = "sprites/lx_565204f1f188", export_x = 0, export_y = 0 },
    { x = 39, y = 135, width = 15, height = 16, offset_x = 0, offset_y = 0, sprite = "sprites/lx_3524e2a73b0a", export_x = 0, export_y = 0 },
    { x = 71, y = 135, width = 15, height = 16, offset_x = 0, offset_y = 0, sprite = "sprites/lx_a67151272758", export_x = 0, export_y = 0 },
    { x = 103, y = 135, width = 15, height = 16, offset_x = 0, offset_y = 0, sprite = "sprites/lx_3524e2a73b0a", export_x = 0, export_y = 0 },
  } },
  ["climb"] = { sprite = "sprites/lx_1e40583d5b02", frame_width = 15, frame_height = 17, trim_x = 1, trim_y = 2, trim_width = 13, trim_height = 15, columns = 17, first_frame = 0, frame_count = 8, fps = 16, loop = true, frames = {
    { x = 11, y = 72, width = 13, height = 15, offset_x = 1, offset_y = 2, sprite = "sprites/lx_04f0c4621cce", export_x = 0, export_y = 0 },
    { x = 43, y = 72, width = 15, height = 16, offset_x = 0, offset_y = 1, sprite = "sprites/lx_d9bb4ca7768e", export_x = 0, export_y = 0 },
    { x = 75, y = 71, width = 15, height = 17, offset_x = 0, offset_y = 0, sprite = "sprites/lx_89017c620eb9", export_x = 0, export_y = 0 },
    { x = 107, y = 72, width = 14, height = 16, offset_x = 0, offset_y = 1, sprite = "sprites/lx_b3be80aa2b25", export_x = 0, export_y = 0 },
    { x = 138, y = 72, width = 13, height = 15, offset_x = 1, offset_y = 2, sprite = "sprites/lx_507f8f6fa21f", export_x = 0, export_y = 0 },
    { x = 168, y = 72, width = 15, height = 16, offset_x = 0, offset_y = 1, sprite = "sprites/lx_f47503f2865e", export_x = 0, export_y = 0 },
    { x = 200, y = 71, width = 15, height = 17, offset_x = 0, offset_y = 0, sprite = "sprites/lx_1c019cc71f8e", export_x = 0, export_y = 0 },
    { x = 233, y = 72, width = 14, height = 16, offset_x = 0, offset_y = 1, sprite = "sprites/lx_cd12460450db", export_x = 0, export_y = 0 },
  } },
} }
return M
