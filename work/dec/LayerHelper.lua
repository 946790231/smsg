--创建半透明层
function createTranslucentLayer()
	local layer = CCLayerColor:create(ccc4(0,0,0,128))
	layer:setContentSize(CCSize(480,800))
	return layer
end

--创建全透明层
function createTransparentLayer()
	local layer = CCLayerColor:create(ccc4(0,0,0,0))
	layer:setContentSize(CCSize(480,800))
	return layer
end

--创建半透明层
function createTranslucentLayerByValue(v)
	local layer = CCLayerColor:create(ccc4(0,0,0,v))
	layer:setContentSize(CCSize(480,800))
	return layer
end