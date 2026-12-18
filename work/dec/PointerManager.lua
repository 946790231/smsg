 require("Pointer")
 
 PointerManager = {}
 
function PointerManager.init(scene)
    PointerManager.scene = scene
end
 
function PointerManager.setShowPointer(isShow)
    if isShow then
        
        local pointer = Pointer:New()
        local pointerPanel = pointer:Create()
        pointer:Show()
        PointerManager.scene:addChild(pointerPanel.layer,1024)
        
        
        PointerManager.pointer = pointer
        PointerManager.pointerPanel = pointerPanel
        
    else
        PointerManager.pointer:Show()
    end
end