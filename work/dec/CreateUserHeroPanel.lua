--创建角色页逻辑
--erica
--

CreateUserHeroPanel = {
panel = nil,
waitingUIPanle,
current_idx=1,
}


function CreateUserHeroPanel:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end

--创建
function CreateUserHeroPanel:Create(para)
	local p_name = "CreateUserHeroUI"
	local panel = Panel:New()
	self.panel = panel
    self.panel:InitPanel(p_name)

    --添加箭头动画
    local moveLeftAction = ActionHelper.createMoveActionForever(-5,0)
	self.panel.arrow_left:runAction(moveLeftAction)

	local moveRightAction = ActionHelper.createMoveActionForever(5,0)
	self.panel.arrow_right:runAction(moveRightAction)

	local sprite_list={
		"button_hero1","button_hero2","button_hero3","button_hero4",
	}
--      曹操  ID：1
--      刘备  ID：2
--      孙权  ID：3
--      董卓  ID：4
	local id_list={
		1,2,3,4,
	}
	local heroNickName = para.name
	local code = para.code
	self.current_idx = 1
	
	local function change(x,y)
		for k,v in ipairs(sprite_list) do
			if isClickSprite(panel[v],x,y) then

				self.current_idx = k
                UmengLogEventLua(TAG_LOG_EVENT_ID_KV,v)
				break
			end
		end
		
	end
	
	local slth_layer = self:SelectUserHero_Layer()	
    self.panel.layer:addChild(slth_layer)
		
	--使用邀请码和不使用邀请码使用同一个回调函数，只是多加两种状态		
	function CreateUserHeroPanel_CallBack(rc)
		self:hideWaiting()
		rc = rc and rc or 0
		--TODO 错误处理
		if rc == 1000 then
			--成功 进入游戏
			NetHttpReq.sendDot(12) --创建角色成功
			self:Release()	
		else
			self.panel.button_play_game_btn:setTouchEnabled(true)
			if rc == 2001 then
				Tips("主公，重名咯！")
			elseif rc == 2002 then
				Tips("主公，要取个正常的名字噢！")
			elseif rc == 2003 then
				Tips("主公，不能重复创建角色噢！")	
			elseif rc == 2004 then
				Tips("注册码不存在")
			elseif rc == 2005 then
				Tips("注册码验证失败")
			else
				Tips("创建角色失败，请重试！")					
			end
		end
	end
	
	function CreateUserHeroPanel_Ontouch(e,x,y) cclog("CreateUserHeroPanel_Ontouch touch",e,x,y)
		if e == "began" then
            touch_pos={x=x,y=y}
        elseif e=="moved" then
            if touch_pos then
                if math.abs(x-touch_pos.x)> 10 or math.abs(y-touch_pos.y)>10 then
                    touch_pos = nil
                end
            end
        else cclogtab{x=x,y=y}
    		if touch_pos then

    		end
        end
		return true
	
	end
	
	function CreateUserHeroPanel_BeginGame()
		self:showWaiting()
		cclog("current_idx"..self.current_idx)
		if code == 0 then
			NetReq.User_create(id_list[self.current_idx], heroNickName)
		else
			NetReq.User_ininvited(id_list[self.current_idx], heroNickName , code)
		end
		self.panel.button_play_game_btn:setTouchEnabled(false)
	end	

	self.panel.button_play_game_btn.item:registerScriptTapHandler(function() CreateUserHeroPanel_BeginGame() BtnSoundEffect() end)
	self.panel.button_play_game_btn:setHandlerPriority(-130)

    return self.panel
end

function CreateUserHeroPanel:SelectUserHero_Layer()
    local winSize = DirectorGetWinSize()
    local layer = CCLayer:create()
	local width = winSize.width
    local height = winSize.height  
	local offset = 350
	local h_position = height/2+70
	local hero_list = {
		{pic="login/hero_1_normal.png",x=0,y=h_position,offsetX=0,name="login/name_1_img.png",desc="卖刀出身，为人阴险、毒辣，典型的腹黑男。适合游戏新手使用。\n职业：铁骑\n特色：属性平均\n推荐位置：边锋",nation="login/wei_txt_img.png",career="card/big/career/1.png",umeng_tag = "button_hero1"},
		{pic="login/hero_2_normal.png",x=0,y=h_position,offsetX=0,name="login/name_2_img.png",desc="本是一个卖草鞋的耕田佬，为人足智多谋，固执、迷信。适合骨灰级玩家使用。\n职业：谋士\n特色：辅助与群攻\n推荐位置：边军",nation="login/shu_txt_img.png",career="card/big/career/3.png",umeng_tag = "button_hero2"},
		{pic="login/hero_3_normal.png",x=0,y=h_position,offsetX=0,name="login/name_3_img.png",desc="东吴集团老板，在其父兄都英年早逝后继承了东吴集团，为人猜忌、果敢。适合游戏老鸟使用。\n职业：神羽\n特色：高攻击\n推荐位置:中军",nation="login/wu_txt_img.png",career="card/big/career/2.png",umeng_tag = "button_hero3"},
		{pic="login/hero_4_normal.png",x=0,y=h_position,offsetX=0,name="login/name_4_img.png",desc="奇丑无比，因采掘矿产发财的土老板暴发户，为人好色、霸道。适合一般游戏者使用。\n职业：近卫\n特色：高防低攻\n推荐位置：前锋",nation="login/qun_txt_img.png",career="card/big/career/0.png",umeng_tag = "button_hero4"},
	}
	
	for k,v in ipairs(hero_list) do
		v.x = winSize.width/2+offset*(k-1)
		local hero_1 = CreateCCSprite(v.pic)
		hero_1:setPosition(v.x,v.y)
		layer:addChild(hero_1)
		local hero_1_card = CreateCCSprite(v.nation)
		hero_1_card:setPosition(v.x+120,v.y+178)
		layer:addChild(hero_1_card)
		local hero_1_career = CreateCCSprite(v.career)
		hero_1_career:setPosition(v.x+120,v.y+80)
		layer:addChild(hero_1_career)
		
	end
	layer:setContentSize(CCSize(winSize.width,winSize.height))

	local hero_name_img = CreateCCSprite(hero_list[1].name)
	self.panel.hero_name:setTexture(hero_name_img:getTexture())
	self.panel.hero_detail:setString(hero_list[1].desc)
	UmengLogEventLua(TAG_LOG_EVENT_ID_KV,hero_list[1].umeng_tag)

	function setSelect(n)
		for k,v in ipairs(hero_list) do
			self.panel["select_"..k.."_btn"].item:setEnabled(false)
		end
		self.panel["select_"..n.."_btn"].item:setEnabled(true)
	end
    
    function updateHeroInfo()

		local hero_1_name = CreateCCSprite(hero_list[self.current_idx].name)
		self.panel.hero_name:setTexture(hero_1_name:getTexture())
		self.panel.hero_detail:setString(hero_list[self.current_idx].desc)
		UmengLogEventLua(TAG_LOG_EVENT_ID_KV,hero_list[self.current_idx].umeng_tag)
		--添加标示
		setSelect(self.current_idx)

    end  
	setSelect(1)
	
    local resX,resY = layer:getPosition()
    function moveNext()
        cclog("moveNext")
        if self.current_idx >=4 then 
            self.current_idx =4 
        else
            self.current_idx = self.current_idx + 1
        end
        
        local curX = -(self.current_idx-1)*offset
        layer:runAction(CCMoveTo:create(0.1,ccp(curX,resY)))
        updateHeroInfo()
    end
    
    function movePer()
        cclog("movePer")
        if self.current_idx <=1 then 
            self.current_idx =1
        else
            self.current_idx = self.current_idx - 1
        end
        local curX = -(self.current_idx-1)*offset
        layer:runAction(CCMoveTo:create(0.1,ccp(curX,resY)))
        updateHeroInfo()
        
    end  
    
	local touch_pos={}
    local curX,curY
    local function ontouch(e,x,y)
        if e == "began" then
            touch_pos={x=x,y=y}
            curX,curY = layer:getPosition()
        elseif e=="moved" then
            cclogtab{l_x=l_x,l_y=l_y}
            layer:setPosition(curX+(x-touch_pos.x),resY)
        else cclogtab{x=x,y=y}
    		if touch_pos then
                if x - touch_pos.x > 10 then
                    movePer()
                elseif touch_pos.x - x > 10 then
                    moveNext()
                end
            end
        end
        return true
    end
    layer:registerScriptTouchHandler(ontouch,false,-128,true)
    layer:setTouchEnabled(true)
   
    return layer
end


--退出
function CreateUserHeroPanel:Release()
	if self.panel then
		self:Hide()
		self.panel.layer:removeFromParentAndCleanup(true)
		self.panel = nil
		self = nil
	end
end

--隐藏
function CreateUserHeroPanel:Hide()
	if self.panel then
		self.panel.layer:setVisible(false)
		self.panel.layer:setTouchEnabled(false)
	end	
end

--显示
function CreateUserHeroPanel:Show()
	if self.panel then
		self.panel.layer:setVisible(true)
		self.panel.layer:registerScriptTouchHandler(CreateUserHeroPanel_Ontouch)--,false,-129,true)
		self.panel.layer:setTouchEnabled(true)
	end
end

function CreateUserHeroPanel:showWaiting(msg)
	local waitingUIPanle = WaitingUIPanel:New()
    self.waitingUIPanle = waitingUIPanle
	local p = self.waitingUIPanle:Create("网络请求中，请稍后...")
	self.waitingUIPanle:Show()
	self.panel.layer:addChild(p.layer)	
end

function CreateUserHeroPanel:hideWaiting()
    self.waitingUIPanle:Hide()
    self.waitingUIPanle:Release()
end