-- Stardust Dragon Destruction Sanctuary
-- Dawn of Destruction Zero | TCG/OCG custom | 190019709
-- CDB alias 44508094 implements the always-treated-as name rule (including deck construction).
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_COUNT then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019709,slot))
 return e
end
local SET_SHOOTING=0xa50
s.listed_names={44508094}
s.listed_series={0xa3,SET_SHOOTING}
function s.initial_effect(c)
    c:EnableReviveLimit()
    Synchro.AddProcedure(c,nil,1,1,Synchro.NonTuner(nil),1,99)
    local a=Effect.CreateEffect(c)
    a:SetDescription(aux.Stringid(id,0))
    a:SetCategory(CATEGORY_SPECIAL_SUMMON)
    a:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
    a:SetProperty(EFFECT_FLAG_DELAY)
    a:SetCode(EVENT_SPSUMMON_SUCCESS)
    a:SetCountLimit(1,id)
    a:SetTarget(s.revtg)
    a:SetOperation(s.revop)
    c:RegisterEffect(a)
    local b=Effect.CreateEffect(c)
    b:SetDescription(aux.Stringid(id,1))
    b:SetCategory(CATEGORY_REMOVE)
    b:SetType(EFFECT_TYPE_QUICK_O)
    b:SetCode(EVENT_FREE_CHAIN)
    b:SetRange(LOCATION_MZONE)
    b:SetCountLimit(1,{id,1})
    b:SetCost(s.bancost)
    b:SetTarget(s.prottg)
    b:SetOperation(s.protop)
    c:RegisterEffect(b)
end
-- Custom archetype membership from CDB setcodes; keep legacy official cards eligible.
function s.shooting(c)
    return c:IsSetCard(SET_SHOOTING)
        or c:IsCode(24696097,35952884,40939228,68431965,63180841,33897356,47264717)
end
function s.revfilter(c,e,tp)
    return c:IsMonster() and (c:IsSetCard(0xa3) or s.shooting(c))
        and (not c:IsLocation(LOCATION_REMOVED) or c:IsFaceup())
        and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.revtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
        and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.revfilter),tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,nil,e,tp) end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE|LOCATION_REMOVED)
end
function s.revop(e,tp,eg,ep,ev,re,r,rp)
    if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.revfilter),tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,1,nil,e,tp)
    if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
end
function s.bancost(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then return c:IsAbleToRemoveAsCost() end
    if Duel.Remove(c,POS_FACEUP,REASON_COST|REASON_TEMPORARY)==0 or not c:IsLocation(LOCATION_REMOVED) then return end
    c:RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD,0,1)
    -- The temporary banishment is the cost: its return is still scheduled if activation is negated.
    local ret=Effect.CreateEffect(c)
    ret:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
    ret:SetCode(EVENT_PHASE|PHASE_END)
    ret:SetLabelObject(c)
    ret:SetCondition(function(e) return e:GetLabelObject():GetFlagEffect(id)>0 end)
    ret:SetOperation(function(e)
        local tc=e:GetLabelObject()
        if tc:IsLocation(LOCATION_REMOVED) and tc:GetFlagEffect(id)>0 then
            Duel.ReturnToField(tc)
            tc:ResetFlagEffect(id)
        end
        e:Reset()
    end)
    ret:SetReset(RESET_PHASE|PHASE_END)
    Duel.RegisterEffect(ret,tp)
end
function s.prottg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
end
function s.protop(e,tp,eg,ep,ev,re,r,rp)
    -- One destruction allowance per affected card, not one shared activation.
    local p=Effect.CreateEffect(e:GetHandler())
    p:SetType(EFFECT_TYPE_FIELD)
    p:SetCode(EFFECT_INDESTRUCTABLE_COUNT)
    p:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
    p:SetTargetRange(LOCATION_ONFIELD,0)
    p:SetValue(1)
    p:SetReset(RESET_PHASE|PHASE_END)
    Duel.RegisterEffect(packProtectionHint(p),tp)
end
