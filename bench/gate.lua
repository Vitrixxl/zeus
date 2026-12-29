-- Strings, tables, closures, coroutines, metatables, numbers, errors, garbage collection.
local t = {}
for i = 1, 20000 do t[i] = (i * 7919) % 10007 end
table.sort(t)
local s = 0
for _, v in ipairs(t) do s = (s * 31 + v) % 1000000007 end
print(s, string.format("%.10g %5.2f %x", math.sin(1), 3.14159, 48879), ("abc"):rep(3, "-"), select("#", 1, 2, 3))
print(pcall(error, "x"), (select(2, pcall(function() local a = nil; return a.b end))):gsub("^[^:]*:", ""))
local c = coroutine.wrap(function(a) for i = 1, 3 do a = coroutine.yield(a * i) end return "end" end)
print(c(2), c(3), c(4), c(5))
print(("hello world from lua"):gsub("(%w+) (%w+)", "%2 %1"), ("k=v; a=b"):match("(%w)=(%w)"), string.pack("i4z", 7, "q"):byte(1, -1))
local V = setmetatable({}, { __call = function(_, x) return setmetatable({ x = x }, { __add = function(a, b) return a.x + b.x end, __lt = function(a, b) return a.x < b.x end }) end })
print(V(3) + V(4), V(1) < V(2), 7 // 2, -7 // 2, -7 % 3, 7.5 // 2, 1 << 40, 5 ~ 3, 10 / 4, 2 ^ 0.5)
local n, keep = 0, {}
for i = 1, 200000 do local x = { i, tostring(i) }; if i % 1000 == 0 then keep[#keep + 1] = x; n = n + #x[2] end end
collectgarbage()
print(n, #keep, keep[7][2], load("local a, b = ... return a * b + 1")(6, 7))
