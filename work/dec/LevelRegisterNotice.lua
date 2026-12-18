-- require("LogEngine")

LevelRegisterNotice = {}
_levelMap={}


function LevelRegisterNotice.init()
  _levelMap[20]=level_20_share
end



function LevelRegisterNotice.compare(old,new)

  if old and old ~= new then 
     local levelCall = _levelMap[new]
     if levelCall ~= nil then
         levelCall()
     end
  end
end


-- 到达20级分享弹窗
function level_20_share()
  logger("LevelRegisterNotice.level_20_share")
   require("ShowOffUIPanel")
   local sp = ShowOffUIPanel:New()
   local panel = sp:Create({head="刚刚在《神魔三国》游戏中成功到达了20级！"})
   Main_getCurSence():addChild(panel.layer)
end

