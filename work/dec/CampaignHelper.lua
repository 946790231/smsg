-- 征章节信息
--looming
--
CampaignHelper = {}


--当第一次进入新地图时，显示章节描述动画
function CampaignHelper.showChapterAnim(mapId)
    local isShowedChapterAnim = ConfigManager.getLocalValueByKey(ConfigManager.KEY_is_chapter_anim_showed.."_"..mapId) == 1
    if not isShowedChapterAnim and DataManager.isOpenedNewMap() then
        ConfigManager.saveLocal(ConfigManager.KEY_is_chapter_anim_showed.."_"..mapId,1)
        
        --显示章节动画
        --加透明层
    	local layer = CCLayer:create()
        local winSize =  DirectorGetWinSize()
        layer:setAnchorPoint(ccp(0.5,0.5))
        layer:setPosition(winSize.width/2,winSize.height/2)
        
        --屏蔽触摸事件
    	layer:registerScriptTouchHandler(function(e,x,y) return true end,false,-128,true)
    	layer:setTouchEnabled(true)
    	CurrentRunningScene():addChild(layer,1025)
        
        local dir = "9.UICampaign/"
        local bg = CreateCCSprite(dir.."chapter_bg.png")
        local chapter_desc = CreateCCSprite(dir.."chapter_desc_"..mapId..".png")
        local chapter_title = CreateCCSprite(dir.."chapter_title_"..mapId..".png")
        local chapter_desc_bg = CreateCCSprite(dir.."chapter_desc_bg.png")
        
        layer:addChild(bg)
        layer:addChild(chapter_title)
        layer:addChild(chapter_desc_bg)
        chapter_desc_bg:addChild(chapter_desc)
        
        
        bg:setAnchorPoint(ccp(0.5,0.5))
        chapter_desc:setAnchorPoint(ccp(0.5,0.5))
        chapter_title:setAnchorPoint(ccp(0.5,0.5))
        chapter_desc_bg:setAnchorPoint(ccp(0.5,0.5))
        
        bg:setPosition(0,0)
        local contentSize = chapter_desc_bg:getContentSize()
        chapter_desc:setPosition(contentSize.width/2,contentSize.height/2)
        
        chapter_title:setPosition(-316,88)
        chapter_desc_bg:setPosition(442,0)
        
        local delay = 0.1
        local t1 = 5/25
        local t2 = 2/25
        local t3 = (13/25)*2.5
        local t4 = 5/25
        
        local arr1 = CCArray:create()
        arr1:addObject(CCMoveTo:create(t1,ccp(0+10,88)))
        arr1:addObject(CCMoveTo:create(t2,ccp(0,88)))
        arr1:addObject(CCDelayTime:create(t3))
        arr1:addObject(CCMoveTo:create(t4,ccp(240,88)))

        local arr2 = CCArray:create()
        arr2:addObject(CCMoveTo:create(t1,ccp(0-10,0)))
        arr2:addObject(CCMoveTo:create(t2,ccp(0,0)))
        arr2:addObject(CCDelayTime:create(t3))
        arr2:addObject(CCMoveTo:create(t4,ccp(-240,0)))
        arr2:addObject(CCCallFunc:create(function()layer:removeFromParentAndCleanup(true) end))
        
        chapter_title:runAction(CCSequence:create(arr1))
        chapter_desc_bg:runAction(CCSequence:create(arr2))
        
        
    end
end