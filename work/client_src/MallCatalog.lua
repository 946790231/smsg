-- Use the client's original tool descriptions and icons. Only actual offers open a purchase panel.
MallCatalog = {}
local pageSize = 12

function MallCatalog.init(owner)
    owner.catalogPage = 1
    local panel = owner.panel
    local scroll = panel.scroll_info
    local bottom = scroll.y
    scroll.y = bottom + 44
    scroll.view_h = scroll.view_h - 44
    local center = DirectorGetWinSize().width/2
    local y = bottom + 22
    owner.pageLabel = CreateLabel("",nil,20,ccc3(255,235,184))
    owner.pageLabel:setPosition(center,y)
    panel.layer:addChild(owner.pageLabel,2)
    local function arrow(direction, image, x)
        local button = createMenuItem(image,image,x,y,function()
            local page = owner.catalogPage + direction
            if page < 1 or page > owner.catalogPages then return end
            owner.catalogPage = page
            owner.g_listView_offy = nil
            ToolGoodUIPanel_freshList()
        end)
        panel.layer:addChild(button,2)
        return button
    end
    owner.prevPage = arrow(-1,"toprank/arrow_left_img.png",center-108)
    owner.nextPage = arrow(1,"toprank/arrow_right_img.png",center+108)
end

-- These five original tools belong in the hero shop. The similarly named 70001 is a sign-in reward.
local heroIds = {11015,11016,11017,11018,11019}
local vipIds = {}
for id=40033,40043 do table.insert(vipIds,id) end
local assigned = {}
for _,id in ipairs(heroIds) do assigned[id] = true end

for _,id in ipairs(vipIds) do assigned[id] = true end

local function offersWithPreviews(offers, ids, allOffers)
    local list, seen, settings = {}, {}, {}
    for _,offer in ipairs(offers or {}) do
        table.insert(list,offer)
        seen[offer.tool_Id or 0] = true
    end
    for _,offer in ipairs(allOffers or {}) do seen[offer.tool_Id or 0] = true end
    for _,row in ipairs(DataManager.mallCatalog or {}) do settings[row.id] = row end
    for _,id in ipairs(ids) do
        if not seen[id] then
            local tool = StaticDataManager.getToolById(id)
            if tool then
                table.insert(list,{catalog=settings[id] or {id=id},good_Name=tool.name,
                    good_Desc=tool.description,smallIcon=tool.icon,money_Num="",
                    need_VipLevel=ids == vipIds and id-40032 or nil})
            end
        end
    end
    return list
end

function MallCatalog.heroOffers(offers)
    return offersWithPreviews(offers,heroIds)
end

function MallCatalog.vipOffers(offers)
    return offersWithPreviews(offers,vipIds,DataManager.getVipGoodList())
end

function MallCatalog.page(owner, offers)
    local seen = {}
    for _,offer in ipairs(offers) do seen[offer.tool_Id or 0] = true end
    local total = #offers
    local first = (owner.catalogPage-1)*pageSize+1
    local page = {}
    for i=first,math.min(#offers,first+pageSize-1) do table.insert(page,offers[i]) end
    for _,row in ipairs(DataManager.mallCatalog or {}) do
        if not seen[row.id] and not assigned[row.id] then
            total = total+1
            if total >= first and total < first+pageSize then
                local tool = StaticDataManager.getToolById(row.id)
                table.insert(page,{catalog=row,good_Name=tool and tool.name or row.name,
                    good_Desc=tool and tool.description or "",smallIcon=tool and tool.icon or "common/default_hero_icon.png",money_Num=""})
            end
        end
    end
    owner.catalogPages = math.max(1,math.ceil(total/pageSize))
    owner.pageLabel:setString(owner.catalogPage.." / "..owner.catalogPages)
    owner.prevPage:setVisible(owner.catalogPage>1)
    owner.nextPage:setVisible(owner.catalogPage<owner.catalogPages)
    return page
end

function MallCatalog.detail(item)
    local row = item.catalog
    local desc = item.good_Desc ~= item.good_Name and ("\n"..item.good_Desc) or ""
    DialogPanel.ShowMsg(item.good_Name..desc.."\n数量："..(row.quantity or "—").."    每日次数："..(row.dailyLimit or "—"),1)
end
