HeroSkillInfoPanel={
}
--创建
function  HeroSkillInfoPanel.Create(para)
	local size=para.bg:getContentSize()
	local scrollView=CCScrollView:create()
	local contentLayer=CCLayer:create()
	
	
	scrollView:setDirection(1)
	scrollView:setViewSize(size)
	scrollView:setContainer(contentLayer)
	scrollView:setPosition(ccp(para.bg:getPositionX()-size.width/2,para.bg:getPositionY()-size.height/2))
	
	
	
	local height=5
	local temp16Label=CCLabelTTF:create("中", "Arial", 16)
	local temp14Label=CCLabelTTF:create("中", "Arial", 14)
	-- contentLayer:addChild(temp16Label)
	-- contentLayer:addChild(temp14Label)
	-- temp16Label:setVisible(false)
	-- temp14Label:setVisible(false)
	for i=1,#para.skillList do
		if para.skillList[i].isTitle then
			height=height+temp16Label:getContentSize().height+5
		else
			local infoTab=HeroSkillInfoPanel.getInfoTable(para.skillList[i].skillInfo)
			if #infoTab>0 then
				for i=1,#infoTab do
					height=height+temp14Label:getContentSize().height+5
				end
			else
				height=height+temp14Label:getContentSize().height+5
			end
		end
	end
	
	if height>size.height then
	contentLayer:setPositionY(-math.abs(height-size.height))
	contentLayer:setContentSize(CCSizeMake(size.width,height))
	else
	contentLayer:setContentSize(CCSizeMake(size.width,size.height))
	height=size.height
	end
	local startX=5
	local startY=height--size.height
	cclog("height:"..height.." size.height:"..size.height)
	
	
	for i=1,#para.skillList do
		local label
		if para.skillList[i].isTitle then
			label=CCLabelTTF:create(para.skillList[i].skillInfo,"Aril",16)
			label:setAnchorPoint(ccp(0,0.5))
			if i==1 then
				startY=startY-label:getContentSize().height/2-5
				height=height+label:getContentSize().height/2
			end
			label:setPosition(ccp(startX,startY))
			contentLayer:addChild(label)
			startY=startY-5
			height=height+5
			startY=startY-label:getContentSize().height
			height=height+label:getContentSize().height
        else
			local infoTab=HeroSkillInfoPanel.getInfoTable(para.skillList[i].skillInfo)
			if #infoTab>0 then
				for i=1,#infoTab do
					label=CCLabelTTF:create(infoTab[i],"Aril",14)
					label:setColor(ccc3(92,54,33))
					label:setAnchorPoint(ccp(0,0.5))
					label:setPosition(ccp(startX,startY))
					contentLayer:addChild(label)
					if i>1 then
						height=height-label:getContentSize().height/2
					end
					startY=startY-5
					height=height+5
					startY=startY-label:getContentSize().height
					height=height+label:getContentSize().height
				end
			else
				label=CCLabelTTF:create(para.skillList[i].skillInfo,"Aril",14)
				label:setColor(ccc3(92,54,33))
				label:setAnchorPoint(ccp(0,0.5))
				label:setPosition(ccp(startX,startY))
				contentLayer:addChild(label)
				startY=startY-5
				height=height+5
				startY=startY-label:getContentSize().height
				height=height+label:getContentSize().height
			end
			
			
		end
		
	end
    return scrollView
end


function  HeroSkillInfoPanel.getInfoTable(para)
	local s_tab={}
	-- CCLuaLog(string.sub(para,1,12))
	-- CCLuaLog(#para)
	local temNum=0
	local count=#para

	CCLuaLog("count:"..count)
	local index=1
	-- for i=1,count do
		-- local b=para:byte(i)
		-- CCLuaLog("b:"..b)
	-- end
	local temp_tab={}
	while index<=count do
		local b=para:byte(index)
		local temp=0
		if b<128 then
		temp=0
		else
		temp=2
		end
		local s=string.sub(para,index,index+temp)
		table.insert(temp_tab,s)
		if #temp_tab>=24 then
			table.insert(s_tab,table.concat(temp_tab,""))
			temp_tab={}
			-- table.insert(temp_tab,s)
		elseif index+temp>=count and #s_tab>0 then
			-- cclog("....")
			table.insert(s_tab,table.concat(temp_tab,""))
		end
		-- CCLuaLog("#temp_tab:"..#temp_tab)
		-- CCLuaLog("s:"..index.." e"..index+temp.."s:"..s.." count:"..count)
		index=index+temp+1
		-- CCLuaLog("b:"..b)
		
	end
	-- local s=string.sub(para,1,6)--truncate_utf8_string(para,i)
	-- table.insert(s_tab,s)
	-- CCLuaLog(s)
	
	-- temNum=temNum+1
	-- if temNum==68 then
		-- table.insert(s_tab,s)
		-- temNum=0
	-- elseif temNum~=68 and i==#para then
		-- table.insert(s_tab,s)
	-- end
	-- end
	-- for i=1,#s_tab do
		-- if i+1<=#s_tab then
			-- s_tab[i+1]=string.sub(s_tab[i+1],#s_tab[i],#s_tab[i+1])
		-- end
	-- end
	-- for i=1,#s_tab do
		-- CCLuaLog(s_tab[i])
	-- end
	return s_tab
end
