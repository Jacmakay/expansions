-- Terminus — Endless Barrage
local s,id=GetID()
function s.initial_effect(c)
    -- Protect the controller from losing by deck-out while face-up.
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_FIELD)
    e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
    e1:SetRange(LOCATION_MZONE)
    e1:SetTargetRange(1,0)
    e1:SetCode(EFFECT_CANNOT_LOSE_DECK)
    e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET|EFFECT_FLAG_CLIENT_HINT)
    e1:SetDescription(aux.Stringid(id,1))
    c:RegisterEffect(e1)

    -- Protect the controller from losing when LP falls to 0.
    local e2=e1:Clone()
    e2:SetCode(EFFECT_CANNOT_LOSE_LP)
    e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET|EFFECT_FLAG_CLIENT_HINT)
    e2:SetDescription(aux.Stringid(id,2))
    c:RegisterEffect(e2)

    -- Indestructible by battle while Terminus is in a Monster Zone.
    local e7=Effect.CreateEffect(c)
    e7:SetType(EFFECT_TYPE_SINGLE)
    e7:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
    e7:SetRange(LOCATION_MZONE)
    e7:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
    e7:SetValue(1)
    e7:SetProperty(EFFECT_FLAG_SINGLE_RANGE|EFFECT_FLAG_CLIENT_HINT)
    e7:SetDescription(aux.Stringid(id,3))
    c:RegisterEffect(e7)

    -- Indestructible by card effects while Terminus is in a Monster Zone.
    local e8=e7:Clone()
    e8:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
    e8:SetProperty(EFFECT_FLAG_SINGLE_RANGE|EFFECT_FLAG_CLIENT_HINT)
    e8:SetDescription(aux.Stringid(id,4))
    c:RegisterEffect(e8)

    -- Neither player can return this Terminus to the Deck/Extra Deck.
    -- EFFECT_CANNOT_TO_DECK is a player-targeted field restriction;
    -- both sides are covered, but only Terminus is a prohibited target.
    local e9=Effect.CreateEffect(c)
    e9:SetType(EFFECT_TYPE_FIELD)
    e9:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
    e9:SetRange(LOCATION_MZONE)
    e9:SetCode(EFFECT_CANNOT_TO_DECK)
    e9:SetTargetRange(1,1)
    e9:SetTarget(s.decklimit)
    e9:SetProperty(EFFECT_FLAG_PLAYER_TARGET|EFFECT_FLAG_CLIENT_HINT)
    e9:SetDescription(aux.Stringid(id,5))
    c:RegisterEffect(e9)

    -- Neither player can return this Terminus to the hand.
    -- Use the same player-targeted restriction as the Deck protection,
    -- scoped to this Terminus only (not to every monster on the field).
    local e10=e9:Clone()
    e10:SetCode(EFFECT_CANNOT_TO_HAND)
    e10:SetProperty(EFFECT_FLAG_PLAYER_TARGET|EFFECT_FLAG_CLIENT_HINT)
    e10:SetDescription(aux.Stringid(id,6))
    c:RegisterEffect(e10)

    -- Permanently lock Terminus's battle position while on the field.
    -- Prevent manual changes, changes by card effects, and face-down turns.
    local e11=Effect.CreateEffect(c)
    e11:SetType(EFFECT_TYPE_SINGLE)
    e11:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
    e11:SetCode(EFFECT_CANNOT_CHANGE_POSITION)
    e11:SetProperty(EFFECT_FLAG_SINGLE_RANGE|EFFECT_FLAG_CLIENT_HINT|EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
    e11:SetRange(LOCATION_MZONE)
    e11:SetDescription(aux.Stringid(id,7))
    c:RegisterEffect(e11)

    local e12=e11:Clone()
    e12:SetCode(EFFECT_CANNOT_CHANGE_POS_E)
    e12:SetProperty(EFFECT_FLAG_SINGLE_RANGE|EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
    c:RegisterEffect(e12)

    local e13=e11:Clone()
    e13:SetCode(EFFECT_CANNOT_TURN_SET)
    e13:SetProperty(EFFECT_FLAG_SINGLE_RANGE|EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
    c:RegisterEffect(e13)


 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetDescription(aux.Stringid(id,0))
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end

function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,1) end
 Duel.DiscardDeck(tp,1,REASON_COST)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil) end
end
function s.change(c,tc,value)
 local x=Effect.CreateEffect(c)
 x:SetType(EFFECT_TYPE_SINGLE)
 x:SetCode(EFFECT_UPDATE_ATTACK)
 x:SetValue(value)
 x:SetReset(RESET_EVENT|RESETS_STANDARD)
 tc:RegisterEffect(x)
end
function s.op(e,tp)
 local c=e:GetHandler()
 local pool=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)
 if #pool==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 local g=pool:Select(tp,1,#pool,nil)
 local fields={}
 for tc in aux.Next(g) do fields[tc]=tc:GetFieldID() end
 local function remains(tc)
  return tc:IsLocation(LOCATION_MZONE) and tc:IsControler(1-tp) and tc:IsFaceup()
   and tc:GetFieldID()==fields[tc]
 end
 while #g>0 do
  local before={}
  for tc in aux.Next(g) do before[tc]=tc:GetAttack() end
  Duel.Destroy(g,REASON_EFFECT)
  if c:IsRelateToEffect(e) and c:IsFaceup() then s.change(c,c,1000) end
  local left=g:Filter(remains,nil)
  if #left==0 then break end
  for tc in aux.Next(left) do
   if tc:GetAttack()>0 and not tc:IsImmuneToEffect(e) then s.change(c,tc,-1000) end
  end
  local zero=left:Filter(function(tc) return tc:GetAttack()<=0 end,nil)
  if #zero>0 then
   Duel.Hint(HINT_CARD,0,id)
   Duel.SendtoGrave(zero,REASON_RULE,1-tp)
  end
  -- Do not loop forever on a fixed-ATK or unaffected survivor.
  local progress=false
  local nextg=left:Filter(remains,nil)
  for tc in aux.Next(nextg) do
   if tc:GetAttack()<before[tc] then progress=true end
  end
  if #nextg==0 or not progress then break end
  g=nextg
  Duel.BreakEffect()
 end
end

function s.decklimit(e,c)
 return c==e:GetHandler()
end
