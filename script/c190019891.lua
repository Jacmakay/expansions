-- Edo Ulquiorra Cifer — Tercera Etapa: Yggdrasil
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019891,slot))
 return e
end
-- Standalone EDOPro Rush Duel implementation draft.
local SINBAD=190019850
local DISTURB=160027062 -- Mad Rare Disturb
local FITZ=160027017 -- Mad Rare Fitz
local MAQUI=160027018 -- Mad Rare Maqui
local function named(c,code) return code~=0 and c:IsCode(code) end
local function disturb(c) return named(c,DISTURB) end
local function face(c) return c:IsFaceup() end
local function dark(c) return c:IsMonster() and c:IsAttribute(ATTRIBUTE_DARK) end
local function opp(tp,filter,loc,...) return Duel.GetMatchingGroup(filter,tp,0,loc,nil,...) end
local function own(tp,filter,loc,...) return Duel.GetMatchingGroup(filter,tp,loc,0,nil,...) end
local function all(c) return true end
local function canback(c) return c:IsAbleToDeck() or (c:IsType(TYPE_FUSION|TYPE_RITUAL) and c.IsAbleToExtra and c:IsAbleToExtra()) end
local function canbackcost(c) return c:IsAbleToDeckAsCost() or (c:IsType(TYPE_FUSION|TYPE_RITUAL) and c.IsAbleToExtraAsCost and c:IsAbleToExtraAsCost()) end
local function back(g,r) if #g>0 then return Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,r or REASON_EFFECT) end return 0 end
local function selectg(tp,g,min,max,hint)
 if #g<min or max<min then return Group.CreateGroup() end
 Duel.Hint(HINT_SELECTMSG,tp,hint or HINTMSG_SELECT)
 return g:Select(tp,min,math.min(max,#g),nil)
end
local function costgroup(tp,n,loc,f,chk,hint,move)
 local g=own(tp,f,loc)
 if chk==0 then return #g>=n end
 move(selectg(tp,g,n,n,hint))
end
local function recycle(n,f)
 return function(e,tp,eg,ep,ev,re,r,rp,chk)
  return costgroup(tp,n,LOCATION_GRAVE,function(c) return canbackcost(c) and (not f or f(c)) end,chk,HINTMSG_TODECK,function(g) back(g,REASON_COST) end)
 end
end
local function discard(n,f)
 return function(e,tp,eg,ep,ev,re,r,rp,chk)
  return costgroup(tp,n,LOCATION_HAND,function(c) return c:IsAbleToGraveAsCost() and (not f or f(c)) end,chk,HINTMSG_TOGRAVE,function(g) Duel.SendtoGrave(g,REASON_COST) end)
 end
end
local function mill(n)
 return function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,n) end
  Duel.DiscardDeck(tp,n,REASON_COST)
 end
end
local function adjust(c,source,code,val,reset,count)
 local e=Effect.CreateEffect(source)
 e:SetType(EFFECT_TYPE_SINGLE) e:SetCode(code) e:SetValue(val)
 e:SetReset(reset or (RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END),count or 1)
 c:RegisterEffect(packProtectionHint(e))
end
local function atk(c,source,n,nextturn)
 adjust(c,source,EFFECT_UPDATE_ATTACK,n,RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,nextturn and 2 or 1)
end
local function destroy(tp,g,n) if #g>0 then return Duel.Destroy(selectg(tp,g,1,n,HINTMSG_DESTROY),REASON_EFFECT) end return 0 end
local function flip(tp,g,n)
 if #g>0 then return Duel.ChangePosition(selectg(tp,g,1,n,HINTMSG_POSCHANGE),POS_FACEDOWN_DEFENSE) end return 0
end
local function tohand(tp,g,n,opt)
 if #g==0 or (opt and not Duel.SelectYesNo(tp,aux.Stringid(id,1))) then return 0 end
 local sg=selectg(tp,g,1,n,HINTMSG_ATOHAND)
 local ct=Duel.SendtoHand(sg,nil,REASON_EFFECT)
 if ct>0 then Duel.ConfirmCards(1-tp,sg:Filter(Card.IsLocation,nil,LOCATION_HAND)) end return ct
end
local function handable(c,f) return c:IsAbleToHand() and f(c) end
local function spg(e,tp,f)
 return own(tp,function(c) return f(c) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP) end,LOCATION_GRAVE)
end
local function summon(e,tp,g,n,opt)
 local z=Duel.GetLocationCount(tp,LOCATION_MZONE)
 if z<=0 or #g==0 or (opt and not Duel.SelectYesNo(tp,aux.Stringid(id,1))) then return 0 end
 return Duel.SpecialSummon(selectg(tp,g,1,math.min(n,z),HINTMSG_SPSUMMON),0,tp,tp,false,false,POS_FACEUP)
end
local function choose(tp,opts)
 local a,b={},{} for i,v in ipairs(opts) do if v then a[#a+1]=i b[#b+1]=aux.Stringid(id,i-1) end end
 if #a==0 then return 0 elseif #a==1 then return a[1] end
 return a[Duel.SelectOption(tp,table.unpack(b))+1]
end
local function effect(c,spell,cost,tg,op,hard,condition)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetType(spell and EFFECT_TYPE_ACTIVATE or EFFECT_TYPE_IGNITION)
 if spell then e:SetCode(EVENT_FREE_CHAIN) else e:SetRange(LOCATION_MZONE) end
 if hard then e:SetCountLimit(1,id) elseif not spell then e:SetCountLimit(1) end
 if condition then e:SetCondition(condition) end
 if cost then e:SetCost(cost) end
 e:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return tg(e,tp) end end)
 e:SetOperation(function(e,tp) op(e,tp,e:GetHandler()) end)
 c:RegisterEffect(e) return e
end
local function namechange(c,code,loc)
 if code==0 then return end
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_SINGLE) e:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e:SetCode(EFFECT_CHANGE_CODE) e:SetRange(loc) e:SetValue(code) c:RegisterEffect(e)
end
local function protect(c,opponent)
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_SINGLE) e:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e:SetRange(LOCATION_MZONE) e:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 e:SetValue(function(e,re,rp) return not opponent or rp~=e:GetHandlerPlayer() end) c:RegisterEffect(packProtectionHint(e))
end
local function contact(c,a,b,union)
 c:EnableReviveLimit() Fusion.AddProcCode2(c,a,b,false,true)
 Fusion.AddContactProc(c,function(tp)
  return own(tp,function(tc) return tc:IsFaceup() and canbackcost(tc) and (tc:IsLocation(LOCATION_MZONE) or (union and tc:IsOriginalType(TYPE_UNION) and tc:GetEquipTarget()~=nil)) end,union and (LOCATION_MZONE|LOCATION_SZONE) or LOCATION_MZONE)
 end,function(g,tp,fc) back(g,REASON_COST|REASON_MATERIAL|REASON_FUSION) end,nil,nil,SUMMON_TYPE_FUSION)
end
local function union(c) return c:IsOriginalType(TYPE_UNION) end
local function sin(c) return c:IsFaceup() and c:IsCode(SINBAD) end
local function equip(c,tc,tp)
 if not tc or not tc:IsFaceup() or Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return false end
 if not Duel.Equip(tp,c,tc,true) then return false end
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_SINGLE) e:SetCode(EFFECT_EQUIP_LIMIT) e:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
 e:SetValue(function(e,x) return x==tc end) e:SetReset(RESET_EVENT|RESETS_STANDARD) c:RegisterEffect(e)
 return true
end
local function unionbon(c,n,protection)
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_EQUIP) e:SetCode(EFFECT_UPDATE_ATTACK) e:SetValue(n) c:RegisterEffect(e)
 if protection then local e2=e:Clone() e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT) e2:SetValue(function(e,re,rp) return rp~=e:GetHandlerPlayer() end) c:RegisterEffect(packProtectionHint(e2)) end
end
local function equipgy(tp,tc,n)
 local g=own(tp,union,LOCATION_GRAVE)
 local z=Duel.GetLocationCount(tp,LOCATION_SZONE)
 if #g==0 or z<=0 then return end
 local sg=selectg(tp,g,1,math.min(n,z),HINTMSG_EQUIP)
 for x in aux.Next(sg) do equip(x,tc,tp) end
end
local function setattack(c,n) adjust(c,c,EFFECT_EXTRA_ATTACK,n) end

local function fusop(c,code,fieldgy)
 local function ff(fc) return fc:IsType(TYPE_FUSION) and fc:ListsCodeAsMaterial(code) end
 local function extra(e,tp,mg) return own(tp,function(tc) return canback(tc) and (fieldgy or (union(tc) and tc:GetEquipTarget()~=nil)) end,fieldgy and LOCATION_GRAVE or LOCATION_SZONE) end
 local function mf(tc) return tc:IsLocation(LOCATION_MZONE) and tc:IsFaceup() and canback(tc) end
 return Fusion.CreateSummonEff(c,ff,mf,extra,Fusion.ShuffleMaterial)
end
local function canfusion(fe,e,tp)
 return fe:GetTarget()(e,tp,nil,0,0,nil,0,0,0)
end
local function dofusion(fe,e,tp) fe:GetOperation()(e,tp,nil,0,0,nil,0,0) end
local function tributeone(c,code)
 if code==0 then return end
 aux.AddNormalSummonProcedure(c,true,true,1,1,SUMMON_TYPE_TRIBUTE,aux.Stringid(id,3),function(x) return x:IsFaceup() and x:IsCode(code) end)
end

function s.initial_effect(c)
 contact(c,190019833,190019892,false) protect(c,true)
 local function rf(x) return x:IsType(TYPE_RITUAL) and x:IsRace(RACE_FIEND) and x:IsAttribute(ATTRIBUTE_DARK) end
 local function ritualgroups(e,tp)
 local mg=own(tp,function(x) return x:IsMonster() and x:HasLevel() and x:GetLevel()>0 and canback(x) end,LOCATION_GRAVE)
 local rg=own(tp,function(x) return rf(x) and x:IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,true,POS_FACEUP) and mg:CheckWithSumGreater(Card.GetLevel,x:GetLevel()) end,LOCATION_EXTRA)
 return mg,rg end
 local function opts(e,tp) local mg,rg=ritualgroups(e,tp) local z=Duel.GetLocationCount(tp,LOCATION_MZONE)>0 return {#opp(tp,canback,LOCATION_ONFIELD)>0,z and #rg>0,z and #spg(e,tp,rf)>0,#opp(tp,function(x) return x:IsFaceup() and x:IsCanTurnSet() end,LOCATION_MZONE)>0} end
 effect(c,false,recycle(3),function(e,tp) local o=opts(e,tp) return o[1] or o[2] or o[3] or o[4] end,function(e,tp,c)
 local k=choose(tp,opts(e,tp)) if k==1 then back(selectg(tp,opp(tp,canback,LOCATION_ONFIELD),1,2,HINTMSG_TODECK)) elseif k==2 then local mg,rg=ritualgroups(e,tp) local tc=selectg(tp,rg,1,1,HINTMSG_SPSUMMON):GetFirst() if not tc then return end Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK) local sg=mg:SelectWithSumGreater(tp,Card.GetLevel,tc:GetLevel()) if #sg>0 then tc:SetMaterial(sg) back(sg,REASON_EFFECT|REASON_MATERIAL|REASON_RITUAL) if Duel.SpecialSummon(tc,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP)>0 then tc:CompleteProcedure() end end elseif k==3 then if summon(e,tp,spg(e,tp,rf),1)>0 then Duel.Draw(tp,1,REASON_EFFECT) end elseif k==4 then Duel.ChangePosition(opp(tp,function(x) return x:IsFaceup() and x:IsCanTurnSet() end,LOCATION_MZONE),POS_FACEDOWN_DEFENSE) end end,true)
end
