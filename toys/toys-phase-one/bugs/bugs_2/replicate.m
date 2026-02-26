function[bugout]=replicate(bugin)
%replicates

[a,b,reg]=size(bugin);
bugout=bugin;
bugout(1,1,5)=bugin(1,1,5)+1;
bugout(1,2,5)=0;
bugout(1,1,2)=fix(rand*3)-1; %set direction
bugout(1,2,2)=fix(rand*3)-1;
bugout(1,2,6)=0;

%pheromones
for i=2:4
    bugout(1,i,8)=bugin(1,i,8)-bugin(1,i,8)/10+rand*((bugin(1,i,8))/20);
end

for evo =4:reg
    if bugin(1,1,evo)== 4 || 6 
    mutate=fix(rand*100); %mutate patience
    if mutate >50
        bugout(1,1,evo)=bugin(1,1,evo)+ bugin(1,1,evo)/10 - (bugin(1,1,evo)/20)*rand; % 10% change
    elseif mutate<5
        bugout(1,1,evo)=bugin(1,1,evo)*(9*rand+1); % * 10 change
    elseif mutate<10 
        bugout(1,1,evo)=bugin(1,1,evo)*rand; % * 1/X change
    end
    if bugout(1,1,evo)>1000
        bugout(1,1,evo)=1000;
    end
    end
end


    
