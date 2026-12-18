T={}

function T.get(language)
  -- dic  if ... return
  local tlang = StaticDataManager.getComplexLang(language)
  if tlang == nil then
     return language
  end 
  return tlang
end



