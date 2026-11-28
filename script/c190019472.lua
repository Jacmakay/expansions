-- Wizaihla Servitor of Finality
-- Custom EDOPro Rush Duel script; artwork ID 190019472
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

function s.initial_effect(c)
    c:EnableReviveLimit()
    Fusion.AddProcMix(c,false,true,galaxy,galaxy)
    s.listed_names={SOVEREIGN}
    activate(c,recycle(galaxy,2),s.tg,s.op)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return cansummon(e,tp,SOVEREIGN,LOCATION_HAND|LOCATION_GRAVE) or (onfield(tp,SOVEREIGN) and has(tp,Card.IsAbleToDeck,0,LOCATION_ONFIELD,1) and Duel.IsPlayerCanDraw(tp,1)) end
end
function s.op(e,tp)
    local a=cansummon(e,tp,SOVEREIGN,LOCATION_HAND|LOCATION_GRAVE)
    local b=onfield(tp,SOVEREIGN) and has(tp,Card.IsAbleToDeck,0,LOCATION_ONFIELD,1) and Duel.IsPlayerCanDraw(tp,1)
    if a and (not b or Duel.SelectOption(tp,aux.Stringid(id,0),aux.Stringid(id,1))==0) then summon(e,tp,SOVEREIGN,LOCATION_HAND|LOCATION_GRAVE)
    elseif b and shuffleopp(tp) then Duel.Draw(tp,1,REASON_EFFECT) end
end
