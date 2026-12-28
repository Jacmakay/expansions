-- Shooting Star Dragon - Genesis Overdrive Zero
-- Dawn of Destruction Zero | TCG/OCG custom | 190019700
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_IMMUNE_EFFECT then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019700,slot))
 return e
end
s.listed_names={24696097,63436931}
function s.initial_effect(c)
    c:EnableReviveLimit()
    s.setzero(c,LOCATION_HAND|LOCATION_DECK|LOCATION_MZONE|LOCATION_GRAVE|LOCATION_REMOVED)
    -- Its printed Extra Deck Level is 12. The special procedure does not sum Levels.
    local p=Effect.CreateEffect(c)
    p:SetType(EFFECT_TYPE_FIELD)
    p:SetCode(EFFECT_SPSUMMON_PROC)
    p:SetProperty(EFFECT_FLAG_UNCOPYABLE|EFFECT_FLAG_IGNORE_IMMUNE)
    p:SetRange(LOCATION_EXTRA)
    p:SetCondition(s.syncon)
    p:SetTarget(s.syntg)
    p:SetOperation(s.synop)
    p:SetValue(SUMMON_TYPE_SYNCHRO)
    c:RegisterEffect(p)
    local sl=Effect.CreateEffect(c)
    sl:SetType(EFFECT_TYPE_SINGLE)
    sl:SetCode(EFFECT_SPSUMMON_CONDITION)
    sl:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
    sl:SetValue(function(e,se,sp,st)
        return not e:GetHandler():IsLocation(LOCATION_EXTRA)
            or (st&SUMMON_TYPE_SYNCHRO)==SUMMON_TYPE_SYNCHRO
    end)
    c:RegisterEffect(sl)
    local im=Effect.CreateEffect(c)
    im:SetType(EFFECT_TYPE_SINGLE)
    im:SetCode(EFFECT_IMMUNE_EFFECT)
    im:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
    im:SetRange(LOCATION_MZONE)
    im:SetValue(function(e,te) return te:GetOwner()~=e:GetHandler() end)
    c:RegisterEffect(packProtectionHint(im))
    local a=Effect.CreateEffect(c)
    a:SetDescription(aux.Stringid(id,0))
    a:SetType(EFFECT_TYPE_IGNITION)
    a:SetRange(LOCATION_MZONE)
    a:SetCountLimit(1)
    a:SetTarget(s.atktg)
    a:SetOperation(s.atkop)
    c:RegisterEffect(a)
    local n=Effect.CreateEffect(c)
    n:SetDescription(aux.Stringid(id,1))
    n:SetCategory(CATEGORY_NEGATE|CATEGORY_REMOVE)
    n:SetType(EFFECT_TYPE_QUICK_O)
    n:SetCode(EVENT_CHAINING)
    n:SetRange(LOCATION_MZONE)
    n:SetCountLimit(1)
    n:SetCondition(s.negcon)
    n:SetCost(s.negcost)
    n:SetTarget(s.negtg)
    n:SetOperation(s.negop)
    c:RegisterEffect(n)
    local b=Effect.CreateEffect(c)
    b:SetDescription(aux.Stringid(id,2))
    b:SetCategory(CATEGORY_REMOVE|CATEGORY_SPECIAL_SUMMON)
    b:SetType(EFFECT_TYPE_QUICK_O)
    b:SetCode(EVENT_CHAINING)
    b:SetRange(LOCATION_MZONE)
    b:SetCondition(s.dodgecon)
    b:SetTarget(s.dodgetg)
    b:SetOperation(s.dodgeop)
    c:RegisterEffect(b)
end
-- Non-positive levels require an explicit EFFECT_ALLOW_NEGATIVE in ocgcore.
function s.setzero(c,range)
    local e=Effect.CreateEffect(c)
    e:SetType(EFFECT_TYPE_SINGLE)
    e:SetProperty(EFFECT_FLAG_SINGLE_RANGE|EFFECT_FLAG_CANNOT_DISABLE)
    e:SetRange(range)
    e:SetCode(EFFECT_ALLOW_NEGATIVE)
    e:SetValue(1)
    c:RegisterEffect(e)
    local e2=e:Clone()
    e2:SetCode(EFFECT_CHANGE_LEVEL_FINAL)
    e2:SetValue(0)
    c:RegisterEffect(e2)
end
function s.iszero(c)
    return c:IsMonster() and c:HasLevel() and c:GetLevel()==0
end

function s.tuner(c,sc)
    return c:IsFaceup() and c:IsType(TYPE_TUNER) and s.iszero(c)
        and c:IsCanBeSynchroMaterial(sc) and c:IsAbleToGrave()
end
function s.star(c,sc)
    return c:IsFaceup() and c:IsCode(24696097)
        and c:IsCanBeSynchroMaterial(sc) and c:IsAbleToGrave()
end
function s.materials(tp,sc,mg)
    local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,0,nil)
    if mg then
        if type(mg)=="Card" then
            g=g:Filter(function(c) return c==mg end,nil)
        else
            g=g:Filter(function(c) return mg:IsContains(c) end,nil)
        end
    end
    return g
end
function s.validpair(d,t,tp,sc,must)
    if t==d or not s.star(d,sc) then return false end
    local g=Group.FromCards(t,d)
    if must then
        if type(must)=="Card" then
            if not g:IsContains(must) then return false end
        elseif not g:Includes(must) then return false end
    end
    return Duel.GetLocationCountFromEx(tp,tp,g,sc)>0
end
function s.tfilter(t,g,tp,sc,must)
    return s.tuner(t,sc) and g:IsExists(s.validpair,1,t,t,tp,sc,must)
end
-- Synchro procedure also handles a Quick Synchro caller's mandatory material.
function s.syncon(e,c,must,mg,min,max)
    if c==nil then return true end
    if (min and min>2) or (max and max>0 and max<2) then return false end
    local tp=c:GetControler()
    local g=s.materials(tp,c,mg)
    return g:IsExists(s.tfilter,1,nil,g,tp,c,must)
end
function s.syntg(e,tp,eg,ep,ev,re,r,rp,chk,c,must,mg,min,max)
    local g=s.materials(tp,c,mg)
    if chk==0 then return g:IsExists(s.tfilter,1,nil,g,tp,c,must) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SMATERIAL)
    local tg=g:FilterSelect(tp,s.tfilter,1,1,nil,g,tp,c,must)
    local t=tg:GetFirst()
    if not t then return false end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SMATERIAL)
    local dg=g:FilterSelect(tp,function(d) return s.validpair(d,t,tp,c,must) end,1,1,t)
    if #dg==0 then return false end
    tg:Merge(dg)
    tg:KeepAlive()
    e:SetLabelObject(tg)
    return true
end
function s.synop(e,tp,eg,ep,ev,re,r,rp,c)
    local g=e:GetLabelObject()
    if not g then return end
    c:SetMaterial(g)
    Duel.SendtoGrave(g,REASON_MATERIAL|REASON_SYNCHRO)
    g:DeleteGroup()
end
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>=5 end
end
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
    if Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)<5 then return end
    local c=e:GetHandler()
    local g=Duel.GetDecktopGroup(tp,5)
    Duel.ConfirmDecktop(tp,5)
    local count=g:FilterCount(function(tc) return s.iszero(tc) or tc:IsType(TYPE_TUNER) end,nil)
    Duel.ShuffleDeck(tp)
    if count<1 or not c:IsFaceup() or not c:IsRelateToEffect(e) then return end
    local ex=Effect.CreateEffect(c)
    ex:SetType(EFFECT_TYPE_SINGLE)
    ex:SetCode(EFFECT_EXTRA_ATTACK)
    ex:SetValue(count)
    ex:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
    c:RegisterEffect(ex)
end
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
    return ep==1-tp and Duel.IsChainNegatable(ev)
end
function s.remcost(c)
    return s.iszero(c) and c:IsAbleToRemoveAsCost()
end
function s.negcost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.remcost,tp,LOCATION_GRAVE,0,1,nil) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
    local g=Duel.SelectMatchingCard(tp,s.remcost,tp,LOCATION_GRAVE,0,1,1,nil)
    Duel.Remove(g,POS_FACEUP,REASON_COST)
end
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
    Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
    local rc=re:GetHandler()
    if rc:IsRelateToEffect(re) and rc:IsAbleToRemove() then
        Duel.SetOperationInfo(0,CATEGORY_REMOVE,Group.FromCards(rc),1,0,0)
    end
end
function s.negop(e,tp,eg,ep,ev,re,r,rp)
    if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToEffect(re) then
        Duel.Remove(re:GetHandler(),POS_FACEUP,REASON_EFFECT)
    end
end
function s.dodgecon(e,tp,eg,ep,ev,re,r,rp)
    return ep==1-tp
end
function s.dodgetg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return e:GetHandler():IsAbleToRemove() end
    Duel.SetOperationInfo(0,CATEGORY_REMOVE,e:GetHandler(),1,0,0)
    Duel.SetPossibleOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
function s.revivefilter(c,e,tp)
    return s.iszero(c) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.dodgeop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if not c:IsRelateToEffect(e) or Duel.Remove(c,POS_FACEUP,REASON_EFFECT|REASON_TEMPORARY)==0
        or not c:IsLocation(LOCATION_REMOVED) then return end
    c:RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD,0,1)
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
    if Duel.GetLocationCount(tp,LOCATION_MZONE)>0
        and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.revivefilter),tp,LOCATION_GRAVE,0,1,nil,e,tp)
        and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
        local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.revivefilter),tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
        if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
    end
end
