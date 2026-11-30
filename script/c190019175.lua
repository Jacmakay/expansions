-- Fusion Beyond Zero
-- Custom Rush Duel | 190019175
local s,id=GetID()
function s.initial_effect(c)
    local e=Fusion.CreateSummonEff(c,nil,s.matfilter,s.extra,s.extraop)
    c:RegisterEffect(e)
end
function s.matfilter(c)
    return c:IsFaceup() and c:IsLocation(LOCATION_MZONE) and c:IsAbleToDeck()
end
function s.gyfilter(c) return c:IsMonster() and c:IsAbleToDeck() end
function s.dawn(c) return c:IsCode(190019199,190019163) end
function s.check(tp,sg,fc) return sg:IsExists(s.dawn,1,nil) end
function s.extra(e,tp,mg)
    return Duel.GetMatchingGroup(aux.NecroValleyFilter(s.gyfilter),tp,LOCATION_GRAVE,0,nil),s.check
end
function s.extraop(e,fc,tp,mg)
    if not mg:IsExists(s.dawn,1,nil) then return false end
    local n=#mg
    local moved=Duel.SendtoDeck(mg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT|REASON_MATERIAL|REASON_FUSION)
    mg:Clear()
    return moved==n
end
