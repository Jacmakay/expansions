--Don The God Bringer Of Technology
local s,id=GetID()
function s.initial_effect(c)
    local e1=Fusion.CreateSummonEff(c,s.fusfilter,s.matfilter,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetType(EFFECT_TYPE_IGNITION)
    e1:SetRange(LOCATION_MZONE)
    e1:SetCountLimit(1)
    e1:SetCost(s.cost)
    c:RegisterEffect(e1)
end
function s.fusfilter(c)
    return c:IsRace(RACE_MACHINE)
end
function s.matfilter(c)
    return c:IsRace(RACE_MACHINE)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,2) end
    Duel.DiscardDeck(tp,2,REASON_COST)
end
