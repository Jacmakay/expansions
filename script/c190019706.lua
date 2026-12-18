-- Shooting Draco-Equiste - Phantom Genesis
-- Dawn of Destruction Zero | TCG/OCG custom | 190019706
local s,id=GetID()
s.listed_series={0xa3}
function s.initial_effect(c)
    c:EnableReviveLimit()
    Fusion.AddProcMix(c,true,true,
        function(tc) return tc:IsRace(RACE_DRAGON) end,
        function(tc) return tc:IsRace(RACE_MACHINE|RACE_SPELLCASTER) end)
    local a=Effect.CreateEffect(c)
    a:SetDescription(aux.Stringid(id,0))
    a:SetCategory(CATEGORY_REMOVE)
    a:SetType(EFFECT_TYPE_QUICK_O)
    a:SetCode(EVENT_FREE_CHAIN)
    a:SetRange(LOCATION_MZONE)
    a:SetCountLimit(1)
    a:SetCost(s.copycost)
    a:SetTarget(s.copytg)
    a:SetOperation(s.copyop)
    c:RegisterEffect(a)
    -- Leave-field trigger is needed after copied effects reset on departure.
    local b=Effect.CreateEffect(c)
    b:SetDescription(aux.Stringid(id,1))
    b:SetCategory(CATEGORY_TODECK|CATEGORY_SPECIAL_SUMMON)
    b:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
    b:SetCode(EVENT_LEAVE_FIELD)
    b:SetProperty(EFFECT_FLAG_DELAY|EFFECT_FLAG_UNCOPYABLE)
    b:SetCondition(s.leavecon)
    b:SetTarget(s.leavetg)
    b:SetOperation(s.leaveop)
    c:RegisterEffect(b)
end
function s.dragon(c)
    return c:IsRace(RACE_DRAGON) and c:IsType(TYPE_SYNCHRO)
end
function s.copyfilter(c)
    return s.dragon(c) and c:IsAbleToRemoveAsCost()
end
function s.copycost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.copyfilter,tp,LOCATION_EXTRA,0,1,nil) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
    local g=Duel.SelectMatchingCard(tp,s.copyfilter,tp,LOCATION_EXTRA,0,1,1,nil)
    local tc=g:GetFirst()
    e:SetLabel(tc and tc:GetOriginalCode() or 0)
    if tc then Duel.Remove(tc,POS_FACEUP,REASON_COST) end
end
function s.copytg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
end
function s.copyop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    local code=e:GetLabel()
    if code~=0 and c:IsRelateToEffect(e) and c:IsFaceup() then
        c:ReplaceEffect(code,RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,2)
    end
end
function s.leavecon(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    return c:GetOwner()==tp and c:IsPreviousControler(tp) and c:IsPreviousLocation(LOCATION_MZONE)
        and (c:IsReason(REASON_BATTLE) or c:GetReasonPlayer()==1-tp)
end
function s.returnfilter(c,tp)
    return c:IsFaceup() and s.dragon(c) and c:IsAbleToDeck()
        and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
function s.leavetg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.returnfilter,tp,LOCATION_REMOVED,0,1,nil,tp) end
    Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_REMOVED)
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.leaveop(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
    local g=Duel.SelectMatchingCard(tp,s.returnfilter,tp,LOCATION_REMOVED,0,1,1,nil,tp)
    local tc=g:GetFirst()
    if not tc or Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)==0 or not tc:IsLocation(LOCATION_EXTRA) then return end
    if Duel.GetLocationCountFromEx(tp,tp,nil,tc)>0
        and tc:IsCanBeSpecialSummoned(e,SUMMON_TYPE_SYNCHRO,tp,false,false)
        and Duel.SpecialSummon(tc,SUMMON_TYPE_SYNCHRO,tp,tp,false,false,POS_FACEUP)>0 then
        tc:CompleteProcedure()
    end
end
