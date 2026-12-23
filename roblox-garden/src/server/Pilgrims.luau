--!strict
-- Pilgrims ask for particular crops and pay well for them.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared.Net)
local Rules = require(Shared.Rules)
local Sessions = require(script.Parent.Sessions)

type Session = Sessions.Session

local Pilgrims = {}

function Pilgrims.refresh(session: Session, now: number)
	local profile = session.profile
	if now < profile.ordersAt then
		return
	end
	profile.ordersAt = now + Rules.ORDER_SECONDS
	profile.orders = {}
	for index = 1, Rules.ORDERS do
		profile.orders[index] = Rules.newOrder(profile, Sessions.id(session), Sessions.rng)
	end
	Sessions.touch(session, "orders", "ordersAt")
end

-- Hand over everything in the bag that this pilgrim still wants, cheapest first.
function Pilgrims.give(session: Session, orderId: any)
	local profile = session.profile
	for index, order in profile.orders do
		if order.id == orderId then
			local bag = table.clone(profile.bag)
			table.sort(bag, function(a, b)
				return Rules.value(a.c, a.s, a.m) < Rules.value(b.c, b.s, b.m)
			end)
			local taken = {}
			local gave = 0
			for _, line in order.lines do
				for _, item in bag do
					if line.have >= line.n then
						break
					end
					-- Mutated crops are kept back; they are worth more elsewhere.
					if item.c == line.c and not item.fav and #item.m == 0 and not taken[item.id] then
						taken[item.id] = true
						line.have += 1
						gave += 1
					end
				end
			end
			if gave == 0 then
				Sessions.toast(session.player, "You have no plain crops of that kind in your bag.", "bad")
				return
			end
			local keep = {}
			for _, item in profile.bag do
				if not taken[item.id] then
					table.insert(keep, item)
				end
			end
			profile.bag = keep
			local done = true
			for _, line in order.lines do
				done = done and line.have >= line.n
			end
			if done then
				table.remove(profile.orders, index)
				Sessions.addCoins(session, order.coins)
				Sessions.addFaith(session, order.faith)
				Sessions.count(session, "pilgrims")
				Net.tell:FireClient(session.player, "ordered", order.who, order.coins, order.faith)
			end
			Sessions.touch(session, "bag", "orders")
			return
		end
	end
end

return Pilgrims
