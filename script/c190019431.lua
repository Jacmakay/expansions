-- The Harbinger of Fear Piercing Eye (190019431)
-- Normal Spell
-- [REQUIREMENT] You control a Level 11 Zombie monster.
-- [EFFECT] Take control of 1 Set monster your opponent controls.
local s,id=GetID()
function s.initial_effect(c)
    local e1=Effect.CreateEffect(c)
    e1:SetCategory(CATEGORY_CONTROL)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetDescription(aux.Stringid(id,9))
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetCondition(s.condition)
    e1:SetTarget(s.target)
    e1:SetOperation(s.operation)
    c:RegisterEffect(e1)
end
function s.reqfilter(c) return c:IsMonster() and c:IsLevel(11) and c:IsRace(RACE_ZOMBIE) end
function s.setfilter(c) return c:IsMonster() and c:IsFacedown() and c:IsControlerCanBeChanged() end
function s.condition(e,tp)
    return Duel.IsExistingMatchingCard(s.reqfilter,tp,LOCATION_MZONE,0,1,nil)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
        and Duel.IsExistingMatchingCard(s.setfilter,tp,0,LOCATION_MZONE,1,nil) end
    Duel.SetOperationInfo(0,CATEGORY_CONTROL,nil,1,1-tp,LOCATION_MZONE)
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
    if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONTROL)
    local g=Duel.SelectMatchingCard(tp,s.setfilter,tp,0,LOCATION_MZONE,1,1,nil)
    if #g>0 then Duel.GetControl(g,tp) end
end
