function BattleArrayUIPanel()
    local p_name = "BattleArrayUI"
    local panel = Panel:New()
    panel:InitPanel(p_name)
    local layer = panel.layer
    local data = {
        {name="dsafsdf",atk=10,def=10,hp=20,on='出战1'},
        {name="dsafsdf2",atk=10,def=10,hp=20,on='出战23'},
        {name="dsafsdf3",atk=10,def=10,hp=20,on='出战3'},
        {name="dsafsdf4",atk=10,def=10,hp=20,on='出战4'},
        {name="dsafsdf5",atk=10,def=10,hp=20,on='出战5'},
        {name="dsafsdf6",atk=10,def=10,hp=20,on='出战6'},
        {name="dsafsdf7",atk=10,def=10,hp=20,on='出战7'},
    }

    local idx = {
       
    }
    local function callback(item)
        cclog(item.data.on)
    end
    panel:InitListView(data,idx,callback)
    local scroll_view = panel.scroll_view
    local touch_pos
    local mv_limit = 10
    local function ontouch(e,x,y)
        if e == "began" then
            touch_pos={x=x,y=y}
        elseif e=="moved" then
            if touch_pos then
                if math.abs(x-touch_pos.x)> mv_limit or math.abs(y-touch_pos.y)>mv_limit then
                    touch_pos = nil
                end
            end
        else cclogtab{x=x,y=y}
    		if touch_pos then
	            local sx = x-scroll_view.x - scroll_view:getContentOffset().x
	            local sy = y-scroll_view.y - scroll_view:getContentOffset().y
	            for i=1,#data do
	                scroll_view.listview_items[i]:Touch(sx,sy,scroll_view)
	            end
    		end
        end
        return true
    end
    panel.layer:registerScriptTouchHandler(ontouch)
    panel.layer:setTouchEnabled(true)
    return panel
end