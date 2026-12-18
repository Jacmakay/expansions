-- Majestic Aether Zero
-- Dawn of Destruction Zero | TCG/OCG custom | 190019711
local s,id=GetID()
local SET_SHOOTING=0xa50
local CARD_MAJESTIC_DRAGON=21159309
s.listed_names={CARD_MAJESTIC_DRAGON}
s.listed_series={0xa3,0x3f,SET_SHOOTING}
function s.initial_effect(c)
    -- This card's name becomes "Majestic Dragon" while face-up on the field.
    local n=Effect.CreateEffect(c)
    n:SetType(EFFECT_TYPE_SINGLE)
    n:SetCode(EFFECT_CHANGE_CODE)
    n:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
    n:SetRange(LOCATION_MZONE)
    n:SetCondition(function(e) return e:GetHandler():IsFaceup() end)
    n:SetValue(CARD_MAJESTIC_DRAGON)
    c:RegisterEffect(n)
    local z=Effect.CreateEffect(c)
    z:SetType(EFFECT_TYPE_SINGLE)
    z:SetProperty(EFFECT_FLAG_SINGLE_RANGE|EFFECT_FLAG_CANNOT_DISABLE)
    z:SetRange(LOCATION_GRAVE)
    z:SetCode(EFFECT_ALLOW_NEGATIVE)
    z:SetValue(1)
    c:RegisterEffect(z)
    local z2=z:Clone()
    z2:SetCode(EFFECT_CHANGE_LEVEL_FINAL)
    z2:SetValue(0)
    c:RegisterEffect(z2)
    local a=Effect.CreateEffect(c)
    a:SetDescription(aux.Stringid(id,0))
    a:SetCategory(CATEGORY_SPECIAL_SUMMON)
    a:SetType(EFFECT_TYPE_IGNITION)
    a:SetRange(LOCATION_HAND)
    a:SetCountLimit(1,id)
    a:SetCost(s.cost)
    a:SetTarget(s.sptg)
    a:SetOperation(s.spop)
    c:RegisterEffect(a)
    local b=Effect.CreateEffect(c)
    b:SetDescription(aux.Stringid(id,1))
    b:SetCategory(CATEGORY_SPECIAL_SUMMON)
    b:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
    b:SetProperty(EFFECT_FLAG_DELAY)
    b:SetCode(EVENT_SUMMON_SUCCESS)
    b:SetCountLimit(1,{id,1})
    b:SetTarget(s.decktg)
    b:SetOperation(s.deckop)
    c:RegisterEffect(b)
    local b2=b:Clone()
    b2:SetCode(EVENT_SPSUMMON_SUCCESS)
    c:RegisterEffect(b2)
    local d=Effect.CreateEffect(c)
    d:SetDescription(aux.Stringid(id,2))
    d:SetCategory(CATEGORY_DESTROY)
    d:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
    d:SetProperty(EFFECT_FLAG_DELAY)
    d:SetCode(EVENT_BE_MATERIAL)
    d:SetCountLimit(1,{id,2})
    d:SetCondition(function(e,tp,eg,ep,ev,re,r,rp)
        return e:GetHandler():IsLocation(LOCATION_GRAVE) and r&REASON_SYNCHRO~=0
    end)
    d:SetTarget(s.destg)
    d:SetOperation(s.desop)
    c:RegisterEffect(d)
end
function s.costfilter(c)
    return c:IsMonster() and not c:IsPublic() and c:IsAbleToDeckAsCost()
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then return not c:IsPublic() and Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_HAND,0,1,c) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
    local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_HAND,0,1,1,c)
    local reveal=g:Clone()
    reveal:AddCard(c)
    Duel.ConfirmCards(1-tp,reveal)
    Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
    Duel.ShuffleHand(tp)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
        and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,tp,LOCATION_HAND)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if c:IsRelateToEffect(e) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
        and c:IsCanBeSpecialSummoned(e,0,tp,false,false) then
        Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
    end
end
-- Custom archetype membership from CDB setcodes; keep legacy official cards eligible.
function s.shooting(c)
    return c:IsSetCard(SET_SHOOTING)
        or c:IsCode(24696097,35952884,40939228,68431965,63180841,33897356,47264717)
end
function s.deckfilter(c,e,tp)
    return not c:IsCode(id) and c:IsMonster() and c:GetLevel()==1
        and (c:IsSetCard(0xa3) or c:IsSetCard(0x3f) or s.shooting(c))
        and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.decktg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
        and Duel.IsExistingMatchingCard(s.deckfilter,tp,LOCATION_DECK,0,1,nil,e,tp) end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
function s.edlimit(e,c,sump,sumtype,sumpos,targetp,se)
    return c:IsLocation(LOCATION_EXTRA)
        and (sumtype&SUMMON_TYPE_FUSION)~=SUMMON_TYPE_FUSION
        and (sumtype&SUMMON_TYPE_SYNCHRO)~=SUMMON_TYPE_SYNCHRO
end
function s.deckop(e,tp,eg,ep,ev,re,r,rp)
    if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
        local g=Duel.SelectMatchingCard(tp,s.deckfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
        if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
    end
    -- "Also" applies the restriction even if the Special Summon cannot resolve.
    local lock=Effect.CreateEffect(e:GetHandler())
    lock:SetType(EFFECT_TYPE_FIELD)
    lock:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
    lock:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
    lock:SetTargetRange(1,0)
    lock:SetTarget(s.edlimit)
    lock:SetReset(RESET_PHASE|PHASE_END)
    Duel.RegisterEffect(lock,tp)
end
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDestructable,tp,0,LOCATION_ONFIELD,1,nil) end
    Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,1-tp,LOCATION_ONFIELD)
end
function s.desop(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
    local g=Duel.SelectMatchingCard(tp,Card.IsDestructable,tp,0,LOCATION_ONFIELD,1,1,nil)
    if #g>0 then Duel.Destroy(g,REASON_EFFECT) end
end
