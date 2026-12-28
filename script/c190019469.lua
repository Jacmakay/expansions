-- Harbinger of Frost Yuki-Onna - Eternal Winter Release
-- EDOPro Rush Duel custom Frost card
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 elseif code==EFFECT_INDESTRUCTABLE_BATTLE then slot=7
 elseif code==EFFECT_CANNOT_TO_DECK then slot=6
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019469,slot))
 return e
end
local function wz(c) return c:IsAttribute(ATTRIBUTE_WATER) and c:IsRace(RACE_ZOMBIE) end
local function wzgrave(c) return wz(c) and c:IsAbleToDeck() end
local function millcost(n)
 return function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.IsPlayerCanDiscardDeck(tp,n) end
  Duel.DiscardDeck(tp,n,REASON_COST)
 end
end
local function onfield(c) return c:IsFaceup() and wz(c) end
local function act(c,cost,target,operation,category)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetDescription(aux.Stringid(id,9))
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 if category then e:SetCategory(category) end
 if cost then e:SetCost(cost) end
 if target then e:SetTarget(target) end
 e:SetOperation(operation)
 c:RegisterEffect(e)
end

function s.batval(e,opponent) return opponent and opponent:IsSummonLocation(LOCATION_GRAVE) end
function s.atkfilter(c) return true end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.atkfilter,tp,0,LOCATION_MZONE,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,1-tp,LOCATION_MZONE)
end
function s.op(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 local g=Duel.SelectMatchingCard(tp,s.atkfilter,tp,0,LOCATION_MZONE,1,2,nil)
 local ct=Duel.Destroy(g,REASON_EFFECT)
 if ct>0 and e:GetHandler():IsFaceup() then
  local e1=Effect.CreateEffect(e:GetHandler())
  e1:SetType(EFFECT_TYPE_SINGLE) e1:SetCode(EFFECT_UPDATE_ATTACK)
  e1:SetValue(ct*500) e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
  e:GetHandler():RegisterEffect(e1)
 end
end
-- Continuous: this face-up card cannot be returned to the Extra Deck
-- by card effects. EFFECT_CANNOT_TO_DECK also covers Extra Deck returns.
-- On newer cores, filter for REASON_EFFECT so costs/rules remain legal.
-- Older EDOPro cores may not provide the reason argument, in which
-- case this acts as unconditional protection while the card is face-up.
function s.cannotreturn(e,tc,tp,reason,re)
 return reason==nil or (reason & REASON_EFFECT)~=0
end

function s.initial_effect(c)
 c:EnableReviveLimit()
 -- No in-monster Ritual Summon procedure: Ritual Spells perform Ritual Summoning.
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE) e1:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 e1:SetValue(function(e,re,rp) return rp~=e:GetHandlerPlayer() end) c:RegisterEffect(packProtectionHint(e1))
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_SINGLE) e2:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
 e2:SetValue(s.batval) c:RegisterEffect(packProtectionHint(e2))
 -- Additional continuous Extra Deck return protection (face-up only).
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_SINGLE)
 e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e3:SetRange(LOCATION_MZONE)
 e3:SetCode(EFFECT_CANNOT_TO_DECK)
 e3:SetValue(s.cannotreturn)
 c:RegisterEffect(packProtectionHint(e3))
 act(c,millcost(3),s.tg,s.op,CATEGORY_DESTROY+CATEGORY_ATKCHANGE)
end
