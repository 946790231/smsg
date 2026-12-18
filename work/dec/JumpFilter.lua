------------------------------------------
-- 文件名称:    JumpFilter.lua
-- 文件标识:   
-- 内容摘要:    跳转过滤器，如果返回值为true，则全部的jump不执行，执行此程序中的jump
-- 其它说明:
------------------------------------------
require "Scheduler"
require "Config"
require "UIUtils"
require "ConfigManager"


function JumpFilter_checkJumpFilter(sourcePanelName,targetPanelName)

	--进入出征时，先判断扫荡状态 
    if targetPanelName=="CampaignUIPanel" then
		local swp = DataManager.getSweepInfo()
		if swp and (swp.status == 0 or swp.status == 1) then
			   LayerManager.jump(sourcePanelName,"SweepInfoUIPanel",nil,true)
			return true
		end
    end
	return nil
end
