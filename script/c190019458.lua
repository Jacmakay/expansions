-- Creation of Fortune Squeeze
-- Custom EDOPro Rush Duel script; artwork ID 190019458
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

local function mill(n)
    return function(e,tp,eg,ep,ev,re,r,rp,chk)
        if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,n) end
        Duel.DiscardDeck(tp,n,REASON_COST)
    end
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

function s.initial_effect(c)
    s.listed_names={FORTUNE}
    activate(c,mill(2),nil,s.op)
end
function s.op(e,tp)
    if not recover(tp,FORTUNE) then return end
    Duel.Draw(tp,1,REASON_EFFECT)
    if Duel.GetFlagEffect(tp,id)==0 then
        Duel.RegisterFlagEffect(tp,id,0,0,1)
        local x=Effect.CreateEffect(e:GetHandler())
        x:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
        x:SetCode(EVENT_PRE_BATTLE_DAMAGE)
        x:SetCondition(function(e,tp,eg,ep,ev) return ep==tp and ev>0 and ev>=Duel.GetLP(tp) and Duel.GetLP(tp)>0 end)
        x:SetOperation(function(e,tp,eg,ep,ev)
            Duel.ChangeBattleDamage(tp,Duel.GetLP(tp)-1)
            e:Reset()
        end)
        Duel.RegisterEffect(x,tp)
    end
end
