local t = require("tests.t")
local S = {}

function S.test_luajit()
    t.truthy(jit ~= nil, "debe ejecutarse con LuaJIT de LÖVE")
    t.eq(_VERSION, "Lua 5.1")
end

function S.test_love_version()
    local major, minor = love.getVersion()
    t.eq(major, 11)
    t.eq(minor, 5)
end

function S.test_seeded_generator_is_reproducible()
    local a = love.math.newRandomGenerator(42)
    local b = love.math.newRandomGenerator(42)
    for _ = 1, 10 do t.eq(a:random(6), b:random(6)) end
end

return S
