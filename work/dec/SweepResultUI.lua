function SweepResultUIPanelData()
	local spriteList={
		{offset={y=360,x=0,},name='light_186_img',comment='光',pic='common/light_186_img.png',},
		{offset={y=23,x=0,},name='big_dialog_bg',comment='弹出层背景',pic='common/big_dialog_bg.png',},
		{offset={y=283,x=0,},comment='标题：战斗。。',name='title_fight',pic='9.UICampaign/title_txt.png',},
		{offset={y=145,x=0,},comment='文字背景',name='msg_bg',pic='9.3.FightResult/victory.png',},
		{offset={y=32,x=-101,},comment='本次进攻获得',name='txt_img_capture',pic='9.3.FightResult/award.png',},
		{offset={y=205,x=21,},name='exp_progress_fg',progress={fg='9.3.FightResult/fight_progress_fg.png',percent=0,ptype=1,},comment='经验进度条',pic='9.3.FightResult/fight_progress_bg.png',},
		{offset={y=234,x=-88,},comment='掉落金币',scale={y=1,x=1,},hide=1,name='ingot_img',pic='common/icon_gold_small.png',},
		{offset={y=-77,x=0,},comment='奖励背景图',name='bg',pic='9.3.FightResult/victory.png',},
		{offset={y=217,x=134,},comment='升级图标',pic='9.3.FightResult/lvup.png',name='lvup',hide=1,},
		{offset={y=175,x=3,},name='lv_up_hp_add',hide=1,comment='基础血量',pic='common/icon_blood.png',},
		{offset={y=152,x=21,},comment='元宝图标',name='img_gold_add',pic='common/icon_gold_small.png',},
		{offset={y=126,x=-149,},name='lv_up_attack_add',hide=1,comment='基础攻击',pic='common/icon_atk.png',},
		{offset={y=128,x=4,},name='lv_up_defenses_add',hide=1,comment='基础防御',pic='common/icon_def.png',},
		{offset={y=153,x=-140,},comment='获得的银币',name='icon_coin',pic='common/icon_coin_small.png',},
		{offset={y=204,x=-143,},comment='经验图标',name='icon_exp',pic='common/icon_exp.png',},
		{offset={y=152,x=-78,},comment='底部背景',name='common_bg_1',pic='9.3.FightResult/common_bg.png',},
		{offset={y=126,x=-78,},name='common_bg_2',hide=1,comment='底部背景',pic='9.3.FightResult/common_bg.png',},
		{offset={y=127,x=72,},name='common_bg_3',hide=1,comment='底部背景',pic='9.3.FightResult/common_bg.png',},
		{offset={y=153,x=85,},comment='底部背景',name='common_bg_4',pic='9.3.FightResult/common_bg.png',},
		{offset={y=97,x=-2,},comment='Vip部分',name='vip_bg',pic='9.3.FightResult/vip_bg.png',},
		{offset={y=-201,x=0,},name='button_txt_sure',comment='按钮关闭',btn={p='common/button174_pressed.png',d='common/button174_disable.png',n='common/button174_normal.png',},pic='9.3.FightResult/close.png',},
		{offset={y=-200,x=0,},name='none_img',pic='9.3.FightResult/next.png',comment='用来定位，不做任何绑定操作',hide=1,},
		{offset={y=-120,x=-124,},name='head_bg',scale={y=0.88,x=0.88,},item=1,comment='头像背景',pic='common/iconbox.png',},
	}
	local txtList={
		{txt='+10000',name='txt_exp_add',size=18,align=1,offset={y=229,x=-126,},atlas={fnt='fnt/num_16_infor.fnt',},hide=1,},
		{txt='+5000',name='txt_silver_add',align=1,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=151,x=-82,},size=18,},
		{txt='+0',name='ingot_value',align=1,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=152,x=80,},size=18,},
		{txt='+150',name='txt_hp_add',hide=1,align=1,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=152,x=80,},size=18,},
		{txt='+35',name='txt_attack_add',hide=1,align=1,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=125,x=-81,},size=18,},
		{txt='+5',name='txt_defenses_add',hide=1,align=1,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=126,x=69,},size=18,},
		{txt='30/230',name='txt_exp',align=1,atlas={fnt='fnt/num16_img.fnt',},offset={y=205,x=18,},size=18,},
		{txt='+0%',name='vip_exp',align=1,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=95,x=-6,},size=18,},
		{txt='+0%',name='si_exp',align=1,atlas={fnt='fnt/num_16_infor.fnt',},offset={y=95,x=115,},size=18,},
	}
	local scroll_info={item_h=82,direction=1,grid={line_count=4,},y=238,item_w=82,view_w=370,item_bg='head_bg',item_focus_pic='common/head_img_clicked.png',x=44,view_h=170,bar={scroll_bar=1,},}
	
	return spriteList,txtList,scroll_info
end