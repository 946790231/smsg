--3D列表
require("SelectButton")
require("Scheduler")


List3DView2 = {
_index=3,
_lastIndex=1,
_offsetCamera=30,
_pCenter={x=0,y=0},
_list={},
_listIndex={},
_desX={},
_moveStarX={},
_moveDes={},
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
_scrollDes=0,
_isMove=false,
_cameraFixZ=-5,
_deaccelerateScroll=nil,
_isClick=true,
}
--中心Zorder
local _centerZorder=10000
local _marginX=10

--触摸多少距离触发切换面板
local _touchChangeX=25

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

--
local _scale=0.9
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

-- local _cameraFixZ=-5

--滚动距离大于多少触发滚动事件
local _deaccelerateScrollingDes=15


function List3DView2:New(o)
    o = o or {}
    setmetatable(o,self)
    self.__index = self
    return o
end


--[[
local para={
		data=self.showList,--精灵列表
		pos={x=240,y=185},--左下角坐标
		size={width=460,height=280},--大小
		bottomY=270,--下标显示的位置
		ChangeCallBack=List3DView_CallBack,--切换回调
		ClickCallBack=List3DView_ClickBack,--点击回调
		index=1,
}
]]--

function List3DView2:Create(para)
	-- local size = CCSizeMake(400,para.data[1]:getContentSize().height)
	local size
	
	self._listIndex={}
	if para then
		size=CCSizeMake(para.size.width,para.size.height)
		self._size=para.size
		self._list=para.data
		self._changeCallBack=para.ChangeCallBack
		self._clickCallBack=para.ClickCallBack
		
	end
	
	
	-- local size = CCSizeMake(300,200)--para.data[1]:getContentSize().height)
	-- self._size=size

	self._scrollView=CCScrollView:create()
	 -- cclog("..........")
	self._scrollView:setViewSize(size)
	cclog("para.pos.y:"..para.pos.y)
	if para.pos.y<400 then
		self._cameraFixZ=5
	end
	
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
			-- _touchChangeX=self._list[i]:getContentSize().width*0.5
			self._centerX=self._list[i]:getContentSize().width*0.8
			self._paddingX=self._list[i]:getContentSize().width*0.25
			cclog("self._centerX"..self._centerX)
		end
		self._containerLayer:addChild(self._list[i])
		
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
	
	
	
	
	self._deaccelerateScroll=function ()
	
		-- cclog("List3DView2_DeaccelerateScrolling Run!!!!!!")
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
			self._scrollDes=0.95*self._scrollDes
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
		end
		
	end
	
	
	
    local function PanelOnTouch(e,x,y)
		return self:OnTouch(e,x,y)
	end
	
	
    self._containerLayer:registerScriptTouchHandler(PanelOnTouch)
    self._containerLayer:setTouchEnabled(true)
	self:RefreshView()
	
	
	-- para.callBack(self._lastIndex)
	
	return self._scrollView
end




function List3DView2:ReSetPositionX()

	

	for i=1,#self._list do
		local sprite=tolua.cast(self._list[i],"CCSprite")
		if sprite then
		
			local y=sprite:getPositionY()
			-- self._moveStarX[i]=x
			
			sprite:stopActionByTag(_kTagFixPositionAct)
			sprite:stopActionByTag(_kTagRePositionAct)
			-- cclog("reset!!!")
			-- sprite:cleanup()
			local des=self._moveStarX[i]
			
			local move=CCEaseBackOut:create(CCMoveTo:create(0.2,ccp(des,y)))
			move:setTag(_kTagRePositionAct)
			sprite:runAction(move)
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

function List3DView2:Move(moveX,isNotLimit)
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

--是否达到限制区域  0为没有到达 1为在减速区域 2为到达限制边界
function List3DView2:isMoveLimitDes()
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




function List3DView2:RefreshView(t,way)
	_isAction=true
	self._isMove=true
	local size=self._size
	local padX=self._padX
	local actTime=0.2
	local scaleTime=0.05
	local moveTime=0.05
	if t then
		actTime=t
		scaleTime=actTime/4
	else
		scaleTime=0
	end
	
	if way then
		if way==0  then
			if self._index>1 then
				self._index=self._index-1
				self:TransPositionAonrPoint(way)
			end
		elseif way==1 then
			if self._index<self._count then
				self._index=self._index+1
				self:TransPositionAonrPoint(way)
			end
		end
	end
	

	for i=1,#self._list do
	
		local sprite=tolua.cast(self._list[i],"CCSprite")
		if sprite then
			
				local x=0
				local z=0
				local action
				local cameraX=_cameraX
				local opacity
				local scale=_scale
				local scaleAction
				local moveAction
				local isSaveAction=true
				local actions=CCArray:create()
				
				if self._index==i then
					
					if self:GetCameraAction(i) then
						cameraX=self:GetCameraAction(i)
						action=CCOrbitCamera:create(actTime,1,0,cameraX,-cameraX,self._cameraFixZ,0)
						actions:addObject(CCDelayTime:create(actTime/4))
						actions:addObject(CCSpawn:createWithTwoActions(action,CCScaleTo:create(actTime,1)))
						isSaveAction=false
					end
					
					z=_centerZorder
					
					sprite:setOpacity(255)
				elseif self._index>i then
					cameraX=-cameraX
					opacity=255-_opacityOffx*(self._index-i-1)
					action=CCOrbitCamera:create(actTime,1,0,0,cameraX,self._cameraFixZ,0)
					actions:addObject(action)
					actions:addObject(CCScaleTo:create(scaleTime,scale))
					
					x=x-self._centerX
					z=i
					
					sprite:setOpacity(self:getMinLimitValue(opacity,_opacityMin))
					
					if not t then
						sprite:setAnchorPoint(ccp(0,0.5))
					end
				else
					
					opacity=255-_opacityOffx*(i-self._index-1)
					action=CCOrbitCamera:create(actTime,1,0,0,cameraX,-self._cameraFixZ,0)
					actions:addObject(action)
					actions:addObject(CCScaleTo:create(scaleTime,scale))
					
					x=x+self._centerX
					z=_centerZorder-i
					
					sprite:setOpacity(self:getMinLimitValue(opacity,_opacityMin))
					
					if not t then
						sprite:setAnchorPoint(ccp(1,0.5))
					end
				end
				if way then
					if self._lastIndex~=self._index and ( self._index==i or self._lastIndex==i )then--
						-- sprite:cleanup()
					else
						action=nil
					end
				end
				
				self._containerLayer:reorderChild(sprite,z)
				
				x=self:CalSpritePosition(i,sprite)
				self._moveStarX[i]=x
				
				
				if not t then
					sprite:setPosition(x,size.height/2)
				end
				
				if action then
					if isSaveAction then
						self:SaveCameraAction(i,cameraX)
					end
					sprite:cleanup()
					-- sprite:stopActionByTag(100)
					local act
					if t then
						act=CCEaseBackOut:create(CCSequence:create(actions))
					else
						act=CCSequence:create(actions)
					end
				
					act:setTag(100)
					sprite:runAction(act)
				end
		end
	end
	-- CCLuaLog("lasth:"..self._lastIndex.."self._index"..self._index)
	self._lastIndex=self._index
	if self._changeCallBack then
		self._changeCallBack(self._index)
	end
	if  t then
		self:RefreshFixPositionByCenterSprite()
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
function List3DView2:getMaxLimitValue(value,limitValue)
	if value>limitValue then
		value=limitValue
	end
	return value
end
--判断最小边界
function List3DView2:getMinLimitValue(value,limitValue)
	if value<limitValue then
		value=limitValue
	end
	return value
end
--创建动作
function List3DView2:SaveCameraAction(i,action)
	if  self._actions[i] then
		-- self._actions[i]:release()
		self._actions[i]=nil
	end
	self._actions[i]=action
	-- self._actions[i]:retain()
end

function List3DView2:GetCameraAction(i)
	return self._actions[i]
	-- return nil
end

function List3DView2:TransPositionAonrPoint(way)
	local sprite=tolua.cast(self._list[self._lastIndex],"CCSprite")
	if sprite then
		local desX
		local aX=sprite:getAnchorPoint().x
		if way==0 then
			desX=sprite:getPositionX()+sprite:getContentSize().width*(1-aX)
			self._moveStarX[self._lastIndex]=self._moveStarX[self._lastIndex]+sprite:getContentSize().width*(1-aX)
			sprite:setAnchorPoint(ccp(1,0.5))
		elseif way==1 then
			desX=sprite:getPositionX()-sprite:getContentSize().width*aX
			self._moveStarX[self._lastIndex]=self._moveStarX[self._lastIndex]-sprite:getContentSize().width*aX
			sprite:setAnchorPoint(ccp(0,0.5))
			
		end
		-- local move=CCMoveTo:create(0.15,ccp(desX,sprite:getPositionY()))
		-- sprite:runAction(move)
		sprite:setPositionX(desX)
		self._desX[self._lastIndex]=desX
	end
end


function List3DView2:RefershData(para)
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
    self._containerLayer:setPosition(self._pCenter.x,self._pCenter.y)
	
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
			_touchChangeX=self._list[i]:getContentSize().width*0.5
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


function List3DView2:RefreshFixPositionByCenterSprite()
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


function List3DView2:CalSpritePosition(i,sprite)
	local x
	if i==self._index then
		local aX=sprite:getAnchorPoint().x
		if aX==0.5 then
			x=self._size.width/2
		elseif aX==1 then
			x=(self._size.width+sprite:getContentSize().width)/2
		else
			x=(self._size.width-sprite:getContentSize().width)/2
		end
		
		
	elseif i>self._index then
		if i==self._index+1 then
			x=self._size.width/2+self._centerX
		else
			x=self._size.width/2+self._paddingX*(i-self._index-1)+self._centerX
		end
	elseif i<self._index then
		if i==self._index-1 then
			x=self._size.width/2-self._centerX
		else
			x=self._size.width/2-self._paddingX*(self._index-i-1)-self._centerX
		end
	end
	return x
end

function List3DView2:getIndexPositionX()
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
local pBegan={x=0,y=0}
function List3DView2:OnTouch(e,x,y)
	
	local vSize=self._size
		local vX,vY=self._scrollView:getPositionX(),self._scrollView:getPositionY()
		local cX,cY=self._containerLayer:convertToNodeSpace(ccp(x,y)).x,self._containerLayer:convertToNodeSpace(ccp(x,y)).y
		if x>vX and x<vX+vSize.width  and y>vY and y<vY+vSize.height then
		
		else
			self:ReSetPositionX()
			return false
		end
		
		
		if e=="began" then
			pBegan.x=x
			pBegan.y=y
			self._isMove=false
			
			
			if self._scrollFunc then
				UnscheduleScriptEntry(self._scrollFunc)
				self._scrollFunc=nil
				-- return
			end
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
			local offx=(centerX-self._size.width/2)
			local actTime=0.2
			if self._scrollDes>_touchChangeX then
				actTime=_touchChangeX/self._scrollDes*actTime
			end
			-- cclog("offx:"..offx.."self._index:"..self._scrollDes)
			if offx>_touchChangeX and self._scrollDes>0 then --and self._index>1 then
				
				self:RefreshView(actTime,0)
			elseif offx<-_touchChangeX and self._scrollDes<0 then--and self._index<self._count then
				self:RefreshView(actTime,1)
			end
		else
			
			if self._isMove==false then
				-- cclog("cX:"..cX.."cY:"..cY)
				local centerX=self:getIndexPositionX()
				local centerSprite=self._list[self._index]
				
				-- if 
				if centerSprite:boundingBox():containsPoint(ccp(cX,cY)) then
					self:PanelClick(self._index)
					
				else
				if cX>=centerX then
					self:RefreshView(0.2,1)
				else
					self:RefreshView(0.2,0)
				end
				
				end
				self:ReSetPositionX()
			else
				if math.abs(self._scrollDes)<=_deaccelerateScrollingDes then
					self:ReSetPositionX()
				else
				if self._scrollFunc==nil and self._deaccelerateScroll then
					self._scrollFunc=ScheduleScriptFunc(self._deaccelerateScroll,0,false)
				end
				end
			end
			
		end
		return true
end

function List3DView2:setClicked(b)
	self._isClick=b
end

function List3DView2:PanelClick(i)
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
		
		if self._clickCallBack and self._isClick==true then
			self._clickCallBack(i)
		end
		
		-- cclog("click i:"..i)
	end



function List3DView2:Release()
	if self._scrollView then
	cclog("List3DView2:Release()")
	if self._scrollFunc then
		UnscheduleScriptEntry(self._scrollFunc)
	end
	if self._containerLayer then
		self._containerLayer:setTouchEnabled(false)
		self._containerLayer:removeFromParentAndCleanup(true)
	end
	self._deaccelerateScroll=nil
	self._scrollView:removeFromParentAndCleanup(true)
    self = nil
	end
end


