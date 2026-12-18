
PhoneAdapterUtil = {}

--获取手机机型
function PhoneAdapterUtil.getPhoneModel()
    return ConfigManager.getPhoneModel()
end

--i9100音效不可用
function PhoneAdapterUtil.isSoundEffectInvalid()
    local phone_model = PhoneAdapterUtil.getPhoneModel()
    return  phone_model and phone_model == "GT-I9100"
end