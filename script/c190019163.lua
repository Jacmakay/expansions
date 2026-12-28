-- Dawn — Rebirth of Destruction Zero
-- Custom Rush Duel | 190019163
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019163,slot))
 return e
end
function s.initial_effect(c)
    -- Level 0 support: allow the original Level in every location.
    do
        local level0=Effect.CreateEffect(c)
        level0:SetType(EFFECT_TYPE_SINGLE)
        level0:SetCode(EFFECT_ALLOW_NEGATIVE)
        level0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
        level0:SetValue(1)
        c:RegisterEffect(level0)
    end
    c:EnableReviveLimit()
    Fusion.AddProcMix(c,false,true,190019199,190019100)
    local ei=Effect.CreateEffect(c)
    ei:SetType(EFFECT_TYPE_SINGLE)
    ei:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
    ei:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
    ei:SetRange(LOCATION_MZONE)
    ei:SetValue(function(e,re,rp) return rp~=e:GetHandlerPlayer() and re and re:IsActiveType(TYPE_MONSTER) end)
    c:RegisterEffect(packProtectionHint(ei))
    local e=Effect.CreateEffect(c)
    e:SetType(EFFECT_TYPE_IGNITION)
    e:SetDescription(aux.Stringid(id,9))
    e:SetRange(LOCATION_MZONE)
    e:SetCountLimit(1)
    e:SetCategory(CATEGORY_ATKCHANGE|CATEGORY_SPECIAL_SUMMON)
    e:SetCost(s.cost)
    e:SetTarget(s.tg)
    e:SetOperation(s.op)
    c:RegisterEffect(e)
end
function s.cf(c) return (c:IsMonster() and c:GetLevel()==0) and c:IsAbleToDeckOrExtraAsCost() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.cf,tp,LOCATION_GRAVE,0,2,nil) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
    Duel.SendtoDeck(Duel.SelectMatchingCard(tp,s.cf,tp,LOCATION_GRAVE,0,2,2,nil),nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.atk(c,owner,n,final,lasting)
    if not c:IsFaceup() or not c:IsLocation(LOCATION_MZONE) then return end
    local e=Effect.CreateEffect(owner)
    e:SetType(EFFECT_TYPE_SINGLE)
    e:SetCode(final and EFFECT_SET_ATTACK_FINAL or EFFECT_UPDATE_ATTACK)
    e:SetValue(n)
    e:SetReset(RESET_EVENT|RESETS_STANDARD|(lasting and 0 or RESET_PHASE|PHASE_END))
    c:RegisterEffect(packProtectionHint(e))
end
function s.sf(c,e,tp) return (c:IsMonster() and c:GetLevel()==0) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
function s.revive(e,tp,loc,oploc,max)
    local ft=math.min(max or 1,Duel.GetLocationCount(tp,LOCATION_MZONE))
    if ft<=0 then return 0 end
    local g=Duel.GetMatchingGroup(s.sf,tp,loc,oploc,nil,e,tp)
    if #g==0 then return 0 end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    return Duel.SpecialSummon(g:Select(tp,1,math.min(ft,#g),nil),0,tp,tp,false,false,POS_FACEUP)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil) end
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
    local tc=Duel.SelectMatchingCard(tp,Card.IsFaceup,tp,0,LOCATION_MZONE,1,1,nil):GetFirst()
    if not tc then return end
    s.atk(tc,e:GetHandler(),0,true,false)
    if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.sf,tp,LOCATION_GRAVE,0,1,nil,e,tp) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
        Duel.BreakEffect()
        local n=s.revive(e,tp,LOCATION_GRAVE,0,2)
        local c=e:GetHandler() if n>0 and c:IsRelateToEffect(e) then s.atk(c,c,500*n,false,false) end
    end
end
