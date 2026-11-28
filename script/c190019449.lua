-- Harbinger System - Proxy Architect
-- Custom EDOPro Rush Duel script; artwork ID 190019449
local s,id=GetID()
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

local function handcost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToGraveAsCost,tp,LOCATION_HAND,0,1,nil) end
    Duel.DiscardHand(tp,Card.IsAbleToGraveAsCost,1,1,REASON_COST)
end
local function selfcost(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then return c:IsFaceup() and c:IsAbleToGraveAsCost() end
    Duel.SendtoGrave(c,REASON_COST)
end
local function recover(tp,...)
    local codes={...}
    local g=pick(tp,function(c) return c:IsCode(table.unpack(codes)) and c:IsAbleToHand() end,LOCATION_GRAVE,0,1,1)
    if #g==0 then return false end
    if Duel.SendtoHand(g,nil,REASON_EFFECT)==0 then return false end
    Duel.ConfirmCards(1-tp,g)
    return true
end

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

function s.initial_effect(c)
    s.listed_names={ENFORCER,TERMINUS_BLADE}
    activate(c,selfcost,s.tg,s.op)
end
local function filter(c,e,tp)
    return (c:IsCode(TERMINUS_BLADE) or (c:IsCode(ENFORCER) and c:IsLocation(LOCATION_HAND))) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>-1 and has(tp,filter,LOCATION_HAND|LOCATION_GRAVE,0,1,e,tp) end
end
function s.op(e,tp)
    if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
    local g=pick(tp,filter,LOCATION_HAND|LOCATION_GRAVE,0,1,1,e,tp)
    if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
end
