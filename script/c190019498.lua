-- Encounter: Always Together, Now Keep Going!
-- Custom EDOPro Rush Duel script; artwork ID 190019498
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

local function single(c,code,value)
    local e=Effect.CreateEffect(c)
    e:SetType(EFFECT_TYPE_SINGLE)
    e:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
    e:SetRange(LOCATION_MZONE)
    e:SetCode(code)
    e:SetValue(value)
    c:RegisterEffect(e)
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
    c:RegisterEffect(e)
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
    s.listed_names={DAWN}
    activate(c,s.cost,s.tg,s.op,true,true):SetCondition(s.con)
end
local function level(c,...)
    if not c:IsMonster() or c:IsType(TYPE_XYZ|TYPE_LINK) then return false end
    local lv=c:GetLevel()
    if c:IsCode(DAWN) and c:GetOriginalLevel()<=1 then lv=0 end
    for _,v in ipairs({...}) do if lv==v then return true end end
    return false
end
local function low(c,e,tp)
    return level(c,0,1) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP)
end
function s.con(e,tp)
    return has(tp,function(c) return c:IsFaceup() and level(c,0,1,9) end,LOCATION_MZONE,0,1)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    local g=Duel.GetMatchingGroup(function(c)
        return c:IsAbleToGraveAsCost() and (has(tp,low,LOCATION_GRAVE,0,1,e,tp) or level(c,0,1))
    end,tp,LOCATION_HAND,0,nil)
    if chk==0 then return #g>0 end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
    Duel.SendtoGrave(g:Select(tp,1,1,nil),REASON_COST)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and (has(tp,low,LOCATION_GRAVE,0,1,e,tp) or has(tp,function(c) return level(c,0,1) and c:IsAbleToGraveAsCost() end,LOCATION_HAND,0,1)) end
end
function s.op(e,tp)
    if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
    local g=pick(tp,low,LOCATION_GRAVE,0,1,1,e,tp)
    if #g==0 or Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)==0 then return end
    if onfield(tp,DAWN) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
        local tc=pick(tp,face,LOCATION_MZONE,0,1,1,DAWN):GetFirst()
        if tc then
            temp(tc,EFFECT_SET_BASE_ATTACK,2500,0,e:GetHandler())
            temp(tc,EFFECT_SET_BASE_DEFENSE,2500,0,e:GetHandler())
        end
    end
end
