-- Edo Ulquiorra Cifer - Resurreccion Murcielago
local s,id=GetID()

local H={}
local ENDRESET=RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END
function H.ritspell(c) return c:IsSpell() and c:IsType(TYPE_RITUAL) end
function H.andf(a,b) return function(c) return a(c) and b(c) end end
function H.exists(tp,f,loc,opp,n) return Duel.IsExistingMatchingCard(f,tp,loc,opp or 0,n or 1,nil) end
function H.select(tp,f,loc,opp,min,max,hint)
 Duel.Hint(HINT_SELECTMSG,tp,hint); return Duel.SelectMatchingCard(tp,f,tp,loc,opp,min,max,nil)
end
function H.handfilter(f) return function(c) return f(c) and c:IsAbleToHand() end end
function H.canadd(tp,f) return H.exists(tp,aux.NecroValleyFilter(H.handfilter(f)),LOCATION_GRAVE) end
function H.add(tp,f,opt)
 f=aux.NecroValleyFilter(H.handfilter(f)); if not H.exists(tp,f,LOCATION_GRAVE) then return false end
 if opt and not Duel.SelectYesNo(tp,aux.Stringid(id,0)) then return false end
 local g=H.select(tp,f,LOCATION_GRAVE,0,1,1,HINTMSG_ATOHAND)
 if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g); return true end
 return false
end
function H.discard(tp,chk,f)
 f=H.andf(f or aux.TRUE,Card.IsAbleToGraveAsCost)
 if chk==0 then return H.exists(tp,f,LOCATION_HAND) end
 local g=H.select(tp,f,LOCATION_HAND,0,1,1,HINTMSG_TOGRAVE); return Duel.SendtoGrave(g,REASON_COST)==1
end
function H.effect(c,code,val,reset,count)
 local x=Effect.CreateEffect(c); x:SetType(EFFECT_TYPE_SINGLE); x:SetCode(code); x:SetValue(val)
 if reset then x:SetReset(reset,count or 1) end; c:RegisterEffect(x); return x
end
function H.live(e) local c=e:GetHandler(); return c:IsFaceup() and c:IsRelateToEffect(e) end
function H.atk(e,n,lasting)
 if H.live(e) then H.effect(e:GetHandler(),EFFECT_UPDATE_ATTACK,n,ENDRESET,lasting or 1) end
end
function H.register(c,typ,code,category,cost,check,op,cond,hard)
 local e=Effect.CreateEffect(c); e:SetType(typ); e:SetCode(code); e:SetCategory(category)
 if typ==EFFECT_TYPE_IGNITION then e:SetRange(LOCATION_MZONE); e:SetCountLimit(1) end
 if hard then e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH) end
 if cond then e:SetCondition(cond) end
 if cost then e:SetCost(function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return cost(e,tp,0) end; cost(e,tp,1) end) end
 e:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return not check or check(e,tp) end end)
 e:SetOperation(op); c:RegisterEffect(e); return e
end
function H.ign(c,cat,cost,check,op) return H.register(c,EFFECT_TYPE_IGNITION,EVENT_FREE_CHAIN,cat,cost,check,op) end
function H.destroyable(c) return c:IsDestructable() end
function H.dest(tp,max) if not H.exists(tp,H.destroyable,0,LOCATION_ONFIELD) then return 0 end; return Duel.Destroy(H.select(tp,H.destroyable,0,LOCATION_ONFIELD,1,max,HINTMSG_DESTROY),REASON_EFFECT) end
function H.canopp(tp) return H.exists(tp,H.destroyable,0,LOCATION_ONFIELD) end
function H.draw(tp,n) if Duel.IsPlayerCanDraw(tp,n) then return Duel.Draw(tp,n,REASON_EFFECT) end; return 0 end
function H.choice(tp,options)
 local labels,keys={},{}; for i,v in ipairs(options) do if v then labels[#labels+1]=aux.Stringid(id,i-1); keys[#keys+1]=i end end
 if #keys==0 then return 0 end; if #keys==1 then return keys[1] end
 return keys[Duel.SelectOption(tp,table.unpack(labels))+1]
end

function s.initial_effect(c)
 c:EnableReviveLimit()
 H.ign(c,CATEGORY_DESTROY|CATEGORY_DRAW|CATEGORY_TOHAND|CATEGORY_ATKCHANGE,function(e,tp,chk) return H.discard(tp,chk) end,function(e,tp) return (H.canopp(tp) and Duel.IsPlayerCanDraw(tp,1)) or H.canadd(tp,H.ritspell) end,function(e,tp)
  local op=H.choice(tp,{H.canopp(tp) and Duel.IsPlayerCanDraw(tp,1),H.canadd(tp,H.ritspell)})
  if op==1 then if H.dest(tp,1)>0 then H.draw(tp,1) end elseif op==2 and H.add(tp,H.ritspell,false) then H.atk(e,1500) end
 end)
end
