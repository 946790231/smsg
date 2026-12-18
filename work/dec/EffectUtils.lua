EffectUtils={}
require('LightBox')

function EffectUtils.DropFlash(pLayer,dropList,onEnsureCallback)
   	local winSize = DirectorGetWinSize()
    local layer = CCLayerColor:create(ccc4(0,0,0,180))
    pLayer:addChild(layer,1024)

	local x = winSize.width/2
	local y = winSize.height/2
	local y_offset = 180
    layer:setContentSize(CCSize(winSize.width,winSize.height))
    
    function remove_self()
        layer:removeFromParentAndCleanup(true)
    end
	
    function ontouch(e,x,y)
        return true
    end
	
    layer:registerScriptTouchHandler(ontouch,false,-128,true)
    layer:setTouchEnabled(true)


    local btn_list = {
		{pic="events/receive_awards_img.png",n="common/button154_normal.png",p="common/button154_pressed.png",x=winSize.width/2,y=120,func=function() if onEnsureCallback then onEnsureCallback() else remove_self() end end},
	}
	for k,v in ipairs(btn_list) do
		local btn = createMenuItem(v.n,v.p,v.x,v.y,v.func)
		layer:addChild(btn)
		local pic = CreateCCSprite(v.pic)
		pic:setPosition(v.x,v.y)
		layer:addChild(pic)
	end
    
    local BOX_X = 225
    local BOX_Y = 300


    local box,boxAction = ActionHelper.createFrameAnim("gift_box_open")
	box:setPosition(BOX_X,BOX_Y)
    layer:addChild(box)
    
	---- 创建 N 个 盒子
    local function createLightBoxs()
        local box_pic = CreateCCSprite("events/box_25.png")
    	box_pic:setPosition(BOX_X,BOX_Y)
        box_pic:setScale(2)
        layer:addChild(box_pic)
    
		if dropList then

			local heroList = dropList.hls and dropList.hls or {}--掉落武将列表
			local equipList = dropList.eqs and dropList.eqs or {}--掉落装备列表
			local toolList = dropList.tls and dropList.tls or {}--掉落材料列表
			
			local gold = dropList.gd and dropList.gd or 0
			local coin = dropList.co and dropList.co or 0
			local exp_value = dropList.exp and dropList.exp or 0
			local heroBag = dropList.hb and dropList.hb or 0
			local equipBag = dropList.eb and dropList.eb or 0
			
			
            local index = 0
            local card = nil
            local startX = 110
            local startY = 430
            
	        local function createLightBox(id,type,num)
	            local card = GetHeadByIdType(id,type,num)
	            local lightBox1 =  LightBox:new()
	            lightBox1:create(card)
	            
	            local x = startX+(index%3)*130
	            local y = startY+math.floor(index/3)*130
	            lightBox1:addToLayer(layer,x,y)
	            index= index + 1
	        end


	 		for i=1,#heroList do 
	            createLightBox(heroList[i].shid,3001)
			end

			for i=1,#equipList do 
				 createLightBox(equipList[i].seid,2001)
			end

			for i=1,#toolList do 
				 createLightBox(toolList[i].tid,1001)
			end
			
			if gold > 0 then
				createLightBox(0,1,gold)
			end
			
			if coin > 0 then
				createLightBox(0,2,coin)
			end
			
			if exp_value > 0 then
				createLightBox(0,5)
			end
			
			if heroBag > 0 then
				createLightBox(0,6,heroBag/5)
			end
			
			if equipBag > 0 then
				createLightBox(0,7,equipBag/5)
			end
		end

    end


    local  callfun  = CCCallFunc:create(createLightBoxs)
    local  arr = CCArray:create()
    arr:addObject(boxAction)
    arr:addObject(callfun)
    box:runAction(CCSequence:create(arr))
end


function EffectUtils.showAssaultEliteAction(_assault_list,scroll_view,layer,_index,dataLen,callback)
    local assault_list = _assault_list
    local show_next_index
    local scroll_index
	local setOffset = false
    local scroll_y_step = 1
	if not _index then 
		_index = #assault_list
        show_next_index = #assault_list
		setOffset = true
    else
        show_next_index = _index - 1 
		if show_next_index > 0 then
			scroll_y_step = assault_list[_index].scroll_index - assault_list[show_next_index].scroll_index
		end
    end
	
    if assault_list[show_next_index] then
		scroll_index = assault_list[show_next_index].scroll_index
		if #_assault_list > 2 then
			scroll_view:setContentOffset(ccp(0,scroll_view.view_h-scroll_view.item_h*dataLen)) --第四个位置
		else

		end	
		-- if scroll_index > 3 then
		-- 	scroll_view:setContentOffset(ccp(0,(scroll_index-dataLen)*scroll_view.item_h), not setOffset)
		-- else
		-- 	scroll_view:setContentOffset(ccp(0,scroll_view.view_h-scroll_view.item_h*dataLen)) --第四个位置
		-- end
		-- EffectUtils.createAssaultAction(_assault_list,scroll_view,layer,scroll_index,show_next_index,#assault_list,dataLen,callback,setOffset,scroll_y_step)
		for i=1,#_assault_list do
			EffectUtils.createAssaultAction(_assault_list,scroll_view,layer,_assault_list[i].scroll_index,_assault_list[i].scroll_index,#assault_list,dataLen,callback,setOffset,scroll_y_step)
		end
        
        local arr = CCArray:create()
       	arr:addObject(CCDelayTime:create(0.8))
       	arr:addObject( CCCallFuncN:create(callback))
        local anim = CCSequence:create(arr)
        scroll_view.container_layer:runAction(anim)
    else
        if callback then
            callback()
        end
    end
end

function EffectUtils.createAssaultAction(_assault_list,scroll_view,layer,scroll_index,list_index,total_num,dataLen,callback,setOffset,scroll_y_step)
		
		local items_h = scroll_view.listview_items
		local item = items_h[scroll_index]
		local x,y = item.campaign_item_bg:getPosition()
		local icon_x,icon_y = items_h[scroll_index].hero_sprit:getPosition()
		local data_list = EffectUtils.Cal_List()
		local assault_x = 0
		local assault_y = 0
		
		-- if scroll_index > 3 then
		-- 	assault_x = data_list[4].x
		-- 	assault_y = data_list[4].y
		-- else
		-- 	assault_x = data_list[scroll_index].x
		-- 	assault_y = data_list[scroll_index].y
		-- end
		if data_list[scroll_index] then
			assault_x = data_list[scroll_index].x
			assault_y = data_list[scroll_index].y
		end	

		local assault,assault_action = ActionHelper.createFrameAnim("assault_action")
		assault:runAction(assault_action)
		assault:setPosition(assault_x,assault_y)
		
		function createMove(x,y)
			local arr_move = CCArray:create()
			arr_move:addObject(CCDelayTime:create(0.43))
			arr_move:addObject(CCMoveTo:create(0.07, ccp(x-7,y+4)))
			arr_move:addObject( CCMoveTo:create(0.07, ccp(x-3,y-4)))
			arr_move:addObject( CCMoveTo:create(0.03, ccp(x-4,y+4)))
			arr_move:addObject( CCMoveTo:create(0.03, ccp(x,y)))
			return arr_move
		end
		local arr_move_1 = createMove(x,y)
		local arr_move_2 = createMove(icon_x,icon_y)
		local sq_move_1 = CCSequence:create(arr_move_1)
		local sq_move_2 = CCSequence:create(arr_move_2)
		items_h[scroll_index].campaign_item_bg:runAction(sq_move_1)
		items_h[scroll_index].hero_sprit:runAction(sq_move_2)
		
		local adds_hit_x = assault_x + 180
		local adds_hit_y = assault_y - 10
		local adds_hit = CreateCCSprite("9.1UICampaignDuplicate/hit_img.png")	   
		adds_hit:setPosition(adds_hit_x,adds_hit_y)
		local adds_c = adds_hit:getContentSize()
		local txt_sprite
		-- local hit_num = total_num - list_index + 1
		local hit_num = dataLen - list_index + 1
		--if hit_num > 2 then
			txt_sprite = CreateCCSprite("9.1UICampaignDuplicate/hit_num_"..hit_num..".png")		
		--else
			--txt_sprite = CreateBlankCCSprite()
		--end
		local txt_sprite_x = adds_hit_x-adds_c.width/2-15
		txt_sprite:setPosition(txt_sprite_x,adds_hit_y)
		
		adds_hit:setVisible(false)	
		txt_sprite:setVisible(false)
		
		local arr_hit = CCArray:create()
        arr_hit:addObject(CCDelayTime:create(0.5))
		arr_hit:addObject(CCCallFunc:create(function() adds_hit:setVisible(true) end)) 
        arr_hit:addObject(CCMoveTo:create(0.05, ccp(adds_hit_x-5,adds_hit_y+5)))
        arr_hit:addObject(CCMoveTo:create(0.05, ccp(adds_hit_x+5,adds_hit_y-5)))
		arr_hit:addObject(CCMoveTo:create(0.05, ccp(adds_hit_x+5,adds_hit_y+5)))
		arr_hit:addObject(CCMoveTo:create(0.05, ccp(adds_hit_x-5,adds_hit_y-5)))
		arr_hit:addObject(CCMoveTo:create(0.05, ccp(adds_hit_x,adds_hit_y)))
		arr_hit:addObject(CCFadeOut:create(0.2))
        arr_hit:addObject(CCCallFunc:create(function() if adds_hit then adds_hit:removeFromParentAndCleanup(true) end end))
		
		local arr_txt_sprite = CCArray:create()
        arr_txt_sprite:addObject(CCDelayTime:create(0.5))
		arr_txt_sprite:addObject(CCCallFunc:create(function() txt_sprite:setVisible(true) end))     
		arr_txt_sprite:addObject(CCMoveTo:create(0.05, ccp(txt_sprite_x-5,adds_hit_y+5)))
        arr_txt_sprite:addObject(CCMoveTo:create(0.05, ccp(txt_sprite_x+5,adds_hit_y-5)))
		arr_txt_sprite:addObject(CCMoveTo:create(0.05, ccp(txt_sprite_x+5,adds_hit_y+5)))
		arr_txt_sprite:addObject(CCMoveTo:create(0.05, ccp(txt_sprite_x-5,adds_hit_y-5)))
		arr_txt_sprite:addObject(CCMoveTo:create(0.05, ccp(txt_sprite_x,adds_hit_y)))
		arr_txt_sprite:addObject(CCFadeOut:create(0.2))
        arr_txt_sprite:addObject(CCCallFunc:create(function() if txt_sprite then txt_sprite:removeFromParentAndCleanup(true) end end))
		
		local sq_2 = CCSequence:create(arr_hit)
		local sq_22 = CCSequence:create(arr_txt_sprite)
		
		adds_hit:runAction(sq_2)
		txt_sprite:runAction(sq_22)
		
		local assault_hit_red = CreateCCSprite("9.1UICampaignDuplicate/elite_red_img.png")	
		assault_hit_red:setPosition(x,y)
		local assault_hit_black = CreateCCSprite("9.1UICampaignDuplicate/elite_black_img.png")	
		assault_hit_black:setPosition(x,y)
		
		assault_hit_red:setVisible(false)	
		assault_hit_black:setVisible(false)
		local bg_sprite = CreateBlankCCSprite()
		local arr_red = CCArray:create()
        arr_red:addObject(CCDelayTime:create(0.43))
		arr_red:addObject(CCCallFunc:create(function() assault_hit_red:setVisible(true) end)) 
		arr_red:addObject(CCDelayTime:create(0.2)) 
        arr_red:addObject( CCCallFunc:create(function() assault_hit_red:removeFromParentAndCleanup(true) end))
		arr_red:addObject(CCCallFunc:create(function() assault_hit_black:setVisible(true) end))
		arr_red:addObject(CCDelayTime:create(0.4)) 
		--arr_red:addObject(CCCallFunc:create(function() assault_hit_black:removeFromParentAndCleanup(true) end))
		arr_red:addObject(CCCallFunc:create(function() bg_sprite:removeFromParentAndCleanup(true) end))
        local sq_3 = CCSequence:create(arr_red)
		bg_sprite:runAction(sq_3)
		
		local arr_black = CCArray:create()
        arr_black:addObject(CCDelayTime:create(0.63))
		arr_black:addObject(CCFadeIn:create(0.2))
		
        local sq_4 = CCSequence:create(arr_black)
		assault_hit_black:runAction(sq_4)
		
		layer:addChild(assault,10)
		layer:addChild(adds_hit,10)
		layer:addChild(txt_sprite,10)
		item.itemLayer:addChild(assault_hit_red,4)
		item.itemLayer:addChild(assault_hit_black,4)
		item.itemLayer:addChild(bg_sprite,4)
		
		local scroll_x,scroll_y = scroll_view.container_layer:getPosition()
		local y_offset_num = scroll_index - 4
		if setOffset then
			if scroll_index == 4 then
				--scroll_view:setContentOffset(ccp(0,-40))
			elseif scroll_index > 4 then
				--scroll_view:setContentOffset(ccp(0,-y+scroll_view.item_h-50))
			end
		end
       
        -- local arr = CCArray:create()
		--[[
		if scroll_y_step > 1 then
			if y_offset_num > 0 then
				arr:addObject(CCMoveBy:create(0.3, ccp(0,-scroll_view.item_h*(scroll_y_step-1)-10)))
				arr:addObject(CCMoveBy:create(0.1, ccp(0,10)))
			elseif y_offset_num == -1 then
				arr:addObject(CCMoveBy:create(0.3, ccp(0,-60)))
				arr:addObject(CCMoveBy:create(0.1, ccp(0,10)))
			end
			arr:addObject(CCDelayTime:create(0.5))
		else
			arr:addObject(CCDelayTime:create(0.9))
		end   
		if y_offset_num > 0 then
			arr:addObject(CCMoveBy:create(0.3, ccp(0,-10)))
			arr:addObject( CCMoveBy:create(0.1, ccp(0,10)))
		else
			if scroll_index > 3 then
				arr:addObject(CCMoveBy:create(0.3, ccp(0,-60)))
				arr:addObject( CCMoveBy:create(0.1, ccp(0,10)))
			else
				arr:addObject(CCDelayTime:create(0.4))
			end
		end]]
		-- arr:addObject(CCDelayTime:create(0.8))
        -- arr:addObject( CCCallFuncN:create(function() EffectUtils.showAssaultEliteAction(_assault_list,scroll_view,layer,list_index,dataLen,callback) end))
       -- arr:addObject( CCCallFuncN:create(callback))
        -- local anim = CCSequence:create(arr)
        -- scroll_view.container_layer:runAction(anim)
	end

function EffectUtils.Cal_List()
	local data_list = {}
	local point_1 = {}
	point_1.x = 240 point_1.y = 495
	local point_2 = {}
	point_2.x = 240 point_2.y = 390
	local point_3 = {}
	point_3.x = 240 point_3.y = 285
	local point_4 = {}
	point_4.x = 240 point_4.y = 210

	table.insert(data_list,point_1)
	table.insert(data_list,point_2)
	table.insert(data_list,point_3)
	table.insert(data_list,point_4)

	return data_list
end

--堆叠计算
function EffectUtils.CalculateHero(hls)
	local shidList ={}
	local shidDic ={}
    for k,v in ipairs(hls) do    --英雄
		--增加堆叠
		if not shidDic[v.shid] then
			shidDic[v.shid] = {}
			local temp = DeepCopy(v)
			temp.num = 1
			shidDic[v.shid] = v
			shidList[v.shid] = temp
		else
			local add_temp = shidList[v.shid]
			add_temp.num = add_temp.num+1
			shidList[v.shid].num = add_temp.num
		end
    end
	return shidList
end

--堆叠计算
function EffectUtils.CalculateEqu(eqs)
	local seidList ={}
	local shidDic ={}
    for k,v in ipairs(eqs) do    --英雄
		--增加堆叠
		if not shidDic[v.seid] then		
			shidDic[v.seid] = {}
			local temp = DeepCopy(v)
			temp.num = 1
			shidDic[v.seid] = v
			seidList[v.seid] = temp
		else
			local add_temp = seidList[v.seid]
			add_temp.num = add_temp.num+1
			seidList[v.seid] = add_temp
		end
    end
	return seidList
end 

--堆叠计算
function EffectUtils.CalculateTool(tls)
	local stidList ={}
	local stidDic ={}
    for k,v in ipairs(tls) do    --英雄
		--增加堆叠
		if not stidDic[v.tid] then		
			stidDic[v.tid] = {}
			local temp = DeepCopy(v)
			temp.num = v.cnt and v.cnt or 1
			stidDic[v.tid] = v
			stidList[v.tid] = temp
		else
			local add_temp = stidList[v.tid]
			add_temp.num = add_temp.num+(v.cnt and v.cnt or 1)
			stidList[v.tid] = add_temp
		end
    end
	return stidList
end 