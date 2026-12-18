ActionTableManager = {}
local _action_table_dic


--格式定义


function ActionTableManager.loadActionTable()
    _action_table_dic={}
    _action_table_dic["FightCard_Hero_Up_Miss"] = {
        action_data = {
            CCSpawn = {
                {CCSequence={{CCFadeOut=0.1}, {CCFadeIn=0.1},}},
                {CCSequence={{CCMoveBy={time=0.1,x=0,y=40}}, {CCDelayTime=0.1}, {CCMoveBy={time=0.1,x=0,y=-40}}, }},
            },
        },
        config={
            delay = 0,
            duration = 0.3,
            duration_consume = 0.1,
            speed = 1,
            scale = 1,
            offset_x = 0,
            offset_y = 0,
        }
    }
    _action_table_dic["FightCard_Hero_Down_Miss"] = {
        action_data = {
            CCSpawn = {
                {CCSequence={{CCFadeOut=0.1}, {CCFadeIn=0.1},}},
                {CCSequence={{CCMoveBy={time=0.1,x=0,y=-40}}, {CCDelayTime=0.1}, {CCMoveBy={time=0.1,x=0,y=40}}, }},
            },
        },
        config={
            delay = 0,
            duration = 0.3,
            duration_consume = 0.1,
            speed = 1,
            scale = 1,
            offset_x = 0,
            offset_y = 0,
        }
    }
    
    _action_table_dic["Word_Flash"] = {
        action_data = {
            CCSpawn = {
                {CCSequence={{CCFadeIn=0.1}, {CCDelayTime=0.2}, {CCFadeOut=0.1},}},
                {CCMoveBy={time=0.2,x=0,y=10}},
                {CCScaleTo={time=0.2,scale=1.5}},
            },
        },
        config={
            delay = 0,
            duration = 0.7,
            duration_consume = 0.3,
            speed = 1,
            scale = 1,
            offset_x = 10,
            offset_y = 25,
        }
    }
    
    _action_table_dic["Word_Flash_Good"] = {
        action_data = {
            CCSequence={{CCFadeIn=0.3}, {CCMoveBy={time=0.5,x=0,y=90}}, {CCFadeOut=0.8},},
        },
        config={
            delay = 0,
            duration = 1.7,
            duration_consume = 0.5,
            speed = 1,
            scale = 1,
            offset_x = 0,
            offset_y = 0,
        }
    }
    
    _action_table_dic["Word_Flash_Bad"] = {
        action_data = {
            CCSequence={{CCFadeIn=0.3}, {CCMoveBy={time=0.5,x=0,y=-90}}, {CCFadeOut=0.8},},
        },
        config={
            delay = 0,
            duration = 1.7,
            duration_consume = 0.5,
            speed = 1,
            scale = 1,
            offset_x = 0,
            offset_y = 0,
        }
    }
    
    _action_table_dic["Blood_Num_Flash"] = {
        action_data = {
            CCSpawn = {
                {CCScaleTo={time=0.2,scale=1.1}},
                {CCMoveBy={time=0.3,x=0,y=30}},
                {CCFadeIn=0.1},
            },
        },
        config={
            delay = 0,
            duration = 0.4,
            duration_consume = 0.3,
            speed = 1,
            scale = 1,
            offset_x = 0,
            offset_y = 0,
        }
    }

    _action_table_dic["FightCard_Hero_Up_Blood_Drop_Move"] = {
        action_data = {
            CCSequence={{CCMoveBy={time=0.1,x=0,y=30}}, {CCMoveBy={time=0.1,x=0,y=-30}}, },
        },
        config={
            delay = 0,
            duration = 0.2,
            duration_consume = 0.2,
            speed = 1,
            scale = 1,
            offset_x = 0,
            offset_y = 0,
        }
    }

    
    _action_table_dic["FightCard_Hero_Down_Blood_Drop_Move"] = {
        action_data = {
            CCSequence={{CCMoveBy={time=0.1,x=0,y=-30}}, {CCMoveBy={time=0.1,x=0,y=30}}, },
        },
        config={
            delay = 0,
            duration = 0.2,
            duration_consume = 0.2,
            speed = 1,
            scale = 1,
            offset_x = 0,
            offset_y = 0,
        }
    }

    _action_table_dic["FightCard_Hero_Normal_Attack_Jump"] = {
        action_data = {
            CCSpawn = {
                {CCSequence={{CCMoveBy={time=0.2,x=0,y=80}}, {CCMoveBy={time=0.08,x=-15,y=-80}},{CCMoveBy={time=0.12,x=15,y=0}}, }},
                {CCSequence={{CCRotateBy={time=0.12,rotate=30}},{CCRotateTo={time=0.08,rotate=0}},{CCRotateBy={time=0.12,rotate=-25}}, {CCRotateTo={time=0.08,rotate=0}},}},
            },
        },
        config={
            delay = 0,
            duration = 0.4,
            duration_consume = 0.32,
            speed = 1,
            scale = 1,
            offset_x = 0,
            offset_y = 0,
        }
    }

    
    _action_table_dic["FightCard_Hero_Doctor_Normal_Attack_Jump"] = {
        action_data = {
            CCSpawn = {
                {CCSequence={{CCMoveBy={time=0.5,x=0,y=60}}, {CCMoveBy={time=0.3,x=0,y=-60}}, }},
                {CCOrbitCamera={time=0.5, radius=1, deltaRadius=0, angleZ=0, deltaAngleZ=360, angleX=0, deltaAngleX=0}},
            },
        },
        config={
            delay = 0,
            duration = 0.8,
            duration_consume = 0.08,
            speed = 1,
            scale = 1,
            offset_x = 0,
            offset_y = 0,
        }
    }

    _action_table_dic["Combo_Skill_Up_Move"] = {
        action_data = {
            CCSequence={
                {CCMoveBy={time=0.2,x=400,y=0}}, 
                {CCMoveBy={time=0.8,x=60,y=0}}, 
                {CCMoveBy={time=0.2,x=400,y=0}}, 
             },
        },
        config={
            delay = 0,
            duration = 1.2,
            duration_consume = 1.2,
            speed = 1,
            scale = 1,
            offset_x = 0,
            offset_y = 0,
        }
    }

    _action_table_dic["Combo_Skill_Down_Move"] = {
        action_data = {
            CCSequence={
                {CCMoveBy={time=0.2,x=-400,y=0}}, 
                {CCMoveBy={time=0.8,x=-60,y=0}}, 
                {CCMoveBy={time=0.2,x=-400,y=0}}, 
             },
        },
        config={
            delay = 0,
            duration = 1.2,
            duration_consume = 1.2,
            speed = 1,
            scale = 1,
            offset_x = 0,
            offset_y = 30,
        }
    }

    _action_table_dic["FightCard_Hero_Scale_Big_Small"] = {
        action_data = {
            CCSequence={
                {CCScaleTo={time=0.1,scale=1.2}}, 
                {CCScaleTo={time=0.7,scale=1.3}}, 
                {CCScaleTo={time=0.1,scale=0.85}}, 
                {CCScaleTo={time=0.05,scale=1.05}}, 
                {CCScaleTo={time=0.05,scale=0.9}}, 
                {CCScaleTo={time=0.05,scale=1.03}}, 
                {CCScaleTo={time=0.2,scale=1}}, 
             },
        },
        config={
            delay = 0,
            duration = 1.25,
            duration_consume = 0.2,
            speed = 1,
            scale = 1,
            offset_x = 0,
            offset_y = 0,
        }
    }

    _action_table_dic["FightCard_Hero_Scale_Big"] = {
        action_data = {
            CCSequence={
                {CCScaleTo={time=0.1,scale=1.3}}, 
                {CCDelayTime=1}, 
                {CCScaleTo={time=0.1,scale=1}}, 
             },
        },
        config={
            delay = 0,
            duration = 1.2,
            duration_consume = 0,
            speed = 1,
            scale = 1,
            offset_x = 0,
            offset_y = 0,
        }
    }
	
	_action_table_dic["FightCard_Card_Shake"] = {
        action_data = {
            CCSequence={{CCMoveBy={time=0.03,x=5,y=5}}, {CCMoveBy={time=0.03,x=-5,y=-5}},
						{CCMoveBy={time=0.03,x=-5,y=5}}, {CCMoveBy={time=0.03,x=5,y=-5}},
						{CCMoveBy={time=0.03,x=5,y=-5}}, {CCMoveBy={time=0.03,x=-5,y=5}},
						{CCMoveBy={time=0.03,x=-5,y=-5}}, {CCMoveBy={time=0.03,x=5,y=5}},},
        },
        config={
            delay = 0,
            duration = 0.24,
            duration_consume = 0.12,
            speed = 1,
            scale = 1,
            offset_x = 0,
            offset_y = 0,
        }
    }

    _action_table_dic["Shake_Screen"] = {
        action_data = {
            CCSequence={
                {CCScaleTo={time=0.05,scale=1.1}}, 
                {CCScaleTo={time=0.05,scale=1}}, 
                {CCScaleTo={time=0.05,scale=1.1}}, 
                {CCScaleTo={time=0.05,scale=1}}, 
                {CCScaleTo={time=0.05,scale=1.1}}, 
                {CCScaleTo={time=0.05,scale=1}}, 
             },
        },
        config={
            delay = 1,
            duration = 0.3,
            duration_consume = 0,
            speed = 1,
            scale = 1,
            offset_x = 0,
            offset_y = 0,
        }
    }
    
    _action_table_dic["ProgressFromTo"] = {
        action_data = {
            CCProgressFromTo={time=0.3,from=0,to=100}
        },
        config={
            delay = 0,
            duration = 0.3,
            duration_consume = 0.1,
            speed = 1,
            scale = 1,
            offset_x = 0,
            offset_y = 0,
        }
    }

	_action_table_dic["Fight_All_Dead_Delay"] = {
        action_data = {
			CCDelayTime=0,
        },
        config={
            delay = 0,
            duration = 0,
            duration_consume = 2,
            speed = 1,
            scale = 1,
            offset_x = 0,
            offset_y = 0,
        }
    }

end






--根据action_table的标签，读取actionTable描述数据
function ActionTableManager.getActionTable(action_table_tag)
    if not _action_table_dic then ActionTableManager.loadActionTable() end
    return DeepCopy(_action_table_dic[action_table_tag])
end