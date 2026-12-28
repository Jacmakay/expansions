-- Harbinger of Twilight Parabellum N.O.U.S.
-- Custom EDOPro Rush Duel script; artwork ID 190019479
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019479,slot))
 return e
end
local ENFORCER=190019213
local TERMINUS_BLADE=190019214
local FORTUNE=190019217
local FROST=190019469
local SOVEREIGN=190019471
local FINALITY_BLADE=190019475
local TERMINUS=190019499
local DAWN=190019199

local function activate(c,cost,tg,op,spell,hard)
    local e=Effect.CreateEffect(c)
    e:SetType(spell and EFFECT_TYPE_ACTIVATE or EFFECT_TYPE_IGNITION)
    if spell then e:SetCode(EVENT_FREE_CHAIN) else e:SetRange(LOCATION_MZONE) end
    if hard then e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH) elseif not spell then e:SetCountLimit(1) end
    if cost then e:SetCost(cost) end
    if tg then e:SetTarget(tg) end
    e:SetOperation(op)
    c:RegisterEffect(e)
    return e
end

local function pick(tp,f,loc,opp,min,max,...)
    local g=Duel.GetMatchingGroup(f,tp,loc,opp,nil,...)
    if #g<min or #g==0 then return Group.CreateGroup() end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SELECT)
    return g:Select(tp,min,math.min(max,#g),nil)
end
local function has(tp,f,loc,opp,n,...)
    return Duel.IsExistingMatchingCard(f,tp,loc,opp,n,nil,...)
end
local function face(c,code)
    return c:IsFaceup() and c:IsCode(code)
end
local function onfield(tp,code)
    return has(tp,face,LOCATION_MZONE,0,1,code)
end

local function ld_cost(e,tp,eg,ep,ev,re,r,rp,chk)
    local function filter(c,a) return c:IsMonster() and c:IsAttribute(a) and c:IsAbleToDeckAsCost() end
    local lg=Duel.GetMatchingGroup(filter,tp,LOCATION_GRAVE,0,nil,ATTRIBUTE_LIGHT)
    local dg=Duel.GetMatchingGroup(filter,tp,LOCATION_GRAVE,0,nil,ATTRIBUTE_DARK)
    local valid=lg:Filter(function(c,g) return #g>1 or (#g==1 and not g:IsContains(c)) end,nil,dg)
    if chk==0 then return #valid>0 end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
    local g=valid:Select(tp,1,1,nil)
    dg:Sub(g)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
    g:Merge(dg:Select(tp,1,1,nil))
    Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
end

local function destroy(tp,loc,n,optional)
    if not has(tp,Card.IsDestructable,0,loc,1) then return false end
    if optional and not Duel.SelectYesNo(tp,aux.Stringid(id,0)) then return false end
    local g=pick(tp,Card.IsDestructable,0,loc,1,n or 1)
    return #g>0 and Duel.Destroy(g,REASON_EFFECT)>0
end
local function shuffleopp(tp)
    local g=pick(tp,Card.IsAbleToDeck,0,LOCATION_ONFIELD,1,1)
    return #g>0 and Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)>0
end
local function bounceopp(tp,optional)
    if not has(tp,Card.IsAbleToHand,0,LOCATION_ONFIELD,1) then return false end
    if optional and not Duel.SelectYesNo(tp,aux.Stringid(id,0)) then return false end
    return Duel.SendtoHand(pick(tp,Card.IsAbleToHand,0,LOCATION_ONFIELD,1,1),nil,REASON_EFFECT)>0
end
local function oppsend(tp)
    local g=pick(1-tp,Card.IsAbleToGrave,LOCATION_ONFIELD,0,1,1)
    return #g>0 and Duel.SendtoGrave(g,REASON_EFFECT)>0
end

local function single(c,code,value)
    local e=Effect.CreateEffect(c)
    e:SetType(EFFECT_TYPE_SINGLE)
    e:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
    e:SetRange(LOCATION_MZONE)
    e:SetCode(code)
    e:SetValue(value)
    c:RegisterEffect(packProtectionHint(e))
    return e
end
local function opponent_effect(e,re,rp)
    return rp~=e:GetHandlerPlayer()
end
local function temp(c,code,val,reset,owner)
    local e=Effect.CreateEffect(owner or c)
    e:SetType(EFFECT_TYPE_SINGLE)
    e:SetCode(code)
    if val~=nil then e:SetValue(val) end
    e:SetReset(RESET_EVENT|RESETS_STANDARD|reset)
    c:RegisterEffect(packProtectionHint(e))
    return e
end
local function battleboost(c,n)
    local e=Effect.CreateEffect(c)
    e:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS)
    e:SetCode(EVENT_BATTLE_DESTROYING)
    e:SetCondition(function(e) return e:GetHandler():IsRelateToBattle() and e:GetHandler():IsFaceup() end)
    e:SetOperation(function(e) temp(e:GetHandler(),EFFECT_UPDATE_ATTACK,n,RESET_PHASE|PHASE_END) end)
    c:RegisterEffect(e)
end

function s.initial_effect(c)
    c:EnableReviveLimit()
    Fusion.AddProcMix(c,false,true,190019477,190019478)
    Fusion.AddContactProc(c,s.contactgroup,s.contactop)
    s.listed_names={190019477,190019478}
    single(c,EFFECT_INDESTRUCTABLE_EFFECT,opponent_effect)
    single(c,EFFECT_ATTACK_ALL,1)
    battleboost(c,1000)
    activate(c,ld_cost,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return has(tp,Card.IsAbleToGrave,0,LOCATION_ONFIELD,1) end end,s.op)
end
function s.contactgroup(tp)
    return Duel.GetMatchingGroup(function(c) return c:IsFaceup() and c:IsAbleToDeckAsCost() end,tp,LOCATION_MZONE,0,nil)
end
function s.contactop(g)
    Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST|REASON_MATERIAL|REASON_FUSION)
end
function s.op(e,tp)
    if not oppsend(tp) then return end
    bounceopp(tp,true)
    local g=Duel.GetFieldGroup(tp,0,LOCATION_MZONE)
    if #g>0 then Duel.ChangePosition(g,POS_FACEUP_ATTACK) end
end
