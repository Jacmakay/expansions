-- I call thy name! ZARAIKEN!
-- Custom Rush Duel | 190019169
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 elseif code==EFFECT_INDESTRUCTABLE_BATTLE then slot=7
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019169,slot))
 return e
end
function s.initial_effect(c)

    local e=Effect.CreateEffect(c)
    e:SetType(EFFECT_TYPE_ACTIVATE)
    e:SetCode(EVENT_FREE_CHAIN)
    e:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e:SetCondition(s.con)
    e:SetCost(s.cost)
    e:SetTarget(s.tg)
    e:SetOperation(s.op)
    c:RegisterEffect(e)
end
function s.con(e,tp)
    return Duel.IsExistingMatchingCard(function(c) return c:IsFaceup() and (c:IsCode(190019007) or c:GetOriginalCode()==190019007 or c:GetLevel()==0) end,tp,LOCATION_MZONE,0,1,nil)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToGraveAsCost,tp,LOCATION_HAND,0,1,nil) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
    Duel.SendtoGrave(Duel.SelectMatchingCard(tp,Card.IsAbleToGraveAsCost,tp,LOCATION_HAND,0,1,1,nil),REASON_COST)
end
function s.sf(c,e,tp) return (c:IsMonster() and (c:GetLevel()==0 or c:IsLevel(1) or c:GetOriginalCode()==190019007 or c:IsCode(190019007))) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
function s.revive(e,tp,loc,oploc,max)
    local ft=math.min(max or 1,Duel.GetLocationCount(tp,LOCATION_MZONE))
    if ft<=0 then return 0 end
    local g=Duel.GetMatchingGroup(s.sf,tp,loc,oploc,nil,e,tp)
    if #g==0 then return 0 end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    return Duel.SpecialSummon(g:Select(tp,1,math.min(ft,#g),nil),0,tp,tp,false,false,POS_FACEUP)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.sf,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
    if s.revive(e,tp,LOCATION_GRAVE,0,1)==0 then return end
    local reset=RESET_PHASE|PHASE_END
    -- If activated during your turn, skip its end and expire at the opponent's end.
    local turns=Duel.GetTurnPlayer()==tp and 2 or 1
    local e1=Effect.CreateEffect(e:GetHandler())
    e1:SetType(EFFECT_TYPE_FIELD) e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
    e1:SetTargetRange(LOCATION_MZONE,0)
    e1:SetTarget(function(e,c) return c:IsFaceup() and c:IsMonster() and (c:GetLevel()==0 or c:IsLevel(1)) end)
    e1:SetValue(1) e1:SetReset(reset,turns) Duel.RegisterEffect(packProtectionHint(e1),tp)
    local e2=e1:Clone() e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT) e2:SetValue(function(e,re,rp) return rp~=tp end) Duel.RegisterEffect(packProtectionHint(e2),tp)
end
