--3D列表
require("SelectButton")
require("Scheduler")


ListView2 = {
_index=3,
_lastIndex=1,
_offsetCamera=30,
_startX=0,
_list={},
_highlight={},
_cover={},
_isCover=false,
_listIndex={},
_desX={},
_moveStarX={},
_size=nil,
_count=10,
_centerX=100,
_paddingX=10,
_containerLayer=nil,
_centerAction=nil,
_actions={},
_changeCallBack=nil,
_clickCallBack=nil,
_scrollView=nil,
_isCenterAction=false,
_scrollFunc=nil,
_highlightFunc=nil,
_scrollDes=0,
_isMove=false,
}
--中心Zorder
local _centerZorder=10000
local _marginX=10

--触摸多少距离触发切换面板
local _touchChangeX=20

--切换后移动的距离
local _changeAfterX=10

--摄像机旋转角度
local _cameraX=70

--摄像机旋转角度偏移量（中心到两边，从大到小递减 ）
local _cameraOffX=5

--最大摄像机旋转角度
local _cameraMax=80

--透明度偏移量（中心到两边，从大到小递减 ）
local _opacityOffx=30

--最小透明度
local _opacityMin=200

--缩小值
local _scale=0.9

local _indexScale=1.2

--最小缩小值
local _scaleOffx=0.1
--缩小值偏移量
local _scaleMin=0

--缩小移动距离
local _moveDes=5

--边界的阻尼距离
local _maxDes=100


--
local _indexPaddingX=15


--元素是否可以移动
local _isCanMove=true

local _isAction=false

--精灵在没有切换当前对象的时候，回到位置的动作标签
local _kTagRePositionAct=1


--切换过程中修正坐标动作标签
local _kTagFixPositionAct=2

local _kTagClickAct=3

local _clickActTime=0.5

local _cameraFixZ=-5

--滚动距离大于多少触发滚动事件
local _deaccelerateScrollingDes=15


function ListView2:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


--[[
local para={
		data=self.showList,--精灵列表
		highlight=self.showList,--对应精灵的高亮列表
		isCover=true,--是否显示遮罩，不写则不显示遮罩
		pos={x=240,y=185},--左下角坐标
		size={width=460,height=280},--大小
		bottomY=270,--下标显示的位置
		ChangeCallBack=List3DView_CallBack,--切换回调
		ClickCallBack=List3DView_ClickBack,--点击回调
		index=1,--初始下标位置，不写默认中心位置
		scale={minScale=0.9,maxScale=1.2},--缩放值
		padding=105,--间隔
}
]]--

function ListView2:Create(para)
	-- local size = CCSizeMake(400,para.data[1]:getContentSize().height)
	local size
	_isAction=false
	self._listIndex={}
	if para then
		size=CCSizeMake(para.size.width,para.size.height)
		self._size=para.size
		self._list=para.data
		self._highlight=para.highlight
		-- self._cover=para.cover
		self._changeCallBack=para.ChangeCallBack
		self._clickCallBack=para.ClickCallBack
		if para.scale then
			_scale=para.scale.minScale
			_indexScale=para.scale.maxScale
		end
		if para.isCover then
			self._isCover=para.isCover
		end
		self._startX=self._size.width/2
	end
	
	
	-- local size = CCSizeMake(300,200)--para.data[1]:getContentSize().height)
	-- self._size=size

	self._scrollView=CCScrollView:create()
	 -- cclog("..........")
	self._scrollView:setViewSize(size)
	
	self._scrollView:setPosition(para.pos.x-size.width/2,para.pos.y)--210)
	self._scrollView:setTouchEnabled(false) 
	
	self._containerLayer=CCLayer:create()--CCLayerColor:create(ccc4(255,255,255,255))  --
	
	self._containerLayer:setContentSize(size)
    -- self._containerLayer:setPosition(self._pCenter.x,self._pCenter.y)
	
	self._scrollView:setContainer(self._containerLayer)
	
	
	-- self._containerLayer:getCamera():setEyeXYZ(10,0,1)
	-- self._list=para.data
	-- self._data=para
	self._count=table.getn(self._list)
	self._lastIndex=math.ceil(self._count/2)
	self._index=self._lastIndex
	if para.index then
		self._index=para.index
	end
	
	
	-- containerLayer:setRotationX(20)
	local startX=(self._size.width-(self._count-1)*_indexPaddingX)/2+13/2
	
	
	for i=1,self._count do
	-- local sprite=CreateCCSprite("card\\small\\"..(i%5)..".png")
		-- self._list[i]=sprite
		-- table.insert(self._list,sprite)
		if i==1 then
			_touchChangeX=self._list[i]:getContentSize().width*0.5
			self._centerX=self._list[i]:getContentSize().width/2+self._list[i]:getContentSize().width
			self._paddingX=self._list[i]:getContentSize().width
			if para.padding then
				self._centerX=para.padding
				self._paddingX=para.padding
			end
			cclog("self._centerX"..self._centerX)
		end
		self._containerLayer:addChild(self._list[i])
		
		if self._highlight[i] then
			local spriteSize=self._list[i]:getContentSize()
			self._list[i]:addChild(self._highlight[i],-1)
			self._highlight[i]:setPosition(ccp(spriteSize.width/2,spriteSize.height/2))
			-- self._containerLayer:addChild(self._highlight[i],_centerZorder)
			if self._index==i then
				self._highlight[i]:setVisible(true)
			else
				self._highlight[i]:setVisible(false)
			end
		end
		
		if self._cover[i] then
			self._containerLayer:addChild(self._cover[i],_centerZorder)
			if self._index==i then
				self._cover[i]:setVisible(false)
			else
				self._cover[i]:setVisible(true)
			end
		end
		
		self._actions[i]=nil
		self._desX[i]=nil
		
		local selectButton = SelectButton:new()
		selectButton:create()
		selectButton:addToLayer(self._containerLayer,startX+_indexPaddingX*(i-1),para.bottomY)
		
		if self._index==i then
			selectButton:setSelect(true)
		end

       table.insert(self._listIndex,selectButton)
	   
	  
	end
	
	
	local function PanelClick(i)
		if self._isCenterAction then
			return 
		end
		
		if self._index~=i then
			-- self._index=i
			-- self:RefreshView()
		else
			
			-- local centerSprite=self._list[self._index]
			-- centerSprite:setAnchorPoint(ccp(0.5,0.5))
			-- centerSprite:setPositionX(self._size.width/2)
			-- self._moveStarX[self._index]=self._size.width/2
			
			-- local actTime=_clickActTime
			-- local actions=CCArray:create()
			-- actions:addObject(CCSpawn:createWithTwoActions(CCOrbitCamera:create(actTime,1,0,0,180,0,0),
			-- CCSequence:createWithTwoActions(CCDelayTime:create(actTime/2),CCScaleTo:create(actTime/2,1.1))))
			-- action=CCSequence:create(actions)
			
			-- action:setTag(_kTagClickAct)
			-- centerSprite:runAction(action)
			-- self._isCenterAction=true
		end
		
		if self._clickCallBack then
			self._clickCallBack(i)
		end
		
		cclog("click i:"..i)
	end
	
	local function ListView2_DeaccelerateScrolling()
		if self._isMove==true then
			UnscheduleScriptEntry(self._scrollFunc)
			self._scrollFunc=nil
			return
		end
		-- cclog("ListView2_DeaccelerateScrolling Run!!!!!!")
		local limitType=self:isMoveLimitDes()
		
		-- cclog("limitType:"..limitType)
		
		local isEnd=false
		if limitType>0 then
			self:Move(self._scrollDes,true)
			if limitType==2 then
					isEnd=true
			end
		elseif limitType==0 then
			self:Move(self._scrollDes,false)
			self._scrollDes=0.8*self._scrollDes
		end
		
		local centerX=self:getIndexPositionX()
		local offx=(centerX-self._size.width/2)
		local actTime=0.2
		if self._scrollDes>_touchChangeX then
			actTime=_touchChangeX/self._scrollDes*actTime
		end
		if offx>_touchChangeX then
			self:RefreshView(actTime,0)
		elseif offx<-_touchChangeX then
			self:RefreshView(actTime,1)
		end
		
		if math.abs(self._scrollDes)<=1 then
			isEnd=true
		end
		
		lastLimitType=limitType
		
		if isEnd==true  then
			if self._scrollFunc then
				UnscheduleScriptEntry(self._scrollFunc)
				self._scrollFunc=nil
			end
			self:ReSetPositionX()
			self._changeCallBack(self._index)
		end
		
	end
	
	
	local pBegan={x=0,y=0}
	local moveX=0
    local function PanelOnTouch(e,x,y)
		local vSize=self._size
		local vX,vY=self._scrollView:getPositionX(),self._scrollView:getPositionY()
		local cX,cY=self._containerLayer:convertToNodeSpace(ccp(x,y)).x,self._containerLayer:convertToNodeSpace(ccp(x,y)).y
		if x>vX and x<vX+vSize.width  and y>vY and y<vY+vSize.height then
		
		else
			-- cclog("reset!2222")
			self:ReSetPositionX()
			return false
		end
		
		
		if e=="began" then
			pBegan.x=x
			pBegan.y=y
			self._isMove=false
			
		-- if self._isCenterAction==true and not centerSprite:getActionByTag(_kTagClickAct) then
			
			-- local actTime=_clickActTime
			-- local actions=CCArray:create()
			-- actions:addObject(CCSpawn:createWithTwoActions(CCOrbitCamera:create(actTime,1,0,0,-180,0,0),
			-- CCSequence:createWithTwoActions(CCDelayTime:create(actTime/2),CCScaleTo:create(actTime/2,1))))
			-- actions:addObject(CCCallFunc:create(function() self._isCenterAction=false end))
			-- action=CCSequence:create(actions)
			
			-- action:setTag(_kTagClickAct)
			-- centerSprite:runAction(action)
		-- end
		elseif e=="moved" then
			
			self._scrollDes=(x-pBegan.x)
			
			if math.abs(self._scrollDes)>=3 then
				self._isMove=true
			end
			
			
			if self._isCenterAction ==false then
				self:Move(self._scrollDes,false)
			end
			pBegan.x=x
			
			
			
			local centerX=self:getIndexPositionX()
			local offx=(centerX-self._startX)--self._size.width/2)
			local actTime=0.2
			if self._scrollDes>_touchChangeX then
				actTime=_touchChangeX/self._scrollDes*actTime
			end
			
			if (offx <_touchChangeX or offx >-_touchChangeX)  and _isAction==false then
				-- cclog("scale and move:"..offx)
				self:MoveToScale(offx)
			end
			
			if offx>_touchChangeX  and self._index>1 then --and self._index>1 then
				-- CCLuaLog("offx111:"..offx.."self._index:"..self._index)
				self:RefreshView(actTime,0)
			elseif offx<-_touchChangeX and  self._index<self._count then--and self._index<self._count then
				-- CCLuaLog("offx111:"..offx.."self._index:"..self._index)
				self:RefreshView(actTime,1)
			end
		else
			
			if self._isMove==false then
				-- cclog("cX:"..cX.."cY:"..cY)
				local centerX=self:getIndexPositionX()
				local centerSprite=self._list[self._index]
				
				-- if 
				if centerSprite:boundingBox():containsPoint(ccp(cX,cY)) then
					PanelClick(self._index)
					self:ReSetPositionX()
				else
				if cX>=centerX then
					self:RefreshView(0.2,1)
					-- self:RefreshView(actTime,0)
					-- for i=1,#self._list do
					-- local sprite=self._list[i]
					-- if sprite then
						-- if sprite:boundingBox():containsPoint(ccp(cX,cY)) then
							-- PanelClick(i)
							-- break
						-- else
						
						-- end
					-- end
					-- end
				else
					self:RefreshView(0.2,0)
					
					-- for i=#self._list,1,-1 do
					-- local sprite=self._list[i]
					-- if sprite then
						-- if sprite:boundingBox():containsPoint(ccp(cX,cY)) then--isClickSprite(sprite,cX,cY) then
							
							-- PanelClick(i)
							-- break
						-- else
						
						-- end
					-- end
					-- end
				end
				
				end
				
			else
				-- cclog("scroll0")
				if math.abs(self._scrollDes)<=_deaccelerateScrollingDes then
					self:ReSetPositionX()
				else
					-- cclog("scroll1")
				if self._scrollFunc==nil then
					self._isMove=false
					-- cclog("scroll2")
					self._scrollFunc=ScheduleScriptFunc(ListView2_DeaccelerateScrolling,0,false)
				end
				end
				-- self:ReSetPositionX()
			end
			
		end
		return true
	end
    self._containerLayer:registerScriptTouchHandler(PanelOnTouch)
    self._containerLayer:setTouchEnabled(true)
	self:RefreshView()
	
	self:RefreshHighlight()
	-- para.callBack(self._lastIndex)
	
	return self._scrollView
end




function ListView2:ReSetPositionX()

	

	for i=1,#self._list do
		local sprite=tolua.cast(self._list[i],"CCSprite")
		if sprite then
		
			local y=sprite:getPositionY()
			local scale
			-- self._moveStarX[i]=x
			
			-- sprite:stopActionByTag(_kTagFixPositionAct)
			-- sprite:stopActionByTag(_kTagRePositionAct)
			-- cclog("reset!!!")
			sprite:cleanup()
			if i==self._index then
				scale=_indexScale
				--sprite:setScale(1.2)
			else
				scale=_scale
				--sprite:setScale(_scale)
			end
			
			local des=self._moveStarX[i]
			
			-- local move=CCEaseOut:create(CCMoveTo:create(0.2,ccp(des,y)),0.8)
			
			local move=CCMoveTo:create(0.3,ccp(des,y))
			local action=CCSpawn:createWithTwoActions(move,CCScaleTo:create(0.3,scale))--CCSequence:createWithTwoActions(CCDelayTime:create(actTime/5)
			local ease=CCEaseBackOut:create(action)
			sprite:runAction(CCSequence:createWithTwoActions(ease,CCCallFunc:create(function() _isAction=false end)))
			-- move:setTag(_kTagRePositionAct)
			
			
		
			
			-- sprite:runAction(move)
			self._moveStarX[i]=des
			-- self._moveStarX[i]=des
			-- sprite:setPositionX()
		end
	end
	
	
	-- if  _isCanMove==false then
		-- return
	-- end
	-- local x=self._containerLayer:getPositionX()
	-- local y=self._containerLayer:getPositionY()
	-- local t=0.3
	-- self._containerLayer:stopAllActions()
	-- if x<-_maxDes/2 then
		-- local move=CCMoveTo:create(t*math.abs(x)/_maxDes,ccp(-_maxDes/2,y))
		-- self._containerLayer:runAction(move)
	-- elseif x>_maxDes/2 then
		-- local move=CCMoveTo:create(t*x/_maxDes,ccp(_maxDes/2,y))
		-- self._containerLayer:runAction(move)
	-- end
	-- cclog("x:"..x)
end

function ListView2:Move(moveX,isNotLimit)
	if  _isCanMove==false then
		return
	end
	
	local centerX=self:getIndexPositionX()
	
	for i=1,#self._list do
		local sprite=self._list[i]
		if sprite then
			local x=sprite:getPositionX()
			local count
			local f
			local moveDes=moveX
			
			if isNotLimit== true then
				sprite:setPositionX(x+moveDes)
			else
			if centerX+moveDes<self._size.width/2 and self._index==self._count then
				f=1-math.abs(centerX-self._size.width/2)/_maxDes
				
				-- cclog("r------>f:"..f.."centerX:"..centerX)
				if centerX+moveDes>self._size.width/2-_maxDes then
					if  moveDes<0  then
						-- if self._count==i then
						-- cclog("r  "..x.."moveDes:"..moveDes)
						-- end
						
						sprite:setPositionX(x+moveDes*f)
					else
						sprite:setPositionX(x+moveDes)
					end
					-- cclog("r"..(x+moveDes*f))
				
				end
			elseif centerX+moveDes>self._size.width/2 and self._index==1 then
				-- cclog("self._size.width/2-centerX:"..self._size.width/2-centerX)
				f=1-math.abs(self._size.width/2-centerX)/_maxDes
				
				-- cclog("f:"..f.."moveDes*f:"..moveDes*f)
				-- cclog("l------>f:"..f.."centerX:"..centerX)
				if centerX+moveDes<self._size.width/2+_maxDes  then
					if  moveDes>0 then
						-- if 1==i then
							-- cclog("l  "..x.."moveDes:"..moveDes)
						-- end
						
						sprite:setPositionX(x+moveDes*f)
					else
						sprite:setPositionX(x+moveDes)
					end

				end
				-- cclog("centerX:"..centerX)
				-- sprite:setPositionX(x+moveDes)
			else
				sprite:setPositionX(x+moveDes)
			end
			end
			
		end
	end
	-- self:RefreshHighlight()
	-- local x=self._containerLayer:getPositionX()
	
	-- if x+moveX>-_maxDes and x+moveX<_maxDes then
		-- if x+moveX>_maxDes/2 and x+moveX>x then
			-- local f=1-(x+moveX)/_maxDes
			-- self._containerLayer:setPositionX(x+moveX*f)
		-- elseif x+moveX<-_maxDes/2 and x+moveX<x then
			-- local f=1-math.abs(x+moveX)/_maxDes
			-- self._containerLayer:setPositionX(x+moveX*f)
		-- else
		-- end
	-- else
	-- end
	-- self:RefreshFixPositionByCenterSprite()
end

function ListView2:MoveToScale(moveX)
	if (self._index==1 and moveX>0 ) or (self._index==self._count and moveX<0)then
		return
	end
	local indexSprite=self._list[self._index]
	-- local indexScale=indexSprite:getScale()
	-- cclog("indexScale1:"..indexScale)
	local scaleDes=_indexScale-_scale
	local nextSprite
	local nextIndex
	if moveX>0 then
		nextIndex=self._index-1
	else
		nextIndex=self._index+1
	end
	if nextIndex >= 1 and nextIndex <= self._count then
		nextSprite=self._list[nextIndex]
	end
	
	local idxScale=math.abs(moveX/_touchChangeX)*scaleDes
	local indexScale=_indexScale-idxScale
	
	if self._index >= 1 and self._index <= self._count then
		indexSprite:setScale(indexScale)
	end
	
	if nextSprite then
		local nextScale=_scale+idxScale
		nextSprite:setScale(nextScale)
	end
	-- cclog("idxScale:"..idxScale)
	
	-- cclog("moveX:"..moveX)
end

--是否达到限制区域  0为没有到达 1为在减速区域 2为到达限制边界
function ListView2:isMoveLimitDes()
	local result=0
	local centerX=self:getIndexPositionX()
	if centerX<self._size.width/2 and self._index==self._count then
		if centerX>self._size.width/2-_maxDes then
			result=1
		else
			result=2
		end
	elseif centerX>self._size.width/2 and self._index==1 then
		if centerX<self._size.width/2+_maxDes  then
			result=1
		else
			result=2
		end
	end
	return result
end




function ListView2:RefreshView(t,way)
	_isAction=true
	local size=self._size
	local padX=self._padX
	local actTime=0.2
	local scaleTime=0.05
	local moveTime=0.05
	if t then
		actTime=0.5
		scaleTime=actTime--/4
	else
		scaleTime=0
	end
	
	if way then
		if way==0  then
			if self._index>1 then
				self._index=self._index-1
			end
		elseif way==1 then
			if self._index<self._count then
				self._index=self._index+1
			end
		end
	end
	

	for i=1,#self._list do
	
		local sprite=tolua.cast(self._list[i],"CCSprite")
		if sprite then
			
				local x=self:CalSpritePosition(i,sprite)
				local y=self._size.height/2
				self._moveStarX[i]=x
				
				local z=0
				local action
				local cameraX=_cameraX
				local opacity
				local scale=_scale
				local scaleAction
				local moveAction
				local isSaveAction=true
				local actions=CCArray:create()
				
				local at=1.5
				
				if self._index==i then
					moveAction=CCMoveTo:create(actTime,ccp(x,y))
					action=CCSpawn:createWithTwoActions(moveAction,CCScaleTo:create(scaleTime,_indexScale))--CCSequence:createWithTwoActions(CCDelayTime:create(actTime/5)
					local ease=CCEaseBackOut:create(action)--CCEaseOut:create(action,at)
					actions:addObject(ease)
					
					-- actions:addObject(CCDelayTime:create(actTime/4))
					-- moveAction=CCMoveTo:create(actTime,ccp(x,y))
					
					-- actions:addObject(CCScaleTo:create(actTime,1.2))
					z=_centerZorder
					sprite:setOpacity(255)
				elseif self._index>i then
					opacity=255-_opacityOffx*(self._index-i-1)
					
					
					moveAction=CCMoveTo:create(actTime,ccp(x,y))
					action=CCSpawn:createWithTwoActions(moveAction,CCScaleTo:create(scaleTime,scale))
					local ease=CCEaseBackOut:create(action)
					-- local easeOut=CCEaseOut:create(action,at)
					actions:addObject(ease)
					
					-- local easeOut=CCEaseOut:create(CCScaleTo:create(actTime,scale),2.5)
					-- moveAction=CCMoveTo:create(actTime,ccp(x,y))
					-- actions:addObject(CCSpawn:createWithTwoActions(moveAction,easeOut))
					-- actions:addObject(CCScaleTo:create(scaleTime,scale))
					z=i
					sprite:setOpacity(self:getMinLimitValue(opacity,_opacityMin))
				else
					opacity=255-_opacityOffx*(i-self._index-1)
					
					moveAction=CCMoveTo:create(actTime,ccp(x,y))
					action=CCSpawn:createWithTwoActions(moveAction,CCScaleTo:create(scaleTime,scale))
					local ease=CCEaseBackOut:create(action)
					-- local easeOut=CCEaseOut:create(action,at)
					actions:addObject(ease)
					
					-- local easeOut=CCEaseOut:create(CCScaleTo:create(actTime,scale),2.5)
					-- moveAction=CCMoveTo:create(actTime,ccp(x,y))
					-- actions:addObject(CCSpawn:createWithTwoActions(moveAction,easeOut))
					-- actions:addObject(CCScaleTo:create(scaleTime,scale))
					z=_centerZorder-i
					sprite:setOpacity(self:getMinLimitValue(opacity,_opacityMin))
				end
				if way then
					if self._lastIndex~=self._index and ( self._index==i or self._lastIndex==i )then
					else
						action=nil
					end
				end
				self._containerLayer:reorderChild(sprite,z)
				
				
				if not t then
					sprite:setPosition(x,size.height/2)
				end
				if actions:count()>0 then
					sprite:cleanup()
					if i==self._count then
						actions:addObject(CCCallFunc:create(function()
							_isAction=false
						end))
					end
					local act=CCSequence:create(actions)
					act:setTag(100)
					sprite:runAction(act)
				end
				-- self:RefreshHighlight()
		end
	end
	
	self._lastIndex=self._index
	if self._changeCallBack and self._scrollFunc==nil then
		self._changeCallBack(self._index)
	end
	if  t then
		-- self:RefreshFixPositionByCenterSprite()
	end
	
	
	 for i=1,self._count do
		local selectButton=self._listIndex[i]
		if selectButton then
			if self._index==i then
				selectButton:setSelect(true)
			else
				selectButton:setSelect(false)
			end
		end
	 end
end

--判断最大边界
function ListView2:getMaxLimitValue(value,limitValue)
	if value>limitValue then
		value=limitValue
	end
	return value
end
--判断最小边界
function ListView2:getMinLimitValue(value,limitValue)
	if value<limitValue then
		value=limitValue
	end
	return value
end


function ListView2:RefershData(para)
	self._list={}
	self._data={}
	self._listIndex={}
	
	self._containerLayer:removeAllChildrenWithCleanup(true)
	
	local size
	if para then
		size=CCSizeMake(para.size.width,para.size.height)
		self._size=para.size
		self._list=para.data
		
		self._changeCallBack=para.ChangeCallBack
		self._clickCallBack=para.ClickCallBack
	end
	
	self._containerLayer:setContentSize(size)
    -- self._containerLayer:setPosition(self._pCenter.x,self._pCenter.y)
	
	-- self._list=para.data
	-- self._data=para
	self._count=table.getn(self._list)
	-- cclog("RefershData:"..self._count)
	self._lastIndex=math.ceil(self._count/2)
	self._index=self._lastIndex
	
	if para.index then
		self._index=para.index
	end
	
	for i=1,#self._actions do	
		self._actions[i]=nil
	end
	self._actions={}
	
	local startX=(self._size.width-(self._count-1)*_indexPaddingX)/2+13/2
	for i=1,self._count do
		if i==1 then
			_touchChangeX=self._list[i]:getContentSize().width*0.25
			self._centerX=self._list[i]:getContentSize().width*0.8
			self._paddingX=self._list[i]:getContentSize().width*0.25
			cclog("self._centerX"..self._centerX)
		end
		self._containerLayer:addChild(self._list[i])
		
		local selectButton = SelectButton:new()
		selectButton:create()
		selectButton:addToLayer(self._containerLayer,startX+_indexPaddingX*(i-1),para.bottomY)
		
		if self._index==i then
			selectButton:setSelect(true)
		end

       table.insert(self._listIndex,selectButton)
		self._actions[i]=nil
		self._desX[i]=nil
	end
	
	self:RefreshView()
end


function ListView2:RefreshFixPositionByCenterSprite()
	local centerSprite=self._list[self._index]
	local centerX=centerSprite:getPositionX()
	local centerY=centerSprite:getPositionY()
	local x
	local aX=centerSprite:getAnchorPoint().x
	if aX==0.5 then
		-- x=centerX
	elseif aX==1 then
		centerX=centerX-centerSprite:getContentSize().width/2
	else
		centerX=centerX+centerSprite:getContentSize().width/2
	end
	
	
	for i=1,#self._list do
		local sprite=self._list[i]
		if sprite then
		if i~=self._index then
			if i>self._index then
				if i==self._index+1 then
					x=centerX+self._centerX
				else
					x=centerX+self._paddingX*(i-self._index-1)+self._centerX
				end
			else
				if i==self._index-1 then
					x=centerX-self._centerX
				else
					x=centerX-self._paddingX*(self._index-i-1)-self._centerX
				end
			end
			
			if sprite:getActionByTag(_kTagFixPositionAct) then
				sprite:stopActionByTag(_kTagFixPositionAct)
				sprite:setPosition(ccp(x,centerY))
			else
			
				local move=CCMoveTo:create(0.15,ccp(x,centerY))
				move:setTag(_kTagFixPositionAct)
				sprite:runAction(move)
			end
			-- _kTagFixPositionAct
		end
		end
	end
end


function ListView2:CalSpritePosition(i,sprite)
	local x
	local centerX=self._startX
	if i==self._index then
		x=centerX--self._size.width/2
	elseif i>self._index then
		if i==self._index+1 then
			x=centerX+self._centerX
		else
			x=centerX+self._paddingX*(i-self._index-1)+self._centerX
		end
	elseif i<self._index then
		if i==self._index-1 then
			x=centerX-self._centerX
		else
			x=centerX-self._paddingX*(self._index-i-1)-self._centerX
		end
	end
	return x
end

function ListView2:getIndexPositionX()
	local centerSprite=self._list[self._index]
			local centerX=centerSprite:getPositionX()
			local aX=centerSprite:getAnchorPoint().x
			if aX==0.5 then
			elseif aX==1 then
				centerX=centerX-centerSprite:getContentSize().width/2
			else
				centerX=centerX+centerSprite:getContentSize().width/2
			end
	return centerX
end

function ListView2:RefreshHighlight()
	
	
	local function ListView2_HighLightUpdate()
		
		for i=1,self._count do
			--设置高亮图片显示
			if self._highlight[i] then
				if self._index==i then
					self._highlight[i]:setVisible(true)
					-- local sprite=self._list[self._index]
					-- self._highlight[i]:setPosition(sprite:getPosition())
				else
					self._highlight[i]:setVisible(false)
				end
			end
			
			if self._list[i] and self._isCover==true then
				if self._index==i then
					self._list[i]:setColor(ccc3(255,255,255))
				else
					self._list[i]:setColor(ccc3(80,80,80))
				end
			end
			--设置遮罩图片显示
			-- if self._cover[i] then
				-- self._cover[i]:setPosition(self._list[i]:getPosition())
				-- if self._index==i then
					-- self._cover[i]:setVisible(false)
				-- else
					-- self._cover[i]:setVisible(true)
				-- end
			-- end
		end
	end
	
	self._highlightFunc=ScheduleScriptFunc(ListView2_HighLightUpdate,0.1,false)
end


function ListView2:Release()
	if self._scrollView then
	cclog("ListView2:Release()")
	if self._scrollFunc then
		UnscheduleScriptEntry(self._scrollFunc)
	end
	if self._highlightFunc then
		UnscheduleScriptEntry(self._highlightFunc)
	end
	if self._containerLayer then
		self._containerLayer:setTouchEnabled(false)
		self._containerLayer:removeFromParentAndCleanup(true)
	end
	self._scrollView:removeFromParentAndCleanup(true)
    self = nil
	end
end


