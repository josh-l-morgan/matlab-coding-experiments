function[bugout]=replicate(bugin)
%replicates

[a,b,reg]=size(bugin);
bugout=bugin;

bugout(1,1,2)=fix(rand*3)-1; %set direction
bugout(1,2,2)=fix(rand*3)-1;

for evo =4:reg
    mutate=fix(rand*100); %mutate patience
    if mutate >60
        bugout(1,1,evo)=bugin(1,1,evo)+ bugin(1,1,evo)/10 - (bugin(1,1,evo)/20)*rand;
    elseif mutate<5
        bugout(1,1,evo)=bugin(1,1,evo)*(9*rand+1);
    elseif mutate<10 
        bugout(1,1,evo)=bugin(1,1,evo)*rand;
    end
end


    
