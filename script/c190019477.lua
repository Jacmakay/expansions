-- Harbinger of Parabellum
-- Custom EDOPro Rush Duel script; artwork ID 190019477
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019477,slot))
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

local function recycle(f,n)
    return function(e,tp,eg,ep,ev,re,r,rp,chk)
        local function filter(c) return c:IsAbleToDeckAsCost() and f(c) end
        if chk==0 then return has(tp,filter,LOCATION_GRAVE,0,n) end
        Duel.SendtoDeck(pick(tp,filter,LOCATION_GRAVE,0,n,n),nil,SEQ_DECKSHUFFLE,REASON_COST)
    end
end
local function galaxy(c) return c:IsMonster() and c:IsRace(RACE_GALAXY) end
local function lv7(c) return c:IsMonster() and c:IsLevel(7) end

local function summonfilter(c,e,tp,code,pos)
    return c:IsCode(code) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,pos)
end
local function cansummon(e,tp,code,loc,pos)
    return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and has(tp,summonfilter,loc,0,1,e,tp,code,pos or POS_FACEUP)
end
local function summon(e,tp,code,loc,pos)
    pos=pos or POS_FACEUP
    if not cansummon(e,tp,code,loc,pos) then return false end
    local g=pick(tp,summonfilter,loc,0,1,1,e,tp,code,pos)
    return Duel.SpecialSummon(g,0,tp,tp,false,false,pos)>0
end
local function selfsummon(c,check,pos)
    local e=Effect.CreateEffect(c)
    e:SetType(EFFECT_TYPE_FIELD)
    e:SetCode(EFFECT_SPSUMMON_PROC)
    e:SetProperty(EFFECT_FLAG_UNCOPYABLE)
    e:SetRange(LOCATION_HAND)
    if pos then e:SetProperty(EFFECT_FLAG_UNCOPYABLE|EFFECT_FLAG_SPSUM_PARAM) e:SetTargetRange(pos,0) end
    e:SetCondition(function(e,c)
        if c==nil then return true end
        local tp=c:GetControler()
        return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and check(tp)
    end)
    c:RegisterEffect(e)
end
local function freenormal(c,check)
    local e=Effect.CreateEffect(c)
    e:SetType(EFFECT_TYPE_SINGLE)
    e:SetCode(EFFECT_SUMMON_PROC)
    e:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
    e:SetCondition(function(e,c,minc)
        if c==nil then return true end
        local tp=c:GetControler()
        return minc==0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and (not check or check(tp))
    end)
    c:RegisterEffect(e)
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
    freenormal(c,function(tp) return Duel.GetFieldGroupCount(tp,0,LOCATION_MZONE)>=2 end)
    single(c,EFFECT_INDESTRUCTABLE_EFFECT,function(e,re,rp) return rp~=e:GetHandlerPlayer() and re:IsActiveType(TYPE_TRAP) end)
    battleboost(c,500)
    activate(c,recycle(Card.IsMonster,2),function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.GetFieldGroupCount(tp,0,LOCATION_MZONE)>0 end end,s.op)
end
function s.op(e,tp)
    local g=Duel.GetFieldGroup(tp,0,LOCATION_MZONE)
    if #g>0 then Duel.ChangePosition(g,POS_FACEUP_ATTACK) end
    local c=e:GetHandler()
    if c:IsFaceup() and c:IsRelateToEffect(e) then temp(c,EFFECT_ATTACK_ALL,1,RESET_PHASE|PHASE_END) end
end
