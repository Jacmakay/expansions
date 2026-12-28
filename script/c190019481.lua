-- Harbinger of Stars Pliage
-- Custom Rush Duel / EDOPro | ID 190019481
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019481,slot))
 return e
end
local GY=LOCATION_GRAVE
local MZ=LOCATION_MZONE
local EX=LOCATION_EXTRA
local function has(tp,f,loc,opp,n,...)
    return Duel.IsExistingMatchingCard(f,tp,loc,opp,n,nil,...)
end
local function pick(tp,f,loc,opp,n,m,hint,...)
    local g=Duel.GetMatchingGroup(f,tp,loc,opp,nil,...)
    if #g<n then return Group.CreateGroup() end
    Duel.Hint(HINT_SELECTMSG,tp,hint or HINTMSG_SELECT)
    return g:Select(tp,n,math.min(m,#g),nil)
end
local function yes(tp,index) return Duel.SelectYesNo(tp,aux.Stringid(id,index or 0)) end
local function activate(c,typ,cat,cost,tg,op,hard,event,con)
    local e=Effect.CreateEffect(c)
    e:SetDescription(aux.Stringid(id,0))
    if cat then e:SetCategory(cat) end
    e:SetType(typ)
    if typ==EFFECT_TYPE_IGNITION then e:SetRange(MZ) e:SetCountLimit(1)
    else e:SetCode(event or EVENT_FREE_CHAIN) end
    if hard then e:SetCountLimit(1,id,hard) end
    if con then e:SetCondition(con) end
    if cost then e:SetCost(cost) end
    if tg then e:SetTarget(tg) end
    e:SetOperation(op)
    c:RegisterEffect(packProtectionHint(e))
    return e
end
local function recycle(f,n)
    return function(e,tp,eg,ep,ev,re,r,rp,chk)
        local function filter(c) return c:IsAbleToDeckAsCost() and f(c) end
        if chk==0 then return has(tp,filter,GY,0,n) end
        Duel.SendtoDeck(pick(tp,filter,GY,0,n,n,HINTMSG_TODECK),nil,SEQ_DECKSHUFFLE,REASON_COST)
    end
end
local function mill(n)
    return function(e,tp,eg,ep,ev,re,r,rp,chk)
        if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,n) end
        Duel.DiscardDeck(tp,n,REASON_COST)
    end
end
local function discard(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToGraveAsCost,tp,LOCATION_HAND,0,1,e:GetHandler()) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
    local g=Duel.SelectMatchingCard(tp,Card.IsAbleToGraveAsCost,tp,LOCATION_HAND,0,1,1,e:GetHandler())
    Duel.SendtoGrave(g,REASON_COST)
end
local function monster(c) return c:IsMonster() end
local function facecode(c,...) return c:IsFaceup() and c:IsCode(...) end
local function onfield(tp,...) return has(tp,facecode,MZ,0,1,...) end
local function spfilter(c,e,tp,f,pos)
    return f(c) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,pos)
end
local function canrevive(e,tp,f,loc,pos)
    return Duel.GetLocationCount(tp,MZ)>0 and has(tp,aux.NecroValleyFilter(spfilter),loc or GY,0,1,e,tp,f,pos or POS_FACEUP)
end
local function revive(e,tp,f,loc,pos)
    pos=pos or POS_FACEUP
    if not canrevive(e,tp,f,loc,pos) then return nil end
    local g=pick(tp,aux.NecroValleyFilter(spfilter),loc or GY,0,1,1,HINTMSG_SPSUMMON,e,tp,f,pos)
    local tc=g:GetFirst()
    if tc and Duel.SpecialSummon(tc,0,tp,tp,false,false,pos)>0 then return tc end
    return nil
end
local function thfilter(c,f) return f(c) and c:IsAbleToHand() end
local function canrecover(tp,f) return has(tp,aux.NecroValleyFilter(thfilter),GY,0,1,f) end
local function recover(tp,f)
    local g=pick(tp,aux.NecroValleyFilter(thfilter),GY,0,1,1,HINTMSG_ATOHAND,f)
    if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g) end
end
local function selfsummon(c,check)
    local e=Effect.CreateEffect(c)
    e:SetType(EFFECT_TYPE_FIELD)
    e:SetCode(EFFECT_SPSUMMON_PROC)
    e:SetProperty(EFFECT_FLAG_UNCOPYABLE)
    e:SetRange(LOCATION_HAND)
    e:SetCondition(function(e,c)
        if c==nil then return true end
        local tp=c:GetControler()
        return Duel.GetLocationCount(tp,MZ)>0 and check(tp)
    end)
    c:RegisterEffect(e)
end
local function single(c,code,value,range)
    local e=Effect.CreateEffect(c)
    e:SetType(EFFECT_TYPE_SINGLE)
    e:SetCode(code)
    e:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
    e:SetRange(range or MZ)
    e:SetValue(value)
    c:RegisterEffect(packProtectionHint(e))
    return e
end
local function temp(c,source,code,val,turns,condition)
    local e=Effect.CreateEffect(source)
    e:SetType(EFFECT_TYPE_SINGLE)
    e:SetCode(code)
    if val~=nil then e:SetValue(val) end
    if condition then e:SetCondition(condition) end
    e:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,turns or 1)
    c:RegisterEffect(packProtectionHint(e))
    return e
end
local function oppdestroy(e,re,rp) return rp==1-e:GetHandlerPlayer() end
local function contactgroup(tp)
    return Duel.GetMatchingGroup(function(c) return c:IsFaceup() and c:IsAbleToDeckOrExtraAsCost() end,tp,MZ,0,nil)
end
local function contactop(g)
    Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST|REASON_MATERIAL|REASON_FUSION)
end

local PLIAGE=160213069
s.listed_names={PLIAGE}
local function normal(c) return c:IsMonster() and c:IsType(TYPE_NORMAL) end
local function materials(tp)
    return Duel.GetMatchingGroup(function(c) return c:IsFaceup() and c:IsMonster() and c:IsAbleToGrave() end,tp,MZ,MZ,nil)
end
-- Simulate the proposed name for the legality check without permanently altering a card.
local function legal(fc,oc,code,mg,tp)
    oc:AssumeProperty(ASSUME_CODE,code)
    local ok=fc:CheckFusionMaterial(mg,oc,tp)
    Duel.AssumeReset()
    return ok
end
local function codes(fc,oc,mg,tp)
    local t={}
    for _,code in ipairs(fc.material or {}) do
        if legal(fc,oc,code,mg,tp) then t[#t+1]=code end
    end
    return t
end
local function oppmat(c,fc,mg,tp)
    return c:IsControler(1-tp) and #codes(fc,c,mg,tp)>0
end
local function fusion(fc,e,tp,mg)
    return fc:IsType(TYPE_FUSION) and fc.material and #fc.material>0
        and fc:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false)
        and mg:IsExists(oppmat,1,nil,fc,mg,tp)
end
function s.initial_effect(c)
    selfsummon(c,function(tp) return has(tp,normal,GY,0,1) end)
    single(c,EFFECT_CHANGE_CODE,PLIAGE)
    single(c,EFFECT_INDESTRUCTABLE_EFFECT,oppdestroy)
    activate(c,EFFECT_TYPE_IGNITION,CATEGORY_SPECIAL_SUMMON|CATEGORY_TOGRAVE,recycle(normal,1),s.tg,s.op)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return has(tp,fusion,EX,0,1,e,tp,materials(tp)) end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,EX)
end
function s.op(e,tp)
    local mg=materials(tp)
    local fc=pick(tp,fusion,EX,0,1,1,HINTMSG_SPSUMMON,e,tp,mg):GetFirst()
    if not fc then return end
    Duel.ConfirmCards(1-tp,fc)
    local g=mg:Filter(oppmat,nil,fc,mg,tp)
    if #g==0 then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
    local oc=g:Select(tp,1,1,nil):GetFirst()
    local ct=codes(fc,oc,mg,tp)
    if #ct==0 then return end
    local code=ct[1]
    if #ct>1 then
        local opts={}
        for i,v in ipairs(ct) do
            opts[#opts+1]=v
            opts[#opts+1]=OPCODE_ISCODE
            if i>1 then opts[#opts+1]=OPCODE_OR end
        end
        code=Duel.AnnounceCard(tp,table.unpack(opts))
    end
    temp(oc,e:GetHandler(),EFFECT_CHANGE_CODE,code,1)
    mg=materials(tp)
    if not fc:CheckFusionMaterial(mg,oc,tp) then return end
    local sg=Duel.SelectFusionMaterial(tp,fc,mg,oc,tp)
    if #sg==0 or not sg:IsContains(oc) then return end
    fc:SetMaterial(sg)
    Duel.SendtoGrave(sg,REASON_EFFECT|REASON_MATERIAL|REASON_FUSION)
    Duel.BreakEffect()
    if Duel.SpecialSummon(fc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)>0 then fc:CompleteProcedure() end
end
