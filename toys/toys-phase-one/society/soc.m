numP = 100
wealth = rand(numP,1) * 100;
force = ones(numP,1);
numAct = 2;
actVal = 1;

for i = 1 : 1000000
   
   actors = fix(rand(1,numAct)*numP)+1;
   w = wealth(actors);
   poor = find(w==min(w),1);
   if w(poor) > 0 %exchange
   avail = sum(wealth>0);
   actVal = length(actors)* avail/numP;
   actVals = actVal * w / sum(w);
   wealth(actors) = w + actVals;
   wealth(wealth>0) = wealth(wealth>0) - actVal/avail;
   end


   if ~mod(i,1000)
   hist(wealth), pause(.1)
   end
end



%{         
We can imagine a default state of social interactions in which those 
without resources will attempt to take resources from those who have them 
by force.  A set of societal rules can be established to prevent the cost 
of constant physical conflict.  All social systems involve power dynamics.  
When one player has a power advantage within a given set of rules, they 
can often use it to accumulate more power.  There is therefore a tendency 
for positive feedback to lead to gross imbalances in power over time.  
When one party has so little power that they no longer benefit from a set 
of rules, they can abandon the rules in favor of force.  While the 
accumulation of power within a set of rules is often coincident with the 
ability to mobilize force, the execution of this force can still have a 
high cost.  Physical conflict can be limited by instituting limits on the 
effects of the positive feedback effects of power dynamics.   Such limits 
can include a minimum level of resources allotted to every participating 
member of the society and a progressively increasing contribution to 
collective resources as individual wealth increases.  Another such limit 
is the guarantee of some degree of power in the form of a vote.  The 
equilibrium point for such a system can often be estimated as the point at 
which it is the cost for those with resources to buy off those without 
resources is equal to the cost of physically resisting them. 

            Various factors can shift the equilibrium point wildly.  The 
most obvious of these is the differential distribution of weaponry, the 
total level of available resources, and the ability of individuals to act 
together as factions.  It is also possible for less obvious factors, such 
as the commitment of an entire populace to the principle of democratic 
rule, to move a society far away from the equilibrium point predicted by 
the balance of force and resources. 
%}